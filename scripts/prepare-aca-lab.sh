#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
evidence="$root/evidence/aca"
credential_file="$evidence/credential-id.txt"

[[ -f "$root/evidence/observation.md" ]] || { printf '%s\n' "$(workshop_text 'evidence/observation.md가 없습니다. Copilot CLI 샌드박스 실습의 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' 'evidence/observation.md is missing. Run the "Prepare the lab files and evidence folders" step of the Copilot CLI sandbox lab first.')" >&2; exit 1; }
for tool in aca node; do
  command -v "$tool" > /dev/null 2>&1 || { printf "$(workshop_text '%s 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.\n' 'The %s command was not found. Complete the setup first.\n')" "$tool" >&2; exit 1; }
done

# In WSL, aca can start the Windows Azure CLI through interop, and that process reads piped standard input
# to its end. So read a piped PAT before the first aca command, and run aca without standard input.
piped_token=''
trap 'unset piped_token token' EXIT
if [[ ! -t 0 ]]; then
  IFS= read -r piped_token || true
fi

# Prints the aca credentials whose type contains "copilot" as "id<TAB>name<TAB>state" lines.
copilot_credentials() {
  aca sandboxgroup credential list -o json < /dev/null | node -e '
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
  printf '%s\n' "$(workshop_text '기존 폴더 유지: evidence/aca' 'Kept the existing folder: evidence/aca')"
else
  mkdir -p "$evidence"
  printf '%s\n' "$(workshop_text '폴더 생성: evidence/aca' 'Created the folder: evidence/aca')"
fi

printf -- '--- %s ---\n' 'aca --version'
aca --version < /dev/null | tee "$evidence/aca-version.txt"

printf -- '--- %s ---\n' 'aca doctor'
aca doctor < /dev/null || { printf '%s\n' "$(workshop_text 'aca doctor에서 실패한 항목을 해결한 뒤 다시 실행하세요.' 'Fix the items that failed in aca doctor, and run the script again.')" >&2; exit 1; }

for name in ws-aca ws-aca-open; do
  sandboxes="$(aca sandbox list -l "name=$name" -o json < /dev/null)" || { printf '%s\n' "$(workshop_text '샌드박스 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.' 'Could not list the sandboxes. Check the aca doctor results.')" >&2; exit 1; }
  if printf '%s' "$sandboxes" | grep -q '"id"'; then
    printf "$(workshop_text 'name=%s 레이블의 샌드박스가 이미 있습니다. 필요한 결과를 회수한 뒤 aca sandbox delete -l name=%s --yes 명령으로 지우고 다시 실행하세요.\n' 'A sandbox with the name=%s label already exists. Retrieve the results you need, delete it with aca sandbox delete -l name=%s --yes, and run the script again.\n')" "$name" "$name" >&2
    exit 1
  fi
done

credentials="$(copilot_credentials)" || { printf '%s\n' "$(workshop_text '자격 증명 목록을 확인하지 못했습니다. aca doctor 결과를 확인하세요.' 'Could not list the credentials. Check the aca doctor results.')" >&2; exit 1; }
if [[ -z "$credentials" ]]; then
  # Read the PAT here instead of at the aca prompt, so that whitespace around a pasted value never reaches aca.
  token=''
  if [[ -t 0 ]]; then
    printf '%s\n' "$(workshop_text 'GitHub Copilot 자격 증명이 없어 새로 만듭니다. PAT: 입력 프롬프트에 사전 준비에서 만든 fine-grained PAT를 붙여넣고 Enter를 누릅니다. 입력한 값은 화면에 표시되지 않습니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여넣습니다. Ctrl+V를 누르면 PAT 대신 제어 문자가 입력됩니다.' "No GitHub Copilot credential exists, so the script creates one. At the PAT: prompt, paste the fine-grained PAT that you created during setup and press Enter. The value that you enter doesn't appear on the screen. In the terminal of the GitHub Copilot app on Windows, including WSL, paste by right-clicking in the terminal. Ctrl+V enters a control character instead of the PAT.")"
    printf 'PAT: '
    IFS= read -rs token || true
    printf '\n'
  else
    printf '%s\n' "$(workshop_text 'GitHub Copilot 자격 증명이 없어 표준 입력으로 받은 PAT로 새로 만듭니다.' 'No GitHub Copilot credential exists, so the script creates one with the PAT from standard input.')"
    token="$piped_token"
  fi
  unset piped_token
  token="${token#"${token%%[![:space:]]*}"}"
  token="${token%"${token##*[![:space:]]}"}"
  [[ -n "$token" ]] || { printf '%s\n' "$(workshop_text 'PAT가 입력되지 않았습니다. 스크립트를 다시 실행하고 PAT: 입력 프롬프트에 PAT를 붙여넣으세요. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되므로, 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여넣습니다.' 'No PAT was entered. Run the script again, and paste the PAT at the PAT: prompt. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so paste the PAT by right-clicking in the terminal.')" >&2; exit 1; }
  # Ctrl+V in the terminal of the GitHub Copilot app on Windows enters a control character instead of the PAT, and
  # repeated pastes join several values. Accept only one fine-grained PAT, so that such a value never becomes a
  # credential that fails authentication later. The characters are listed without ranges to avoid locale collation.
  if [[ "$token" != github_pat_?* || "$token" == github_pat_*github_pat_* ]] ||
    [[ "$token" == *[!0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_]* ]]; then
    token_length="${#token}"
    unset token
    characters='characters'
    [[ "$token_length" -ne 1 ]] || characters='character'
    printf '%s\n' "$(workshop_text "입력한 값(${token_length}자)은 github_pat_로 시작하는 fine-grained PAT 하나가 아닙니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되므로, 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여넣습니다. 스크립트를 다시 실행하고 PAT를 한 번만 붙여넣으세요." "The value that you entered ($token_length $characters) isn't a single fine-grained PAT, which starts with github_pat_. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so paste the PAT by right-clicking in the terminal. Run the script again, and paste the PAT once.")" >&2
    exit 1
  fi
  printf '%s' "$token" | aca sandboxgroup credential create --type github-copilot || { unset token; printf '%s\n' "$(workshop_text 'GitHub Copilot 자격 증명을 만들지 못했습니다.' 'Could not create the GitHub Copilot credential.')" >&2; exit 1; }
  unset token
  credentials="$(copilot_credentials)"
else
  unset piped_token
fi
count="$(printf '%s\n' "$credentials" | grep -c . || true)"
if [[ "$count" -ne 1 ]]; then
  printf '%s\n' "$(workshop_text 'GitHub Copilot 자격 증명이 하나가 아닙니다. 이 실습에 사용할 자격 증명 하나만 남기고 다시 실행하세요.' "There isn't exactly one GitHub Copilot credential. Keep only the credential for this lab, and run the script again.")" >&2
  printf '%s\n' "$credentials" | cut -f2,3 >&2
  exit 1
fi

printf '%s\n' "$credentials" | cut -f1 > "$credential_file"
printf "$(workshop_text '사용할 자격 증명: %s (%s)\n' 'Credential to use: %s (%s)\n')" "$(printf '%s' "$credentials" | cut -f2)" "$(printf '%s' "$credentials" | cut -f3)"
printf '%s\n' "$(workshop_text '자격 증명 ID를 evidence/aca/credential-id.txt에 저장했습니다. 샌드박스를 만들고 정리할 때 이 파일을 사용합니다.' 'Saved the credential ID to evidence/aca/credential-id.txt. The steps that create and clean up sandboxes use this file.')"
