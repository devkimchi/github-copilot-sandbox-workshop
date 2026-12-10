#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('\A[0-9a-fA-F]{40}\z')]
    [string]$CommitSha
)

$ErrorActionPreference = 'Stop'
# This script runs inside the VM without the repository, so it reads only the WORKSHOP_LANG
# environment variable. Keep the default in sync with $WORKSHOP_SOURCE_LANG in
# scripts/workshop-language.ps1.
$WORKSHOP_SOURCE_LANG = 'en'
$workshopLanguage = "$env:WORKSHOP_LANG".Trim().ToLowerInvariant()
if ($workshopLanguage -notin 'ko', 'en') { $workshopLanguage = $WORKSHOP_SOURCE_LANG }
function Get-WorkshopText([string]$Ko, [string]$En) {
    if ($workshopLanguage -eq 'en') { return $En }
    return $Ko
}

$target = Join-Path $PSScriptRoot 'install-vm-tools.ps1'
if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
    throw (Get-WorkshopText -Ko "설치 스크립트가 없습니다: $target" -En "The installation script is missing: $target")
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = "$target.$timestamp"
$temporary = Join-Path $PSScriptRoot ".install-vm-tools.$([guid]::NewGuid().ToString('N')).tmp"
$url = "https://raw.githubusercontent.com/devkimchi/github-copilot-sandbox-workshop/$CommitSha/windows-vm/scripts/install-vm-tools.ps1"
$previousProtocol = [Net.ServicePointManager]::SecurityProtocol

try {
    [IO.File]::Copy($target, $backup, $false)
    Write-Host (Get-WorkshopText -Ko "[INFO] 기존 파일을 백업했습니다: $backup" -En "[INFO] Backed up the existing file: $backup")

    [Net.ServicePointManager]::SecurityProtocol = $previousProtocol -bor [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $url -OutFile $temporary -UseBasicParsing -TimeoutSec 60 -ErrorAction Stop
    $content = [IO.File]::ReadAllText($temporary, [Text.Encoding]::UTF8)

    $tokens = $null
    $parseErrors = $null
    [System.Management.Automation.Language.Parser]::ParseInput(
        $content, [ref]$tokens, [ref]$parseErrors
    ) | Out-Null
    if ([string]::IsNullOrWhiteSpace($content) -or $parseErrors.Count -gt 0) {
        throw (Get-WorkshopText -Ko "다운로드한 스크립트가 비어 있거나 구문 오류가 있습니다.`n$($parseErrors | Out-String)" -En "The downloaded script is empty or has syntax errors.`n$($parseErrors | Out-String)")
    }

    [IO.File]::WriteAllText($temporary, $content, (New-Object Text.UTF8Encoding $true))
    # An untyped $null becomes an empty backup path when PowerShell calls this method.
    [IO.File]::Replace($temporary, $target, [NullString]::Value)
    Write-Host (Get-WorkshopText -Ko "[PASS] 설치 스크립트를 갱신했습니다: $target (commit=$CommitSha)" -En "[PASS] Updated the installation script: $target (commit=$CommitSha)")
    Write-Host (Get-WorkshopText -Ko '[INFO] 설치 스크립트를 검토한 뒤 별도로 실행하세요. 자동 실행하지 않았습니다.' -En '[INFO] Review the installation script, then run it separately. It was not run automatically.')
}
finally {
    [Net.ServicePointManager]::SecurityProtocol = $previousProtocol
    if (Test-Path -LiteralPath $temporary) {
        Remove-Item -LiteralPath $temporary -Force -ErrorAction Stop
    }
}
