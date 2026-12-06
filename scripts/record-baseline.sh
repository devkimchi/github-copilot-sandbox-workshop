#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
observation="$root/evidence/observation.md"
setup="$root/evidence/setup"

[[ -f "$observation" ]] || { printf '관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: %s\n' "$observation" >&2; exit 1; }
for name in baseline.txt git-before.txt remotes.txt outer-status.txt; do
  [[ -f "$setup/$name" ]] || { printf '시작 상태 파일이 없습니다. "외부 확인용 파일과 시작 상태 기록" 절을 먼저 실행하세요: %s\n' "$setup/$name" >&2; exit 1; }
done
baseline="$(tr -d '\r\n' < "$setup/baseline.txt")"
[[ -n "$baseline" ]] || { printf '기준 커밋 해시가 비어 있습니다: %s\n' "$setup/baseline.txt" >&2; exit 1; }

count_lines() { grep -c . "$1" || true; }
workspace_changes="$(count_lines "$setup/git-before.txt")"
outer_changes="$(count_lines "$setup/outer-status.txt")"
remotes="$(awk 'NF { print $1 }' "$setup/remotes.txt" | sort -u | grep -c . || true)"

value="CWD $root/workspace; baseline $baseline; workspace 시작 전 변경 ${workspace_changes}개; 원격 ${remotes}개; 저장소 루트 변경 ${outer_changes}개; sandbox 이름/ID는 비공개 보관"
evidence='evidence/setup/baseline.txt, git-before.txt, remotes.txt, outer-status.txt, canary-before.txt'
row="| CWD와 baseline, sandbox 이름/ID(비공개 보관) | ${value//|/\\|} | $evidence |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
ROW="$row" awk '
  /^\| CWD와 baseline/ { print ENVIRON["ROW"]; found = 1; next }
  { print }
  END { if (!found) exit 3 }
' "$observation" > "$temporary" || { printf '%s\n' '관찰표에서 "CWD와 baseline" 행을 찾지 못했습니다.' >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf '관찰표의 환경과 원자료에 기록했습니다.\n%s\n' "$row"
