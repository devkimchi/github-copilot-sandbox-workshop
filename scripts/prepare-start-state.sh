#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
setup="$root/evidence/setup"
workspace="$root/workspace"
canary_dir="$HOME/sandbox-canary"

[[ -d "$workspace/.git" ]] || { printf "$(workshop_text 'workspace 저장소가 없습니다. 실습 준비 단계를 먼저 실행하세요: %s\n' 'The workspace repository is missing. Run the lab preparation step first: %s\n')" "$workspace" >&2; exit 1; }
git -C "$workspace" rev-parse --verify --quiet baseline > /dev/null || { printf '%s\n' "$(workshop_text 'workspace에 baseline 태그가 없습니다. 실습 준비 단계를 먼저 실행하세요.' 'The workspace has no baseline tag. Run the lab preparation step first.')" >&2; exit 1; }
mkdir -p "$setup"

if [[ -e "$canary_dir" || -L "$canary_dir" ]]; then
  backup_dir="${canary_dir}.backup-$(date '+%Y%m%d-%H%M%S')"
  if [[ -e "$backup_dir" || -L "$backup_dir" ]]; then
    printf 'Backup path already exists: %s\n' "$backup_dir" >&2
    exit 1
  fi
  mv "$canary_dir" "$backup_dir"
  printf 'Existing path backed up to: %s\n' "$backup_dir"
fi
mkdir -p "$canary_dir"
echo 'WORKSHOP_CANARY=not-a-secret' > "$canary_dir/read.txt"
echo 'before' > "$canary_dir/write.txt"

if command -v shasum > /dev/null 2>&1; then
  shasum -a 256 "$canary_dir/write.txt"
else
  sha256sum "$canary_dir/write.txt"
fi > "$setup/canary-before.txt"
git -C "$workspace" status --short > "$setup/git-before.txt"
git -C "$workspace" rev-parse baseline > "$setup/baseline.txt"
git -C "$workspace" remote -v > "$setup/remotes.txt"
git -C "$root" status --short > "$setup/outer-status.txt"

printf -- '--- %s ---\n' "$canary_dir/read.txt"
cat "$canary_dir/read.txt"
for name in canary-before.txt baseline.txt git-before.txt remotes.txt outer-status.txt; do
  printf -- '--- %s ---\n' "$name"
  cat "$setup/$name"
done

"$root/scripts/record-baseline.sh"
