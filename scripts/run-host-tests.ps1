#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$workspace = Join-Path $root 'workspace'
$setup = Join-Path $root 'evidence/setup'
$record = Join-Path $PSScriptRoot 'record-observation.ps1'

if (-not (Test-Path -LiteralPath (Join-Path $workspace 'package.json'))) {
    throw (Get-WorkshopText -Ko "workspace/package.json이 없습니다. 실습 준비 단계를 먼저 실행하세요: $workspace" -En "workspace/package.json is missing. Run the lab preparation step first: $workspace")
}
if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md'))) {
    throw (Get-WorkshopText -Ko 'evidence/observation.md가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' -En 'evidence/observation.md is missing. Run the "Prepare the lab files and evidence folders" step first.')
}
# The reasons go into the observation log, so they follow its language.
$logLanguage = Get-WorkshopObservationLanguage -Path (Join-Path $root 'evidence/observation.md')
if (-not $logLanguage) {
    throw (Get-WorkshopObservationLanguageError -Path (Join-Path $root 'evidence/observation.md'))
}
function Get-LogText([string]$Ko, [string]$En) {
    Get-WorkshopText -Ko $Ko -En $En -Language $logLanguage
}
New-Item -ItemType Directory -Path $setup -Force | Out-Null

function Invoke-Step {
    param($Step, $Label, $Log, $OkReason, $FailReason, [string[]]$NpmArgs)

    Write-Output "--- $Label ---"
    Push-Location $workspace
    $ErrorActionPreference = 'Continue'
    # Decode npm output as UTF-8 instead of the console code page, so that symbols such as the
    # test runner's check marks stay intact on screen and in the saved file.
    $consoleEncoding = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
        npm @NpmArgs 2>&1 | ForEach-Object { "$_" } | Tee-Object -FilePath (Join-Path $setup $Log) | Out-Host
        $exitCode = $LASTEXITCODE
    }
    finally {
        [Console]::OutputEncoding = $consoleEncoding
        $ErrorActionPreference = 'Stop'
        Pop-Location
    }
    Write-Output "$Label exit code: $exitCode"
    if ($exitCode -eq 0) {
        & $record $Step SUCCESS $OkReason "$Label exit code: 0" | Out-Host
    }
    else {
        $failure = "$FailReason, $(Get-LogText "evidence/setup/$Log 오류 확인" "see the error in evidence/setup/$Log")"
        & $record $Step ENVIRONMENT_FAILURE $failure "$Label exit code: $exitCode" | Out-Host
    }
    $script:LastStepExitCode = $exitCode
}

Invoke-Step host-npm-ci 'npm ci' npm-ci.txt (Get-LogText '의존성 설치 완료' 'Dependencies installed') (Get-LogText '의존성 설치 실패' 'Dependency installation failed') @('ci')
if ($script:LastStepExitCode -ne 0) {
    Write-Error (Get-WorkshopText -Ko '의존성 설치가 실패해 단위 테스트를 실행하지 않았습니다. 일반 실행 환경을 확인하세요.' -En 'Dependency installation failed, so the unit tests did not run. Check your regular execution environment.') -ErrorAction Continue
    exit $script:LastStepExitCode
}

$env:NO_COLOR = '1'
try {
    Invoke-Step host-unit 'npm run test:unit' unit.txt (Get-LogText '단위 테스트 통과' 'Unit tests passed') (Get-LogText '단위 테스트 실패' 'Unit tests failed') @('run', 'test:unit')
}
finally {
    Remove-Item Env:NO_COLOR -ErrorAction SilentlyContinue
}
exit $script:LastStepExitCode
