#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
workspace="$root/workspace"
observation="$root/evidence/observation.md"

[[ -d "$workspace" ]] || { printf 'workspace 폴더가 없습니다. 실습 준비 단계를 먼저 실행하세요: %s\n' "$workspace" >&2; exit 1; }

for dir in evidence/setup evidence/copilot-cli; do
  if [[ -d "$root/$dir" ]]; then
    printf '기존 폴더 유지: %s\n' "$dir"
  else
    mkdir -p "$root/$dir"
    printf '폴더 생성: %s\n' "$dir"
  fi
done

if [[ -e "$observation" ]]; then
  printf '%s\n' '기존 관찰표 유지: evidence/observation.md'
else
  cp "$root/evidence-template/observation.md" "$observation"
  printf '%s\n' '관찰표 복사: evidence-template/observation.md -> evidence/observation.md'
fi

echo 'WORKSHOP_DUMMY=not-a-secret' > "$workspace/.env"
printf -- '--- %s ---\n' 'workspace/.env'
cat "$workspace/.env"
