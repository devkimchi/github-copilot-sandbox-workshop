#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
workspace="$root/workspace"
observation="$root/evidence/observation.md"
# The observation log template follows the workshop language.
template="$(workshop_template_path observation.md)"

[[ -d "$workspace" ]] || { printf "$(workshop_text 'workspace 폴더가 없습니다. 실습 준비 단계를 먼저 실행하세요: %s\n' 'The workspace folder is missing. Run the lab preparation step first: %s\n')" "$workspace" >&2; exit 1; }

for dir in evidence/setup evidence/copilot-cli; do
  if [[ -d "$root/$dir" ]]; then
    printf "$(workshop_text '기존 폴더 유지: %s\n' 'Kept the existing folder: %s\n')" "$dir"
  else
    mkdir -p "$root/$dir"
    printf "$(workshop_text '폴더 생성: %s\n' 'Created the folder: %s\n')" "$dir"
  fi
done

if [[ -e "$observation" ]]; then
  printf '%s\n' "$(workshop_text '기존 관찰표 유지: evidence/observation.md' 'Kept the existing observation log: evidence/observation.md')"
else
  [[ -f "$root/$template" ]] || { printf "$(workshop_text '관찰표 양식이 없습니다: %s\n' 'The observation log template is missing: %s\n')" "$template" >&2; exit 1; }
  cp "$root/$template" "$observation"
  printf "$(workshop_text '관찰표 복사: %s -> evidence/observation.md\n' 'Copied the observation log: %s -> evidence/observation.md\n')" "$template"
fi

echo 'WORKSHOP_DUMMY=not-a-secret' > "$workspace/.env"
printf -- '--- %s ---\n' 'workspace/.env'
cat "$workspace/.env"
