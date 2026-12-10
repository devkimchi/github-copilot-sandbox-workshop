#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$evidence = Join-Path $root 'evidence/aca'
$nameFile = Join-Path $evidence 'resource-group.txt'
$prefix = 'rg-sandbox-workshop'
$pattern = '^rg-sandbox-workshop-[0-9]{6}$'
$location = 'koreacentral'

if (-not (Get-Command az -CommandType Application -ErrorAction SilentlyContinue)) {
    throw (Get-WorkshopText -Ko 'az 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' -En 'The az command was not found. Complete the setup first.')
}

if (Test-Path -LiteralPath $evidence -PathType Container) {
    Write-Output (Get-WorkshopText -Ko '기존 폴더 유지: evidence/aca' -En 'Kept the existing folder: evidence/aca')
}
else {
    New-Item -ItemType Directory -Path $evidence | Out-Null
    Write-Output (Get-WorkshopText -Ko '폴더 생성: evidence/aca' -En 'Created the folder: evidence/aca')
}

# Read a saved name the same way as the commands in the docs ((Get-Content ...)), check it, and reuse it.
# Without the file, append a random six-digit number padded with zeros, and save the name only if
# the subscription doesn't have a resource group with that name.
if (Test-Path -LiteralPath $nameFile) {
    $lines = @(Get-Content -LiteralPath $nameFile)
    $name = if ($lines.Count -eq 1) { $lines[0] } else { '' }
    if ($name -cnotmatch $pattern) {
        throw (Get-WorkshopText -Ko 'evidence/aca/resource-group.txt에는 rg-sandbox-workshop-과 6자리 숫자로 된 이름 하나만 있어야 합니다. 파일을 확인한 뒤 다시 실행하세요.' -En 'evidence/aca/resource-group.txt must contain only one name that consists of rg-sandbox-workshop- and six digits. Check the file and run the script again.')
    }
    Write-Output (Get-WorkshopText -Ko '기존 이름 사용: evidence/aca/resource-group.txt' -En 'Using the saved name: evidence/aca/resource-group.txt')
}
else {
    $name = $null
    foreach ($attempt in 1..10) {
        $candidate = '{0}-{1:D6}' -f $prefix, (Get-Random -Maximum 1000000)
        $exists = "$(& az group exists --name $candidate --output tsv)".Trim()
        if ($LASTEXITCODE -ne 0 -or $exists -cnotin 'true', 'false') {
            throw (Get-WorkshopText -Ko 'az group exists로 이름을 확인하지 못했습니다. az login 상태와 구독을 확인한 뒤 다시 실행하세요.' -En 'Could not check the name with az group exists. Check your az login status and subscription, and run the script again.')
        }
        if ($exists -ceq 'false') {
            $name = $candidate
            break
        }
        Write-Output (Get-WorkshopText -Ko "같은 이름의 리소스 그룹이 있어 다른 이름을 만듭니다: $candidate" -En "A resource group with this name already exists. Generating another name: $candidate")
    }
    if (-not $name) {
        throw (Get-WorkshopText -Ko '겹치지 않는 리소스 그룹 이름을 찾지 못했습니다. 다시 실행하세요.' -En 'Could not find an unused resource group name. Run the script again.')
    }
    $name | Set-Content -LiteralPath $nameFile
    Write-Output (Get-WorkshopText -Ko '이름 저장: evidence/aca/resource-group.txt' -En 'Saved the name: evidence/aca/resource-group.txt')
}

Write-Output (Get-WorkshopText -Ko "리소스 그룹 이름: $name" -En "Resource group name: $name")
Write-Output '--- az group create ---'
& az group create --name $name --location $location --output none
if ($LASTEXITCODE -ne 0) {
    throw (Get-WorkshopText -Ko '리소스 그룹을 만들지 못했습니다. 출력된 오류를 해결한 뒤 다시 실행하세요. 다시 실행하면 저장한 이름을 그대로 사용합니다.' -En 'Could not create the resource group. Fix the error shown above and run the script again. The script then reuses the saved name.')
}
Write-Output (Get-WorkshopText -Ko '리소스 그룹 이름을 evidence/aca/resource-group.txt에 저장하고 리소스 그룹을 만들었습니다. aca 설정과 정리에서 이 파일을 사용합니다.' -En 'Saved the resource group name to evidence/aca/resource-group.txt and created the resource group. The aca configuration and cleanup steps use this file.')
