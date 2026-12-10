#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$observation = Join-Path $root 'evidence/observation.md'
$setup = Join-Path $root 'evidence/setup'
$raw = Join-Path $setup 'environment.txt'

if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw (Get-WorkshopText -Ko "관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: $observation" -En "The observation log is missing. Run the `"Prepare the lab files and evidence folders`" step first: $observation")
}

# The rows and the raw file follow the language of the observation log; prompts and messages follow the workshop language.
$logLanguage = Get-WorkshopObservationLanguage -Path $observation
if (-not $logLanguage) {
    throw (Get-WorkshopObservationLanguageError -Path $observation)
}
function Get-LogText([string]$Ko, [string]$En) {
    Get-WorkshopText -Ko $Ko -En $En -Language $logLanguage
}

function Get-PersonalSandboxSettings {
    $failed = Get-LogText '개인 샌드박스 설정 확인 실패' 'Personal sandbox settings check failed'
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
    if ($entries.Count -eq 0) { return Get-LogText '개인 샌드박스 설정 기본값' 'Personal sandbox settings at defaults' }
    $list = $entries -join ', '
    return Get-LogText "개인 샌드박스 설정 변경($list)" "Personal sandbox settings changed ($list)"
}

# Returns the organization policy answers in a language, in the order of the options.
function Get-OrganizationOptions([string]$Language) {
    @(
        (Get-WorkshopText -Ko '조직 정책 없음((managed) 표시 없음)' -En 'No organization policy (no (managed) label)' -Language $Language),
        (Get-WorkshopText -Ko '조직 정책 있음((managed) 표시 있음)' -En 'Organization policy present ((managed) label shown)' -Language $Language),
        (Get-WorkshopText -Ko '조직 정책 확인하지 않음' -En 'Organization policy not checked' -Language $Language)
    )
}

# Returns the index of the selected option, or the last index when input ends.
function Select-Option([string]$Prompt, [string[]]$Options) {
    Write-Host $Prompt
    for ($i = 0; $i -lt $Options.Count; $i++) { Write-Host "  $($i + 1)) $($Options[$i])" }
    while ($true) {
        $answer = Read-Host (Get-WorkshopText -Ko '번호 선택' -En 'Select a number')
        if ($null -eq $answer) { return $Options.Count - 1 }
        $number = 0
        if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $Options.Count) {
            return $number - 1
        }
        Write-Host (Get-WorkshopText -Ko '목록의 번호를 입력하세요.' -En 'Enter a number from the list.')
    }
}

$settings = Get-PersonalSandboxSettings
$logOptions = Get-OrganizationOptions $logLanguage
if ([Console]::IsInputRedirected) {
    $org = $logOptions[-1]
}
else {
    $choice = Select-Option (Get-WorkshopText -Ko 'Copilot CLI의 /sandbox 화면에 (managed) 표시가 있었나요?' -En 'Did the Copilot CLI /sandbox screen show (managed)?') (Get-OrganizationOptions (Get-WorkshopLanguage))
    $org = $logOptions[$choice]
}
$Policy = "$settings, $org"

New-Item -ItemType Directory -Path $setup -Force | Out-Null

$runtime = [System.Runtime.InteropServices.RuntimeInformation]
$osDescription = $runtime::OSDescription.Trim()
# OSDescription shows Windows 11 as "Microsoft Windows 10.0.<build>". On Windows, record the product
# and the build the way check-prerequisites.ps1 does, and keep OSDescription in the raw file.
$osName = $osDescription
if ($IsWindows) {
    $build = [Environment]::OSVersion.Version.Build
    $osName = if ($build -ge 22000) { "Windows 11 (build $build)" } else { "Windows (build $build)" }
}
$os = "$osName, $($runtime::OSArchitecture), HOST PowerShell $($PSVersionTable.PSVersion)"

function Get-ToolVersion([string]$Name) {
    if (-not (Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue)) {
        return Get-LogText "$Name 설치 안 됨" "$Name not installed"
    }
    $output = & $Name --version 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) {
        return Get-LogText "$Name 버전 확인 실패" "$Name version check failed"
    }
    $first = (@($output | Where-Object { $_.Trim() }) | Select-Object -First 1) -replace '\.\s*$', ''
    if ("$first" -match [regex]::Escape($Name)) { return "$first".Trim() }
    return "$Name $first".Trim()
}
$versions = foreach ($tool in 'copilot', 'node', 'npm', 'git', 'sbx', 'aca') { Get-ToolVersion $tool }

$policyLabel = Get-LogText '시작 전 설정과 조직 정책' 'Initial settings and organization policy'
$osLines = @("OS: $os")
if ($osName -ne $osDescription) { $osLines += "OSDescription: $osDescription" }
$osLines + $versions + @("${policyLabel}: $Policy") |
    Set-Content -LiteralPath $raw

function ConvertTo-Cell([string]$Value) {
    ($Value -replace "`r?`n", ' ').Replace('|', '\|')
}
$osLabel = "| $(Get-LogText 'OS/build와 실행 위치' 'OS/build and execution location') |"
$versionLabel = "| $(Get-LogText 'Copilot/Node/Git/sbx/aca 버전' 'Copilot/Node/Git/sbx/aca versions') |"
$rows = [ordered]@{
    $osLabel               = "$osLabel $(ConvertTo-Cell $os) | evidence/setup/environment.txt |"
    $versionLabel          = "$versionLabel $(ConvertTo-Cell ($versions -join '; ')) | evidence/setup/environment.txt |"
    "| $policyLabel |"     = "| $policyLabel | $(ConvertTo-Cell $Policy) | evidence/setup/environment.txt |"
}

$found = 0
$lines = [System.IO.File]::ReadAllLines($observation) | ForEach-Object {
    $line = $_
    $match = $rows.Keys | Where-Object { $line.StartsWith($_, [StringComparison]::Ordinal) } | Select-Object -First 1
    if ($match) {
        $found++
        $rows[$match]
    }
    else {
        $line
    }
}
if ($found -ne 3) {
    $tableName = Get-LogText '환경과 원자료' 'Environment and raw evidence'
    throw (Get-WorkshopText -Ko "관찰표에서 `"$tableName`" 행을 찾지 못했습니다." -En "Could not find the `"$tableName`" rows in the observation log.")
}
[System.IO.File]::WriteAllLines($observation, [string[]]$lines, [System.Text.UTF8Encoding]::new($false))

Write-Output (Get-WorkshopText -Ko '관찰표의 환경과 원자료에 기록했습니다.' -En 'Recorded in the Environment and raw evidence table of the observation log.')
$rows.Values
