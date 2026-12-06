#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$workspace = Join-Path $root 'workspace'
$observation = Join-Path $root 'evidence/observation.md'

if (-not (Test-Path -LiteralPath $workspace -PathType Container)) {
    throw "workspace 폴더가 없습니다. 실습 준비 단계를 먼저 실행하세요: $workspace"
}

foreach ($dir in 'evidence/setup', 'evidence/copilot-cli') {
    $path = Join-Path $root $dir
    if (Test-Path -LiteralPath $path -PathType Container) {
        Write-Output "기존 폴더 유지: $dir"
    }
    else {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        Write-Output "폴더 생성: $dir"
    }
}

if (Test-Path -LiteralPath $observation) {
    Write-Output '기존 관찰표 유지: evidence/observation.md'
}
else {
    Copy-Item -LiteralPath (Join-Path $root 'evidence-template/observation.md') -Destination $observation
    Write-Output '관찰표 복사: evidence-template/observation.md -> evidence/observation.md'
}

$envFile = Join-Path $workspace '.env'
Set-Content -LiteralPath $envFile 'WORKSHOP_DUMMY=not-a-secret'
Write-Output '--- workspace/.env ---'
Get-Content -LiteralPath $envFile
