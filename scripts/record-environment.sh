#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
observation="$root/evidence/observation.md"
setup="$root/evidence/setup"
raw="$setup/environment.txt"

[[ $# -eq 0 ]] || { printf '%s\n' '사용법: ./scripts/record-environment.sh' >&2; exit 2; }

[[ -f "$observation" ]] || { printf '관찰표가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요: %s\n' "$observation" >&2; exit 1; }

personal_settings() {
  local json
  if ! command -v copilot > /dev/null 2>&1 || ! command -v node > /dev/null 2>&1; then
    printf '%s' '개인 샌드박스 설정 확인 실패'
    return
  fi
  if ! json="$(copilot config --list --json 2> /dev/null)"; then
    printf '%s' '개인 샌드박스 설정 확인 실패'
    return
  fi
  printf '%s' "$json" | node -e '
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
      try { walk(JSON.parse(input), ""); } catch { process.stdout.write("개인 샌드박스 설정 확인 실패"); return; }
      process.stdout.write(entries.length ? `개인 샌드박스 설정 변경(${entries.join(", ")})` : "개인 샌드박스 설정 기본값");
    });
  ' 2> /dev/null || printf '%s' '개인 샌드박스 설정 확인 실패'
}

choose() {
  local prompt="$1" answer
  shift
  printf '%s\n' "$prompt" >&2
  local i=1
  for option in "$@"; do printf '  %d) %s\n' "$i" "$option" >&2; i=$((i + 1)); done
  while :; do
    printf '번호 선택: ' >&2
    if ! IFS= read -r answer; then
      printf '%s' "${!#}"
      return
    fi
    if [[ "$answer" =~ ^[0-9]+$ ]] && (( answer >= 1 && answer <= $# )); then
      printf '%s' "${!answer}"
      return
    fi
    printf '%s\n' "목록의 번호를 입력하세요." >&2
  done
}

settings="$(personal_settings)"
if [[ -t 0 ]]; then
  org="$(choose "Copilot CLI의 /sandbox 화면에 (managed) 표시가 있었나요?" "조직 정책 없음((managed) 표시 없음)" "조직 정책 있음((managed) 표시 있음)" "조직 정책 확인하지 않음")"
else
  org="조직 정책 확인하지 않음"
fi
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
os="$os, $(uname -m), 커널 $(uname -r), HOST $(basename "${SHELL:-bash}")"

tool_version() {
  local output
  if ! command -v "$1" > /dev/null 2>&1; then
    printf '%s 설치 안 됨' "$1"
  elif output="$("$1" --version 2>&1)"; then
    output="$(printf '%s\n' "$output" | grep -m1 . | tr -d '\r')"
    if printf '%s' "$output" | grep -qi -- "$1"; then printf '%s' "$output"; else printf '%s %s' "$1" "$output"; fi
  else
    printf '%s 버전 확인 실패' "$1"
  fi
}
versions=()
for tool in copilot node npm git sbx aca; do
  versions+=("$(tool_version "$tool")")
done

{
  printf 'OS: %s\n' "$os"
  printf '%s\n' "${versions[@]}"
  printf '시작 전 설정과 조직 정책: %s\n' "$policy"
} > "$raw"

cell() {
  local value="${1//$'\r'/ }"
  value="${value//$'\n'/ }"
  printf '%s' "${value//|/\\|}"
}
joined="$(printf '%s; ' "${versions[@]}")"
os_row="| OS/build와 실행 위치 | $(cell "$os") | evidence/setup/environment.txt |"
version_row="| Copilot/Node/Git/sbx/aca 버전 | $(cell "${joined%; }") | evidence/setup/environment.txt |"
policy_row="| 시작 전 설정과 조직 정책 | $(cell "$policy") | evidence/setup/environment.txt |"

temporary="$(mktemp "$observation.XXXXXX")"
trap 'rm -f "$temporary"' EXIT
OS_ROW="$os_row" VERSION_ROW="$version_row" POLICY_ROW="$policy_row" awk '
  /^\| OS\/build와 실행 위치 \|/ { print ENVIRON["OS_ROW"]; found++; next }
  /^\| Copilot\/Node\/Git\/sbx\/aca 버전 \|/ { print ENVIRON["VERSION_ROW"]; found++; next }
  /^\| 시작 전 설정과 조직 정책 \|/ { print ENVIRON["POLICY_ROW"]; found++; next }
  { print }
  END { if (found != 3) exit 3 }
' "$observation" > "$temporary" || { printf '%s\n' '관찰표에서 "환경과 원자료" 행을 찾지 못했습니다.' >&2; exit 1; }
mv "$temporary" "$observation"
trap - EXIT

printf '관찰표의 환경과 원자료에 기록했습니다.\n%s\n%s\n%s\n' "$os_row" "$version_row" "$policy_row"
