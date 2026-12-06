#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
evidence="$root/evidence/docker-mixin"
lock="$root/workspace-docker/package-lock.json"

[[ -f "$root/evidence/observation.md" ]] || { printf '%s\n' 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' >&2; exit 1; }
[[ -f "$lock" ]] || { printf '%s\n' 'workspace-docker/package-lock.json이 없습니다. Docker 샌드박스 실습의 준비 단계를 먼저 실행하세요.' >&2; exit 1; }
for tool in sbx node; do
  command -v "$tool" > /dev/null 2>&1 || { printf '%s 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.\n' "$tool" >&2; exit 1; }
done
names="$(sbx ls -q)" || { printf '%s\n' 'sbx ls를 실행하지 못했습니다. sbx login 상태를 확인하세요.' >&2; exit 1; }
existing="$(printf '%s\n' "$names" | grep -xE 'ws-mixin|ws-custom' | paste -sd ' ' - || true)"
if [[ -n "$existing" ]]; then
  printf '같은 이름의 샌드박스가 이미 있습니다: %s\n필요한 결과를 보관한 뒤 sbx rm --force %s 명령으로 지우고 다시 실행하세요.\n' "$existing" "$existing" >&2
  exit 1
fi

if [[ -d "$evidence" ]]; then
  printf '%s\n' '기존 폴더 유지: evidence/docker-mixin'
else
  mkdir -p "$evidence"
  printf '%s\n' '폴더 생성: evidence/docker-mixin'
fi

node -e '
  const lock = require(process.argv[1]);
  for (const name of ["@playwright/test", "playwright", "playwright-core"]) {
    const entry = lock.packages && lock.packages[`node_modules/${name}`];
    console.log(`${name} ${entry ? entry.version : "없음"}`);
  }
' "$lock" > "$evidence/playwright-version.txt"
sbx policy ls > "$evidence/policy-before.txt"

for name in playwright-version.txt policy-before.txt; do
  printf -- '--- evidence/docker-mixin/%s ---\n' "$name"
  cat "$evidence/$name"
done

if printf '%s\n' "$names" | grep -qx 'ws-clone'; then
  printf '%s\n' '기본 환경 비교에 사용할 샌드박스: ws-clone'
else
  printf '%s\n' 'ws-clone이 없습니다. 기본 환경 E2E 단계 전에 Docker 샌드박스 실습의 Clone 샌드박스를 다시 만드세요.' >&2
fi
