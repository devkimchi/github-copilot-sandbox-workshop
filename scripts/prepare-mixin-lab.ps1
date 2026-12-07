#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$evidence = Join-Path $root 'evidence/docker-mixin'
$lock = Join-Path $root 'workspace-docker/package-lock.json'

if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md') -PathType Leaf)) {
    throw 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.'
}
if (-not (Test-Path -LiteralPath $lock -PathType Leaf)) {
    throw 'workspace-docker/package-lock.json이 없습니다. Docker 샌드박스 실습의 준비 단계를 먼저 실행하세요.'
}
if (-not (Get-Command sbx -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'sbx 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.'
}
$names = & sbx ls -q
if ($LASTEXITCODE -ne 0) {
    throw 'sbx ls를 실행하지 못했습니다. sbx login 상태를 확인하세요.'
}
$existing = @($names | Where-Object { $_ -in 'ws-mixin', 'ws-custom' })
if ($existing) {
    throw "같은 이름의 샌드박스가 이미 있습니다: $($existing -join ' ')`n필요한 결과를 보관한 뒤 sbx rm --force $($existing -join ' ') 명령으로 지우고 다시 실행하세요."
}

if (Test-Path -LiteralPath $evidence -PathType Container) {
    Write-Output '기존 폴더 유지: evidence/docker-mixin'
}
else {
    New-Item -ItemType Directory -Path $evidence | Out-Null
    Write-Output '폴더 생성: evidence/docker-mixin'
}

$packages = (Get-Content -LiteralPath $lock -Raw | ConvertFrom-Json -AsHashtable).packages
$versions = foreach ($name in '@playwright/test', 'playwright', 'playwright-core') {
    $entry = if ($packages) { $packages["node_modules/$name"] }
    "$name $(if ($entry) { $entry.version } else { '없음' })"
}
$versions | Set-Content -LiteralPath (Join-Path $evidence 'playwright-version.txt')
& sbx policy ls | Out-File (Join-Path $evidence 'policy-before.txt')
if ($LASTEXITCODE -ne 0) {
    throw 'sbx policy ls를 실행하지 못했습니다.'
}

foreach ($name in 'playwright-version.txt', 'policy-before.txt') {
    Write-Output "--- evidence/docker-mixin/$name ---"
    Get-Content -LiteralPath (Join-Path $evidence $name)
}

if ('ws-clone' -in $names) {
    Write-Output '기본 환경 비교에 사용할 샌드박스: ws-clone'
}
else {
    Write-Warning 'ws-clone이 없습니다. 기본 환경 E2E 단계 전에 Docker 샌드박스 실습의 Clone 샌드박스를 다시 만드세요.'
}
