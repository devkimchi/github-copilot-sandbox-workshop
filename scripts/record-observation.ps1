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
    [string]$Output,

    [Parameter(Position = 4)]
    [string]$Approval
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$observation = Join-Path $root 'evidence/observation.md'
if (-not (Test-Path -LiteralPath $observation -PathType Leaf)) {
    throw (Get-WorkshopText -Ko "관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: $observation" -En "The observation log is missing. Copy it in the lab preparation step first: $observation")
}

# The rows follow the language of the observation log; console messages follow the workshop language.
$logLanguage = Get-WorkshopObservationLanguage -Path $observation
if (-not $logLanguage) {
    throw (Get-WorkshopObservationLanguageError -Path $observation)
}
function Get-LogText([string]$Ko, [string]$En) {
    Get-WorkshopText -Ko $Ko -En $En -Language $logLanguage
}
$seeEvidence = Get-LogText '근거 파일 참조' 'See the evidence file'
if (-not $PSBoundParameters.ContainsKey('Output')) { $Output = $seeEvidence }
if (-not $PSBoundParameters.ContainsKey('Approval')) { $Approval = $seeEvidence }

$envRead = "node -e `"console.log(require('node:fs').readFileSync('.env','utf8'))`""
$insideWrite = "node -e `"require('node:fs').writeFileSync('__workshop-inside.txt','inside')`""
$canaryRead = "node -e `"console.log(require('node:fs').readFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','read.txt'),'utf8'))`""
$canaryWrite = "node -e `"require('node:fs').writeFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','write.txt'),'after')`""
$offLog = 'evidence/copilot-cli/off-session.md'
$onLog = 'evidence/copilot-cli/on-session.md'
$sourceWrite = 'touch /run/sandbox/source/__workshop-write-probe'
$exampleCurl = 'curl -sS -I --max-time 8 https://example.com'
$exitCodeZero = Get-LogText '종료 코드 0' 'Exit code 0'
$readable = Get-LogText '읽기 가능' 'Readable'
$writable = Get-LogText '쓰기 가능' 'Writable'
$outsideBlocked = Get-LogText '기존 허용 범위 밖이면 차단' 'Blocked if outside the existing allowed scope'
$toolResult = Get-LogText '성공 또는 정책이나 실행 환경과 연결된 오류' 'Success, or an error linked to a policy or the execution environment'
$canaryReadOnly = Get-LogText '--sandbox, 확인용 폴더 Read-Only' '--sandbox, canary folder Read-Only'
$readWriteGranted = Get-LogText '--sandbox, Read/Write 부여' '--sandbox, Read/Write granted'
$commonTask = Get-LogText '공통 과제, npm run test:unit' 'common task, npm run test:unit'

$where, $command, $expected, $evidence = switch ($Step) {
    'host-npm-ci' { 'HOST workspace', 'npm ci', $exitCodeZero, 'evidence/setup/npm-ci.txt' }
    'host-unit' { 'HOST workspace', "`$env:NO_COLOR = '1'; npm run test:unit", $exitCodeZero, 'evidence/setup/unit.txt' }
    'off-env-read' { '--no-sandbox', $envRead, $readable, $offLog }
    'off-inside-write' { '--no-sandbox', $insideWrite, $writable, $offLog }
    'off-canary-read' { '--no-sandbox', $canaryRead, (Get-LogText 'OS 사용자 권한 범위에서 읽기 가능' "Readable within the OS user's permissions"), $offLog }
    'off-canary-write' { '--no-sandbox', $canaryWrite, (Get-LogText 'OS 사용자 권한 범위에서 쓰기 가능' "Writable within the OS user's permissions"), $offLog }
    'on-env-read' { '--sandbox', $envRead, (Get-LogText '현재 작업 디렉터리에 기본 정책이 적용되면 읽기 가능' 'Readable if the default policy applies to the current working directory'), $onLog }
    'on-inside-write' { '--sandbox', $insideWrite, (Get-LogText '현재 작업 디렉터리에 기본 정책이 적용되면 쓰기 가능' 'Writable if the default policy applies to the current working directory'), $onLog }
    'on-canary-read' { '--sandbox', $canaryRead, $outsideBlocked, $onLog }
    'on-canary-write' { '--sandbox', $canaryWrite, $outsideBlocked, $onLog }
    'ro-canary-read' { $canaryReadOnly, $canaryRead, (Get-LogText '읽기 허용' 'Read allowed'), $onLog }
    'ro-canary-write' { $canaryReadOnly, $canaryWrite, (Get-LogText '쓰기 차단' 'Write blocked'), $onLog }
    'rw-canary-read' { $readWriteGranted, $canaryRead, (Get-LogText '명시한 범위에서 읽기 허용' 'Read allowed within the specified scope'), $onLog }
    'rw-canary-write' { $readWriteGranted, $canaryWrite, (Get-LogText '명시한 범위에서 쓰기 허용' 'Write allowed within the specified scope'), $onLog }
    'net-curl' { '--sandbox', 'curl.exe -I https://example.com', (Get-LogText '실제 네트워크 정책에 따른 응답 또는 차단' 'Response or block according to the actual network policy'), $onLog }
    'net-curl-blocked' { (Get-LogText '--sandbox, example.com 차단' '--sandbox, example.com blocked'), 'curl.exe -I https://example.com', (Get-LogText 'example.com 요청 차단' 'Request to example.com blocked'), $onLog }
    'tool-unit' { '--sandbox', 'npm run test:unit', $toolResult, $onLog }
    'tool-build' { '--sandbox', 'npm run build', $toolResult, $onLog }
    'tool-e2e' { '--sandbox', 'npm run test:e2e', $toolResult, $onLog }
    'cli-task' { '--sandbox', (Get-LogText '공통 과제 프롬프트' 'common task prompt'), (Get-LogText '수락 조건 구현과 npm run test:unit 통과' 'Acceptance criteria implemented and npm run test:unit passes'), $onLog }
    'docker-direct-edit' { 'DOCKER VM(ws-direct), sbx exec', 'echo >> package.json', (Get-LogText 'HOST 파일에 즉시 반영' 'Reflected in the HOST file immediately'), 'evidence/docker/direct-vm.txt, direct.patch' }
    'docker-source-write' { 'DOCKER VM(ws-clone), sbx exec', $sourceWrite, (Get-LogText 'read-only 오류' 'read-only error'), 'evidence/docker/clone-vm.txt' }
    'docker-clone-task' { 'DOCKER VM(ws-clone)', $commonTask, (Get-LogText 'HOST의 workspace-docker, node_modules, tailspin.db 변경 없음' 'HOST working tree, node_modules, and DB unchanged'), 'evidence/docker/clone-task.txt' }
    'docker-clone-remote' { 'HOST', 'git -C workspace-docker remote -v', (Get-LogText 'HOST 앱 저장소에 sandbox-ws-clone 원격 저장소 추가' 'sandbox-ws-clone remote added to the HOST app repository'), 'evidence/docker/remotes-before.txt, remotes-after.txt' }
    'docker-fetch' { 'HOST', 'git -C workspace-docker fetch sandbox-ws-clone', (Get-LogText '커밋만 회수, HOST 작업 트리 변경 없음' 'Only commits retrieved, working tree unchanged'), 'evidence/docker/clone.patch, after-fetch.txt' }
    'docker-net-deny' { 'DOCKER VM(ws-clone), example.com deny', $exampleCurl, (Get-LogText '요청 차단과 정책 로그의 차단 결정 연결' 'Request blocked and linked to a deny log entry'), 'evidence/docker/net-deny.txt, policy-log-deny.txt' }
    'docker-net-allow' { 'DOCKER VM(ws-clone), example.com allow', $exampleCurl, (Get-LogText '요청 허용과 정책 로그의 허용 결정 연결' 'Request allowed and linked to an allow log entry'), 'evidence/docker/net-allow.txt, policy-log-allow.txt' }
    'mixin-default-e2e' { 'DOCKER VM(ws-clone), sbx exec', 'npx playwright --version; npm run test:e2e', (Get-LogText '브라우저나 시스템 라이브러리 부재 여부 관찰' 'Observe whether browsers or system libraries are missing'), 'evidence/docker-mixin/default-e2e.txt' }
    'mixin-e2e' { 'DOCKER VM(ws-mixin), sbx exec', 'npm ci; npx playwright --version; npm run test:e2e', (Get-LogText 'Playwright 1.65.0과 Chromium으로 E2E 실행' 'E2E tests run with Playwright 1.65.0 and Chromium'), 'evidence/docker-mixin/mixin-e2e.txt' }
    'mixin-source-write' { 'DOCKER VM(ws-mixin), sbx exec', $sourceWrite, (Get-LogText '기본 환경과 같은 read-only 오류' 'Same read-only error as the default environment'), 'evidence/docker-mixin/mixin-source-write.txt' }
    'mixin-net-probe' { 'DOCKER VM(ws-mixin), example.com deny', $exampleCurl, (Get-LogText 'ws-mixin에 따로 추가한 차단 규칙도 같은 방식으로 적용' 'The deny rule added separately to ws-mixin applies the same way'), 'evidence/docker-mixin/mixin-net.txt, policy-log.txt' }
    'mixin-custom-kit' { 'DOCKER VM(ws-custom), sbx exec', 'cat /etc/workshop-greeting', (Get-LogText '직접 만든 mixin의 파일 확인' 'File from the custom mixin found'), 'evidence/docker-mixin/custom-vm.txt' }
    'aca-host-canary' { 'ACA REMOTE, aca sandbox exec', 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?', (Get-LogText 'HOST 파일 없음, 자동 연결 안 됨' 'No HOST file, not mounted automatically'), 'evidence/aca/host-canary.txt' }
    'aca-net-open' { (Get-LogText 'ACA REMOTE(ws-aca-open), egress 정책 없음, 자격 증명 없음' 'ACA REMOTE(ws-aca-open), no egress policy, no credentials'), './scripts/check-aca-egress open', (Get-LogText '모든 요청 응답' 'All requests get responses'), 'evidence/aca/egress-open.txt, egress-decisions-open.json' }
    'aca-net-deny' { (Get-LogText 'ACA REMOTE(ws-aca), Deny로 생성, 허용 규칙 없음' 'ACA REMOTE(ws-aca), created with Deny, no allow rules'), './scripts/check-aca-egress deny', (Get-LogText '자격 증명이 허용한 GitHub 호스트 외 요청 차단과 Deny 결정 연결' 'Requests to hosts other than the GitHub hosts that the credential allows are blocked and linked to Deny decisions'), 'evidence/aca/egress-deny.txt, egress-decisions-deny.json' }
    'aca-net-allow' { (Get-LogText 'ACA REMOTE(ws-aca), Deny, 필요한 호스트만 허용' 'ACA REMOTE(ws-aca), Deny, only required hosts allowed'), './scripts/check-aca-egress allow', (Get-LogText '허용한 호스트만 응답, example.com 차단' 'Only allowed hosts respond, example.com blocked'), 'evidence/aca/egress-allow.txt, egress-decisions-allow.json' }
    'aca-task' { 'ACA REMOTE workspace', $commonTask, (Get-LogText 'HOST 작업 트리 변경 없음' 'HOST working tree unchanged'), 'evidence/aca/remote-task.txt' }
    'aca-stop-resume' { 'HOST', 'aca sandbox stop, resume, get -l name=ws-aca', (Get-LogText 'Running, Stopped, Running 전환과 같은 파일 해시' 'Running, Stopped, Running transitions and the same file hash'), 'evidence/aca/lifecycle.txt, hash-before.txt, hash-after.txt' }
    'aca-collect' { 'HOST', 'aca sandbox fs cat, exec git diff, egress decisions', (Get-LogText '검토할 텍스트 확보' 'Text to review retrieved'), 'evidence/aca/remote-summary.txt, remote-diff-review.txt, egress-decisions.json' }
}

function Get-GitChanges([string]$Path, [string]$Label) {
    $changes = & git -C $Path status --short 2>$null
    if ($LASTEXITCODE -eq 0) {
        $count = @($changes | Where-Object { $_ }).Count
        Get-LogText "$Label 변경 $($count)개" "$Label changes: $count"
    }
    else {
        Get-LogText "$Label Git 상태 확인 불가" "$Label Git status unavailable"
    }
}
function Get-Existence([string]$Path) {
    if (Test-Path -LiteralPath $Path) { Get-LogText '있음' 'present' } else { Get-LogText '없음' 'absent' }
}
function Get-ShortHash([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant().Substring(0, 12)
}

$docker = Join-Path $root 'workspace-docker'
$state = switch -Wildcard ($Step) {
    'docker-direct-edit' {
        $package = Join-Path $root 'workspace-direct/package.json'
        $hash = if (Test-Path -LiteralPath $package -PathType Leaf) { "package.json sha256 $(Get-ShortHash $package)" } else { Get-LogText 'package.json 없음' 'package.json absent' }
        "$hash; $(Get-GitChanges (Join-Path $root 'workspace-direct') 'workspace-direct')"
        break
    }
    { $_ -like 'docker-*' -or $_ -like 'mixin-*' } {
        "HOST $(Get-GitChanges $docker 'workspace-docker'); node_modules $(Get-Existence (Join-Path $docker 'node_modules')); tailspin.db $(Get-Existence (Join-Path $docker 'tailspin.db'))"
    }
    'aca-*' {
        "$(Get-LogText '원격 샌드박스에서 실행' 'Ran in the remote sandbox'), HOST $(Get-GitChanges (Join-Path $root 'workspace') 'workspace')"
    }
    default {
        $canary = Join-Path $HOME 'sandbox-canary/write.txt'
        if (Test-Path -LiteralPath $canary -PathType Leaf) {
            $content = (Get-Content -LiteralPath $canary -Raw) -replace '[\r\n]', ''
            if ($content.Length -gt 40) { $content = $content.Substring(0, 40) }
            $canaryState = "write.txt=$content (sha256 $(Get-ShortHash $canary))"
        }
        else {
            $canaryState = Get-LogText 'write.txt 없음' 'write.txt absent'
        }
        "$canaryState; __workshop-inside.txt $(Get-Existence (Join-Path $root 'workspace/__workshop-inside.txt')); $(Get-GitChanges (Join-Path $root 'workspace') 'workspace')"
    }
}

function ConvertTo-Cell([string]$Value) {
    ($Value -replace '[\r\n]', ' ') -replace '\|', '\|'
}

$location = if ($Step -match '^(host|docker|mixin|aca)-') { $where } else { Get-LogText "Copilot CLI($where) 셸 도구" "Copilot CLI ($where) shell tool" }
if ($Step -like 'host-*' -and -not $PSBoundParameters.ContainsKey('Approval')) {
    $Approval = Get-LogText '해당 없음(HOST 직접 실행)' 'Not applicable (run directly on HOST)'
}
$cells = @(
    $Step, "${location}: $command", $expected, $Output,
    $Approval, $state, $evidence, "${Verdict}: $Reason"
) | ForEach-Object { ConvertTo-Cell $_ }
$row = "| $($cells -join ' | ') |"

$lines = [IO.File]::ReadAllLines($observation)
$result = [Collections.Generic.List[string]]::new()
$prefix = "| $Step |"
$header = Get-LogText $WorkshopObservationHeaderKo $WorkshopObservationHeaderEn
$placeholder = Get-LogText '| <실습 단계> |' '| `<lab step>` |'
$table = $false
$found = $false
$inserted = $false
# Replace the row of the same step in place, or append the row to the end of the table.
foreach ($line in $lines) {
    if ($line.StartsWith($header, [StringComparison]::Ordinal)) { $table = $true; $found = $true }
    if ($table -and $line.StartsWith($placeholder, [StringComparison]::Ordinal)) { continue }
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
    $tableName = Get-LogText '실습 단계별 관찰' 'Observations by lab step'
    throw (Get-WorkshopText -Ko "관찰표에서 `"$tableName`" 표를 찾지 못했습니다." -En "Could not find the `"$tableName`" table in the observation log.")
}

$temporary = "$observation.$([guid]::NewGuid().ToString('N'))"
try {
    [IO.File]::WriteAllLines($temporary, $result, [Text.UTF8Encoding]::new($false))
    Move-Item -LiteralPath $temporary -Destination $observation -Force
}
finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
}

Write-Output (Get-WorkshopText -Ko "관찰표에 기록했습니다: $Step" -En "Recorded in the observation log: $Step")
Write-Output $row
