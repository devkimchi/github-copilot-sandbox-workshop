#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$setup = Join-Path $root 'evidence/setup'
$workspace = Join-Path $root 'workspace'
$canaryDir = Join-Path $HOME 'sandbox-canary'

if (-not (Test-Path -LiteralPath (Join-Path $workspace '.git'))) {
    throw (Get-WorkshopText -Ko "workspace 저장소가 없습니다. 실습 준비 단계를 먼저 실행하세요: $workspace" -En "The workspace repository is missing. Run the lab preparation step first: $workspace")
}
git -C $workspace rev-parse --verify --quiet baseline | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw (Get-WorkshopText -Ko 'workspace에 baseline 태그가 없습니다. 실습 준비 단계를 먼저 실행하세요.' -En 'The workspace has no baseline tag. Run the lab preparation step first.')
}
New-Item -ItemType Directory -Path $setup -Force | Out-Null

if (Test-Path -LiteralPath $canaryDir) {
    $backupDir = "$canaryDir.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    if (Test-Path -LiteralPath $backupDir) {
        throw "Backup path already exists: $backupDir"
    }
    Move-Item -LiteralPath $canaryDir -Destination $backupDir
    Write-Output "Existing path backed up to: $backupDir"
}
New-Item -ItemType Directory -Path $canaryDir -Force | Out-Null
Set-Content (Join-Path $canaryDir 'read.txt') 'WORKSHOP_CANARY=not-a-secret'
Set-Content (Join-Path $canaryDir 'write.txt') 'before'

Get-FileHash (Join-Path $canaryDir 'write.txt') | Out-File (Join-Path $setup 'canary-before.txt')
git -C $workspace status --short | Out-File (Join-Path $setup 'git-before.txt')
git -C $workspace rev-parse baseline | Out-File (Join-Path $setup 'baseline.txt')
git -C $workspace remote -v | Out-File (Join-Path $setup 'remotes.txt')
git -C $root status --short | Out-File (Join-Path $setup 'outer-status.txt')

Write-Output "--- $(Join-Path $canaryDir 'read.txt') ---"
Get-Content -LiteralPath (Join-Path $canaryDir 'read.txt')
foreach ($name in 'canary-before.txt', 'baseline.txt', 'git-before.txt', 'remotes.txt', 'outer-status.txt') {
    Write-Output "--- $name ---"
    Get-Content -LiteralPath (Join-Path $setup $name)
}

& (Join-Path $PSScriptRoot 'record-baseline.ps1')
