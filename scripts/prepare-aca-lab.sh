#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
evidence="$root/evidence/aca"
credential_file="$evidence/credential-id.txt"

[[ -f "$root/evidence/observation.md" ]] || { printf '%s\n' 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' >&2; exit 1; }
for tool in aca node; do
  command -v "$tool" > /dev/null 2>&1 || { printf '%s 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.\n' "$tool" >&2; exit 1; }
done

# aca 자격 증명 목록에서 type에 copilot이 들어간 항목을 "id<TAB>name<TAB>state" 형식으로 출력한다.
copilot_credentials() {
  aca sandboxgroup credential list -o json | node -e '
    let text = "";
    process.stdin.on("data", (chunk) => (text += chunk)).on("end", () => {
      const value = JSON.parse(text.trim() || "[]");
      const items = Array.isArray(value) ? value : value.value || value.items || [value];
      for (const item of items) {
        if (/copilot/i.test(String(item.type))) console.log([item.id, item.name, item.state].join("\t"));
      }
    });
  '
}

if [[ -d "$evidence" ]]; then
  printf '%s\n' '기존 폴더 유지: evidence/aca'
else
  mkdir -p "$evidence"
  printf '%s\n' '폴더 생성: evidence/aca'
fi

printf -- '--- %s ---\n' 'aca --version'
aca --version | tee "$evidence/aca-version.txt"

printf -- '--- %s ---\n' 'aca doctor'
aca doctor || { printf '%s\n' 'aca doctor에서 실패한 항목을 해결한 뒤 다시 실행하세요.' >&2; exit 1; }

for name in ws-aca ws-aca-open; do
  sandboxes="$(aca sandbox list -l "name=$name" -o json)" || { printf '%s\n' '샌드박스 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.' >&2; exit 1; }
  if printf '%s' "$sandboxes" | grep -q '"id"'; then
    printf 'name=%s 레이블의 샌드박스가 이미 있습니다. 필요한 결과를 회수한 뒤 aca sandbox delete -l name=%s --yes 명령으로 지우고 다시 실행하세요.\n' "$name" "$name" >&2
    exit 1
  fi
done

credentials="$(copilot_credentials)" || { printf '%s\n' '자격 증명 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.' >&2; exit 1; }
if [[ -z "$credentials" ]]; then
  printf '%s\n' 'GitHub Copilot 자격 증명이 없어 새로 만듭니다. 토큰을 물으면 사전 준비에서 만든 fine-grained PAT를 붙여넣고 Enter를 누릅니다.'
  aca sandboxgroup credential create --type github-copilot
  credentials="$(copilot_credentials)"
fi
count="$(printf '%s\n' "$credentials" | grep -c . || true)"
if [[ "$count" -ne 1 ]]; then
  printf '%s\n' 'GitHub Copilot 자격 증명이 하나가 아닙니다. 이 실습에 사용할 자격 증명 하나만 남기고 다시 실행하세요.' >&2
  printf '%s\n' "$credentials" | cut -f2,3 >&2
  exit 1
fi

printf '%s\n' "$credentials" | cut -f1 > "$credential_file"
printf '사용할 자격 증명: %s (%s)\n' "$(printf '%s' "$credentials" | cut -f2)" "$(printf '%s' "$credentials" | cut -f3)"
printf '%s\n' '자격 증명 ID를 evidence/aca/credential-id.txt에 저장했습니다. 샌드박스를 만들고 정리할 때 이 파일을 사용합니다.'
