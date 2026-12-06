#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Policy = '인자로 지정하지 않음'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$observation = Join-Path $root 'evidence/observation.md'
$setup = Join-Path $root 'evidence/setup'
$raw = Join-Path $setup 'environment.txt'

if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw "관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: $observation"
}
New-Item -ItemType Directory -Path $setup -Force | Out-Null

$runtime = [System.Runtime.InteropServices.RuntimeInformation]
$os = "$($runtime::OSDescription.Trim()), $($runtime::OSArchitecture), HOST PowerShell $($PSVersionTable.PSVersion)"

function Get-ToolVersion([string]$Name) {
    if (-not (Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue)) {
        return "$Name 설치 안 됨"
    }
    $output = & $Name --version 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) {
        return "$Name 버전 확인 실패"
    }
    $first = @($output | Where-Object { $_.Trim() }) | Select-Object -First 1
    if ("$first" -match [regex]::Escape($Name)) { return "$first".Trim() }
    return "$Name $first".Trim()
}
$versions = foreach ($tool in 'copilot', 'node', 'npm', 'git', 'sbx', 'aca') { Get-ToolVersion $tool }

@("OS: $os") + $versions + @("시작 전 설정과 조직 정책: $Policy") |
    Set-Content -LiteralPath $raw

function ConvertTo-Cell([string]$Value) {
    ($Value -replace "`r?`n", ' ').Replace('|', '\|')
}
$rows = [ordered]@{
    '^\| OS/build와 실행 위치 \|'           = "| OS/build와 실행 위치 | $(ConvertTo-Cell $os) | evidence/setup/environment.txt |"
    '^\| Copilot/Node/Git/sbx/aca 버전 \|' = "| Copilot/Node/Git/sbx/aca 버전 | $(ConvertTo-Cell ($versions -join '; ')) | evidence/setup/environment.txt |"
    '^\| 시작 전 설정과 조직 정책 \|'        = "| 시작 전 설정과 조직 정책 | $(ConvertTo-Cell $Policy) | evidence/setup/environment.txt |"
}

$found = 0
$lines = [System.IO.File]::ReadAllLines($observation) | ForEach-Object {
    $line = $_
    $match = $rows.Keys | Where-Object { $line -match $_ } | Select-Object -First 1
    if ($match) {
        $found++
        $rows[$match]
    }
    else {
        $line
    }
}
if ($found -ne 3) {
    throw '관찰표에서 "환경과 원자료" 행을 찾지 못했습니다.'
}
[System.IO.File]::WriteAllLines($observation, [string[]]$lines, [System.Text.UTF8Encoding]::new($false))

Write-Output '관찰표의 환경과 원자료에 기록했습니다.'
$rows.Values
