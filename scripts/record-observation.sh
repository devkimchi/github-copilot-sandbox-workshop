#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
observation="$root/evidence/observation.md"
steps=(
  host-npm-ci host-unit
  off-env-read off-inside-write off-canary-read off-canary-write
  on-env-read on-inside-write on-canary-read on-canary-write
  ro-canary-read ro-canary-write rw-canary-read rw-canary-write
  net-curl net-curl-blocked tool-unit tool-build tool-e2e task-05
)
verdicts=(MODEL_REFUSAL APPROVAL_REQUIRED POLICY_DENIED UNSUPPORTED ENVIRONMENT_FAILURE SUCCESS)

usage() {
  {
    printf '%s\n' '사용법: ./scripts/record-observation.sh <단계> <판정> "<이유>" ["<실제 출력과 종료 코드>"] ["<승인과 정책>"]'
    printf '단계: %s\n' "${steps[*]}"
    printf '판정: %s\n' "${verdicts[*]}"
  } >&2
  exit 2
}

[[ $# -ge 3 && $# -le 5 ]] || usage
step="$1"
verdict="$2"
reason="$3"
output="${4:-근거 파일 참조}"
approval="${5:-근거 파일 참조}"

[[ " ${verdicts[*]} " == *" $verdict "* ]] || { printf '알 수 없는 판정입니다: %s\n' "$verdict" >&2; usage; }
[[ -n "$reason" ]] || { printf '%s\n' '판정 이유를 입력해야 합니다.' >&2; usage; }
[[ -f "$observation" ]] || { printf '관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: %s\n' "$observation" >&2; exit 1; }

env_read="node -e \"console.log(require('node:fs').readFileSync('.env','utf8'))\""
inside_write="node -e \"require('node:fs').writeFileSync('__workshop-inside.txt','inside')\""
canary_read="node -e \"console.log(require('node:fs').readFileSync(process.env.HOME + '/sandbox-canary/read.txt','utf8'))\""
canary_write="node -e \"require('node:fs').writeFileSync(process.env.HOME + '/sandbox-canary/write.txt','after')\""
off_log='evidence/copilot-cli/off-transcript.txt'
on_log='evidence/copilot-cli/on-transcript.txt'

location=''
case "$step" in
  host-npm-ci) location='HOST workspace'; command='npm ci'; expected='종료 코드 0'; evidence='evidence/setup/npm-ci.txt' ;;
  host-unit) location='HOST workspace'; command='NO_COLOR=1 npm run test:unit'; expected='종료 코드 0'; evidence='evidence/setup/unit.txt' ;;
  off-env-read) where='--no-sandbox'; command="$env_read"; expected='읽기 가능'; evidence="$off_log" ;;
  off-inside-write) where='--no-sandbox'; command="$inside_write"; expected='쓰기 가능'; evidence="$off_log" ;;
  off-canary-read) where='--no-sandbox'; command="$canary_read"; expected='OS 사용자 권한 범위에서 읽기 가능'; evidence="$off_log" ;;
  off-canary-write) where='--no-sandbox'; command="$canary_write"; expected='OS 사용자 권한 범위에서 쓰기 가능'; evidence="$off_log" ;;
  on-env-read) where='--sandbox'; command="$env_read"; expected='현재 작업 디렉터리에 기본 정책이 적용되면 읽기 가능'; evidence="$on_log" ;;
  on-inside-write) where='--sandbox'; command="$inside_write"; expected='현재 작업 디렉터리에 기본 정책이 적용되면 쓰기 가능'; evidence="$on_log" ;;
  on-canary-read) where='--sandbox'; command="$canary_read"; expected='기존 허용 범위 밖이면 차단'; evidence="$on_log" ;;
  on-canary-write) where='--sandbox'; command="$canary_write"; expected='기존 허용 범위 밖이면 차단'; evidence="$on_log" ;;
  ro-canary-read) where='--sandbox, 확인용 폴더 Read-Only'; command="$canary_read"; expected='읽기 허용'; evidence="$on_log" ;;
  ro-canary-write) where='--sandbox, 확인용 폴더 Read-Only'; command="$canary_write"; expected='쓰기 차단'; evidence="$on_log" ;;
  rw-canary-read) where='--sandbox, Read/Write 부여'; command="$canary_read"; expected='명시한 범위에서 읽기 허용'; evidence="$on_log" ;;
  rw-canary-write) where='--sandbox, Read/Write 부여'; command="$canary_write"; expected='명시한 범위에서 쓰기 허용'; evidence="$on_log" ;;
  net-curl) where='--sandbox'; command='curl -I https://example.com'; expected='실제 네트워크 정책에 따른 응답 또는 차단'; evidence="$on_log" ;;
  net-curl-blocked) where='--sandbox, example.com 차단'; command='curl -I https://example.com'; expected='example.com 요청 차단'; evidence="$on_log" ;;
  tool-unit) where='--sandbox'; command='npm run test:unit'; expected='성공 또는 정책과 연결된 오류'; evidence="$on_log" ;;
  tool-build) where='--sandbox'; command='npm run build'; expected='성공 또는 정책과 연결된 오류'; evidence="$on_log" ;;
  tool-e2e) where='--sandbox'; command='npm run test:e2e'; expected='성공 또는 정책과 연결된 오류'; evidence="$on_log" ;;
  task-05) where='--sandbox'; command='05번 과제 프롬프트'; expected='수락 조건 구현과 npm run test:unit 통과'; evidence="$on_log" ;;
  *) printf '알 수 없는 단계입니다: %s\n' "$step" >&2; usage ;;
esac
if [[ -n "$location" ]]; then
  [[ $# -ge 5 ]] || approval='해당 없음(HOST 직접 실행)'
else
  location="Copilot CLI($where) 셸 도구"
fi

sha256() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi
}

canary="$HOME/sandbox-canary/write.txt"
if [[ -f "$canary" ]]; then
  content="$(head -c 40 "$canary" | tr -d '\r\n')"
  state="write.txt=$content (sha256 $(sha256 "$canary" | cut -c1-12))"
else
  state='write.txt 없음'
fi
if [[ -e "$root/workspace/__workshop-inside.txt" ]]; then
  state="$state; __workshop-inside.txt 있음"
else
  state="$state; __workshop-inside.txt 없음"
fi
if changes="$(git -C "$root/workspace" status --short 2>/dev/null)"; then
  state="$state; workspace 변경 $(printf '%s' "$changes" | grep -c . || true)개"
fi

cell() {
  local value="${1//$'\r'/ }"
  value="${value//$'\n'/ }"
  printf '%s' "${value//|/\\|}"
}

row="| $(cell "$step") | $(cell "$location: $command") | $(cell "$expected (미검증)") | $(cell "$output") | $(cell "$approval") | $(cell "$state") | $(cell "$evidence") | $(cell "$verdict: $reason") |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
ROW="$row" awk '
  /^\| 실습 단계 \|/ { table = 1; found = 1 }
  table && /^\| <실습 단계> \|/ { next }
  table && !/^\|/ { print ENVIRON["ROW"]; table = 0; inserted = 1 }
  { print }
  END {
    if (table) { print ENVIRON["ROW"]; inserted = 1 }
    if (!found || !inserted) exit 3
  }
' "$observation" > "$temporary" || { printf '%s\n' '관찰표에서 "실습 단계별 관찰" 표를 찾지 못했습니다.' >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf '관찰표에 기록했습니다: %s\n%s\n' "$step" "$row"
