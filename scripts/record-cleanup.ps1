#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('copilot', 'docker', 'aca', 'vm')]
    [string]$Target,

    [Parameter(Mandatory, Position = 1)]
    [ValidateNotNullOrEmpty()]
    [string]$Created,

    [Parameter(Mandatory, Position = 2)]
    [ValidateNotNullOrEmpty()]
    [string]$Cleanup,

    [Parameter(Position = 3)]
    [string]$Remaining
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$observation = Join-Path $root 'evidence/observation.md'
if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw (Get-WorkshopText -Ko "관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: $observation" -En "The observation log is missing. Run the `"Prepare the lab files and evidence folders`" step first: $observation")
}

# The row follows the language of the observation log; console messages follow the workshop language.
$logLanguage = Get-WorkshopObservationLanguage -Path $observation
if (-not $logLanguage) {
    throw (Get-WorkshopObservationLanguageError -Path $observation)
}
function Get-LogText([string]$Ko, [string]$En) {
    Get-WorkshopText -Ko $Ko -En $En -Language $logLanguage
}

function Get-FileCount([string]$Name) {
    $folder = Join-Path $root "evidence/$Name"
    if (Test-Path -LiteralPath $folder -PathType Container) {
        $count = @(Get-ChildItem -LiteralPath $folder -File -Recurse).Count
        Get-LogText "evidence/$Name 파일 $($count)개" "evidence/$Name files: $count"
    }
    else {
        Get-LogText "evidence/$Name 없음" "evidence/$Name absent"
    }
}

function ConvertFrom-JsonList([string[]]$Text) {
    $joined = ($Text -join "`n").Trim()
    if (-not $joined) { return }
    $value = ConvertFrom-Json -InputObject $joined -NoEnumerate
    if ($value -is [array]) { return $value }
    foreach ($name in 'value', 'items') {
        if ($value.PSObject.Properties[$name]) { return $value.$name }
    }
    return $value
}

# Returns the global copilot and github secrets in the sbx secret ls table, separated by commas. Finds
# the SCOPE and NAME columns from the header. Returns $null if sbx secret ls fails or prints neither a
# table header nor "No secrets found".
function Get-GlobalSecrets {
    $lines = @(& sbx secret ls 2>$null)
    if ($LASTEXITCODE -ne 0) { return $null }
    $known = $false
    $scope = -1
    $name = -1
    $found = @()
    foreach ($line in $lines) {
        $fields = @("$line".Trim() -split '\s+')
        if ("$line".StartsWith('No secrets found', [StringComparison]::Ordinal)) { $known = $true }
        elseif ($fields -ccontains 'SCOPE' -and $fields -ccontains 'NAME') {
            $scope = [array]::IndexOf($fields, 'SCOPE')
            $name = [array]::IndexOf($fields, 'NAME')
            $known = $true
        }
        elseif ($scope -ge 0 -and $fields.Count -gt [Math]::Max($scope, $name) -and $fields[$scope] -ceq '(global)' -and $fields[$name] -cin 'copilot', 'github') {
            $found += $fields[$name]
        }
    }
    if (-not $known) { return $null }
    (@('copilot', 'github') | Where-Object { $_ -in $found }) -join ','
}

$hasRemaining = $PSBoundParameters.ContainsKey('Remaining')
switch ($Target) {
    'copilot' {
        $label = Get-LogText 'Copilot 교육용 grant/deny' 'Copilot workshop grant/deny'
        $kept = Get-FileCount 'copilot-cli'
        if (-not $hasRemaining) {
            $canary = Join-Path $HOME 'sandbox-canary'
            $count = if (Test-Path -LiteralPath $canary) { @(Get-ChildItem -LiteralPath $canary -File -Recurse).Count } else { 0 }
            $Remaining = Get-LogText "sandbox-canary 파일 $($count)개 남음" "sandbox-canary files remaining: $count"
        }
    }
    'docker' {
        $label = Get-LogText 'Docker 이름/정책' 'Docker names/policies'
        $kept = "$(Get-FileCount 'docker'); $(Get-FileCount 'docker-mixin')"
        if (-not $hasRemaining) {
            $Remaining = Get-LogText 'sbx ls 확인 불가' 'sbx ls unavailable'
            $secretState = Get-LogText 'sbx secret ls 확인 불가' 'sbx secret ls unavailable'
            if (Get-Command sbx -CommandType Application -ErrorAction SilentlyContinue) {
                $names = & sbx ls -q 2>$null
                if ($LASTEXITCODE -eq 0) {
                    $left = @($names | Where-Object { $_ -in 'ws-direct', 'ws-clone', 'ws-mixin', 'ws-custom', 'sbx-kit-builder' })
                    $Remaining = "$(Get-LogText 'sbx ls 결과 남은 교육용 샌드박스:' 'sbx ls workshop sandboxes:') $(if ($left) { $left -join ',' } else { Get-LogText '없음' 'none' })"
                }
                $secrets = Get-GlobalSecrets
                if ($null -ne $secrets) {
                    $secretState = "$(Get-LogText 'sbx secret ls 결과 copilot/github 비밀 값:' 'sbx secret ls copilot/github:') $(if ($secrets) { $secrets } else { Get-LogText '없음' 'none' })"
                }
            }
            $Remaining = "$Remaining; $secretState"
        }
    }
    'aca' {
        $label = Get-LogText 'ACA ID/저장 자원/PAT' 'ACA IDs/stored resources/PAT'
        $kept = Get-FileCount 'aca'
        if (-not $hasRemaining) {
            $Remaining = Get-LogText 'aca 목록 확인 불가' 'aca list unavailable'
            if (Get-Command aca -CommandType Application -ErrorAction SilentlyContinue) {
                $sandboxes = & aca sandbox list -l name=ws-aca -o json 2>$null
                $sandboxesOk = $LASTEXITCODE -eq 0
                $openSandboxes = & aca sandbox list -l name=ws-aca-open -o json 2>$null
                $sandboxesOk = $sandboxesOk -and $LASTEXITCODE -eq 0
                $credentials = & aca sandboxgroup credential list -o json 2>$null
                if ($sandboxesOk -and $LASTEXITCODE -eq 0) {
                    try {
                        $sandboxCount = @(ConvertFrom-JsonList $sandboxes).Count
                        $openSandboxCount = @(ConvertFrom-JsonList $openSandboxes).Count
                        $credentialCount = @(ConvertFrom-JsonList $credentials | Where-Object { "$($_.type)" -match 'copilot' }).Count
                        $Remaining = Get-LogText "aca 목록 결과 ws-aca $($sandboxCount)개, ws-aca-open $($openSandboxCount)개, GitHub Copilot 자격 증명 $($credentialCount)개" "aca list: ws-aca $sandboxCount, ws-aca-open $openSandboxCount, GitHub Copilot credentials $credentialCount"
                    }
                    catch {
                        $Remaining = Get-LogText 'aca 목록 확인 불가' 'aca list unavailable'
                    }
                }
            }
        }
    }
    'vm' {
        $label = Get-LogText '선택 VM 전용 환경' 'Optional dedicated VM environment'
        $kept = Get-LogText '해당 없음' 'Not applicable'
        if (-not $hasRemaining) { $Remaining = Get-LogText '인자로 지정하지 않음' 'Not specified as an argument' }
    }
}

function ConvertTo-Cell([string]$Value) {
    ($Value -replace '[\r\n]', ' ') -replace '\|', '\|'
}
$row = "| $label | $((@($Created, $kept, $Cleanup, $Remaining) | ForEach-Object { ConvertTo-Cell $_ }) -join ' | ') |"

$found = $false
$lines = [IO.File]::ReadAllLines($observation) | ForEach-Object {
    if ($_.StartsWith("| $label |")) {
        $found = $true
        $row
    }
    else {
        $_
    }
}
if (-not $found) {
    throw (Get-WorkshopText -Ko "관찰표에서 `"$label`" 행을 찾지 못했습니다." -En "Could not find the `"$label`" row in the observation log.")
}
[IO.File]::WriteAllLines($observation, [string[]]$lines, [Text.UTF8Encoding]::new($false))

Write-Output (Get-WorkshopText -Ko '관찰표의 복구와 정리에 기록했습니다.' -En 'Recorded in the Recovery and cleanup table of the observation log.')
Write-Output $row
