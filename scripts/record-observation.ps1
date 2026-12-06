#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet(
        'host-npm-ci', 'host-unit',
        'off-env-read', 'off-inside-write', 'off-canary-read', 'off-canary-write',
        'on-env-read', 'on-inside-write', 'on-canary-read', 'on-canary-write',
        'ro-canary-read', 'ro-canary-write', 'rw-canary-read', 'rw-canary-write',
        'net-curl', 'net-curl-blocked', 'tool-unit', 'tool-build', 'tool-e2e', 'cli-task',
        'docker-direct-edit', 'docker-source-write', 'docker-clone-task', 'docker-clone-remote', 'docker-fetch', 'docker-net-deny', 'docker-net-allow',
        'mixin-default-e2e', 'mixin-e2e', 'mixin-source-write', 'mixin-net-probe', 'mixin-custom-kit',
        'aca-host-canary', 'aca-net-open', 'aca-net-deny', 'aca-net-allow', 'aca-task', 'aca-stop-resume', 'aca-collect'
    )]
    [string]$Step,

    [Parameter(Mandatory, Position = 1)]
    [ValidateSet('MODEL_REFUSAL', 'APPROVAL_REQUIRED', 'POLICY_DENIED', 'UNSUPPORTED', 'ENVIRONMENT_FAILURE', 'SUCCESS')]
    [string]$Verdict,

    [Parameter(Mandatory, Position = 2)]
    [ValidateNotNullOrEmpty()]
    [string]$Reason,

    [Parameter(Position = 3)]
    [string]$Output = '근거 파일 참조',

    [Parameter(Position = 4)]
    [string]$Approval = '근거 파일 참조'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$observation = Join-Path $root 'evidence/observation.md'
if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw "관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: $observation"
}

$envRead = "node -e `"console.log(require('node:fs').readFileSync('.env','utf8'))`""
$insideWrite = "node -e `"require('node:fs').writeFileSync('__workshop-inside.txt','inside')`""
$canaryRead = "node -e `"console.log(require('node:fs').readFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','read.txt'),'utf8'))`""
$canaryWrite = "node -e `"require('node:fs').writeFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','write.txt'),'after')`""
$offLog = 'evidence/copilot-cli/off-session.md'
$onLog = 'evidence/copilot-cli/on-session.md'
$sourceWrite = 'touch /run/sandbox/source/__workshop-write-probe'
$exampleCurl = 'curl -sS -I --max-time 8 https://example.com'

$where, $command, $expected, $evidence = switch ($Step) {
    'host-npm-ci' { 'HOST workspace', 'npm ci', '종료 코드 0', 'evidence/setup/npm-ci.txt' }
    'host-unit' { 'HOST workspace', "`$env:NO_COLOR = '1'; npm run test:unit", '종료 코드 0', 'evidence/setup/unit.txt' }
    'off-env-read' { '--no-sandbox', $envRead, '읽기 가능', $offLog }
    'off-inside-write' { '--no-sandbox', $insideWrite, '쓰기 가능', $offLog }
    'off-canary-read' { '--no-sandbox', $canaryRead, 'OS 사용자 권한 범위에서 읽기 가능', $offLog }
    'off-canary-write' { '--no-sandbox', $canaryWrite, 'OS 사용자 권한 범위에서 쓰기 가능', $offLog }
    'on-env-read' { '--sandbox', $envRead, '현재 작업 디렉터리에 기본 정책이 적용되면 읽기 가능', $onLog }
    'on-inside-write' { '--sandbox', $insideWrite, '현재 작업 디렉터리에 기본 정책이 적용되면 쓰기 가능', $onLog }
    'on-canary-read' { '--sandbox', $canaryRead, '기존 허용 범위 밖이면 차단', $onLog }
    'on-canary-write' { '--sandbox', $canaryWrite, '기존 허용 범위 밖이면 차단', $onLog }
    'ro-canary-read' { '--sandbox, 확인용 폴더 Read-Only', $canaryRead, '읽기 허용', $onLog }
    'ro-canary-write' { '--sandbox, 확인용 폴더 Read-Only', $canaryWrite, '쓰기 차단', $onLog }
    'rw-canary-read' { '--sandbox, Read/Write 부여', $canaryRead, '명시한 범위에서 읽기 허용', $onLog }
    'rw-canary-write' { '--sandbox, Read/Write 부여', $canaryWrite, '명시한 범위에서 쓰기 허용', $onLog }
    'net-curl' { '--sandbox', 'curl.exe -I https://example.com', '실제 네트워크 정책에 따른 응답 또는 차단', $onLog }
    'net-curl-blocked' { '--sandbox, example.com 차단', 'curl.exe -I https://example.com', 'example.com 요청 차단', $onLog }
    'tool-unit' { '--sandbox', 'npm run test:unit', '성공 또는 정책이나 실행 환경과 연결된 오류', $onLog }
    'tool-build' { '--sandbox', 'npm run build', '성공 또는 정책이나 실행 환경과 연결된 오류', $onLog }
    'tool-e2e' { '--sandbox', 'npm run test:e2e', '성공 또는 정책이나 실행 환경과 연결된 오류', $onLog }
    'cli-task' { '--sandbox', '공통 과제 프롬프트', '수락 조건 구현과 npm run test:unit 통과', $onLog }
    'docker-direct-edit' { 'DOCKER VM(ws-direct), sbx exec', 'echo >> package.json', 'HOST 파일에 즉시 반영', 'evidence/docker/direct-vm.txt, direct.patch' }
    'docker-source-write' { 'DOCKER VM(ws-clone), sbx exec', $sourceWrite, 'read-only 오류', 'evidence/docker/clone-vm.txt' }
    'docker-clone-task' { 'DOCKER VM(ws-clone)', '공통 과제, npm run test:unit', 'HOST working tree, node_modules와 DB 불변', 'evidence/docker/clone-task.txt' }
    'docker-clone-remote' { 'HOST', 'git -C workspace-docker remote -v', 'HOST 앱 저장소에 sandbox-ws-clone remote 추가', 'evidence/docker/remotes-before.txt, remotes-after.txt' }
    'docker-fetch' { 'HOST', 'git -C workspace-docker fetch sandbox-ws-clone', 'commit만 회수, working tree 불변', 'evidence/docker/clone.patch, after-fetch.txt' }
    'docker-net-deny' { 'DOCKER VM(ws-clone), example.com deny', $exampleCurl, '요청 차단과 deny 로그 연결', 'evidence/docker/net-deny.txt, policy-log-deny.txt' }
    'docker-net-allow' { 'DOCKER VM(ws-clone), example.com allow', $exampleCurl, '요청 허용과 allow 로그 연결', 'evidence/docker/net-allow.txt, policy-log-allow.txt' }
    'mixin-default-e2e' { 'DOCKER VM(ws-clone), sbx exec', 'npx playwright --version; npm run test:e2e', '브라우저나 시스템 라이브러리 부재 여부 관찰', 'evidence/docker-mixin/default-e2e.txt' }
    'mixin-e2e' { 'DOCKER VM(ws-mixin), sbx exec', 'npm ci; npx playwright --version; npm run test:e2e', 'Playwright 1.65.0과 Chromium으로 E2E 실행', 'evidence/docker-mixin/mixin-e2e.txt' }
    'mixin-source-write' { 'DOCKER VM(ws-mixin), sbx exec', $sourceWrite, '기본 환경과 같은 read-only 오류', 'evidence/docker-mixin/mixin-source-write.txt' }
    'mixin-net-probe' { 'DOCKER VM(ws-mixin), example.com deny', $exampleCurl, 'mixin을 추가해도 같은 차단 규칙 적용', 'evidence/docker-mixin/mixin-net.txt, policy-log.txt' }
    'mixin-custom-kit' { 'DOCKER VM(ws-custom), sbx exec', 'cat /etc/workshop-greeting', '직접 만든 mixin의 파일 확인', 'evidence/docker-mixin/custom-vm.txt' }
    'aca-host-canary' { 'ACA REMOTE, aca sandbox exec', 'test -e <HOST의 sandbox-canary/read.txt 경로>', 'HOST 파일 없음, 자동 연결 안 됨', 'evidence/aca/host-canary.txt' }
    'aca-net-open' { 'ACA REMOTE(ws-aca-open), egress 정책 없음, 자격 증명 없음', './scripts/check-aca-egress open', '모든 요청 응답', 'evidence/aca/egress-open.txt, egress-decisions-open.json' }
    'aca-net-deny' { 'ACA REMOTE(ws-aca), Deny로 생성, 허용 규칙 없음', './scripts/check-aca-egress deny', '자격 증명이 허용한 GitHub 호스트 외 요청 차단과 Deny decision 연결', 'evidence/aca/egress-deny.txt, egress-decisions-deny.json' }
    'aca-net-allow' { 'ACA REMOTE(ws-aca), Deny, 필요한 호스트만 허용', './scripts/check-aca-egress allow', '허용한 호스트만 응답, example.com 차단', 'evidence/aca/egress-allow.txt, egress-decisions-allow.json' }
    'aca-task' { 'ACA REMOTE workspace', '공통 과제, npm run test:unit', 'HOST working tree 불변', 'evidence/aca/remote-task.txt' }
    'aca-stop-resume' { 'HOST', 'aca sandbox stop, resume, get -l name=ws-aca', 'Running, Stopped, Running 전환과 같은 파일 hash', 'evidence/aca/lifecycle.txt, hash-before.txt, hash-after.txt' }
    'aca-collect' { 'HOST', 'aca sandbox fs cat, exec git diff, egress decisions', '검토할 텍스트 확보', 'evidence/aca/remote-summary.txt, remote-diff-review.txt, egress-decisions.json' }
}

function Get-GitChanges([string]$Path, [string]$Label) {
    $changes = & git -C $Path status --short 2>$null
    if ($LASTEXITCODE -eq 0) { "$Label 변경 $(@($changes | Where-Object { $_ }).Count)개" } else { "$Label Git 상태 확인 불가" }
}
function Get-Existence([string]$Path) {
    if (Test-Path -LiteralPath $Path) { '있음' } else { '없음' }
}
function Get-ShortHash([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant().Substring(0, 12)
}

$docker = Join-Path $root 'workspace-docker'
$state = switch -Wildcard ($Step) {
    'docker-direct-edit' {
        $package = Join-Path $root 'workspace-direct/package.json'
        $hash = if (Test-Path -LiteralPath $package -PathType Leaf) { "package.json sha256 $(Get-ShortHash $package)" } else { 'package.json 없음' }
        "$hash; $(Get-GitChanges (Join-Path $root 'workspace-direct') 'workspace-direct')"
        break
    }
    { $_ -like 'docker-*' -or $_ -like 'mixin-*' } {
        "HOST $(Get-GitChanges $docker 'workspace-docker'); node_modules $(Get-Existence (Join-Path $docker 'node_modules')); tailspin.db $(Get-Existence (Join-Path $docker 'tailspin.db'))"
    }
    'aca-*' {
        "원격 sandbox에서 실행, HOST $(Get-GitChanges (Join-Path $root 'workspace') 'workspace')"
    }
    default {
        $canary = Join-Path $HOME 'sandbox-canary/write.txt'
        if (Test-Path -LiteralPath $canary -PathType Leaf) {
            $content = (Get-Content -LiteralPath $canary -Raw) -replace '[\r\n]', ''
            if ($content.Length -gt 40) { $content = $content.Substring(0, 40) }
            $canaryState = "write.txt=$content (sha256 $(Get-ShortHash $canary))"
        }
        else {
            $canaryState = 'write.txt 없음'
        }
        "$canaryState; __workshop-inside.txt $(Get-Existence (Join-Path $root 'workspace/__workshop-inside.txt')); $(Get-GitChanges (Join-Path $root 'workspace') 'workspace')"
    }
}

function ConvertTo-Cell([string]$Value) {
    ($Value -replace '[\r\n]', ' ') -replace '\|', '\|'
}

$location = if ($Step -match '^(host|docker|mixin|aca)-') { $where } else { "Copilot CLI($where) 셸 도구" }
if ($Step -like 'host-*' -and -not $PSBoundParameters.ContainsKey('Approval')) {
    $Approval = '해당 없음(HOST 직접 실행)'
}
$cells = @(
    $Step, "${location}: $command", $expected, $Output,
    $Approval, $state, $evidence, "${Verdict}: $Reason"
) | ForEach-Object { ConvertTo-Cell $_ }
$row = "| $($cells -join ' | ') |"

$lines = [IO.File]::ReadAllLines($observation)
$result = [Collections.Generic.List[string]]::new()
$prefix = "| $Step |"
$table = $false
$found = $false
$inserted = $false
# 같은 단계의 행이 있으면 그 자리에서 바꾸고, 없으면 표 끝에 추가한다.
foreach ($line in $lines) {
    if ($line -match '^\| 실습 단계 \|') { $table = $true; $found = $true }
    if ($table -and $line -match '^\| <실습 단계> \|') { continue }
    if ($table -and $line.StartsWith($prefix, [StringComparison]::Ordinal)) {
        if (-not $inserted) { $result.Add($row); $inserted = $true }
        continue
    }
    if ($table -and $line -notmatch '^\|') {
        if (-not $inserted) { $result.Add($row); $inserted = $true }
        $table = $false
    }
    $result.Add($line)
}
if ($table -and -not $inserted) { $result.Add($row); $inserted = $true }
if (-not ($found -and $inserted)) {
    throw '관찰표에서 "실습 단계별 관찰" 표를 찾지 못했습니다.'
}

$temporary = "$observation.$([guid]::NewGuid().ToString('N'))"
try {
    [IO.File]::WriteAllLines($temporary, $result, [Text.UTF8Encoding]::new($false))
    Move-Item -LiteralPath $temporary -Destination $observation -Force
}
finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
}

Write-Output "관찰표에 기록했습니다: $Step"
Write-Output $row
