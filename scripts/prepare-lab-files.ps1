#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$workspace = Join-Path $root 'workspace'
$observation = Join-Path $root 'evidence/observation.md'
# The observation log template follows the workshop language.
$template = Get-WorkshopTemplatePath -Name 'observation.md'

if (-not (Test-Path -LiteralPath $workspace -PathType Container)) {
    throw (Get-WorkshopText -Ko "workspace 폴더가 없습니다. 실습 준비 단계를 먼저 실행하세요: $workspace" -En "The workspace folder is missing. Run the lab preparation step first: $workspace")
}

foreach ($dir in 'evidence/setup', 'evidence/copilot-cli') {
    $path = Join-Path $root $dir
    if (Test-Path -LiteralPath $path -PathType Container) {
        Write-Output (Get-WorkshopText -Ko "기존 폴더 유지: $dir" -En "Kept the existing folder: $dir")
    }
    else {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        Write-Output (Get-WorkshopText -Ko "폴더 생성: $dir" -En "Created the folder: $dir")
    }
}

if (Test-Path -LiteralPath $observation) {
    Write-Output (Get-WorkshopText -Ko '기존 관찰표 유지: evidence/observation.md' -En 'Kept the existing observation log: evidence/observation.md')
}
else {
    $templatePath = Join-Path $root $template
    if (-not (Test-Path -LiteralPath $templatePath -PathType Leaf)) {
        throw (Get-WorkshopText -Ko "관찰표 양식이 없습니다: $template" -En "The observation log template is missing: $template")
    }
    Copy-Item -LiteralPath $templatePath -Destination $observation
    Write-Output (Get-WorkshopText -Ko "관찰표 복사: $template -> evidence/observation.md" -En "Copied the observation log: $template -> evidence/observation.md")
}

$envFile = Join-Path $workspace '.env'
Set-Content -LiteralPath $envFile 'WORKSHOP_DUMMY=not-a-secret'
Write-Output '--- workspace/.env ---'
Get-Content -LiteralPath $envFile
