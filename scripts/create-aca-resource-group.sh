#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
evidence="$root/evidence/aca"
name_file="$evidence/resource-group.txt"
prefix='rg-sandbox-workshop'
pattern='^rg-sandbox-workshop-[0-9]{6}$'
location='koreacentral'

command -v az > /dev/null 2>&1 || { printf '%s\n' 'az 명령을 찾을 수 없습니다. 사전 준비를 먼저 마치세요.' >&2; exit 1; }

if [[ -d "$evidence" ]]; then
  printf '%s\n' '기존 폴더 유지: evidence/aca'
else
  mkdir -p "$evidence"
  printf '%s\n' '폴더 생성: evidence/aca'
fi

# 저장한 이름은 문서의 명령("$(cat ...)")과 같은 방식으로 읽어 검사하고 다시 사용한다. 파일이 없으면 0으로 채운 6자리 무작위 숫자를 붙이고, 구독에 없는 이름일 때만 저장한다.
if [[ -e "$name_file" ]]; then
  name="$(cat "$name_file")"
  [[ "$name" =~ $pattern ]] || { printf '%s\n' 'evidence/aca/resource-group.txt에는 rg-sandbox-workshop-과 6자리 숫자로 된 이름 하나만 있어야 합니다. 파일을 확인한 뒤 다시 실행하세요.' >&2; exit 1; }
  printf '%s\n' '기존 이름 사용: evidence/aca/resource-group.txt'
else
  name=''
  for _ in {1..10}; do
    number="$(od -An -N4 -tu4 /dev/urandom | tr -d ' \n')"
    candidate="$(printf '%s-%06d' "$prefix" "$((number % 1000000))")"
    exists="$(az group exists --name "$candidate" --output tsv)" || exists=''
    case "$exists" in
      false) name="$candidate"; break ;;
      true) printf '같은 이름의 리소스 그룹이 있어 다른 이름을 만듭니다: %s\n' "$candidate" ;;
      *) printf '%s\n' 'az group exists로 이름을 확인하지 못했습니다. az login 상태와 구독을 확인한 뒤 다시 실행하세요.' >&2; exit 1 ;;
    esac
  done
  [[ -n "$name" ]] || { printf '%s\n' '겹치지 않는 리소스 그룹 이름을 찾지 못했습니다. 다시 실행하세요.' >&2; exit 1; }
  printf '%s\n' "$name" > "$name_file"
  printf '%s\n' '이름 저장: evidence/aca/resource-group.txt'
fi

printf '리소스 그룹 이름: %s\n' "$name"
printf -- '--- %s ---\n' 'az group create'
az group create --name "$name" --location "$location" --output none || { printf '%s\n' '리소스 그룹을 만들지 못했습니다. 출력된 오류를 해결한 뒤 다시 실행하세요. 다시 실행하면 저장한 이름을 그대로 사용합니다.' >&2; exit 1; }
printf '%s\n' '리소스 그룹 이름을 evidence/aca/resource-group.txt에 저장하고 리소스 그룹을 만들었습니다. aca 설정과 정리에서 이 파일을 사용합니다.'
