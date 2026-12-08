#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$evidence = Join-Path $root 'evidence/docker'

if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md') -PathType Leaf)) {
    throw (Get-WorkshopText -Ko 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' -En 'evidence/observation.md is missing. Run the "Prepare the lab files and evidence folders" step of the Copilot CLI sandbox lab first.')
}
if (-not (Get-Command sbx -CommandType Application -ErrorAction SilentlyContinue)) {
    throw (Get-WorkshopText -Ko 'sbx 명령을 찾을 수 없습니다. 사전 준비에서 Docker Sandboxes CLI를 설치하세요.' -En 'The sbx command was not found. Install the Docker Sandboxes CLI as described in the setup.')
}
$names = & sbx ls -q
if ($LASTEXITCODE -ne 0) {
    throw (Get-WorkshopText -Ko 'sbx ls를 실행하지 못했습니다. sbx login 상태를 확인하세요.' -En 'Could not run sbx ls. Check your sbx login status.')
}
$existing = @($names | Where-Object { $_ -in 'ws-direct', 'ws-clone' })
if ($existing) {
    $list = $existing -join ' '
    throw (Get-WorkshopText -Ko "같은 이름의 샌드박스가 이미 있습니다: $list`n필요한 결과를 보관한 뒤 sbx rm --force $list 명령으로 지우고 다시 실행하세요." -En "Sandboxes with the same names already exist: $list`nSave the results you need, delete them with sbx rm --force $list, and run the script again.")
}

Push-Location $root
try {
    foreach ($target in 'workspace-direct', 'workspace-docker') {
        if (Test-Path -LiteralPath $target) {
            git -C $target rev-parse --verify --quiet baseline | Out-Null
            if ($LASTEXITCODE -ne 0) {
                throw (Get-WorkshopText -Ko "$($target)에 baseline 태그가 없습니다. 폴더를 확인하세요." -En "$target has no baseline tag. Check the folder.")
            }
            Write-Output (Get-WorkshopText -Ko "기존 앱 사용: $target" -En "Using the existing app: $target")
        }
        else {
            & (Join-Path $PSScriptRoot 'download-sample.ps1') -Target $target
        }
    }

    if (Test-Path -LiteralPath $evidence -PathType Container) {
        Write-Output (Get-WorkshopText -Ko '기존 폴더 유지: evidence/docker' -En 'Kept the existing folder: evidence/docker')
    }
    else {
        New-Item -ItemType Directory -Path $evidence | Out-Null
        Write-Output (Get-WorkshopText -Ko '폴더 생성: evidence/docker' -En 'Created the folder: evidence/docker')
    }

    $hash = (Get-FileHash -LiteralPath 'workspace-direct/package.json' -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  package.json" | Set-Content -LiteralPath (Join-Path $evidence 'direct-hash-before.txt')
    git -C workspace-direct status --short | Out-File (Join-Path $evidence 'direct-before.txt')
    git -C workspace-docker status --short | Out-File (Join-Path $evidence 'clone-before.txt')
    git -C workspace-docker remote -v | Out-File (Join-Path $evidence 'remotes-before.txt')
}
finally {
    Pop-Location
}

foreach ($name in 'direct-before.txt', 'direct-hash-before.txt', 'clone-before.txt', 'remotes-before.txt') {
    Write-Output "--- evidence/docker/$name ---"
    Get-Content -LiteralPath (Join-Path $evidence $name)
}
