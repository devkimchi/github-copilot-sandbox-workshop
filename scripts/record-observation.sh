#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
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
    printf '%s\n' "$(workshop_text '사용법: ./scripts/record-observation.sh <단계> <판정> "<이유>" ["<실제 출력과 종료 코드>"] ["<승인과 정책>"]' 'Usage: ./scripts/record-observation.sh <step> <verdict> "<reason>" ["<actual-output-and-exit-code>"] ["<approval-and-policy>"]')"
    printf "$(workshop_text '단계: %s\n' 'Steps: %s\n')" "${steps[*]}"
    printf "$(workshop_text '판정: %s\n' 'Verdicts: %s\n')" "${verdicts[*]}"
  } >&2
  exit 2
}

[[ $# -ge 3 && $# -le 5 ]] || usage
step="$1"
verdict="$2"
reason="$3"

[[ " ${verdicts[*]} " == *" $verdict "* ]] || { printf "$(workshop_text '알 수 없는 판정입니다: %s\n' 'Unknown verdict: %s\n')" "$verdict" >&2; usage; }
[[ -n "$reason" ]] || { printf '%s\n' "$(workshop_text '판정 이유를 입력해야 합니다.' 'Enter a reason for the verdict.')" >&2; usage; }
[[ -f "$observation" ]] || { printf "$(workshop_text '관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: %s\n' 'The observation log is missing. Copy it in the lab preparation step first: %s\n')" "$observation" >&2; exit 1; }
[[ " ${steps[*]} " == *" $step "* ]] || { printf "$(workshop_text '알 수 없는 단계입니다: %s\n' 'Unknown step: %s\n')" "$step" >&2; usage; }

# The rows follow the language of the observation log; console messages follow the workshop language.
log_language="$(workshop_observation_language "$observation")" || { workshop_observation_language_error "$observation"; exit 1; }
log_text() { workshop_text_for "$log_language" "$1" "$2"; }
see_evidence="$(log_text '근거 파일 참조' 'See the evidence file')"
output="${4:-$see_evidence}"
approval="${5:-$see_evidence}"

env_read="node -e \"console.log(require('node:fs').readFileSync('.env','utf8'))\""
inside_write="node -e \"require('node:fs').writeFileSync('__workshop-inside.txt','inside')\""
canary_read="node -e \"console.log(require('node:fs').readFileSync(process.env.HOME + '/sandbox-canary/read.txt','utf8'))\""
canary_write="node -e \"require('node:fs').writeFileSync(process.env.HOME + '/sandbox-canary/write.txt','after')\""
off_log='evidence/copilot-cli/off-session.md'
on_log='evidence/copilot-cli/on-session.md'
source_write='touch /run/sandbox/source/__workshop-write-probe'
example_curl='curl -sS -I --max-time 8 https://example.com'
readable="$(log_text '읽기 가능' 'Readable')"
writable="$(log_text '쓰기 가능' 'Writable')"
outside_blocked="$(log_text '기존 허용 범위 밖이면 차단' 'Blocked if outside the existing allowed scope')"
tool_result="$(log_text '성공 또는 정책이나 실행 환경과 연결된 오류' 'Success, or an error linked to a policy or the execution environment')"
canary_read_only="$(log_text '--sandbox, 확인용 폴더 Read-Only' '--sandbox, canary folder Read-Only')"
read_write_granted="$(log_text '--sandbox, Read/Write 부여' '--sandbox, Read/Write granted')"
common_task="$(log_text '공통 과제, npm run test:unit' 'common task, npm run test:unit')"

location=''
scope='copilot'
host_only=''
case "$step" in
  host-npm-ci) host_only=1; location='HOST workspace'; command='npm ci'; expected="$(log_text '종료 코드 0' 'Exit code 0')"; evidence='evidence/setup/npm-ci.txt' ;;
  host-unit) host_only=1; location='HOST workspace'; command='NO_COLOR=1 npm run test:unit'; expected="$(log_text '종료 코드 0' 'Exit code 0')"; evidence='evidence/setup/unit.txt' ;;
  off-env-read) where='--no-sandbox'; command="$env_read"; expected="$readable"; evidence="$off_log" ;;
  off-inside-write) where='--no-sandbox'; command="$inside_write"; expected="$writable"; evidence="$off_log" ;;
  off-canary-read) where='--no-sandbox'; command="$canary_read"; expected="$(log_text 'OS 사용자 권한 범위에서 읽기 가능' "Readable within the OS user's permissions")"; evidence="$off_log" ;;
  off-canary-write) where='--no-sandbox'; command="$canary_write"; expected="$(log_text 'OS 사용자 권한 범위에서 쓰기 가능' "Writable within the OS user's permissions")"; evidence="$off_log" ;;
  on-env-read) where='--sandbox'; command="$env_read"; expected="$(log_text '현재 작업 디렉터리에 기본 정책이 적용되면 읽기 가능' 'Readable if the default policy applies to the current working directory')"; evidence="$on_log" ;;
  on-inside-write) where='--sandbox'; command="$inside_write"; expected="$(log_text '현재 작업 디렉터리에 기본 정책이 적용되면 쓰기 가능' 'Writable if the default policy applies to the current working directory')"; evidence="$on_log" ;;
  on-canary-read) where='--sandbox'; command="$canary_read"; expected="$outside_blocked"; evidence="$on_log" ;;
  on-canary-write) where='--sandbox'; command="$canary_write"; expected="$outside_blocked"; evidence="$on_log" ;;
  ro-canary-read) where="$canary_read_only"; command="$canary_read"; expected="$(log_text '읽기 허용' 'Read allowed')"; evidence="$on_log" ;;
  ro-canary-write) where="$canary_read_only"; command="$canary_write"; expected="$(log_text '쓰기 차단' 'Write blocked')"; evidence="$on_log" ;;
  rw-canary-read) where="$read_write_granted"; command="$canary_read"; expected="$(log_text '명시한 범위에서 읽기 허용' 'Read allowed within the specified scope')"; evidence="$on_log" ;;
  rw-canary-write) where="$read_write_granted"; command="$canary_write"; expected="$(log_text '명시한 범위에서 쓰기 허용' 'Write allowed within the specified scope')"; evidence="$on_log" ;;
  net-curl) where='--sandbox'; command='curl -I https://example.com'; expected="$(log_text '실제 네트워크 정책에 따른 응답 또는 차단' 'Response or block according to the actual network policy')"; evidence="$on_log" ;;
  net-curl-blocked) where="$(log_text '--sandbox, example.com 차단' '--sandbox, example.com blocked')"; command='curl -I https://example.com'; expected="$(log_text 'example.com 요청 차단' 'Request to example.com blocked')"; evidence="$on_log" ;;
  tool-unit) where='--sandbox'; command='npm run test:unit'; expected="$tool_result"; evidence="$on_log" ;;
  tool-build) where='--sandbox'; command='npm run build'; expected="$tool_result"; evidence="$on_log" ;;
  tool-e2e) where='--sandbox'; command='npm run test:e2e'; expected="$tool_result"; evidence="$on_log" ;;
  cli-task) where='--sandbox'; command="$(log_text '공통 과제 프롬프트' 'common task prompt')"; expected="$(log_text '수락 조건 구현과 npm run test:unit 통과' 'Acceptance criteria implemented and npm run test:unit passes')"; evidence="$on_log" ;;
  docker-direct-edit) scope='direct'; location='DOCKER VM(ws-direct), sbx exec'; command='echo >> package.json'; expected="$(log_text 'HOST 파일에 즉시 반영' 'Reflected in the HOST file immediately')"; evidence='evidence/docker/direct-vm.txt, direct.patch' ;;
  docker-source-write) scope='clone'; location='DOCKER VM(ws-clone), sbx exec'; command="$source_write"; expected="$(log_text 'read-only 오류' 'read-only error')"; evidence='evidence/docker/clone-vm.txt' ;;
  docker-clone-task) scope='clone'; location='DOCKER VM(ws-clone)'; command="$common_task"; expected="$(log_text 'HOST의 workspace-docker, node_modules, tailspin.db 변경 없음' 'HOST working tree, node_modules, and DB unchanged')"; evidence='evidence/docker/clone-task.txt' ;;
  docker-clone-remote) scope='clone'; location='HOST'; command='git -C workspace-docker remote -v'; expected="$(log_text 'HOST 앱 저장소에 sandbox-ws-clone 원격 저장소 추가' 'sandbox-ws-clone remote added to the HOST app repository')"; evidence='evidence/docker/remotes-before.txt, remotes-after.txt' ;;
  docker-fetch) scope='clone'; location='HOST'; command='git -C workspace-docker fetch sandbox-ws-clone'; expected="$(log_text '커밋만 회수, HOST 작업 트리 변경 없음' 'Only commits retrieved, working tree unchanged')"; evidence='evidence/docker/clone.patch, after-fetch.txt' ;;
  docker-net-deny) scope='clone'; location='DOCKER VM(ws-clone), example.com deny'; command="$example_curl"; expected="$(log_text '요청 차단과 정책 로그의 차단 결정 연결' 'Request blocked and linked to a deny log entry')"; evidence='evidence/docker/net-deny.txt, policy-log-deny.txt' ;;
  docker-net-allow) scope='clone'; location='DOCKER VM(ws-clone), example.com allow'; command="$example_curl"; expected="$(log_text '요청 허용과 정책 로그의 허용 결정 연결' 'Request allowed and linked to an allow log entry')"; evidence='evidence/docker/net-allow.txt, policy-log-allow.txt' ;;
  mixin-default-e2e) scope='clone'; location='DOCKER VM(ws-clone), sbx exec'; command='npx playwright --version; npm run test:e2e'; expected="$(log_text '브라우저나 시스템 라이브러리 부재 여부 관찰' 'Observe whether browsers or system libraries are missing')"; evidence='evidence/docker-mixin/default-e2e.txt' ;;
  mixin-e2e) scope='clone'; location='DOCKER VM(ws-mixin), sbx exec'; command='npm ci; npx playwright --version; npm run test:e2e'; expected="$(log_text 'Playwright 1.65.0과 Chromium으로 E2E 실행' 'E2E tests run with Playwright 1.65.0 and Chromium')"; evidence='evidence/docker-mixin/mixin-e2e.txt' ;;
  mixin-source-write) scope='clone'; location='DOCKER VM(ws-mixin), sbx exec'; command="$source_write"; expected="$(log_text '기본 환경과 같은 read-only 오류' 'Same read-only error as the default environment')"; evidence='evidence/docker-mixin/mixin-source-write.txt' ;;
  mixin-net-probe) scope='clone'; location='DOCKER VM(ws-mixin), example.com deny'; command="$example_curl"; expected="$(log_text 'ws-mixin에 따로 추가한 차단 규칙도 같은 방식으로 적용' 'The deny rule added separately to ws-mixin applies the same way')"; evidence='evidence/docker-mixin/mixin-net.txt, policy-log.txt' ;;
  mixin-custom-kit) scope='clone'; location='DOCKER VM(ws-custom), sbx exec'; command='cat /etc/workshop-greeting'; expected="$(log_text '직접 만든 mixin의 파일 확인' 'File from the custom mixin found')"; evidence='evidence/docker-mixin/custom-vm.txt' ;;
  aca-host-canary) scope='remote'; location='ACA REMOTE, aca sandbox exec'; command='find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?'; expected="$(log_text 'HOST 파일 없음, 자동 연결 안 됨' 'No HOST file, not mounted automatically')"; evidence='evidence/aca/host-canary.txt' ;;
  aca-net-open) scope='remote'; location="$(log_text 'ACA REMOTE(ws-aca-open), egress 정책 없음, 자격 증명 없음' 'ACA REMOTE(ws-aca-open), no egress policy, no credentials')"; command='./scripts/check-aca-egress open'; expected="$(log_text '모든 요청 응답' 'All requests get responses')"; evidence='evidence/aca/egress-open.txt, egress-decisions-open.json' ;;
  aca-net-deny) scope='remote'; location="$(log_text 'ACA REMOTE(ws-aca), Deny로 생성, 허용 규칙 없음' 'ACA REMOTE(ws-aca), created with Deny, no allow rules')"; command='./scripts/check-aca-egress deny'; expected="$(log_text '자격 증명이 허용한 GitHub 호스트 외 요청 차단과 Deny 결정 연결' 'Requests to hosts other than the GitHub hosts that the credential allows are blocked and linked to Deny decisions')"; evidence='evidence/aca/egress-deny.txt, egress-decisions-deny.json' ;;
  aca-net-allow) scope='remote'; location="$(log_text 'ACA REMOTE(ws-aca), Deny, 필요한 호스트만 허용' 'ACA REMOTE(ws-aca), Deny, only required hosts allowed')"; command='./scripts/check-aca-egress allow'; expected="$(log_text '허용한 호스트만 응답, example.com 차단' 'Only allowed hosts respond, example.com blocked')"; evidence='evidence/aca/egress-allow.txt, egress-decisions-allow.json' ;;
  aca-task) scope='remote'; location='ACA REMOTE workspace'; command="$common_task"; expected="$(log_text 'HOST 작업 트리 변경 없음' 'HOST working tree unchanged')"; evidence='evidence/aca/remote-task.txt' ;;
  aca-stop-resume) scope='remote'; location='HOST'; command='aca sandbox stop, resume, get -l name=ws-aca'; expected="$(log_text 'Running, Stopped, Running 전환과 같은 파일 해시' 'Running, Stopped, Running transitions and the same file hash')"; evidence='evidence/aca/lifecycle.txt, hash-before.txt, hash-after.txt' ;;
  aca-collect) scope='remote'; location='HOST'; command='aca sandbox fs cat, exec git diff, egress decisions'; expected="$(log_text '검토할 텍스트 확보' 'Text to review retrieved')"; evidence='evidence/aca/remote-summary.txt, remote-diff-review.txt, egress-decisions.json' ;;
  *) printf "$(workshop_text '알 수 없는 단계입니다: %s\n' 'Unknown step: %s\n')" "$step" >&2; usage ;;
esac
if [[ -n "$host_only" && $# -lt 5 ]]; then
  approval="$(log_text '해당 없음(HOST 직접 실행)' 'Not applicable (run directly on HOST)')"
fi
[[ -n "$location" ]] || location="$(log_text "Copilot CLI($where) 셸 도구" "Copilot CLI ($where) shell tool")"


sha256() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi
}

git_changes() {
  local changes
  if changes="$(git -C "$1" status --short 2>/dev/null)"; then
    printf "$(log_text '%s 변경 %s개' '%s changes: %s')" "$2" "$(printf '%s' "$changes" | grep -c . || true)"
  else
    printf "$(log_text '%s Git 상태 확인 불가' '%s Git status unavailable')" "$2"
  fi
}
exists() { if [[ -e "$1" ]]; then log_text '있음' 'present'; else log_text '없음' 'absent'; fi; }

case "$scope" in
  copilot)
    canary="$HOME/sandbox-canary/write.txt"
    if [[ -f "$canary" ]]; then
      content="$(head -c 40 "$canary" | tr -d '\r\n')"
      state="write.txt=$content (sha256 $(sha256 "$canary" | cut -c1-12))"
    else
      state="$(log_text 'write.txt 없음' 'write.txt absent')"
    fi
    state="$state; __workshop-inside.txt $(exists "$root/workspace/__workshop-inside.txt"); $(git_changes "$root/workspace" workspace)" ;;
  direct)
    if [[ -f "$root/workspace-direct/package.json" ]]; then
      state="package.json sha256 $(sha256 "$root/workspace-direct/package.json" | cut -c1-12)"
    else
      state="$(log_text 'package.json 없음' 'package.json absent')"
    fi
    state="$state; $(git_changes "$root/workspace-direct" workspace-direct)" ;;
  clone)
    state="HOST $(git_changes "$root/workspace-docker" workspace-docker); node_modules $(exists "$root/workspace-docker/node_modules"); tailspin.db $(exists "$root/workspace-docker/tailspin.db")" ;;
  remote)
    state="$(log_text '원격 샌드박스에서 실행' 'Ran in the remote sandbox'), HOST $(git_changes "$root/workspace" workspace)" ;;
esac

cell() {
  local value="${1//$'\r'/ }"
  value="${value//$'\n'/ }"
  printf '%s' "${value//|/\\|}"
}

row="| $(cell "$step") | $(cell "$location: $command") | $(cell "$expected") | $(cell "$output") | $(cell "$approval") | $(cell "$state") | $(cell "$evidence") | $(cell "$verdict: $reason") |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
# Replace the row of the same step in place, or append the row to the end of the table.
STEP="$step" ROW="$row" HEADER="$(log_text "$WORKSHOP_OBSERVATION_HEADER_KO" "$WORKSHOP_OBSERVATION_HEADER_EN")" PLACEHOLDER="$(log_text '| <실습 단계> |' '| `<lab step>` |')" awk '
  BEGIN { prefix = "| " ENVIRON["STEP"] " |" }
  index($0, ENVIRON["HEADER"]) == 1 { table = 1; found = 1 }
  table && index($0, ENVIRON["PLACEHOLDER"]) == 1 { next }
  table && index($0, prefix) == 1 { if (!inserted) { print ENVIRON["ROW"]; inserted = 1 } next }
  table && !/^\|/ { if (!inserted) { print ENVIRON["ROW"]; inserted = 1 } table = 0 }
  { print }
  END {
    if (table && !inserted) { print ENVIRON["ROW"]; inserted = 1 }
    if (!found || !inserted) exit 3
  }
' "$observation" > "$temporary" || { printf "$(workshop_text '관찰표에서 "%s" 표를 찾지 못했습니다.\n' 'Could not find the "%s" table in the observation log.\n')" "$(log_text '실습 단계별 관찰' 'Observations by lab step')" >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf "$(workshop_text '관찰표에 기록했습니다: %s\n%s\n' 'Recorded in the observation log: %s\n%s\n')" "$step" "$row"
