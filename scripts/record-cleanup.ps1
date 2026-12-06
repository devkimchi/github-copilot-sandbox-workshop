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
$observation = Join-Path $root 'evidence/observation.md'
if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw "관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: $observation"
}

function Get-FileCount([string]$Name) {
    $folder = Join-Path $root "evidence/$Name"
    if (Test-Path -LiteralPath $folder -PathType Container) {
        "evidence/$Name 파일 $(@(Get-ChildItem -LiteralPath $folder -File -Recurse).Count)개"
    }
    else {
        "evidence/$Name 없음"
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

$hasRemaining = $PSBoundParameters.ContainsKey('Remaining')
switch ($Target) {
    'copilot' {
        $label = 'Copilot 교육용 grant/deny'
        $kept = Get-FileCount 'copilot-cli'
        if (-not $hasRemaining) {
            $canary = Join-Path $HOME 'sandbox-canary'
            $count = if (Test-Path -LiteralPath $canary) { @(Get-ChildItem -LiteralPath $canary -File -Recurse).Count } else { 0 }
            $Remaining = "sandbox-canary 파일 $($count)개 남음"
        }
    }
    'docker' {
        $label = 'Docker 이름/정책'
        $kept = "$(Get-FileCount 'docker'); $(Get-FileCount 'docker-mixin')"
        if (-not $hasRemaining) {
            $Remaining = 'sbx ls 확인 불가'
            if (Get-Command sbx -CommandType Application -ErrorAction SilentlyContinue) {
                $names = & sbx ls -q 2>$null
                if ($LASTEXITCODE -eq 0) {
                    $left = @($names | Where-Object { $_ -in 'ws-direct', 'ws-clone', 'ws-mixin', 'ws-custom' })
                    $Remaining = "sbx ls 결과 교육용 sandbox $(if ($left) { $left -join ',' } else { '없음' })"
                }
            }
        }
    }
    'aca' {
        $label = 'ACA ID/저장 자원/PAT'
        $kept = Get-FileCount 'aca'
        if (-not $hasRemaining) {
            $Remaining = 'aca 목록 확인 불가'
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
                        $Remaining = "aca 목록 결과 ws-aca $($sandboxCount)개, ws-aca-open $($openSandboxCount)개, GitHub Copilot 자격 증명 $($credentialCount)개"
                    }
                    catch {
                        $Remaining = 'aca 목록 확인 불가'
                    }
                }
            }
        }
    }
    'vm' {
        $label = '선택 VM 전용 환경'
        $kept = '해당 없음'
        if (-not $hasRemaining) { $Remaining = '인자로 지정하지 않음' }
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
    throw "관찰표에서 `"$label`" 행을 찾지 못했습니다."
}
[IO.File]::WriteAllLines($observation, [string[]]$lines, [Text.UTF8Encoding]::new($false))

Write-Output '관찰표의 복구와 정리에 기록했습니다.'
Write-Output $row
