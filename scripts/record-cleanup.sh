#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
observation="$root/evidence/observation.md"

usage() {
  printf '%s\n' "$(workshop_text '사용법: ./scripts/record-cleanup.sh <copilot|docker|aca|vm> "<내가 만든 자원/설정>" "<정리/복구 명령과 실제 결과>" ["<잔존 자원 확인>"]' 'Usage: ./scripts/record-cleanup.sh <copilot|docker|aca|vm> "<resources-and-settings-you-created>" "<cleanup-or-recovery-commands-and-actual-results>" ["<remaining-resources-check>"]')" >&2
  exit 2
}

[[ $# -ge 3 && $# -le 4 ]] || usage
target="$1"
created="$2"
cleanup="$3"
[[ -n "$created" && -n "$cleanup" ]] || usage
[[ -f "$observation" ]] || { printf "$(workshop_text '관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: %s\n' 'The observation log is missing. Run the "Prepare the lab files and evidence folders" step first: %s\n')" "$observation" >&2; exit 1; }
case "$target" in
  copilot | docker | aca | vm) ;;
  *) printf "$(workshop_text '알 수 없는 대상입니다: %s\n' 'Unknown target: %s\n')" "$target" >&2; usage ;;
esac

# The row follows the language of the observation log; console messages follow the workshop language.
log_language="$(workshop_observation_language "$observation")" || { workshop_observation_language_error "$observation"; exit 1; }
log_text() { workshop_text_for "$log_language" "$1" "$2"; }

count_files() {
  local folder="$root/evidence/$1"
  if [[ -d "$folder" ]]; then
    printf "$(log_text 'evidence/%s 파일 %s개' 'evidence/%s files: %s')" "$1" "$(find "$folder" -type f | grep -c . || true)"
  else
    printf "$(log_text 'evidence/%s 없음' 'evidence/%s absent')" "$1"
  fi
}

# Prints the global copilot and github secrets in the sbx secret ls table, separated by commas. Finds
# the SCOPE and NAME columns from the header. Fails if sbx secret ls fails or prints neither a table
# header nor "No secrets found".
global_secrets() {
  sbx secret ls 2>/dev/null | awk '
    { sub(/\r$/, "") }
    /^No secrets found/ { known = 1; next }
    {
      scope_field = 0; name_field = 0
      for (i = 1; i <= NF; i++) { if ($i == "SCOPE") scope_field = i; else if ($i == "NAME") name_field = i }
      if (scope_field && name_field) { scope = scope_field; name = name_field; known = 1; next }
    }
    scope && $scope == "(global)" && ($name == "copilot" || $name == "github") { found[$name] = 1 }
    END {
      if (!known) exit 1
      if ("copilot" in found) list = "copilot"
      if ("github" in found) list = list (list == "" ? "" : ",") "github"
      print list
    }
  '
}

case "$target" in
  copilot)
    label="$(log_text 'Copilot 교육용 grant/deny' 'Copilot workshop grant/deny')"
    kept="$(count_files copilot-cli)"
    if [[ $# -ge 4 ]]; then
      remaining="$4"
    else
      canary="$HOME/sandbox-canary"
      remaining="$(printf "$(log_text 'sandbox-canary 파일 %s개 남음' 'sandbox-canary files remaining: %s')" "$(find "$canary" -type f 2>/dev/null | grep -c . || true)")"
    fi ;;
  docker)
    label="$(log_text 'Docker 이름/정책' 'Docker names/policies')"
    kept="$(count_files docker); $(count_files docker-mixin)"
    if [[ $# -ge 4 ]]; then
      remaining="$4"
    else
      if command -v sbx > /dev/null 2>&1 && names="$(sbx ls -q 2>/dev/null)"; then
        left="$(printf '%s\n' "$names" | grep -xE 'ws-direct|ws-clone|ws-mixin|ws-custom|sbx-kit-builder' | paste -sd ',' - || true)"
        remaining="$(log_text 'sbx ls 결과 남은 교육용 샌드박스:' 'sbx ls workshop sandboxes:') ${left:-$(log_text '없음' 'none')}"
      else
        remaining="$(log_text 'sbx ls 확인 불가' 'sbx ls unavailable')"
      fi
      if command -v sbx > /dev/null 2>&1 && secrets="$(global_secrets)"; then
        remaining="$remaining; $(log_text 'sbx secret ls 결과 copilot/github 비밀 값:' 'sbx secret ls copilot/github:') ${secrets:-$(log_text '없음' 'none')}"
      else
        remaining="$remaining; $(log_text 'sbx secret ls 확인 불가' 'sbx secret ls unavailable')"
      fi
    fi ;;
  aca)
    label="$(log_text 'ACA ID/저장 자원/PAT' 'ACA IDs/stored resources/PAT')"
    kept="$(count_files aca)"
    if [[ $# -ge 4 ]]; then
      remaining="$4"
    elif command -v aca > /dev/null 2>&1 && command -v node > /dev/null 2>&1 \
      && sandboxes="$(aca sandbox list -l name=ws-aca -o json 2>/dev/null)" \
      && open_sandboxes="$(aca sandbox list -l name=ws-aca-open -o json 2>/dev/null)" \
      && credentials="$(aca sandboxgroup credential list -o json 2>/dev/null)"; then
      remaining="$(SANDBOXES="$sandboxes" OPEN_SANDBOXES="$open_sandboxes" CREDENTIALS="$credentials" node -e '
        const [summary, failed] = process.argv.slice(1);
        const list = (text) => {
          const value = JSON.parse(text.trim() || "[]");
          return Array.isArray(value) ? value : value.value || value.items || [value];
        };
        try {
          const counts = [
            list(process.env.SANDBOXES).length,
            list(process.env.OPEN_SANDBOXES).length,
            list(process.env.CREDENTIALS).filter((item) => /copilot/i.test(String(item.type))).length,
          ];
          process.stdout.write(summary.replace(/%s/g, () => counts.shift()));
        } catch {
          process.stdout.write(failed);
        }
      ' "$(log_text 'aca 목록 결과 ws-aca %s개, ws-aca-open %s개, GitHub Copilot 자격 증명 %s개' 'aca list: ws-aca %s, ws-aca-open %s, GitHub Copilot credentials %s')" "$(log_text 'aca 목록 확인 불가' 'aca list unavailable')")"
    else
      remaining="$(log_text 'aca 목록 확인 불가' 'aca list unavailable')"
    fi ;;
  vm)
    label="$(log_text '선택 VM 전용 환경' 'Optional dedicated VM environment')"
    kept="$(log_text '해당 없음' 'Not applicable')"
    remaining="${4:-$(log_text '인자로 지정하지 않음' 'Not specified as an argument')}" ;;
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
' "$observation" > "$temporary" || { printf "$(workshop_text '관찰표에서 "%s" 행을 찾지 못했습니다.\n' 'Could not find the "%s" row in the observation log.\n')" "$label" >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf "$(workshop_text '관찰표의 복구와 정리에 기록했습니다.\n%s\n' 'Recorded in the Recovery and cleanup table of the observation log.\n%s\n')" "$row"
