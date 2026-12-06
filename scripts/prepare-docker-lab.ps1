#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$evidence = Join-Path $root 'evidence/docker'

if (-not (Test-Path -LiteralPath (Join-Path $root 'evidence/observation.md') -PathType Leaf)) {
    throw 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.'
}
if (-not (Get-Command sbx -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'sbx 명령을 찾을 수 없습니다. 사전 준비에서 Docker Sandboxes CLI를 설치하세요.'
}
$names = & sbx ls -q
if ($LASTEXITCODE -ne 0) {
    throw 'sbx ls를 실행하지 못했습니다. sbx login 상태를 확인하세요.'
}
$existing = @($names | Where-Object { $_ -in 'ws-direct', 'ws-clone' })
if ($existing) {
    throw "같은 이름의 샌드박스가 이미 있습니다: $($existing -join ' ')`n필요한 결과를 보관한 뒤 sbx rm --force $($existing -join ' ') 명령으로 지우고 다시 실행하세요."
}

Push-Location $root
try {
    foreach ($target in 'workspace-direct', 'workspace-docker') {
        if (Test-Path -LiteralPath $target) {
            git -C $target rev-parse --verify --quiet baseline | Out-Null
            if ($LASTEXITCODE -ne 0) {
                throw "$($target)에 baseline 태그가 없습니다. 폴더를 확인하세요."
            }
            Write-Output "기존 앱 사용: $target"
        }
        else {
            & (Join-Path $PSScriptRoot 'download-sample.ps1') -Target $target
        }
    }

    if (Test-Path -LiteralPath $evidence -PathType Container) {
        Write-Output '기존 폴더 유지: evidence/docker'
    }
    else {
        New-Item -ItemType Directory -Path $evidence | Out-Null
        Write-Output '폴더 생성: evidence/docker'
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
