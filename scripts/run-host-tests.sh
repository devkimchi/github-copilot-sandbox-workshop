#!/usr/bin/env bash
set -uo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/scripts/workshop-language.sh"
workspace="$root/workspace"
setup="$root/evidence/setup"
record="$root/scripts/record-observation.sh"

[[ -f "$workspace/package.json" ]] || { printf "$(workshop_text 'workspace/package.json이 없습니다. 실습 준비 단계를 먼저 실행하세요: %s\n' 'workspace/package.json is missing. Run the lab preparation step first: %s\n')" "$workspace" >&2; exit 1; }
[[ -f "$root/evidence/observation.md" ]] || { printf '%s\n' "$(workshop_text 'evidence/observation.md가 없습니다. 실습 파일과 기록 폴더 준비 단계를 먼저 실행하세요.' 'evidence/observation.md is missing. Run the "Prepare the lab files and evidence folders" step first.')" >&2; exit 1; }
# The reasons go into the observation log, so they follow its language.
log_language="$(workshop_observation_language "$root/evidence/observation.md")" || { workshop_observation_language_error "$root/evidence/observation.md"; exit 1; }
log_text() { workshop_text_for "$log_language" "$1" "$2"; }
mkdir -p "$setup"

# run_step <step> <command-label> <output-file> <success-reason> <failure-reason> -- <command...>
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
    "$record" "$step" ENVIRONMENT_FAILURE "$fail_reason, $(printf "$(log_text 'evidence/setup/%s 오류 확인' 'see the error in evidence/setup/%s')" "$log")" "$label exit code: $exit_code" || return 1
  fi
  return "$exit_code"
}

run_step host-npm-ci 'npm ci' npm-ci.txt "$(log_text '의존성 설치 완료' 'Dependencies installed')" "$(log_text '의존성 설치 실패' 'Dependency installation failed')" -- npm ci || {
  code=$?
  printf '%s\n' "$(workshop_text '의존성 설치가 실패해 단위 테스트를 실행하지 않았습니다. 일반 실행 환경을 확인하세요.' 'Dependency installation failed, so the unit tests did not run. Check your regular execution environment.')" >&2
  exit "$code"
}
run_step host-unit 'npm run test:unit' unit.txt "$(log_text '단위 테스트 통과' 'Unit tests passed')" "$(log_text '단위 테스트 실패' 'Unit tests failed')" -- env NO_COLOR=1 npm run test:unit
