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
foreach ($name in 'AZURE_VM_NAME', 'AZURE_RESOURCE_GROUP', 'AZURE_VM_ADMIN_USERNAME') {
    $value = & azd env get-value $name --environment $env:AZURE_ENV_NAME
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko "배포 출력 확인 실패: $name" -En "Failed to read the deployment output: $name") }
    Write-Host "$name=$value"
}
Write-Host (Get-WorkshopText -Ko 'Azure portal의 해당 VM > 연결 > Bastion으로 접속하세요.' -En 'In the Azure portal, go to the VM and select Connect > Bastion to connect.')
