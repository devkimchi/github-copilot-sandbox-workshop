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

for name in AZURE_VM_NAME AZURE_RESOURCE_GROUP AZURE_VM_ADMIN_USERNAME; do
  if ! value="$(azd env get-value "$name" --environment "${AZURE_ENV_NAME:-}")"; then
    printf "$(workshop_text '배포 출력 확인 실패: %s\n' 'Failed to read the deployment output: %s\n')" "$name" >&2
    exit 1
  fi
  echo "$name=$value"
done

printf '%s\n' "$(workshop_text 'Azure portal의 해당 VM > 연결 > Bastion으로 접속하세요.' 'In the Azure portal, go to the VM and select Connect > Bastion to connect.')"
