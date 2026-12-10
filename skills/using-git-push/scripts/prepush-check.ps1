<#
.SYNOPSIS
    推送前核对：本地已提交未推送的改动，是否让 docs/current 的现状过期。

.DESCRIPTION
    只读检查，不改任何文件。退出码：
      0  通过，可以推送（或没有未推送提交）
      1  发现不一致，需先更新现状层
      2  前置条件不满足（脏工作区、没有可比较的基准、没有 docs/current）

.EXAMPLE
    .\prepush-check.ps1

.EXAMPLE
    .\prepush-check.ps1 -Json
#>
[CmdletBinding()]
param(
    [string]$Repo = '',
    [string]$Base = '',
    [string]$RulesFile = '',
    [switch]$Json,
    [switch]$AllowDirty
)

$ErrorActionPreference = 'Stop'

$script:GitCode = 0

function gitq {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & git @GitArgs 2>$null
        $script:GitCode = $LASTEXITCODE
        return $out
    } finally {
        $ErrorActionPreference = $prev
    }
}

function Glob-ToRegex {
    param([string]$Glob)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('^')
    $i = 0
    $special = '\.+()^$|{}[]'
    while ($i -lt $Glob.Length) {
        $c = $Glob[$i]
        if ($c -eq '*') {
            if ((($i + 1) -lt $Glob.Length) -and ($Glob[$i + 1] -eq '*')) {
                [void]$sb.Append('.*')
                $i++
            } else {
                [void]$sb.Append('[^/]*')
            }
        } elseif ($c -eq '?') {
            [void]$sb.Append('[^/]')
        } elseif ($special.IndexOf($c) -ge 0) {
            [void]$sb.Append('\')
            [void]$sb.Append($c)
        } else {
            [void]$sb.Append($c)
        }
        $i++
    }
    [void]$sb.Append('$')
    return New-Object System.Text.RegularExpressions.Regex($sb.ToString())
}

function Emit {
    param(
        [bool]$Ok,
        [string[]]$Issues = @(),
        [string]$BaseRef = '',
        [int]$Commits = 0,
        [string]$ErrorText = ''
    )
    if ($Json) {
        [pscustomobject]@{
            ok      = $Ok
            base    = $BaseRef
            commits = $Commits
            issues  = @($Issues)
            error   = $ErrorText
        } | ConvertTo-Json -Depth 4 -Compress
        return
    }
    if ($ErrorText) {
        Write-Host ("无法检查：{0}" -f $ErrorText) -ForegroundColor Red
        return
    }
    if ($Ok) {
        Write-Host ("通过：可以推送（范围内 {0} 个提交）" -f $Commits) -ForegroundColor Green
        return
    }
    Write-Host ("发现 {0} 处不一致，先处理再推送：" -f @($Issues).Count) -ForegroundColor Yellow
    foreach ($issue in @($Issues)) {
        Write-Host ("  - {0}" -f $issue)
    }
}

if (-not $Repo) {
    $top = gitq rev-parse --show-toplevel
    if (($script:GitCode -ne 0) -or (-not $top)) {
        Emit -Ok $false -ErrorText '不在 git 仓库里'
        exit 2
    }
    $Repo = $top
}
$Repo = (Resolve-Path -LiteralPath $Repo).Path
$Repo = $Repo.TrimEnd('\', '/')

$curDir = Join-Path $Repo 'docs/current'
if (-not (Test-Path -LiteralPath $curDir)) {
    Emit -Ok $false -ErrorText '没有 docs/current/，该仓库没有可核对的现状层；跳过检查（不算通过）'
    exit 2
}

$dirty = @(gitq -C $Repo status --porcelain)
if (($dirty.Count -gt 0) -and (-not $AllowDirty)) {
    Emit -Ok $false -ErrorText ("工作区有 {0} 处未提交改动；文档只描述已提交的现实，先提交或暂存" -f $dirty.Count)
    exit 2
}

if (-not $Base) {
    $up = gitq -C $Repo rev-parse --abbrev-ref --symbolic-full-name '@{upstream}'
    if (($script:GitCode -eq 0) -and $up) {
        $Base = $up
    }
}
if (-not $Base) {
    $branch = gitq -C $Repo rev-parse --abbrev-ref HEAD
    if (($script:GitCode -eq 0) -and $branch -and ($branch -ne 'HEAD')) {
        $candidate = "origin/$branch"
        gitq -C $Repo rev-parse --verify --quiet "refs/remotes/$candidate" | Out-Null
        if ($script:GitCode -eq 0) {
            $Base = $candidate
        }
    }
}
if (-not $Base) {
    Emit -Ok $false -ErrorText '当前分支没有上游，也没有 origin/<当前分支>；用 -Base <ref> 指定比较基准'
    exit 2
}

$mergeBase = gitq -C $Repo merge-base $Base HEAD
if (($script:GitCode -ne 0) -or (-not $mergeBase)) {
    $mergeBase = $Base
}
$range = "$mergeBase..HEAD"

$hashes = @(gitq -C $Repo log --format=%h $range)
$commitCount = @($hashes).Count
if ($commitCount -eq 0) {
    Emit -Ok $true -BaseRef $Base -Commits 0
    exit 0
}
$changed = @(gitq -C $Repo diff --name-only $range)

if (-not $RulesFile) {
    $candidates = @(
        (Join-Path $Repo '.prepush-rules.json'),
        (Join-Path $PSScriptRoot 'prepush-rules.json')
    )
    $found = @($candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) })
    if ($found.Count -gt 0) {
        $RulesFile = $found[0]
    }
}
$rules = @()
if ($RulesFile) {
    $rules = @((Get-Content -Raw -Encoding UTF8 -LiteralPath $RulesFile | ConvertFrom-Json).rules)
}

$issues = New-Object System.Collections.Generic.List[string]
$seen = New-Object System.Collections.Generic.HashSet[string]
$needDocs = New-Object System.Collections.Specialized.OrderedDictionary

foreach ($rule in $rules) {
    if (-not $rule.glob) { continue }
    $rx = Glob-ToRegex $rule.glob
    $hits = @($changed | Where-Object { $rx.IsMatch($_) })
    if ($hits.Count -eq 0) { continue }
    $sample = @()
    foreach ($h in @($hits | Select-Object -First 3)) {
        $sample += $h
    }
    foreach ($doc in @($rule.docs)) {
        if (-not $doc) { continue }
        if (-not (Test-Path -LiteralPath (Join-Path $Repo $doc))) { continue }
        if (-not $needDocs.Contains($doc)) {
            $needDocs[$doc] = @()
        }
        $needDocs[$doc] = @($needDocs[$doc]) + @("{0}（{1} 个文件：{2}）" -f $rule.glob, $hits.Count, ($sample -join ', '))
    }
}

foreach ($doc in @($needDocs.Keys)) {
    $issues.Add(("[规则] {0} 需确认：{1}" -f $doc, (@($needDocs[$doc]) -join '；')))
}

$knownTop = @('skills', 'tools', 'docs', 'LICENSES', '.github', '.githooks')
foreach ($f in @(Get-ChildItem -LiteralPath $curDir -Filter *.md -File)) {
    $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $f.FullName
    $docRel = $f.FullName.Substring($Repo.Length + 1).Replace('\', '/')
    foreach ($m in [regex]::Matches($text, '`([^`\r\n]+)`')) {
        $raw = $m.Groups[1].Value.Trim()
        if ($raw -match '[<>*$%{}|]') { continue }
        if ($raw -match '^[A-Za-z]+://') { continue }
        if ($raw -match '^[A-Za-z]:') { continue }
        if ($raw -match '\.\.(?!\/)') { continue }
        $head = ($raw -split '\s+')[0]
        if (-not $head) { continue }
        $norm = $head -replace '\\', '/'
        $norm = $norm -replace '^\./', ''
        if (-not ($norm -match '/')) { continue }
        $firstSeg = ($norm -split '/')[0]
        if ($knownTop -notcontains $firstSeg) { continue }
        if (Test-Path -LiteralPath (Join-Path $Repo $norm)) { continue }
        $key = "ref|$docRel|$raw"
        if ($seen.Add($key)) {
            $issues.Add(("[引用] {0} 里 {1} 指向的路径不存在" -f $docRel, $raw))
        }
    }
}

$wfDir = Join-Path $Repo 'docs/workflow'
if (Test-Path -LiteralPath $wfDir) {
    foreach ($d in @(Get-ChildItem -LiteralPath $wfDir -Directory)) {
        $status = ''
        $prdPath = Join-Path $d.FullName 'prd.md'
        if (Test-Path -LiteralPath $prdPath) {
            $prdText = Get-Content -Raw -Encoding UTF8 -LiteralPath $prdPath
            $sm = [regex]::Match($prdText, '\*\*状态\*\*[:：]\s*(\S+)')
            if ($sm.Success) { $status = $sm.Groups[1].Value }
        }
        foreach ($g in @(Get-ChildItem -LiteralPath $d.FullName -Filter *.md -File)) {
            if ($g.Name -notmatch '^(sequence-.+|state-.+|er)\.md$') { continue }
            $curFile = Join-Path $curDir $g.Name
            if (-not (Test-Path -LiteralPath $curFile)) { continue }
            $h1 = (Get-FileHash -LiteralPath $g.FullName -Algorithm SHA256).Hash
            $h2 = (Get-FileHash -LiteralPath $curFile -Algorithm SHA256).Hash
            if ($h1 -eq $h2) { continue }
            $st = if ($status) { $status } else { '未知' }
            $key = "fig|{0}|{1}" -f $d.Name, $g.Name
            if ($seen.Add($key)) {
                $issues.Add(("[现场图] docs/workflow/{0}/{1} 与 docs/current/{1} 内容不一致（需求状态：{2}）" -f $d.Name, $g.Name, $st))
            }
        }
    }
}

if ($issues.Count -eq 0) {
    Emit -Ok $true -BaseRef $Base -Commits $commitCount
    exit 0
}
Emit -Ok $false -Issues $issues.ToArray() -BaseRef $Base -Commits $commitCount
exit 1
