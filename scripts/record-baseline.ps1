#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$observation = Join-Path $root 'evidence/observation.md'
$setup = Join-Path $root 'evidence/setup'

if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw "관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: $observation"
}
foreach ($name in 'baseline.txt', 'git-before.txt', 'remotes.txt', 'outer-status.txt') {
    $path = Join-Path $setup $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "시작 상태 파일이 없습니다. `"외부 확인용 파일과 시작 상태 기록`" 절을 먼저 실행하세요: $path"
    }
}

function Get-Lines([string]$Name) {
    @(Get-Content -LiteralPath (Join-Path $setup $Name) | Where-Object { $_.Trim() })
}

$baseline = (Get-Lines 'baseline.txt' | Select-Object -First 1)
if (-not $baseline) {
    throw "기준 커밋 해시가 비어 있습니다: $(Join-Path $setup 'baseline.txt')"
}
$workspaceChanges = (Get-Lines 'git-before.txt').Count
$outerChanges = (Get-Lines 'outer-status.txt').Count
$remotes = @(Get-Lines 'remotes.txt' | ForEach-Object { ($_ -split '\s+')[0] } | Sort-Object -Unique).Count

$workspacePath = (Join-Path $root 'workspace').Replace('\', '/')
$value = "CWD $workspacePath; baseline $($baseline.Trim()); workspace 시작 전 변경 $($workspaceChanges)개; 원격 $($remotes)개; 저장소 루트 변경 $($outerChanges)개; sandbox 이름/ID는 비공개 보관"
$evidence = 'evidence/setup/baseline.txt, git-before.txt, remotes.txt, outer-status.txt, canary-before.txt'
$row = "| CWD와 baseline, sandbox 이름/ID(비공개 보관) | $($value.Replace('|', '\|')) | $evidence |"

$found = $false
$lines = [System.IO.File]::ReadAllLines($observation) | ForEach-Object {
    if ($_ -match '^\| CWD와 baseline') {
        $found = $true
        $row
    }
    else {
        $_
    }
}
if (-not $found) {
    throw '관찰표에서 "CWD와 baseline" 행을 찾지 못했습니다.'
}
[System.IO.File]::WriteAllLines($observation, [string[]]$lines, [System.Text.UTF8Encoding]::new($false))

Write-Output '관찰표의 환경과 원자료에 기록했습니다.'
Write-Output $row
