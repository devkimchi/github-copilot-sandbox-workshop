#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$evidence = Join-Path $root 'evidence/aca'
$nameFile = Join-Path $evidence 'resource-group.txt'
$prefix = 'rg-sandbox-workshop'
$pattern = '^rg-sandbox-workshop-[0-9]{6}$'
$location = 'koreacentral'

if (-not (Get-Command az -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'az 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.'
}

if (Test-Path -LiteralPath $evidence -PathType Container) {
    Write-Output '기존 폴더 유지: evidence/aca'
}
else {
    New-Item -ItemType Directory -Path $evidence | Out-Null
    Write-Output '폴더 생성: evidence/aca'
}

# 저장한 이름은 문서의 명령((Get-Content ...))과 같은 방식으로 읽어 검사하고 다시 사용한다. 파일이 없으면 0으로 채운 6자리 무작위 숫자를 붙이고, 구독에 없는 이름일 때만 저장한다.
if (Test-Path -LiteralPath $nameFile) {
    $lines = @(Get-Content -LiteralPath $nameFile)
    $name = if ($lines.Count -eq 1) { $lines[0] } else { '' }
    if ($name -cnotmatch $pattern) {
        throw 'evidence/aca/resource-group.txt에는 rg-sandbox-workshop-과 6자리 숫자로 된 이름 하나만 있어야 합니다. 파일을 확인한 뒤 다시 실행하세요.'
    }
    Write-Output '기존 이름 사용: evidence/aca/resource-group.txt'
}
else {
    $name = $null
    foreach ($attempt in 1..10) {
        $candidate = '{0}-{1:D6}' -f $prefix, (Get-Random -Maximum 1000000)
        $exists = "$(& az group exists --name $candidate --output tsv)".Trim()
        if ($LASTEXITCODE -ne 0 -or $exists -cnotin 'true', 'false') {
            throw 'az group exists로 이름을 확인하지 못했습니다. az login 상태와 구독을 확인한 뒤 다시 실행하세요.'
        }
        if ($exists -ceq 'false') {
            $name = $candidate
            break
        }
        Write-Output "같은 이름의 리소스 그룹이 있어 다른 이름을 만듭니다: $candidate"
    }
    if (-not $name) {
        throw '겹치지 않는 리소스 그룹 이름을 찾지 못했습니다. 다시 실행하세요.'
    }
    $name | Set-Content -LiteralPath $nameFile
    Write-Output '이름 저장: evidence/aca/resource-group.txt'
}

Write-Output "리소스 그룹 이름: $name"
Write-Output '--- az group create ---'
& az group create --name $name --location $location --output none
if ($LASTEXITCODE -ne 0) {
    throw '리소스 그룹을 만들지 못했습니다. 출력된 오류를 해결한 뒤 다시 실행하세요. 다시 실행하면 저장한 이름을 그대로 사용합니다.'
}
Write-Output '리소스 그룹 이름을 evidence/aca/resource-group.txt에 저장하고 리소스 그룹을 만들었습니다. aca 설정과 정리에서 이 파일을 사용합니다.'
