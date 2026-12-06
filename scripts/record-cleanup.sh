#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
observation="$root/evidence/observation.md"

usage() {
  printf '%s\n' '사용법: ./scripts/record-cleanup.sh <copilot|docker|aca|vm> "<내가 만든 자원/설정>" "<정리/복구 명령과 실제 결과>" ["<잔존 자원 확인>"]' >&2
  exit 2
}

[[ $# -ge 3 && $# -le 4 ]] || usage
target="$1"
created="$2"
cleanup="$3"
[[ -n "$created" && -n "$cleanup" ]] || usage
[[ -f "$observation" ]] || { printf '관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: %s\n' "$observation" >&2; exit 1; }

count_files() {
  local folder="$root/evidence/$1"
  if [[ -d "$folder" ]]; then
    printf 'evidence/%s 파일 %s개' "$1" "$(find "$folder" -type f | grep -c . || true)"
  else
    printf 'evidence/%s 없음' "$1"
  fi
}

case "$target" in
  copilot)
    label='Copilot 교육용 grant/deny'
    kept="$(count_files copilot-cli)"
    if [[ $# -ge 4 ]]; then
      remaining="$4"
    else
      canary="$HOME/sandbox-canary"
      remaining="sandbox-canary 파일 $(find "$canary" -type f 2>/dev/null | grep -c . || true)개 남음"
    fi ;;
  docker)
    label='Docker 이름/정책'
    kept="$(count_files docker); $(count_files docker-mixin)"
    if [[ $# -ge 4 ]]; then
      remaining="$4"
    elif command -v sbx > /dev/null 2>&1 && names="$(sbx ls -q 2>/dev/null)"; then
      left="$(printf '%s\n' "$names" | grep -xE 'ws-direct|ws-clone|ws-mixin|ws-custom' | paste -sd ',' - || true)"
      remaining="sbx ls 결과 교육용 sandbox ${left:-없음}"
    else
      remaining='sbx ls 확인 불가'
    fi ;;
  aca)
    label='ACA ID/저장 자원/PAT'
    kept="$(count_files aca)"
    if [[ $# -ge 4 ]]; then
      remaining="$4"
    elif command -v aca > /dev/null 2>&1 && command -v node > /dev/null 2>&1 \
      && sandboxes="$(aca sandbox list -l name=ws-aca -o json 2>/dev/null)" \
      && open_sandboxes="$(aca sandbox list -l name=ws-aca-open -o json 2>/dev/null)" \
      && credentials="$(aca sandboxgroup credential list -o json 2>/dev/null)"; then
      remaining="$(SANDBOXES="$sandboxes" OPEN_SANDBOXES="$open_sandboxes" CREDENTIALS="$credentials" node -e '
        const list = (text) => {
          const value = JSON.parse(text.trim() || "[]");
          return Array.isArray(value) ? value : value.value || value.items || [value];
        };
        try {
          const sandboxes = list(process.env.SANDBOXES).length;
          const openSandboxes = list(process.env.OPEN_SANDBOXES).length;
          const credentials = list(process.env.CREDENTIALS).filter((item) => /copilot/i.test(String(item.type))).length;
          process.stdout.write(`aca 목록 결과 ws-aca ${sandboxes}개, ws-aca-open ${openSandboxes}개, GitHub Copilot 자격 증명 ${credentials}개`);
        } catch {
          process.stdout.write("aca 목록 확인 불가");
        }
      ')"
    else
      remaining='aca 목록 확인 불가'
    fi ;;
  vm)
    label='선택 VM 전용 환경'
    kept='해당 없음'
    remaining="${4:-인자로 지정하지 않음}" ;;
  *) printf '알 수 없는 대상입니다: %s\n' "$target" >&2; usage ;;
esac

cell() {
  local value="${1//$'\r'/ }"
  value="${value//$'\n'/ }"
  printf '%s' "${value//|/\\|}"
}
row="| $label | $(cell "$created") | $(cell "$kept") | $(cell "$cleanup") | $(cell "$remaining") |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
LABEL="| $label |" ROW="$row" awk '
  index($0, ENVIRON["LABEL"]) == 1 { print ENVIRON["ROW"]; found = 1; next }
  { print }
  END { if (!found) exit 3 }
' "$observation" > "$temporary" || { printf '관찰표에서 "%s" 행을 찾지 못했습니다.\n' "$label" >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf '관찰표의 복구와 정리에 기록했습니다.\n%s\n' "$row"
