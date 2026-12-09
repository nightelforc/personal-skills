#!/usr/bin/env pwsh
# 检查/同步 skills/ 里每个技能与上游仓库的差异。
# 直连 GitHub 在这台机器上会被掐断：默认走本机 7892 代理，可用 -NoProxy 或 SKILLS_PROXY 覆盖。
param(
    [switch]$Apply,
    [switch]$Snapshot,
    [string[]]$Only,
    [switch]$NoProxy
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$skillsDir = Join-Path $repo 'skills'
$manifest = Join-Path $repo 'skills.json'
$changelog = Join-Path $repo 'CHANGELOG.md'
$work = Join-Path $env:TEMP ('skills-update-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory $work -Force | Out-Null

$proxy = if ($NoProxy) { '' } elseif ($env:SKILLS_PROXY) { $env:SKILLS_PROXY } else { 'http://127.0.0.1:7892' }
$proxyArgs = if ($proxy) { @('--proxy', $proxy) } else { @() }

function FileDigest([string]$path) {
    $bytes = [IO.File]::ReadAllBytes($path)
    if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { $bs = $bytes }
    else {
        $text = [Text.Encoding]::UTF8.GetString($bytes) -replace "`r`n", "`n"
        $bs = [Text.Encoding]::UTF8.GetBytes($text)
    }
    $sha = [Security.Cryptography.SHA256]::Create()
    try { ([BitConverter]::ToString($sha.ComputeHash($bs)) -replace '-', '').ToLowerInvariant() } finally { $sha.Dispose() }
}

function DirDigest([string]$dir) {
    $lines = Get-ChildItem $dir -Recurse -File | Sort-Object FullName | ForEach-Object {
        $rel = $_.FullName.Substring($dir.Length).TrimStart('\', '/') -replace '\\', '/'
        "$rel" + ':' + (FileDigest $_.FullName)
    }
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $bs = [Text.Encoding]::UTF8.GetBytes(($lines -join "`n"))
        ([BitConverter]::ToString($sha.ComputeHash($bs)) -replace '-', '').ToLowerInvariant()
    } finally { $sha.Dispose() }
}

function Resolve-Head([string]$url) {
    $slug = ($url -replace '^https://github\.com/', '') -replace '\.git$', ''
    # github.com 的 HTTPS 会被中途掐断，api.github.com 被共享出口 IP 打满 60 次/小时，
    # 所以提交号先走 atom 提要，再退 git+openssl，最后退「按分支取归档」。
    for ($i = 1; $i -le 2; $i++) {
        $atom = (& curl.exe -s -L --max-time 60 @proxyArgs "https://github.com/$slug/commits/HEAD.atom") -join "`n"
        if ($atom -match 'Grit::Commit/([0-9a-f]{40})') { return [pscustomobject]@{ Commit = $Matches[1] } }
        $prev = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $out = & git -c http.sslBackend=openssl -c http.proxy=$proxy -c https.proxy=$proxy ls-remote "https://github.com/$slug.git" HEAD 2>&1
        } finally { $ErrorActionPreference = $prev }
        if ($LASTEXITCODE -eq 0 -and $out -and ($out -join "`n") -match '^([0-9a-f]{40})') { return [pscustomobject]@{ Commit = $Matches[1] } }
    }
    foreach ($br in 'main', 'master') {
        $ref = "refs/heads/$br"
        $probe = & curl.exe -s -L --max-time 180 @proxyArgs -o (Join-Path $work 'probe.tgz') -w '%{http_code}' "https://codeload.github.com/$slug/tar.gz/$ref"
        if ("$probe".Trim() -eq '200') { return [pscustomobject]@{ Commit = $ref } }
    }
    throw "解析不到上游 HEAD: $slug（atom / git / 分支归档都没成功）"
}

function Get-Tarball([string]$url, [string]$commit, [string]$dest) {
    $slug = ($url -replace '^https://github\.com/', '') -replace '\.git$', ''
    $archive = Join-Path $work ('src-' + [guid]::NewGuid().ToString('N').Substring(0, 6) + '.tar.gz')
    $null = & curl.exe -s -L --max-time 300 @proxyArgs -o $archive "https://codeload.github.com/$slug/tar.gz/$commit"
    if (-not (Test-Path $archive) -or (Get-Item $archive).Length -lt 1024) { throw "下载失败: $slug @ $commit" }
    $extract = Join-Path $dest 'src'
    if (Test-Path $extract) { Remove-Item $extract -Recurse -Force }
    New-Item -ItemType Directory $extract -Force | Out-Null
    # 上游偶尔有 Windows 建不出来的条目（例如异常的 AGENTS.md），tar 会报错但继续解；
    # 原生 stderr 在 ErrorActionPreference=Stop 下会打断脚本，这里临时放宽。
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & tar.exe -xzf $archive -C $extract --strip-components=1 2>&1 | Out-Null } finally { $ErrorActionPreference = $prev }
    if (-not (Test-Path (Join-Path $extract 'skills'))) { throw "解压后缺少 skills/ 目录: $archive" }
    $extract
}

function Write-Manifest {
    $m.generatedAt = (Get-Date).ToString('yyyy-MM-ddTHH:mm:sszzz')
    $json = $m | ConvertTo-Json -Depth 8
    [IO.File]::WriteAllText($manifest, $json, (New-Object Text.UTF8Encoding($false)))
}

$m = Get-Content $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
$all = @($m.skills)
if (-not $all.Count) {
    "skills.json 清单为空，没有需要比对的上游技能。"
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
    exit 0
}
$localOnly = @($all | Where-Object { -not $_.upstream } | ForEach-Object { $_.name })
$targets = @($all | Where-Object { $_.upstream -and (-not $Only -or $Only -contains $_.name) })

if ($localOnly.Count) { "跳过没有上游的技能（不覆盖）: $($localOnly -join ', ')" }
if (-not $targets.Count) {
    "没有需要比对的上游技能。"
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
    exit 0
}

if ($Snapshot) {
    foreach ($s in @($m.skills)) {
        $dir = Join-Path $skillsDir $s.name
        if (-not (Test-Path $dir)) { "跳过（目录不存在）: $($s.name)"; continue }
        $s | Add-Member -NotePropertyName contentDigest -NotePropertyValue (DirDigest $dir) -Force
    }
    Write-Manifest
    "已把 $($m.skills.Count) 个技能当前内容记为基线。"
    exit 0
}

$upstreams = @{}
foreach ($g in ($targets | Group-Object upstream)) {
    $head = Resolve-Head $g.Name
    $src = Get-Tarball $g.Name $head.Commit (Join-Path $work ($g.Name -replace '[^a-z0-9]', '-'))
    $upstreams[$g.Name] = [pscustomobject]@{ Commit = $head.Commit; Src = $src }
    "上游 $($g.Name) -> $(if ($head.Commit -match '^[0-9a-f]{40}$') { $head.Commit.Substring(0, 7) } else { $head.Commit })"
}

$rows = @()
$toApply = @()
foreach ($s in $targets) {
    $up = $upstreams[$s.upstream]
    $upDir = Join-Path $up.Src $s.upstreamPath
    if (-not (Test-Path $upDir)) { $rows += [pscustomobject]@{ 技能 = $s.name; 结果 = '上游缺失'; 改 = 0; 增 = 0; 删 = 0; 明细 = $s.upstreamPath }; continue }
    $localDir = Join-Path $skillsDir $s.name
    $localDigest = DirDigest $localDir
    $upDigest = DirDigest $upDir
    $base = $s.contentDigest

    $mod = 0; $add = 0; $del = 0; $detail = @()
    if ($localDigest -ne $upDigest) {
        $lf = @(Get-ChildItem $localDir -Recurse -File | ForEach-Object { $_.FullName.Substring($localDir.Length).TrimStart('\', '/') -replace '\\', '/' })
        $uf = @(Get-ChildItem $upDir -Recurse -File | ForEach-Object { $_.FullName.Substring($upDir.Length).TrimStart('\', '/') -replace '\\', '/' })
        foreach ($p in $uf) {
            if ($lf -notcontains $p) { $add++; $detail += "增 $p"; continue }
            if ((FileDigest (Join-Path $upDir $p)) -ne (FileDigest (Join-Path $localDir $p))) { $mod++; $detail += "改 $p" }
        }
        foreach ($p in ($lf | Where-Object { $uf -notcontains $_ })) { $del++; $detail += "删 $p" }
    }

    if (-not $base) { $verdict = '无基线'; $result = '无法判断' }
    elseif ($localDigest -eq $upDigest) { $result = '未变' }
    elseif ($localDigest -eq $base) { $result = '可更新'; $toApply += [pscustomobject]@{ Skill = $s; Local = $localDir; Up = $upDir; Commit = $up.Commit } }
    else { $result = '冲突（本地也改过，不覆盖）' }

    $rows += [pscustomobject]@{
        技能 = $s.name; 结果 = $result; 改 = $mod; 增 = $add; 删 = $del
        明细 = (($detail | Select-Object -First 6) -join '; ')
    }
}

$rows | Format-Table -AutoSize -Wrap

if (-not $Apply) {
    "`n$($toApply.Count) 个技能可更新；加 -Apply 才会写入。"
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
    exit 0
}
if (-not $toApply.Count) { "没有需要更新的技能。"; exit 0 }

foreach ($a in $toApply) {
    $name = $a.Skill.name
    $dest = Join-Path $skillsDir $name
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Copy-Item $a.Up $dest -Recurse
    $a.Skill | Add-Member -NotePropertyName contentDigest -NotePropertyValue (DirDigest $dest) -Force
    $a.Skill | Add-Member -NotePropertyName baselineCommit -NotePropertyValue $a.Commit -Force
    $a.Skill | Add-Member -NotePropertyName baselineDate -NotePropertyValue ((Get-Date).ToString('yyyy-MM-dd')) -Force
}
Write-Manifest

$stamp = (Get-Date).ToString('yyyy-MM-dd HH:mm')
$names = ($toApply | ForEach-Object { $_.Skill.name }) -join ', '
$commits = ($toApply | ForEach-Object { if ($_.Commit -match '^[0-9a-f]{40}$') { $_.Commit.Substring(0, 7) } else { $_.Commit } } | Select-Object -Unique) -join ', '
$line = "- ${stamp} 同步上游 ${commits}: $names"
$header = "# 更新记录`n`n由 ``tools/update-skills.ps1 -Apply`` 自动追加。`n"
if (-not (Test-Path $changelog)) { [IO.File]::WriteAllText($changelog, $header + "`n" + $line + "`n", (New-Object Text.UTF8Encoding($false))) }
else { [IO.File]::AppendAllText($changelog, $line + "`n", (New-Object Text.UTF8Encoding($false))) }

"已同步 $($toApply.Count) 个技能，并写入 CHANGELOG.md。"
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
