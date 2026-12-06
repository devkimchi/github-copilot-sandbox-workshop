#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
observation="$root/evidence/observation.md"
steps=(
  host-npm-ci host-unit
  off-env-read off-inside-write off-canary-read off-canary-write
  on-env-read on-inside-write on-canary-read on-canary-write
  ro-canary-read ro-canary-write rw-canary-read rw-canary-write
  net-curl net-curl-blocked tool-unit tool-build tool-e2e cli-task
  docker-direct-edit docker-source-write docker-clone-task docker-clone-remote docker-fetch docker-net-deny docker-net-allow
  mixin-default-e2e mixin-e2e mixin-source-write mixin-net-probe mixin-custom-kit
  aca-host-canary aca-net-open aca-net-deny aca-net-allow aca-task aca-stop-resume aca-collect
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
off_log='evidence/copilot-cli/off-session.md'
on_log='evidence/copilot-cli/on-session.md'
source_write='touch /run/sandbox/source/__workshop-write-probe'
example_curl='curl -sS -I --max-time 8 https://example.com'

location=''
scope='copilot'
host_only=''
case "$step" in
  host-npm-ci) host_only=1; location='HOST workspace'; command='npm ci'; expected='종료 코드 0'; evidence='evidence/setup/npm-ci.txt' ;;
  host-unit) host_only=1; location='HOST workspace'; command='NO_COLOR=1 npm run test:unit'; expected='종료 코드 0'; evidence='evidence/setup/unit.txt' ;;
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
  tool-unit) where='--sandbox'; command='npm run test:unit'; expected='성공 또는 정책이나 실행 환경과 연결된 오류'; evidence="$on_log" ;;
  tool-build) where='--sandbox'; command='npm run build'; expected='성공 또는 정책이나 실행 환경과 연결된 오류'; evidence="$on_log" ;;
  tool-e2e) where='--sandbox'; command='npm run test:e2e'; expected='성공 또는 정책이나 실행 환경과 연결된 오류'; evidence="$on_log" ;;
  cli-task) where='--sandbox'; command='공통 과제 프롬프트'; expected='수락 조건 구현과 npm run test:unit 통과'; evidence="$on_log" ;;
  docker-direct-edit) scope='direct'; location='DOCKER VM(ws-direct), sbx exec'; command='echo >> package.json'; expected='HOST 파일에 즉시 반영'; evidence='evidence/docker/direct-vm.txt, direct.patch' ;;
  docker-source-write) scope='clone'; location='DOCKER VM(ws-clone), sbx exec'; command="$source_write"; expected='read-only 오류'; evidence='evidence/docker/clone-vm.txt' ;;
  docker-clone-task) scope='clone'; location='DOCKER VM(ws-clone)'; command='공통 과제, npm run test:unit'; expected='HOST working tree, node_modules와 DB 불변'; evidence='evidence/docker/clone-task.txt' ;;
  docker-clone-remote) scope='clone'; location='HOST'; command='git -C workspace-docker remote -v'; expected='HOST 앱 저장소에 sandbox-ws-clone remote 추가'; evidence='evidence/docker/remotes-before.txt, remotes-after.txt' ;;
  docker-fetch) scope='clone'; location='HOST'; command='git -C workspace-docker fetch sandbox-ws-clone'; expected='commit만 회수, working tree 불변'; evidence='evidence/docker/clone.patch, after-fetch.txt' ;;
  docker-net-deny) scope='clone'; location='DOCKER VM(ws-clone), example.com deny'; command="$example_curl"; expected='요청 차단과 deny 로그 연결'; evidence='evidence/docker/net-deny.txt, policy-log-deny.txt' ;;
  docker-net-allow) scope='clone'; location='DOCKER VM(ws-clone), example.com allow'; command="$example_curl"; expected='요청 허용과 allow 로그 연결'; evidence='evidence/docker/net-allow.txt, policy-log-allow.txt' ;;
  mixin-default-e2e) scope='clone'; location='DOCKER VM(ws-clone), sbx exec'; command='npx playwright --version; npm run test:e2e'; expected='브라우저나 시스템 라이브러리 부재 여부 관찰'; evidence='evidence/docker-mixin/default-e2e.txt' ;;
  mixin-e2e) scope='clone'; location='DOCKER VM(ws-mixin), sbx exec'; command='npm ci; npx playwright --version; npm run test:e2e'; expected='Playwright 1.65.0과 Chromium으로 E2E 실행'; evidence='evidence/docker-mixin/mixin-e2e.txt' ;;
  mixin-source-write) scope='clone'; location='DOCKER VM(ws-mixin), sbx exec'; command="$source_write"; expected='기본 환경과 같은 read-only 오류'; evidence='evidence/docker-mixin/mixin-source-write.txt' ;;
  mixin-net-probe) scope='clone'; location='DOCKER VM(ws-mixin), example.com deny'; command="$example_curl"; expected='mixin을 추가해도 같은 차단 규칙 적용'; evidence='evidence/docker-mixin/mixin-net.txt, policy-log.txt' ;;
  mixin-custom-kit) scope='clone'; location='DOCKER VM(ws-custom), sbx exec'; command='cat /etc/workshop-greeting'; expected='직접 만든 mixin의 파일 확인'; evidence='evidence/docker-mixin/custom-vm.txt' ;;
  aca-host-canary) scope='remote'; location='ACA REMOTE, aca sandbox exec'; command='test -e <HOST의 sandbox-canary/read.txt 경로>'; expected='HOST 파일 없음, 자동 연결 안 됨'; evidence='evidence/aca/host-canary.txt' ;;
  aca-net-open) scope='remote'; location='ACA REMOTE(ws-aca-open), egress 정책 없음, 자격 증명 없음'; command='./scripts/check-aca-egress open'; expected='모든 요청 응답'; evidence='evidence/aca/egress-open.txt, egress-decisions-open.json' ;;
  aca-net-deny) scope='remote'; location='ACA REMOTE(ws-aca), Deny로 생성, 허용 규칙 없음'; command='./scripts/check-aca-egress deny'; expected='자격 증명이 허용한 GitHub 호스트 외 요청 차단과 Deny decision 연결'; evidence='evidence/aca/egress-deny.txt, egress-decisions-deny.json' ;;
  aca-net-allow) scope='remote'; location='ACA REMOTE(ws-aca), Deny, 필요한 호스트만 허용'; command='./scripts/check-aca-egress allow'; expected='허용한 호스트만 응답, example.com 차단'; evidence='evidence/aca/egress-allow.txt, egress-decisions-allow.json' ;;
  aca-task) scope='remote'; location='ACA REMOTE workspace'; command='공통 과제, npm run test:unit'; expected='HOST working tree 불변'; evidence='evidence/aca/remote-task.txt' ;;
  aca-stop-resume) scope='remote'; location='HOST'; command='aca sandbox stop, resume, get -l name=ws-aca'; expected='Running, Stopped, Running 전환과 같은 파일 hash'; evidence='evidence/aca/lifecycle.txt, hash-before.txt, hash-after.txt' ;;
  aca-collect) scope='remote'; location='HOST'; command='aca sandbox fs cat, exec git diff, egress decisions'; expected='검토할 텍스트 확보'; evidence='evidence/aca/remote-summary.txt, remote-diff-review.txt, egress-decisions.json' ;;
  *) printf '알 수 없는 단계입니다: %s\n' "$step" >&2; usage ;;
esac
if [[ -n "$host_only" && $# -lt 5 ]]; then
  approval='해당 없음(HOST 직접 실행)'
fi
[[ -n "$location" ]] || location="Copilot CLI($where) 셸 도구"


sha256() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi
}

git_changes() {
  local changes
  if changes="$(git -C "$1" status --short 2>/dev/null)"; then
    printf '%s 변경 %s개' "$2" "$(printf '%s' "$changes" | grep -c . || true)"
  else
    printf '%s Git 상태 확인 불가' "$2"
  fi
}
exists() { if [[ -e "$1" ]]; then printf '있음'; else printf '없음'; fi; }

case "$scope" in
  copilot)
    canary="$HOME/sandbox-canary/write.txt"
    if [[ -f "$canary" ]]; then
      content="$(head -c 40 "$canary" | tr -d '\r\n')"
      state="write.txt=$content (sha256 $(sha256 "$canary" | cut -c1-12))"
    else
      state='write.txt 없음'
    fi
    state="$state; __workshop-inside.txt $(exists "$root/workspace/__workshop-inside.txt"); $(git_changes "$root/workspace" workspace)" ;;
  direct)
    if [[ -f "$root/workspace-direct/package.json" ]]; then
      state="package.json sha256 $(sha256 "$root/workspace-direct/package.json" | cut -c1-12)"
    else
      state='package.json 없음'
    fi
    state="$state; $(git_changes "$root/workspace-direct" workspace-direct)" ;;
  clone)
    state="HOST $(git_changes "$root/workspace-docker" workspace-docker); node_modules $(exists "$root/workspace-docker/node_modules"); tailspin.db $(exists "$root/workspace-docker/tailspin.db")" ;;
  remote)
    state="원격 sandbox에서 실행, HOST $(git_changes "$root/workspace" workspace)" ;;
esac

cell() {
  local value="${1//$'\r'/ }"
  value="${value//$'\n'/ }"
  printf '%s' "${value//|/\\|}"
}

row="| $(cell "$step") | $(cell "$location: $command") | $(cell "$expected") | $(cell "$output") | $(cell "$approval") | $(cell "$state") | $(cell "$evidence") | $(cell "$verdict: $reason") |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
# 같은 단계의 행이 있으면 그 자리에서 바꾸고, 없으면 표 끝에 추가한다.
STEP="$step" ROW="$row" awk '
  BEGIN { prefix = "| " ENVIRON["STEP"] " |" }
  /^\| 실습 단계 \|/ { table = 1; found = 1 }
  table && /^\| <실습 단계> \|/ { next }
  table && index($0, prefix) == 1 { if (!inserted) { print ENVIRON["ROW"]; inserted = 1 } next }
  table && !/^\|/ { if (!inserted) { print ENVIRON["ROW"]; inserted = 1 } table = 0 }
  { print }
  END {
    if (table && !inserted) { print ENVIRON["ROW"]; inserted = 1 }
    if (!found || !inserted) exit 3
  }
' "$observation" > "$temporary" || { printf '%s\n' '관찰표에서 "실습 단계별 관찰" 표를 찾지 못했습니다.' >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf '관찰표에 기록했습니다: %s\n%s\n' "$step" "$row"
