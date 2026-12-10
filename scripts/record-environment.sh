#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
observation="$root/evidence/observation.md"
setup="$root/evidence/setup"
raw="$setup/environment.txt"

[[ $# -eq 0 ]] || { printf '%s\n' "$(workshop_text '사용법: ./scripts/record-environment.sh' 'Usage: ./scripts/record-environment.sh')" >&2; exit 2; }

[[ -f "$observation" ]] || { printf "$(workshop_text '관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: %s\n' 'The observation log is missing. Run the "Prepare the lab files and evidence folders" step first: %s\n')" "$observation" >&2; exit 1; }

# The rows and the raw file follow the language of the observation log; prompts and messages follow the workshop language.
log_language="$(workshop_observation_language "$observation")" || { workshop_observation_language_error "$observation"; exit 1; }
log_text() { workshop_text_for "$log_language" "$1" "$2"; }

personal_settings() {
  local json failed
  failed="$(log_text '개인 샌드박스 설정 확인 실패' 'Personal sandbox settings check failed')"
  if ! command -v copilot > /dev/null 2>&1 || ! command -v node > /dev/null 2>&1; then
    printf '%s' "$failed"
    return
  fi
  if ! json="$(copilot config --list --json 2> /dev/null)"; then
    printf '%s' "$failed"
    return
  fi
  printf '%s' "$json" | node -e '
    const [failed, changed, unchanged] = process.argv.slice(1);
    let input = "";
    process.stdin.on("data", (chunk) => (input += chunk)).on("end", () => {
      const entries = [];
      const walk = (value, path) => {
        if (value && typeof value === "object" && !Array.isArray(value)) {
          for (const [key, child] of Object.entries(value)) walk(child, path ? `${path}.${key}` : key);
        } else if (path === "sandbox" || path.startsWith("sandbox.")) {
          entries.push(typeof value === "boolean" ? `${path}=${value ? "on" : "off"}` : path);
        }
      };
      try { walk(JSON.parse(input), ""); } catch { process.stdout.write(failed); return; }
      process.stdout.write(entries.length ? changed.replace("%s", () => entries.join(", ")) : unchanged);
    });
  ' "$failed" "$(log_text '개인 샌드박스 설정 변경(%s)' 'Personal sandbox settings changed (%s)')" "$(log_text '개인 샌드박스 설정 기본값' 'Personal sandbox settings at defaults')" 2> /dev/null || printf '%s' "$failed"
}

# Prints the organization policy answer for a language: org_text <ko|en> <1|2|3>.
org_text() {
  case "$2" in
    1) workshop_text_for "$1" '조직 정책 없음((managed) 표시 없음)' 'No organization policy (no (managed) label)' ;;
    2) workshop_text_for "$1" '조직 정책 있음((managed) 표시 있음)' 'Organization policy present ((managed) label shown)' ;;
    *) workshop_text_for "$1" '조직 정책 확인하지 않음' 'Organization policy not checked' ;;
  esac
}

# Prints the number of the selected option, or the last number when input ends.
choose() {
  local prompt="$1" answer
  shift
  printf '%s\n' "$prompt" >&2
  local i=1
  for option in "$@"; do printf '  %d) %s\n' "$i" "$option" >&2; i=$((i + 1)); done
  while :; do
    printf '%s' "$(workshop_text '번호 선택: ' 'Select a number: ')" >&2
    if ! IFS= read -r answer; then
      printf '%s' "$#"
      return
    fi
    if [[ "$answer" =~ ^[0-9]+$ ]] && (( answer >= 1 && answer <= $# )); then
      printf '%s' "$answer"
      return
    fi
    printf '%s\n' "$(workshop_text '목록의 번호를 입력하세요.' 'Enter a number from the list.')" >&2
  done
}

settings="$(personal_settings)"
if [[ -t 0 ]]; then
  choice="$(choose "$(workshop_text 'Copilot CLI의 /sandbox 화면에 (managed) 표시가 있었나요?' 'Did the Copilot CLI /sandbox screen show (managed)?')" "$(org_text "$WORKSHOP_LANGUAGE" 1)" "$(org_text "$WORKSHOP_LANGUAGE" 2)" "$(org_text "$WORKSHOP_LANGUAGE" 3)")"
else
  choice=3
fi
org="$(org_text "$log_language" "$choice")"
policy="$settings, $org"
mkdir -p "$setup"

os_name="$(uname -s)"
case "$os_name" in
  Darwin) os="macOS $(sw_vers -productVersion 2>/dev/null || echo unknown) ($(sw_vers -buildVersion 2>/dev/null || echo unknown))" ;;
  Linux)
    os="$( (. /etc/os-release 2>/dev/null && printf '%s' "${PRETTY_NAME:-Linux}") || echo Linux)"
    if grep -qi microsoft /proc/version 2>/dev/null; then os="$os, WSL"; fi ;;
  *) os="$os_name" ;;
esac
os="$os, $(uname -m), $(log_text '커널' 'kernel') $(uname -r), HOST $(basename "${SHELL:-bash}")"

tool_version() {
  local output
  if ! command -v "$1" > /dev/null 2>&1; then
    printf "$(log_text '%s 설치 안 됨' '%s not installed')" "$1"
  elif output="$("$1" --version 2>&1)"; then
    output="$(printf '%s\n' "$output" | grep -m1 . | tr -d '\r' | sed 's/[.][[:space:]]*$//')"
    if printf '%s' "$output" | grep -qi -- "$1"; then printf '%s' "$output"; else printf '%s %s' "$1" "$output"; fi
  else
    printf "$(log_text '%s 버전 확인 실패' '%s version check failed')" "$1"
  fi
}
versions=()
for tool in copilot node npm git sbx aca; do
  versions+=("$(tool_version "$tool")")
done

{
  printf 'OS: %s\n' "$os"
  printf '%s\n' "${versions[@]}"
  printf '%s: %s\n' "$(log_text '시작 전 설정과 조직 정책' 'Initial settings and organization policy')" "$policy"
} > "$raw"

cell() {
  local value="${1//$'\r'/ }"
  value="${value//$'\n'/ }"
  printf '%s' "${value//|/\\|}"
}
joined="$(printf '%s; ' "${versions[@]}")"
os_label="| $(log_text 'OS/build와 실행 위치' 'OS/build and execution location') |"
version_label="| $(log_text 'Copilot/Node/Git/sbx/aca 버전' 'Copilot/Node/Git/sbx/aca versions') |"
policy_label="| $(log_text '시작 전 설정과 조직 정책' 'Initial settings and organization policy') |"
os_row="$os_label $(cell "$os") | evidence/setup/environment.txt |"
version_row="$version_label $(cell "${joined%; }") | evidence/setup/environment.txt |"
policy_row="$policy_label $(cell "$policy") | evidence/setup/environment.txt |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
OS_LABEL="$os_label" VERSION_LABEL="$version_label" POLICY_LABEL="$policy_label" \
  OS_ROW="$os_row" VERSION_ROW="$version_row" POLICY_ROW="$policy_row" awk '
  index($0, ENVIRON["OS_LABEL"]) == 1 { print ENVIRON["OS_ROW"]; found++; next }
  index($0, ENVIRON["VERSION_LABEL"]) == 1 { print ENVIRON["VERSION_ROW"]; found++; next }
  index($0, ENVIRON["POLICY_LABEL"]) == 1 { print ENVIRON["POLICY_ROW"]; found++; next }
  { print }
  END { if (found != 3) exit 3 }
' "$observation" > "$temporary" || { printf "$(workshop_text '관찰표에서 "%s" 행을 찾지 못했습니다.\n' 'Could not find the "%s" rows in the observation log.\n')" "$(log_text '환경과 원자료' 'Environment and raw evidence')" >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf "$(workshop_text '관찰표의 환경과 원자료에 기록했습니다.\n%s\n%s\n%s\n' 'Recorded in the Environment and raw evidence table of the observation log.\n%s\n%s\n%s\n')" "$os_row" "$version_row" "$policy_row"
