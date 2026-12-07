#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
evidence="$root/evidence/docker"

[[ -f "$root/evidence/observation.md" ]] || { printf '%s\n' 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' >&2; exit 1; }
command -v sbx > /dev/null 2>&1 || { printf '%s\n' 'sbx 명령을 찾을 수 없습니다. 사전 준비에서 Docker Sandboxes CLI를 설치하세요.' >&2; exit 1; }
names="$(sbx ls -q)" || { printf '%s\n' 'sbx ls를 실행하지 못했습니다. sbx login 상태를 확인하세요.' >&2; exit 1; }
existing="$(printf '%s\n' "$names" | grep -xE 'ws-direct|ws-clone' | paste -sd ' ' - || true)"
if [[ -n "$existing" ]]; then
  printf '같은 이름의 샌드박스가 이미 있습니다: %s\n필요한 결과를 보관한 뒤 sbx rm --force %s 명령으로 지우고 다시 실행하세요.\n' "$existing" "$existing" >&2
  exit 1
fi

cd "$root"
for target in workspace-direct workspace-docker; do
  if [[ -e "$target" ]]; then
    git -C "$target" rev-parse --verify --quiet baseline > /dev/null || { printf '%s에 baseline 태그가 없습니다. 폴더를 확인하세요.\n' "$target" >&2; exit 1; }
    printf '기존 앱 사용: %s\n' "$target"
  else
    bash "$root/scripts/download-sample.sh" "$target"
  fi
done

if [[ -d "$evidence" ]]; then
  printf '%s\n' '기존 폴더 유지: evidence/docker'
else
  mkdir -p "$evidence"
  printf '%s\n' '폴더 생성: evidence/docker'
fi

if command -v shasum > /dev/null 2>&1; then
  (cd workspace-direct && shasum -a 256 package.json)
else
  (cd workspace-direct && sha256sum package.json)
fi > "$evidence/direct-hash-before.txt"
git -C workspace-direct status --short > "$evidence/direct-before.txt"
git -C workspace-docker status --short > "$evidence/clone-before.txt"
git -C workspace-docker remote -v > "$evidence/remotes-before.txt"

for name in direct-before.txt direct-hash-before.txt clone-before.txt remotes-before.txt; do
  printf -- '--- evidence/docker/%s ---\n' "$name"
  cat "$evidence/$name"
done
