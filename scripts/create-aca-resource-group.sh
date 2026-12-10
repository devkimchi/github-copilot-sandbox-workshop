#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
evidence="$root/evidence/aca"
name_file="$evidence/resource-group.txt"
prefix='rg-sandbox-workshop'
pattern='^rg-sandbox-workshop-[0-9]{6}$'
location='koreacentral'

command -v az > /dev/null 2>&1 || { printf '%s\n' "$(workshop_text 'az 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' 'The az command was not found. Complete the setup first.')" >&2; exit 1; }

if [[ -d "$evidence" ]]; then
  printf '%s\n' "$(workshop_text '기존 폴더 유지: evidence/aca' 'Kept the existing folder: evidence/aca')"
else
  mkdir -p "$evidence"
  printf '%s\n' "$(workshop_text '폴더 생성: evidence/aca' 'Created the folder: evidence/aca')"
fi

# Read a saved name the same way as the commands in the docs ("$(cat ...)"), check it, and reuse it.
# Without the file, append a random six-digit number padded with zeros, and save the name only if
# the subscription doesn't have a resource group with that name.
if [[ -e "$name_file" ]]; then
  name="$(cat "$name_file")"
  [[ "$name" =~ $pattern ]] || { printf '%s\n' "$(workshop_text 'evidence/aca/resource-group.txt에는 rg-sandbox-workshop-과 6자리 숫자로 된 이름 하나만 있어야 합니다. 파일을 확인한 뒤 다시 실행하세요.' 'evidence/aca/resource-group.txt must contain only one name that consists of rg-sandbox-workshop- and six digits. Check the file and run the script again.')" >&2; exit 1; }
  printf '%s\n' "$(workshop_text '기존 이름 사용: evidence/aca/resource-group.txt' 'Using the saved name: evidence/aca/resource-group.txt')"
else
  name=''
  for _ in {1..10}; do
    number="$(od -An -N4 -tu4 /dev/urandom | tr -d ' \n')"
    candidate="$(printf '%s-%06d' "$prefix" "$((number % 1000000))")"
    exists="$(az group exists --name "$candidate" --output tsv)" || exists=''
    case "$exists" in
      false) name="$candidate"; break ;;
      true) printf "$(workshop_text '같은 이름의 리소스 그룹이 있어 다른 이름을 만듭니다: %s\n' 'A resource group with this name already exists. Generating another name: %s\n')" "$candidate" ;;
      *) printf '%s\n' "$(workshop_text 'az group exists로 이름을 확인하지 못했습니다. az login 상태와 구독을 확인한 뒤 다시 실행하세요.' 'Could not check the name with az group exists. Check your az login status and subscription, and run the script again.')" >&2; exit 1 ;;
    esac
  done
  [[ -n "$name" ]] || { printf '%s\n' "$(workshop_text '겹치지 않는 리소스 그룹 이름을 찾지 못했습니다. 다시 실행하세요.' 'Could not find an unused resource group name. Run the script again.')" >&2; exit 1; }
  printf '%s\n' "$name" > "$name_file"
  printf '%s\n' "$(workshop_text '이름 저장: evidence/aca/resource-group.txt' 'Saved the name: evidence/aca/resource-group.txt')"
fi

printf "$(workshop_text '리소스 그룹 이름: %s\n' 'Resource group name: %s\n')" "$name"
printf -- '--- %s ---\n' 'az group create'
az group create --name "$name" --location "$location" --output none || { printf '%s\n' "$(workshop_text '리소스 그룹을 만들지 못했습니다. 출력된 오류를 해결한 뒤 다시 실행하세요. 다시 실행하면 저장한 이름을 그대로 사용합니다.' 'Could not create the resource group. Fix the error shown above and run the script again. The script then reuses the saved name.')" >&2; exit 1; }
printf '%s\n' "$(workshop_text '리소스 그룹 이름을 evidence/aca/resource-group.txt에 저장하고 리소스 그룹을 만들었습니다. aca 설정과 정리에서 이 파일을 사용합니다.' 'Saved the resource group name to evidence/aca/resource-group.txt and created the resource group. The aca configuration and cleanup steps use this file.')"
