#!/usr/bin/env pwsh
# 把本仓库 skills/ 铺到本机 agent 的技能目录（Windows）。
# 只复制、不删目标目录里多出来的文件；内容一致就跳过。
param(
    [string]$Target = (Join-Path $env:USERPROFILE '.agents\skills'),
    [string[]]$Skills,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$srcRoot = Join-Path $repo 'skills'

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

if (-not (Test-Path $srcRoot)) { throw "找不到技能目录: $srcRoot" }
$srcFull = (Resolve-Path $srcRoot).Path.TrimEnd('\')
if (Test-Path $Target) {
    $tgtFull = (Resolve-Path $Target).Path.TrimEnd('\')
    if ($tgtFull -eq $srcFull -or $tgtFull.StartsWith($srcFull + '\')) {
        throw "目标目录位于本仓库内部（$tgtFull），换一个 -Target"
    }
}

$dirs = @(Get-ChildItem $srcRoot -Directory | Where-Object { -not $Skills -or $Skills -contains $_.Name })
if (-not $dirs.Count) {
    if ($Skills) { throw "没有匹配的技能: $($Skills -join ', ')" }
    "skills/ 为空，没有可安装的技能。等第一批技能进来再跑。"
    exit 0
}

$rows = @()
$changed = 0
foreach ($d in $dirs) {
    $dest = Join-Path $Target $d.Name
    $status = '新增'
    if (Test-Path $dest) {
        $status = if ((DirDigest $d.FullName) -eq (DirDigest $dest)) { '未变' } else { '更新' }
    }
    if ($status -ne '未变') {
        $changed++
        if (-not $DryRun) {
            if (Test-Path $dest) {
                $extra = @(Get-ChildItem $dest -Recurse -File | ForEach-Object { $_.FullName.Substring($dest.Length).TrimStart('\', '/') } |
                    Where-Object { -not (Test-Path (Join-Path $d.FullName $_)) })
                if ($extra.Count) { "  注意：$($d.Name) 目标目录有 $($extra.Count) 个源里没有的文件，按惯例保留" }
                Remove-Item $dest -Recurse -Force
            }
            New-Item -ItemType Directory (Split-Path $dest -Parent) -Force | Out-Null
            Copy-Item $d.FullName $dest -Recurse -Force
            if (-not (Test-Path (Join-Path $dest 'SKILL.md'))) { throw "复制后缺少 SKILL.md: $dest" }
        }
    }
    $rows += [pscustomobject]@{ 技能 = $d.Name; 状态 = $status }
}

$rows | Format-Table -AutoSize
"目标目录: $Target"
if ($DryRun) { "预演：$changed 个技能会被写入（加 -DryRun 只看看不写，去掉才真复制）" }
else { "完成：$changed 个技能写入，$($rows.Count - $changed) 个已是最新。" }
