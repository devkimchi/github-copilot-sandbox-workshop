#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$evidence = Join-Path $root 'evidence/docker-mixin'
$lock = Join-Path $root 'workspace-docker/package-lock.json'

if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md') -PathType Leaf)) {
    throw (Get-WorkshopText -Ko 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' -En 'evidence/observation.md is missing. Run the "Prepare the lab files and evidence folders" step of the Copilot CLI sandbox lab first.')
}
if (-not (Test-Path -LiteralPath $lock -PathType Leaf)) {
    throw (Get-WorkshopText -Ko 'workspace-docker/package-lock.json이 없습니다. Docker 샌드박스 실습의 준비 단계를 먼저 실행하세요.' -En 'workspace-docker/package-lock.json is missing. Run the preparation step of the Docker sandbox lab first.')
}
if (-not (Get-Command sbx -CommandType Application -ErrorAction SilentlyContinue)) {
    throw (Get-WorkshopText -Ko 'sbx 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' -En 'The sbx command was not found. Complete the setup first.')
}
$names = & sbx ls -q
if ($LASTEXITCODE -ne 0) {
    throw (Get-WorkshopText -Ko 'sbx ls를 실행하지 못했습니다. sbx login 상태를 확인하세요.' -En 'Could not run sbx ls. Check your sbx login status.')
}
$existing = @($names | Where-Object { $_ -in 'ws-mixin', 'ws-custom' })
if ($existing) {
    $list = $existing -join ' '
    throw (Get-WorkshopText -Ko "같은 이름의 샌드박스가 이미 있습니다: $list`n필요한 결과를 보관한 뒤 sbx rm --force $list 명령으로 지우고 다시 실행하세요." -En "Sandboxes with the same names already exist: $list`nSave the results you need, delete them with sbx rm --force $list, and run the script again.")
}

if (Test-Path -LiteralPath $evidence -PathType Container) {
    Write-Output (Get-WorkshopText -Ko '기존 폴더 유지: evidence/docker-mixin' -En 'Kept the existing folder: evidence/docker-mixin')
}
else {
    New-Item -ItemType Directory -Path $evidence | Out-Null
    Write-Output (Get-WorkshopText -Ko '폴더 생성: evidence/docker-mixin' -En 'Created the folder: evidence/docker-mixin')
}

$packages = (Get-Content -LiteralPath $lock -Raw | ConvertFrom-Json -AsHashtable).packages
$missing = Get-WorkshopText -Ko '없음' -En 'none'
$versions = foreach ($name in '@playwright/test', 'playwright', 'playwright-core') {
    $entry = if ($packages) { $packages["node_modules/$name"] }
    "$name $(if ($entry) { $entry.version } else { $missing })"
}
$versions | Set-Content -LiteralPath (Join-Path $evidence 'playwright-version.txt')
& sbx policy ls | Out-File (Join-Path $evidence 'policy-before.txt')
if ($LASTEXITCODE -ne 0) {
    throw (Get-WorkshopText -Ko 'sbx policy ls를 실행하지 못했습니다.' -En 'Could not run sbx policy ls.')
}

foreach ($name in 'playwright-version.txt', 'policy-before.txt') {
    Write-Output "--- evidence/docker-mixin/$name ---"
    Get-Content -LiteralPath (Join-Path $evidence $name)
}

if ('ws-clone' -in $names) {
    Write-Output (Get-WorkshopText -Ko '기본 환경 비교에 사용할 샌드박스: ws-clone' -En 'Sandbox to compare with the default environment: ws-clone')
}
else {
    Write-Warning (Get-WorkshopText -Ko 'ws-clone이 없습니다. 기본 환경 E2E 단계 전에 Docker 샌드박스 실습의 Clone 샌드박스를 다시 만드세요.' -En "ws-clone doesn't exist. Before the default environment E2E step, re-create the Clone sandbox from the Docker sandbox lab.")
}
