#requires -Version 7.0
[CmdletBinding()]
param(
    [ValidatePattern('^workspace(?:-[A-Za-z0-9_-]+)?$')]
    [string]$Target = 'workspace'
)

$ErrorActionPreference = 'Stop'
# This script can run alone. Use the shared language helper when it is next to this
# script; otherwise read only the WORKSHOP_LANG environment variable.
$languageHelper = Join-Path $PSScriptRoot 'workshop-language.ps1'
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
$sha = '9cd9a450f923c7a084bd47d661877d82ff710826'
$paths = @(
    '.gitignore', 'LICENSE', 'astro.config.mjs', 'db', 'drizzle.config.ts',
    'e2e-tests', 'eslint.config.js', 'package.json', 'package-lock.json',
    'playwright.config.ts', 'public', 'src', 'tsconfig.json',
    'tsconfig.tsgo.json', 'vitest.config.ts'
)
$destination = Join-Path (Get-Location).Path $Target
if (Test-Path -LiteralPath $destination) {
    throw (Get-WorkshopText -Ko "대상이 이미 존재합니다. 덮어쓰지 않습니다: $destination" -En "The target already exists and is not overwritten: $destination")
}
foreach ($tool in 'git', 'curl.exe', 'tar.exe') {
    Get-Command $tool -ErrorAction Stop | Out-Null
}

$temp = Join-Path ([IO.Path]::GetTempPath()) "tailspin-workshop-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    $archive = Join-Path $temp 'tailspin.tar.gz'
    $staging = Join-Path $temp 'app'
    New-Item -ItemType Directory -Path $staging | Out-Null
    & curl.exe -fsSL --output $archive "https://github.com/github-samples/tailspin-toys/archive/$sha.tar.gz"
    if ($LASTEXITCODE -ne 0) {
        # Where archive downloads are blocked, get the same commit with git clone.
        Write-Warning (Get-WorkshopText -Ko '아카이브를 내려받지 못해 git clone으로 다시 시도합니다.' -En 'Could not download the archive. Retrying with git clone.')
        $source = Join-Path $temp 'source'
        & git clone --quiet https://github.com/github-samples/tailspin-toys.git $source
        if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko '고정 스냅샷 다운로드 실패' -En 'Failed to download the pinned snapshot') }
        & git -C $source archive --format=tar.gz --prefix="tailspin-toys-$sha/" --output=$archive $sha
        if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko '고정 스냅샷 다운로드 실패' -En 'Failed to download the pinned snapshot') }
    }
    $members = $paths | ForEach-Object { "tailspin-toys-$sha/$_" }
    & tar.exe -xzf $archive -C $staging --strip-components=1 @members
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko '앱 파일 추출 실패' -En 'Failed to extract the app files') }
    foreach ($path in $paths) {
        if (-not (Test-Path -LiteralPath (Join-Path $staging $path))) {
            throw (Get-WorkshopText -Ko "필수 추출 경로 누락: $path" -En "A required extraction path is missing: $path")
        }
    }
    Move-Item -LiteralPath $staging -Destination $destination -ErrorAction Stop
    & git -C $destination init --initial-branch=main --quiet
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko "Git 초기화 실패. 부분 결과 확인: $destination" -En "Git initialization failed. Check the partial result: $destination") }
    & git -C $destination config core.autocrlf false
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko 'Git 줄 끝 설정 실패' -En 'Failed to configure Git line endings') }
    & git -C $destination add -A
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko '기준 파일 staging 실패' -En 'Failed to stage the baseline files') }
    & git -C $destination -c user.name=workshop -c user.email=workshop@example.invalid -c commit.gpgsign=false commit --quiet -m "Tailspin Toys app files @ $sha" -m 'Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>'
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko '기준 커밋 생성 실패' -En 'Failed to create the baseline commit') }
    & git -C $destination tag baseline
    if ($LASTEXITCODE -ne 0) { throw (Get-WorkshopText -Ko 'baseline 태그 생성 실패' -En 'Failed to create the baseline tag') }
    Write-Output (Get-WorkshopText -Ko "앱 준비 완료: $destination (원본 $sha). 의존성 설치와 테스트는 실행하지 않았습니다." -En "App ready: $destination (source $sha). The script didn't install dependencies or run tests.")
}
finally {
    # Remove only the temporary folder that this run created. Keep the target workspace even on failure.
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop
}
