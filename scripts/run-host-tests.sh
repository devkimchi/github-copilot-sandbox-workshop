#!/usr/bin/env bash
set -uo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
workspace="$root/workspace"
setup="$root/evidence/setup"
record="$root/scripts/record-observation.sh"

[[ -f "$workspace/package.json" ]] || { printf 'workspace/package.json이 없습니다. 실습 준비 단계를 먼저 실행하세요: %s\n' "$workspace" >&2; exit 1; }
[[ -f "$root/evidence/observation.md" ]] || { printf '%s\n' 'evidence/observation.md가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' >&2; exit 1; }
mkdir -p "$setup"

# run_step <단계> <표시할 명령> <출력 파일> <성공 이유> <실패 이유> -- <명령...>
run_step() {
  local step="$1" label="$2" log="$3" ok_reason="$4" fail_reason="$5"
  shift 6
  printf -- '--- %s ---\n' "$label"
  (cd "$workspace" && "$@") 2>&1 | tee "$setup/$log"
  local exit_code=$?
  printf '%s exit code: %s\n' "$label" "$exit_code"
  if [[ $exit_code -eq 0 ]]; then
    "$record" "$step" SUCCESS "$ok_reason" "$label exit code: 0" || return 1
  else
    "$record" "$step" ENVIRONMENT_FAILURE "$fail_reason, evidence/setup/$log 오류 확인" "$label exit code: $exit_code" || return 1
  fi
  return "$exit_code"
}

run_step host-npm-ci 'npm ci' npm-ci.txt '의존성 설치 완료' '의존성 설치 실패' -- npm ci || {
  code=$?
  printf '%s\n' '의존성 설치가 실패해 단위 테스트를 실행하지 않았습니다. 일반 실행 환경을 확인하세요.' >&2
  exit "$code"
}
run_step host-unit 'npm run test:unit' unit.txt '단위 테스트 통과' '단위 테스트 실패' -- env NO_COLOR=1 npm run test:unit
