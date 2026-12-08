#!/usr/bin/env bash
set -euo pipefail

# ACA sandboxes run this script alone. Use the shared language helper when it is next to
# this script; otherwise read only the WORKSHOP_LANG environment variable.
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ -f "$script_dir/workshop-language.sh" ]]; then
  source "$script_dir/workshop-language.sh"
else
  # Keep this default in sync with WORKSHOP_SOURCE_LANG in scripts/workshop-language.sh.
  WORKSHOP_SOURCE_LANG='ko'
  case "${WORKSHOP_LANG:-}" in
    [Kk][Oo]) WORKSHOP_LANGUAGE=ko ;;
    [Ee][Nn]) WORKSHOP_LANGUAGE=en ;;
    *) WORKSHOP_LANGUAGE="$WORKSHOP_SOURCE_LANG" ;;
  esac
  workshop_text() { if [[ "$WORKSHOP_LANGUAGE" == en ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
fi

target="${1:-workspace}"
if [[ $# -gt 1 || ! "$target" =~ ^workspace(-[A-Za-z0-9_-]+)?$ ]]; then
  printf '%s\n' "$(workshop_text '사용법: bash download-sample.sh [workspace 또는 workspace-이름]' 'Usage: bash download-sample.sh [workspace or workspace-<name>]')" >&2
  exit 2
fi
if [[ -e "$target" || -L "$target" ]]; then
  printf "$(workshop_text '대상이 이미 존재합니다. 덮어쓰지 않습니다: %s\n' 'The target already exists and is not overwritten: %s\n')" "$target" >&2
  exit 1
fi
for tool in git curl tar mktemp; do command -v "$tool" >/dev/null; done

sha=9cd9a450f923c7a084bd47d661877d82ff710826
paths=(
  .gitignore LICENSE astro.config.mjs db drizzle.config.ts e2e-tests
  eslint.config.js package.json package-lock.json playwright.config.ts
  public src tsconfig.json tsconfig.tsgo.json vitest.config.ts
)
temp="$(mktemp -d "${TMPDIR:-/tmp}/tailspin-workshop.XXXXXXXX")"
extract_failed="$(workshop_text '추출 실패. 부분 workspace가 있다면 보존했습니다.' 'Extraction failed. Any partial workspace was kept.')"
trap 'rm -rf -- "$temp"' EXIT
trap 'printf "%s\n" "$extract_failed" >&2' ERR
mkdir "$temp/app"
# Where archive downloads are blocked, such as in an ACA sandbox with a credential attached,
# get the same commit with git clone.
if ! curl -fsSL --output "$temp/tailspin.tar.gz" \
  "https://github.com/github-samples/tailspin-toys/archive/$sha.tar.gz"; then
  printf '%s\n' "$(workshop_text '아카이브를 내려받지 못해 git clone으로 다시 시도합니다.' 'Could not download the archive. Retrying with git clone.')" >&2
  git clone --quiet https://github.com/github-samples/tailspin-toys.git "$temp/source"
  git -C "$temp/source" archive --format=tar.gz --prefix="tailspin-toys-$sha/" \
    --output="$temp/tailspin.tar.gz" "$sha"
fi
members=()
for path in "${paths[@]}"; do members+=("tailspin-toys-$sha/$path"); done
tar -xzf "$temp/tailspin.tar.gz" -C "$temp/app" --strip-components=1 "${members[@]}"
for path in "${paths[@]}"; do
  if [[ ! -e "$temp/app/$path" ]]; then
    printf "$(workshop_text '필수 추출 경로 누락: %s\n' 'A required extraction path is missing: %s\n')" "$path" >&2
    exit 1
  fi
done
mv "$temp/app" "$target"
git -C "$target" init --initial-branch=main --quiet
git -C "$target" config core.autocrlf false
git -C "$target" add -A
git -C "$target" -c user.name=workshop -c user.email=workshop@example.invalid \
  -c commit.gpgsign=false commit --quiet -m "Tailspin Toys app files @ $sha" \
  -m 'Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>'
git -C "$target" tag baseline
printf "$(workshop_text '앱 준비 완료: %s (원본 %s). 의존성 설치와 테스트는 실행하지 않았습니다.\n' "App ready: %s (source %s). The script didn't install dependencies or run tests.\n")" "$target" "$sha"
