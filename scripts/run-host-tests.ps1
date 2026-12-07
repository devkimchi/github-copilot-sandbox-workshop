#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$workspace = Join-Path $root 'workspace'
$setup = Join-Path $root 'evidence/setup'
$record = Join-Path $PSScriptRoot 'record-observation.ps1'

if (-not (Test-Path -LiteralPath (Join-Path $workspace 'package.json'))) {
    throw "workspace/package.json이 없습니다. 실습 준비 단계를 먼저 실행하세요: $workspace"
}
if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md'))) {
    throw 'evidence/observation.md가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.'
}
New-Item -ItemType Directory -Path $setup -Force | Out-Null

function Invoke-Step {
    param($Step, $Label, $Log, $OkReason, $FailReason, [string[]]$NpmArgs)

    Write-Output "--- $Label ---"
    Push-Location $workspace
    $ErrorActionPreference = 'Continue'
    try {
        npm @NpmArgs 2>&1 | ForEach-Object { "$_" } | Tee-Object -FilePath (Join-Path $setup $Log) | Out-Host
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = 'Stop'
        Pop-Location
    }
    Write-Output "$Label exit code: $exitCode"
    if ($exitCode -eq 0) {
        & $record $Step SUCCESS $OkReason "$Label exit code: 0" | Out-Host
    }
    else {
        & $record $Step ENVIRONMENT_FAILURE "$FailReason, evidence/setup/$Log 오류 확인" "$Label exit code: $exitCode" | Out-Host
    }
    $script:LastStepExitCode = $exitCode
}

Invoke-Step host-npm-ci 'npm ci' npm-ci.txt '의존성 설치 완료' '의존성 설치 실패' @('ci')
if ($script:LastStepExitCode -ne 0) {
    Write-Error '의존성 설치가 실패해 단위 테스트를 실행하지 않았습니다. 일반 실행 환경을 확인하세요.' -ErrorAction Continue
    exit $script:LastStepExitCode
}

$env:NO_COLOR = '1'
try {
    Invoke-Step host-unit 'npm run test:unit' unit.txt '단위 테스트 통과' '단위 테스트 실패' @('run', 'test:unit')
}
finally {
    Remove-Item Env:NO_COLOR -ErrorAction SilentlyContinue
}
exit $script:LastStepExitCode
