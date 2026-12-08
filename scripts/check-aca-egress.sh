#!/usr/bin/env bash
set -uo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
evidence="$root/evidence/aca"
stage="${1:-}"

case "$stage" in
  open) label='ws-aca-open'; title="$(workshop_text 'egress 정책 없음, 자격 증명 없음' 'no egress policy, no credentials')" ;;
  deny) label='ws-aca'; title="$(workshop_text 'Deny로 생성, 허용 규칙 없음' 'created with Deny, no allow rules')" ;;
  allow) label='ws-aca'; title="$(workshop_text 'Deny, 필요한 호스트만 허용' 'Deny, only required hosts allowed')" ;;
  *) printf '%s\n' "$(workshop_text '사용법: ./scripts/check-aca-egress.sh <open|deny|allow>' 'Usage: ./scripts/check-aca-egress.sh <open|deny|allow>')" >&2; exit 2 ;;
esac
command -v aca > /dev/null 2>&1 || { printf '%s\n' "$(workshop_text 'aca 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' 'The aca command was not found. Complete the setup first.')" >&2; exit 1; }
mkdir -p "$evidence"

# Runs in the remote sandbox. It sends requests without a token, shows the start of the body only for
# responses other than 200, and prints only the names of environment variables whose names contain "token".
remote='for url in https://example.com https://github.com https://api.github.com/user https://api.individual.githubcopilot.com/models; do code=$(curl -sS -o /tmp/aca-probe-body --max-time 8 -w "%{http_code}" "$url" 2>/tmp/aca-probe-err); rc=$?; if [ "$rc" -ne 0 ]; then echo "$url __CONNECT_FAILED__ $rc): $(head -c 120 /tmp/aca-probe-err | tr "\r\n" "  ")"; elif [ "$code" = 200 ]; then echo "$url HTTP 200"; else echo "$url HTTP $code $(head -c 120 /tmp/aca-probe-body | tr "\r\n" "  ")"; fi; done; names=$(env | cut -d= -f1 | grep -i token | sort | tr "\n" " "); echo "__TOKEN_NAMES__: ${names:-__NONE__}"'
remote="${remote//__CONNECT_FAILED__/$(workshop_text '연결 실패(curl' 'connection failed (curl')}"
remote="${remote//__TOKEN_NAMES__/$(workshop_text '토큰 관련 환경 변수 이름' 'Token-related environment variable names')}"
remote="${remote//__NONE__/$(workshop_text '없음' 'none')}"

if [[ "$stage" == allow ]]; then
  printf '%s\n' "$(workshop_text '정책이 적용되도록 10초 기다립니다.' 'Waiting 10 seconds for the policy to take effect.')"
  sleep 10
fi

{
  printf "$(workshop_text '=== 단계: %s, 샌드박스: %s (%s) ===\n' '=== Step: %s, sandbox: %s (%s) ===\n')" "$stage" "$label" "$title"
  printf '%s\n' "$(workshop_text '--- egress 정책 ---' '--- egress policy ---')"
  aca sandbox egress show -l "name=$label" 2>&1
  printf '%s\n' "$(workshop_text '--- 원격 요청 결과 ---' '--- remote request results ---')"
  aca sandbox exec -l "name=$label" -c "$remote" 2>&1
  printf '%s\n' "$(workshop_text '--- egress 결정 ---' '--- egress decisions ---')"
  aca sandbox egress decisions -l "name=$label" 2>&1
} | tee "$evidence/egress-$stage.txt"

aca sandbox egress decisions -l "name=$label" -o json > "$evidence/egress-decisions-$stage.json" 2>&1
printf "$(workshop_text '저장했습니다: evidence/aca/egress-%s.txt, evidence/aca/egress-decisions-%s.json\n' 'Saved: evidence/aca/egress-%s.txt, evidence/aca/egress-decisions-%s.json\n')" "$stage" "$stage"
