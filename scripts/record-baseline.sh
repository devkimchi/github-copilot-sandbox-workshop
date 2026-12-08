#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
observation="$root/evidence/observation.md"
setup="$root/evidence/setup"

[[ -f "$observation" ]] || { printf "$(workshop_text '관찰표가 없습니다. 실습 준비 단계에서 먼저 복사하세요: %s\n' 'The observation log is missing. Copy it in the lab preparation step first: %s\n')" "$observation" >&2; exit 1; }
for name in baseline.txt git-before.txt remotes.txt outer-status.txt; do
  [[ -f "$setup/$name" ]] || { printf "$(workshop_text '시작 상태 파일이 없습니다. "외부 확인용 파일과 시작 상태 기록" 절을 먼저 실행하세요: %s\n' 'A starting state file is missing. Complete the "Create the canary files and record the starting state" section first: %s\n')" "$setup/$name" >&2; exit 1; }
done
baseline="$(tr -d '\r\n' < "$setup/baseline.txt")"
[[ -n "$baseline" ]] || { printf "$(workshop_text '기준 커밋 해시가 비어 있습니다: %s\n' 'The baseline commit hash is empty: %s\n')" "$setup/baseline.txt" >&2; exit 1; }
# The row follows the language of the observation log; console messages follow the workshop language.
log_language="$(workshop_observation_language "$observation")" || { workshop_observation_language_error "$observation"; exit 1; }
log_text() { workshop_text_for "$log_language" "$1" "$2"; }

count_lines() { grep -c . "$1" || true; }
workspace_changes="$(count_lines "$setup/git-before.txt")"
outer_changes="$(count_lines "$setup/outer-status.txt")"
remotes="$(awk 'NF { print $1 }' "$setup/remotes.txt" | sort -u | grep -c . || true)"

value="CWD $root/workspace; baseline $baseline; $(log_text "workspace 시작 전 변경 ${workspace_changes}개; 원격 ${remotes}개; 저장소 루트 변경 ${outer_changes}개; sandbox 이름/ID는 비공개 보관" "workspace changes before the start: ${workspace_changes}; remotes: ${remotes}; repository root changes: ${outer_changes}; sandbox names/IDs kept private")"
evidence='evidence/setup/baseline.txt, git-before.txt, remotes.txt, outer-status.txt, canary-before.txt'
label="$(log_text 'CWD와 baseline, sandbox 이름/ID(비공개 보관)' 'CWD and baseline, sandbox name/ID (kept private)')"
row="| $label | ${value//|/\\|} | $evidence |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
PREFIX="$(log_text '| CWD와 baseline' '| CWD and baseline')" ROW="$row" awk '
  index($0, ENVIRON["PREFIX"]) == 1 { print ENVIRON["ROW"]; found = 1; next }
  { print }
  END { if (!found) exit 3 }
' "$observation" > "$temporary" || { printf "$(workshop_text '관찰표에서 "%s" 행을 찾지 못했습니다.\n' 'Could not find the "%s" row in the observation log.\n')" "$(log_text 'CWD와 baseline' 'CWD and baseline')" >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf "$(workshop_text '관찰표의 환경과 원자료에 기록했습니다.\n%s\n' 'Recorded in the Environment and raw evidence table of the observation log.\n%s\n')" "$row"
