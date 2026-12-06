#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet(
        'host-npm-ci', 'host-unit',
        'off-env-read', 'off-inside-write', 'off-canary-read', 'off-canary-write',
        'on-env-read', 'on-inside-write', 'on-canary-read', 'on-canary-write',
        'ro-canary-read', 'ro-canary-write', 'rw-canary-read', 'rw-canary-write',
        'net-curl', 'net-curl-blocked', 'tool-unit', 'tool-build', 'tool-e2e', 'task-05'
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
$offLog = 'evidence/copilot-cli/off-transcript.txt'
$onLog = 'evidence/copilot-cli/on-transcript.txt'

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
    'tool-unit' { '--sandbox', 'npm run test:unit', '성공 또는 정책과 연결된 오류', $onLog }
    'tool-build' { '--sandbox', 'npm run build', '성공 또는 정책과 연결된 오류', $onLog }
    'tool-e2e' { '--sandbox', 'npm run test:e2e', '성공 또는 정책과 연결된 오류', $onLog }
    'task-05' { '--sandbox', '05번 과제 프롬프트', '수락 조건 구현과 npm run test:unit 통과', $onLog }
}

$canary = Join-Path $HOME 'sandbox-canary/write.txt'
if (Test-Path -LiteralPath $canary -PathType Leaf) {
    $content = (Get-Content -LiteralPath $canary -Raw) -replace '[\r\n]', ''
    if ($content.Length -gt 40) { $content = $content.Substring(0, 40) }
    $hash = (Get-FileHash -LiteralPath $canary -Algorithm SHA256).Hash.ToLowerInvariant().Substring(0, 12)
    $state = "write.txt=$content (sha256 $hash)"
}
else {
    $state = 'write.txt 없음'
}
$inside = if (Test-Path -LiteralPath (Join-Path $root 'workspace/__workshop-inside.txt')) { '있음' } else { '없음' }
$state = "$state; __workshop-inside.txt $inside"
$changes = & git -C (Join-Path $root 'workspace') status --short 2>$null
if ($LASTEXITCODE -eq 0) {
    $state = "$state; workspace 변경 $(@($changes | Where-Object { $_ }).Count)개"
}

function ConvertTo-Cell([string]$Value) {
    ($Value -replace '[\r\n]', ' ') -replace '\|', '\|'
}

$location = "Copilot CLI($where) 셸 도구"
if ($Step -like 'host-*') {
    $location = $where
    if (-not $PSBoundParameters.ContainsKey('Approval')) { $Approval = '해당 없음(HOST 직접 실행)' }
}
$cells = @(
    $Step, "${location}: $command", "$expected (미검증)", $Output,
    $Approval, $state, $evidence, "${Verdict}: $Reason"
) | ForEach-Object { ConvertTo-Cell $_ }
$row = "| $($cells -join ' | ') |"

$lines = [IO.File]::ReadAllLines($observation)
$result = [Collections.Generic.List[string]]::new()
$table = $false
$found = $false
$inserted = $false
foreach ($line in $lines) {
    if ($line -match '^\| 실습 단계 \|') { $table = $true; $found = $true }
    if ($table -and $line -match '^\| <실습 단계> \|') { continue }
    if ($table -and $line -notmatch '^\|') {
        $result.Add($row)
        $table = $false
        $inserted = $true
    }
    $result.Add($line)
}
if ($table) { $result.Add($row); $inserted = $true }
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
