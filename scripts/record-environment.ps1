#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$observation = Join-Path $root 'evidence/observation.md'
$setup = Join-Path $root 'evidence/setup'
$raw = Join-Path $setup 'environment.txt'

if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw "관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: $observation"
}

function Get-PersonalSandboxSettings {
    $failed = '개인 샌드박스 설정 확인 실패'
    if (-not (Get-Command copilot -CommandType Application -ErrorAction SilentlyContinue)) { return $failed }
    $json = & copilot config --list --json 2>$null
    if ($LASTEXITCODE -ne 0) { return $failed }
    try { $settings = ($json -join "`n") | ConvertFrom-Json -AsHashtable } catch { return $failed }
    $entries = [System.Collections.Generic.List[string]]::new()
    function Add-Entry($Value, [string]$Path) {
        if ($Value -is [System.Collections.IDictionary]) {
            foreach ($key in $Value.Keys) {
                Add-Entry $Value[$key] ($(if ($Path) { "$Path.$key" } else { "$key" }))
            }
        }
        elseif ($Path -eq 'sandbox' -or $Path.StartsWith('sandbox.')) {
            if ($Value -is [bool]) { $entries.Add("$Path=$(if ($Value) { 'on' } else { 'off' })") }
            else { $entries.Add($Path) }
        }
    }
    Add-Entry $settings ''
    if ($entries.Count -eq 0) { return '개인 샌드박스 설정 기본값' }
    return "개인 샌드박스 설정 변경($($entries -join ', '))"
}

function Select-Option([string]$Prompt, [string[]]$Options) {
    Write-Host $Prompt
    for ($i = 0; $i -lt $Options.Count; $i++) { Write-Host "  $($i + 1)) $($Options[$i])" }
    while ($true) {
        $answer = Read-Host '번호 선택'
        if ($null -eq $answer) { return $Options[-1] }
        $number = 0
        if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $Options.Count) {
            return $Options[$number - 1]
        }
        Write-Host '목록의 번호를 입력하세요.'
    }
}

$settings = Get-PersonalSandboxSettings
if ([Console]::IsInputRedirected) {
    $org = '조직 정책 확인하지 않음'
}
else {
    $org = Select-Option 'Copilot CLI의 /sandbox 화면에 (managed) 표시가 있었나요?' @('조직 정책 없음((managed) 표시 없음)', '조직 정책 있음((managed) 표시 있음)', '조직 정책 확인하지 않음')
}
$Policy = "$settings, $org"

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
