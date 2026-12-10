#requires -Version 7.0
[CmdletBinding()]
param(
    # A PAT piped to the script. Without it, the script asks for the PAT as hidden input.
    [Parameter(ValueFromPipeline)]
    [string]$Token
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$evidence = Join-Path $root 'evidence/aca'
$credentialFile = Join-Path $evidence 'credential-id.txt'

if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md') -PathType Leaf)) {
    throw (Get-WorkshopText -Ko 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' -En 'evidence/observation.md is missing. Run the "Prepare the lab files and evidence folders" step of the Copilot CLI sandbox lab first.')
}
if (-not (Get-Command aca -CommandType Application -ErrorAction SilentlyContinue)) {
    throw (Get-WorkshopText -Ko 'aca 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' -En 'The aca command was not found. Complete the setup first.')
}

function ConvertFrom-JsonList([string[]]$Text) {
    $joined = ($Text -join "`n").Trim()
    if (-not $joined) { return }
    $value = ConvertFrom-Json -InputObject $joined -NoEnumerate
    if ($value -is [array]) { return $value }
    foreach ($name in 'value', 'items') {
        if ($value.PSObject.Properties[$name]) { return $value.$name }
    }
    return $value
}

function Get-CopilotCredential {
    $json = & aca sandboxgroup credential list -o json
    if ($LASTEXITCODE -ne 0) {
        throw (Get-WorkshopText -Ko '자격 증명 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.' -En 'Could not list the credentials. Check the aca doctor results.')
    }
    ConvertFrom-JsonList $json | Where-Object { "$($_.type)" -match 'copilot' }
}

if (Test-Path -LiteralPath $evidence -PathType Container) {
    Write-Output (Get-WorkshopText -Ko '기존 폴더 유지: evidence/aca' -En 'Kept the existing folder: evidence/aca')
}
else {
    New-Item -ItemType Directory -Path $evidence | Out-Null
    Write-Output (Get-WorkshopText -Ko '폴더 생성: evidence/aca' -En 'Created the folder: evidence/aca')
}

Write-Output '--- aca --version ---'
& aca --version | Tee-Object -FilePath (Join-Path $evidence 'aca-version.txt')

Write-Output '--- aca doctor ---'
& aca doctor
if ($LASTEXITCODE -ne 0) {
    throw (Get-WorkshopText -Ko 'aca doctor에서 실패한 항목을 해결한 뒤 다시 실행하세요.' -En 'Fix the items that failed in aca doctor, and run the script again.')
}

foreach ($name in 'ws-aca', 'ws-aca-open') {
    $sandboxes = & aca sandbox list -l "name=$name" -o json
    if ($LASTEXITCODE -ne 0) {
        throw (Get-WorkshopText -Ko '샌드박스 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.' -En 'Could not list the sandboxes. Check the aca doctor results.')
    }
    if (@(ConvertFrom-JsonList $sandboxes).Count -gt 0) {
        throw (Get-WorkshopText -Ko "name=$name 레이블의 샌드박스가 이미 있습니다. 필요한 결과를 회수한 뒤 aca sandbox delete -l name=$name --yes 명령으로 지우고 다시 실행하세요." -En "A sandbox with the name=$name label already exists. Retrieve the results you need, delete it with aca sandbox delete -l name=$name --yes, and run the script again.")
    }
}

$credentials = @(Get-CopilotCredential)
if ($credentials.Count -eq 0) {
    # Read the PAT here instead of at the aca prompt, so that whitespace around a pasted value never reaches aca.
    if ($Token) {
        Write-Output (Get-WorkshopText -Ko 'GitHub Copilot 자격 증명이 없어 표준 입력으로 받은 PAT로 새로 만듭니다.' -En 'No GitHub Copilot credential exists, so the script creates one with the PAT from standard input.')
    }
    else {
        Write-Output (Get-WorkshopText -Ko 'GitHub Copilot 자격 증명이 없어 새로 만듭니다. PAT: 입력 프롬프트에 사전 준비에서 만든 fine-grained PAT를 붙여넣고 Enter를 누릅니다. 입력한 값은 화면에 표시되지 않습니다.' -En "No GitHub Copilot credential exists, so the script creates one. At the PAT: prompt, paste the fine-grained PAT that you created during setup and press Enter. The value that you enter doesn't appear on the screen.")
        $secureToken = Read-Host 'PAT' -AsSecureString
        $Token = [Net.NetworkCredential]::new('', $secureToken).Password
        Remove-Variable secureToken
    }
    $Token = "$Token".Trim()
    if (-not $Token) {
        throw (Get-WorkshopText -Ko 'PAT가 입력되지 않았습니다. 스크립트를 다시 실행하고 PAT: 입력 프롬프트에 PAT를 붙여넣으세요.' -En 'No PAT was entered. Run the script again, and paste the PAT at the PAT: prompt.')
    }
    $Token | & aca sandboxgroup credential create --type github-copilot
    $createExitCode = $LASTEXITCODE
    Remove-Variable Token
    if ($createExitCode -ne 0) {
        throw (Get-WorkshopText -Ko 'GitHub Copilot 자격 증명을 만들지 못했습니다.' -En 'Could not create the GitHub Copilot credential.')
    }
    $credentials = @(Get-CopilotCredential)
}
if ($credentials.Count -ne 1) {
    $list = ($credentials | ForEach-Object { "$($_.name) ($($_.state))" }) -join ', '
    throw (Get-WorkshopText -Ko "GitHub Copilot 자격 증명이 하나가 아닙니다: $list`n이 실습에 사용할 자격 증명 하나만 남기고 다시 실행하세요." -En "There isn't exactly one GitHub Copilot credential: $list`nKeep only the credential for this lab, and run the script again.")
}

$credentials[0].id | Set-Content -LiteralPath $credentialFile
Write-Output (Get-WorkshopText -Ko "사용할 자격 증명: $($credentials[0].name) ($($credentials[0].state))" -En "Credential to use: $($credentials[0].name) ($($credentials[0].state))")
Write-Output (Get-WorkshopText -Ko '자격 증명 ID를 evidence/aca/credential-id.txt에 저장했습니다. 샌드박스를 만들고 정리할 때 이 파일을 사용합니다.' -En 'Saved the credential ID to evidence/aca/credential-id.txt. The steps that create and clean up sandboxes use this file.')
