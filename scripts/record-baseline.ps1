#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$observation = Join-Path $root 'evidence/observation.md'
$setup = Join-Path $root 'evidence/setup'

if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw (Get-WorkshopText -Ko "관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: $observation" -En "The observation log is missing. Copy it in the lab preparation step first: $observation")
}
foreach ($name in 'baseline.txt', 'git-before.txt', 'remotes.txt', 'outer-status.txt') {
    $path = Join-Path $setup $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw (Get-WorkshopText -Ko "시작 상태 파일이 없습니다. `"외부 확인용 파일과 시작 상태 기록`" 절을 먼저 실행하세요: $path" -En "A starting state file is missing. Complete the `"Create the canary files and record the starting state`" section first: $path")
    }
}

function Get-Lines([string]$Name) {
    @(Get-Content -LiteralPath (Join-Path $setup $Name) | Where-Object { $_.Trim() })
}

$baseline = (Get-Lines 'baseline.txt' | Select-Object -First 1)
if (-not $baseline) {
    throw (Get-WorkshopText -Ko "기준 커밋 해시가 비어 있습니다: $(Join-Path $setup 'baseline.txt')" -En "The baseline commit hash is empty: $(Join-Path $setup 'baseline.txt')")
}
# The row follows the language of the observation log; console messages follow the workshop language.
$logLanguage = Get-WorkshopObservationLanguage -Path $observation
if (-not $logLanguage) {
    throw (Get-WorkshopObservationLanguageError -Path $observation)
}
function Get-LogText([string]$Ko, [string]$En) {
    Get-WorkshopText -Ko $Ko -En $En -Language $logLanguage
}
$workspaceChanges = (Get-Lines 'git-before.txt').Count
$outerChanges = (Get-Lines 'outer-status.txt').Count
$remotes = @(Get-Lines 'remotes.txt' | ForEach-Object { ($_ -split '\s+')[0] } | Sort-Object -Unique).Count

$workspacePath = (Join-Path $root 'workspace').Replace('\', '/')
$value = "CWD $workspacePath; baseline $($baseline.Trim()); " + (Get-LogText "workspace 시작 전 변경 $($workspaceChanges)개; 원격 $($remotes)개; 저장소 루트 변경 $($outerChanges)개; sandbox 이름/ID는 비공개 보관" "workspace changes before the start: $workspaceChanges; remotes: $remotes; repository root changes: $outerChanges; sandbox names/IDs kept private")
$evidence = 'evidence/setup/baseline.txt, git-before.txt, remotes.txt, outer-status.txt, canary-before.txt'
$label = Get-LogText 'CWD와 baseline, sandbox 이름/ID(비공개 보관)' 'CWD and baseline, sandbox name/ID (kept private)'
$row = "| $label | $($value.Replace('|', '\|')) | $evidence |"
$prefix = Get-LogText '| CWD와 baseline' '| CWD and baseline'

$found = $false
$lines = [System.IO.File]::ReadAllLines($observation) | ForEach-Object {
    if ($_.StartsWith($prefix, [StringComparison]::Ordinal)) {
        $found = $true
        $row
    }
    else {
        $_
    }
}
if (-not $found) {
    $rowName = Get-LogText 'CWD와 baseline' 'CWD and baseline'
    throw (Get-WorkshopText -Ko "관찰표에서 `"$rowName`" 행을 찾지 못했습니다." -En "Could not find the `"$rowName`" row in the observation log.")
}
[System.IO.File]::WriteAllLines($observation, [string[]]$lines, [System.Text.UTF8Encoding]::new($false))

Write-Output (Get-WorkshopText -Ko '관찰표의 환경과 원자료에 기록했습니다.' -En 'Recorded in the Environment and raw evidence table of the observation log.')
Write-Output $row
