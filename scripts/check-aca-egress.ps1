#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('open', 'deny', 'allow')]
    [string]$Stage
)

$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'workshop-language.ps1')
$evidence = Join-Path $root 'evidence/aca'
$label = if ($Stage -eq 'open') { 'ws-aca-open' } else { 'ws-aca' }
$title = @{
    open = Get-WorkshopText -Ko 'egress 정책 없음, 자격 증명 없음' -En 'no egress policy, no credentials'
    deny = Get-WorkshopText -Ko 'Deny로 생성, 허용 규칙 없음' -En 'created with Deny, no allow rules'
    allow = Get-WorkshopText -Ko 'Deny, 필요한 호스트만 허용' -En 'Deny, only required hosts allowed'
}[$Stage]

if (-not (Get-Command aca -CommandType Application -ErrorAction SilentlyContinue)) {
    throw (Get-WorkshopText -Ko 'aca 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' -En 'The aca command was not found. Complete the setup first.')
}
New-Item -ItemType Directory -Path $evidence -Force | Out-Null

# Runs in the remote sandbox. It sends requests without a token, shows the start of the body only for
# responses other than 200, and prints only the names of environment variables whose names contain "token".
$remote = @'
for url in https://example.com https://github.com https://api.github.com/user https://api.individual.githubcopilot.com/models; do code=$(curl -sS -o /tmp/aca-probe-body --max-time 8 -w "%{http_code}" "$url" 2>/tmp/aca-probe-err); rc=$?; if [ "$rc" -ne 0 ]; then echo "$url __CONNECT_FAILED__ $rc): $(head -c 120 /tmp/aca-probe-err | tr "\r\n" "  ")"; elif [ "$code" = 200 ]; then echo "$url HTTP 200"; else echo "$url HTTP $code $(head -c 120 /tmp/aca-probe-body | tr "\r\n" "  ")"; fi; done; names=$(env | cut -d= -f1 | grep -i token | sort | tr "\n" " "); echo "__TOKEN_NAMES__: ${names:-__NONE__}"
'@
$remote = $remote.Replace('__CONNECT_FAILED__', (Get-WorkshopText -Ko '연결 실패(curl' -En 'connection failed (curl'))
$remote = $remote.Replace('__TOKEN_NAMES__', (Get-WorkshopText -Ko '토큰 관련 환경 변수 이름' -En 'Token-related environment variable names'))
$remote = $remote.Replace('__NONE__', (Get-WorkshopText -Ko '없음' -En 'none'))

if ($Stage -eq 'allow') {
    Write-Output (Get-WorkshopText -Ko '정책이 적용되도록 10초 기다립니다.' -En 'Waiting 10 seconds for the policy to take effect.')
    Start-Sleep -Seconds 10
}

# aca writes UTF-8, including the remote output that it passes through. PowerShell decodes native command output
# with [Console]::OutputEncoding, so use UTF-8 while reading it, even if the console uses a code page such as 437.
$previousOutputEncoding = [Console]::OutputEncoding
try {
    [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $report = & {
        Get-WorkshopText -Ko "=== 단계: $Stage, 샌드박스: $label ($title) ===" -En "=== Step: $Stage, sandbox: $label ($title) ==="
        Get-WorkshopText -Ko '--- egress 정책 ---' -En '--- egress policy ---'
        & aca sandbox egress show -l "name=$label" 2>&1 | ForEach-Object { "$_" }
        Get-WorkshopText -Ko '--- 원격 요청 결과 ---' -En '--- remote request results ---'
        & aca sandbox exec -l "name=$label" -c $remote 2>&1 | ForEach-Object { "$_" }
        Get-WorkshopText -Ko '--- egress 결정 ---' -En '--- egress decisions ---'
        & aca sandbox egress decisions -l "name=$label" 2>&1 | ForEach-Object { "$_" }
    }
    $report | Tee-Object -FilePath (Join-Path $evidence "egress-$Stage.txt")

    & aca sandbox egress decisions -l "name=$label" -o json 2>&1 | ForEach-Object { "$_" } |
        Set-Content -LiteralPath (Join-Path $evidence "egress-decisions-$Stage.json")
}
finally {
    [Console]::OutputEncoding = $previousOutputEncoding
}
Write-Output (Get-WorkshopText -Ko "저장했습니다: evidence/aca/egress-$Stage.txt, evidence/aca/egress-decisions-$Stage.json" -En "Saved: evidence/aca/egress-$Stage.txt, evidence/aca/egress-decisions-$Stage.json")
