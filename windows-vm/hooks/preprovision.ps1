#requires -Version 7.0
$ErrorActionPreference = 'Stop'
# azd runs this hook from windows-vm/. Use the shared language helper in the repository;
# without it, read only the WORKSHOP_LANG environment variable.
$languageHelper = Join-Path $PSScriptRoot '../../scripts/workshop-language.ps1'
if (Test-Path -LiteralPath $languageHelper -PathType Leaf) {
    . $languageHelper
}
else {
    # Keep this default in sync with $WORKSHOP_SOURCE_LANG in scripts/workshop-language.ps1.
    $WORKSHOP_SOURCE_LANG = 'en'
    $workshopLanguage = "$env:WORKSHOP_LANG".Trim().ToLowerInvariant()
    if ($workshopLanguage -notin 'ko', 'en') { $workshopLanguage = $WORKSHOP_SOURCE_LANG }
    function Get-WorkshopText([string]$Ko, [string]$En) {
        if ($workshopLanguage -eq 'en') { return $En }
        return $Ko
    }
}
foreach ($name in 'AZURE_ENV_NAME', 'AZURE_LOCATION', 'AZURE_SUBSCRIPTION_ID') {
    $value = [Environment]::GetEnvironmentVariable($name)
    if ([string]::IsNullOrWhiteSpace($value) -or $value -match 'TBD|<|>') {
        throw (Get-WorkshopText -Ko "azd 환경 변수 $name 값을 실제 검증 값으로 설정하세요." -En "Set the azd environment variable $name to a real, verified value.")
    }
}
$imageVersion = [Environment]::GetEnvironmentVariable('WORKSHOP_VM_IMAGE_VERSION')
if ($null -ne $imageVersion -and $imageVersion -cne 'latest' -and $imageVersion -notmatch '^\d+\.\d+\.\d+$') {
    throw (Get-WorkshopText -Ko 'WORKSHOP_VM_IMAGE_VERSION은 latest 또는 확인한 고정 숫자 버전이어야 합니다.' -En 'WORKSHOP_VM_IMAGE_VERSION must be latest or a pinned numeric version that you verified.')
}
