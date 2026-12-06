#!/usr/bin/env bash
set -uo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
evidence="$root/evidence/aca"
stage="${1:-}"

case "$stage" in
  open) label='ws-aca-open'; title='egress 정책 없음, 자격 증명 없음' ;;
  deny) label='ws-aca'; title='Deny로 생성, 허용 규칙 없음' ;;
  allow) label='ws-aca'; title='Deny, 필요한 호스트만 허용' ;;
  *) printf '%s\n' '사용법: ./scripts/check-aca-egress.sh <open|deny|allow>' >&2; exit 2 ;;
esac
command -v aca > /dev/null 2>&1 || { printf '%s\n' 'aca 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' >&2; exit 1; }
mkdir -p "$evidence"

# 원격에서 실행한다. 토큰 없이 요청하고, 200이 아닌 응답만 본문 앞부분을 보여 준다. 이름에 token이 들어간 환경 변수는 이름만 출력한다.
remote='for url in https://example.com https://github.com https://api.github.com/user https://api.individual.githubcopilot.com/models; do code=$(curl -sS -o /tmp/aca-probe-body --max-time 8 -w "%{http_code}" "$url" 2>/tmp/aca-probe-err); rc=$?; if [ "$rc" -ne 0 ]; then echo "$url 연결 실패(curl $rc): $(head -c 120 /tmp/aca-probe-err | tr "\r\n" "  ")"; elif [ "$code" = 200 ]; then echo "$url HTTP 200"; else echo "$url HTTP $code $(head -c 120 /tmp/aca-probe-body | tr "\r\n" "  ")"; fi; done; names=$(env | cut -d= -f1 | grep -i token | sort | tr "\n" " "); echo "토큰 관련 환경 변수 이름: ${names:-없음}"'

if [[ "$stage" == allow ]]; then
  printf '%s\n' '정책이 적용되도록 10초 기다립니다.'
  sleep 10
fi

{
  printf '=== 단계: %s, 샌드박스: %s (%s) ===\n' "$stage" "$label" "$title"
  printf '%s\n' '--- egress 정책 ---'
  aca sandbox egress show -l "name=$label" 2>&1
  printf '%s\n' '--- 원격 요청 결과 ---'
  aca sandbox exec -l "name=$label" -c "$remote" 2>&1
  printf '%s\n' '--- egress 결정 ---'
  aca sandbox egress decisions -l "name=$label" 2>&1
} | tee "$evidence/egress-$stage.txt"

aca sandbox egress decisions -l "name=$label" -o json > "$evidence/egress-decisions-$stage.json" 2>&1
printf '저장했습니다: evidence/aca/egress-%s.txt, evidence/aca/egress-decisions-%s.json\n' "$stage" "$stage"
