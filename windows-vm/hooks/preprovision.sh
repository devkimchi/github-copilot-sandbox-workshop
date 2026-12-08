#!/usr/bin/env bash
set -euo pipefail

# azd runs this hook from windows-vm/. Use the shared language helper in the repository;
# without it, read only the WORKSHOP_LANG environment variable.
hook_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ -f "$hook_dir/../../scripts/workshop-language.sh" ]]; then
  source "$hook_dir/../../scripts/workshop-language.sh"
else
  # Keep this default in sync with WORKSHOP_SOURCE_LANG in scripts/workshop-language.sh.
  WORKSHOP_SOURCE_LANG='en'
  case "${WORKSHOP_LANG:-}" in
    [Kk][Oo]) WORKSHOP_LANGUAGE=ko ;;
    [Ee][Nn]) WORKSHOP_LANGUAGE=en ;;
    *) WORKSHOP_LANGUAGE="$WORKSHOP_SOURCE_LANG" ;;
  esac
  workshop_text() { if [[ "$WORKSHOP_LANGUAGE" == en ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
fi

for name in AZURE_ENV_NAME AZURE_LOCATION AZURE_SUBSCRIPTION_ID; do
  value="${!name:-}"
  if [[ -z "${value//[[:space:]]/}" || "$value" == *TBD* || "$value" == *[\<\>]* ]]; then
    printf "$(workshop_text 'azd 환경 변수 %s 값을 실제 검증 값으로 설정하세요.\n' 'Set the azd environment variable %s to a real, verified value.\n')" "$name" >&2
    exit 1
  fi
done

if [[ -n "${WORKSHOP_VM_IMAGE_VERSION+x}" ]]; then
  image_version="$WORKSHOP_VM_IMAGE_VERSION"
  if [[ "$image_version" != "latest" && ! "$image_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    printf '%s\n' "$(workshop_text 'WORKSHOP_VM_IMAGE_VERSION은 latest 또는 확인한 고정 숫자 버전이어야 합니다.' 'WORKSHOP_VM_IMAGE_VERSION must be latest or a pinned numeric version that you verified.')" >&2
    exit 1
  fi
fi
