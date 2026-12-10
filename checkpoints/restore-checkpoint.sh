#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# ACA sandboxes can run this script alone. Use the shared language helper when the repository
# is present; otherwise read only the WORKSHOP_LANG environment variable.
if [[ -f "$script_dir/../scripts/workshop-language.sh" ]]; then
  source "$script_dir/../scripts/workshop-language.sh"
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

if [[ $# -lt 2 || $# -gt 3 ]]; then
  printf '%s\n' "$(workshop_text '사용법: bash restore-checkpoint.sh <workspace> <patch> [대상 밖 backup 폴더]' 'Usage: bash restore-checkpoint.sh <workspace> <patch> [backup-folder-outside-the-target]')" >&2
  exit 2
fi
for tool in git tar realpath mktemp; do command -v "$tool" >/dev/null; done
target="$(realpath "$1")"
patch="$(realpath "$2")"
backup_root="$(realpath -m "${3:-$script_dir/../evidence/backup}")"
if [[ ! "$(basename "$target")" =~ ^workspace(-[A-Za-z0-9_-]+)?$ || ! -d "$target/.git" || ! -s "$patch" ]]; then
  printf '%s\n' "$(workshop_text '독립 workspace Git 저장소와 비어 있지 않은 검증된 패치가 필요합니다.' 'A standalone workspace Git repository and a verified, non-empty patch are required.')" >&2
  exit 1
fi
if [[ "$patch" == "$target/"* || "$backup_root" == "$target" || "$backup_root" == "$target/"* ]]; then
  printf '%s\n' "$(workshop_text '패치와 백업은 복구 대상 밖에 두어야 합니다.' 'Keep the patch and the backup outside the recovery target.')" >&2
  exit 1
fi
git -C "$target" rev-parse --verify 'refs/tags/baseline^{commit}'
mkdir -p "$backup_root"
backup="$(mktemp -d "$backup_root/restore.XXXXXXXX")"
tar -czf "$backup/snapshot.tar.gz" -C "$target" .
git -C "$target" diff --binary --output="$backup/from-baseline.patch" baseline --
git -C "$target" status --short > "$backup/status.txt"
git -C "$target" ls-files --others --exclude-standard -z > "$backup/untracked.list"
printf "$(workshop_text '전체 백업(ignored 파일, .git 포함): %s\n대상: %s\n' 'Full backup (including ignored files and .git): %s\nTarget: %s\n')" "$backup" "$target"
printf '%s\n' "$(workshop_text 'HEAD/브랜치는 보존하고 파일과 index를 baseline으로 복구합니다.' 'Restoring the files and the index to baseline. HEAD and the branch stay as they are.')"
read -r -p "$(workshop_text '계속하려면 RESTORE를 입력하세요: ' 'Type RESTORE to continue: ')" answer
if [[ "$answer" != RESTORE ]]; then
  printf '%s\n' "$(workshop_text '복구 취소. 백업은 보존합니다.' 'Recovery canceled. The backup is kept.')" >&2
  exit 1
fi
while IFS= read -r -d '' file; do
  if [[ "$file" == /* || "$file" == ../* || "$file" == */../* ]]; then
    printf "$(workshop_text '대상 밖 파일 이동 거부: %s\n' 'Refusing to move a file outside the target: %s\n')" "$file" >&2
    exit 1
  fi
  mkdir -p "$backup/untracked/$(dirname -- "$file")"
  mv -- "$target/$file" "$backup/untracked/$file"
done < "$backup/untracked.list"
git -C "$target" restore --source=baseline --staged --worktree -- .
if ! git -C "$target" apply --check -- "$patch"; then
  printf "$(workshop_text '패치 사전 검사 실패. baseline 파일 상태에서 중단. 백업: %s\n' 'The patch precheck failed. Stopped with the files at baseline. Backup: %s\n')" "$backup" >&2
  exit 1
fi
git -C "$target" apply -- "$patch"
printf "$(workshop_text '패치 적용 완료. 사람이 diff와 테스트를 확인하세요. 백업: %s\n' 'Patch applied. Review the diff and run the tests yourself. Backup: %s\n')" "$backup"
