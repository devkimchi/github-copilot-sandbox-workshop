#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$evidence = Join-Path $root 'evidence/aca'
$credentialFile = Join-Path $evidence 'credential-id.txt'

if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md') -PathType Leaf)) {
    throw 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.'
}
if (-not (Get-Command aca -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'aca 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.'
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
        throw '자격 증명 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.'
    }
    ConvertFrom-JsonList $json | Where-Object { "$($_.type)" -match 'copilot' }
}

if (Test-Path -LiteralPath $evidence -PathType Container) {
    Write-Output '기존 폴더 유지: evidence/aca'
}
else {
    New-Item -ItemType Directory -Path $evidence | Out-Null
    Write-Output '폴더 생성: evidence/aca'
}

Write-Output '--- aca --version ---'
& aca --version | Tee-Object -FilePath (Join-Path $evidence 'aca-version.txt')

Write-Output '--- aca doctor ---'
& aca doctor
if ($LASTEXITCODE -ne 0) {
    throw 'aca doctor에서 실패한 항목을 해결한 뒤 다시 실행하세요.'
}

foreach ($name in 'ws-aca', 'ws-aca-open') {
    $sandboxes = & aca sandbox list -l "name=$name" -o json
    if ($LASTEXITCODE -ne 0) {
        throw '샌드박스 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.'
    }
    if (@(ConvertFrom-JsonList $sandboxes).Count -gt 0) {
        throw "name=$name 레이블의 샌드박스가 이미 있습니다. 필요한 결과를 회수한 뒤 aca sandbox delete -l name=$name --yes 명령으로 지우고 다시 실행하세요."
    }
}

$credentials = @(Get-CopilotCredential)
if ($credentials.Count -eq 0) {
    Write-Output 'GitHub Copilot 자격 증명이 없어 새로 만듭니다. 토큰을 물으면 사전 준비에서 만든 fine-grained PAT를 붙여넣고 Enter를 누릅니다.'
    & aca sandboxgroup credential create --type github-copilot
    if ($LASTEXITCODE -ne 0) {
        throw 'GitHub Copilot 자격 증명을 만들지 못했습니다.'
    }
    $credentials = @(Get-CopilotCredential)
}
if ($credentials.Count -ne 1) {
    $list = ($credentials | ForEach-Object { "$($_.name) ($($_.state))" }) -join ', '
    throw "GitHub Copilot 자격 증명이 하나가 아닙니다: $list`n이 실습에 사용할 자격 증명 하나만 남기고 다시 실행하세요."
}

$credentials[0].id | Set-Content -LiteralPath $credentialFile
Write-Output "사용할 자격 증명: $($credentials[0].name) ($($credentials[0].state))"
Write-Output '자격 증명 ID를 evidence/aca/credential-id.txt에 저장했습니다. 샌드박스를 만들고 정리할 때 이 파일을 사용합니다.'
