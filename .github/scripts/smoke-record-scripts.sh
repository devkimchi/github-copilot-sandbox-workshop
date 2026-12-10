#!/usr/bin/env bash
# Smoke tests for the language-aware recording scripts and prepare-lab-files (Bash).
# Each case runs in a temporary copy of the scripts and templates with a temporary HOME,
# so it never touches evidence/ or ~/sandbox-canary.
#
# Usage: bash .github/scripts/smoke-record-scripts.sh [work-directory]
# Without a work directory, the script uses a temporary directory and removes it at the end.
set -euo pipefail

repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
if [[ $# -gt 0 ]]; then
  mkdir -p "$1"
  work="$(cd -- "$1" && pwd -P)/bash"
  rm -rf -- "$work"
  mkdir -p "$work"
else
  work="$(mktemp -d "${TMPDIR:-/tmp}/smoke-record-scripts.XXXXXX")"
  trap 'rm -rf -- "$work"' EXIT
  # The scripts print physical paths, for example /private/var instead of /var on macOS.
  work="$(cd -- "$work" && pwd -P)"
fi

source_lang="$(unset WORKSHOP_LANG; source "$repo/scripts/workshop-language.sh" 2> /dev/null; printf '%s' "$WORKSHOP_SOURCE_LANG")"
failures=0
status=0
out=''

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1" >&2; failures=$((failures + 1)); }

# t <ko|en> '<Korean>' '<English>': prints the text for a language.
t() { if [[ "$1" == en ]]; then printf '%s' "$3"; else printf '%s' "$2"; fi; }
other() { if [[ "$1" == en ]]; then printf ko; else printf en; fi; }

# Prints the repository path of a template for a language, like workshop_template_path.
template_for() {
  if [[ "$1" == "$source_lang" ]]; then printf 'evidence-template/%s' "$2"; else printf 'localizations/%s/evidence-template/%s' "$1" "$2"; fi
}

# make_copy <directory>: copies the scripts and every evidence template.
make_copy() {
  local dir lang
  rm -rf -- "$1"
  mkdir -p "$1"
  cp -R "$repo/scripts" "$repo/evidence-template" "$1/"
  for dir in "$repo"/localizations/*/evidence-template; do
    [[ -d "$dir" ]] || continue
    lang="$(basename "$(dirname "$dir")")"
    mkdir -p "$1/localizations/$lang"
    cp -R "$dir" "$1/localizations/$lang/"
  done
}

# run <name> <workshop-lang or empty> <script> [args...]: runs a script in $copy with $home.
run() {
  local name="$1" lang="$2" script="$3"
  shift 3
  out="$work/out/$name"
  mkdir -p "$(dirname "$out")"
  set +e
  if [[ -n "$lang" ]]; then
    env HOME="$home" WORKSHOP_LANG="$lang" "$BASH" "$copy/$script" "$@" > "$out.out" 2> "$out.err" < /dev/null
  else
    env -u WORKSHOP_LANG HOME="$home" "$BASH" "$copy/$script" "$@" > "$out.out" 2> "$out.err" < /dev/null
  fi
  status=$?
  set -e
}

expect_status() {
  if [[ "$status" == "$1" ]]; then pass "$2"; else fail "$2: exit $status, expected $1"; sed 's/^/     /' "$out.err" >&2; fi
}
# expect_first <file> <line> <label>: the first line of a file equals the given text.
expect_first() {
  local first
  first="$(head -n 1 "$1")"
  if [[ "$first" == "$2" ]]; then pass "$3"; else fail "$3: first line [$first], expected [$2]"; fi
}
# expect_text <file> <text> <label>: the file contains the text.
expect_text() {
  if grep -Fq -- "$2" "$1"; then pass "$3"; else fail "$3: [$2] not found in $1"; fi
}
expect_no_text() {
  if grep -Fq -- "$2" "$1"; then fail "$3: [$2] still in $1"; else pass "$3"; fi
}
# expect_row <file> <prefix> <text> <label>: a line starts with the prefix and contains the text.
expect_row() {
  if PREFIX="$2" TEXT="$3" awk 'index($0, ENVIRON["PREFIX"]) == 1 && index($0, ENVIRON["TEXT"]) { found = 1 } END { exit !found }' "$1"; then
    pass "$4"
  else
    fail "$4: no row starts with [$2] and contains [$3]"
    grep -F -- "${2%% |*}" "$1" | sed 's/^/     /' >&2 || true
  fi
}
count_rows() { PREFIX="$2" awk 'index($0, ENVIRON["PREFIX"]) == 1 { n++ } END { print n + 0 }' "$1"; }

# stub <name>: writes an executable /bin/sh stub of a command, with the body from standard input, to
# $work/stubs/<name>/<name>. A case that runs with that folder first on the PATH uses the stub.
stub() {
  mkdir -p "$work/stubs/$1"
  { printf '#!/bin/sh\n'; cat; } > "$work/stubs/$1/$1"
  chmod +x "$work/stubs/$1/$1"
}
# Copilot CLI prints its version with a trailing period.
stub copilot <<'EOF'
if [ "$1" = --version ]; then echo 'GitHub Copilot CLI 9.9.9.'; else echo '{}'; fi
EOF
# sbx ls -q lists no sandboxes, and SMOKE_SBX selects what sbx secret ls prints, in the table format of sbx.
stub sbx <<'EOF'
if [ "$1 $2" = "ls -q" ]; then exit 0; fi
if [ "$1 $2" != "secret ls" ]; then exit 1; fi
case "$SMOKE_SBX" in
  present) printf '%s\n' 'SCOPE        TYPE      NAME      SECRET' '(global)     service   github    (stored)' '(global)     service   openai    (stored)' '(global)     service   copilot   (stored)' 'ws-clone     service   github    (stored)' ;;
  scoped) printf '%s\n' 'SCOPE        TYPE      NAME      SECRET' '(global)     service   openai    (stored)' 'ws-clone     service   copilot   (stored)' 'ws-clone     service   github    (stored)' ;;
  absent) printf '%s\n' 'No secrets found' '    try: sbx secret set SERVICE' ;;
  *) echo "error: stub failure" >&2; exit 1 ;;
esac
EOF

for log in ko en; do
  cross="$(other "$log")"
  copy="$work/$log/repo"
  home="$work/$log/home"
  make_copy "$copy"
  mkdir -p "$copy/evidence/copilot-cli" "$home/sandbox-canary"
  printf 'r\n' > "$home/sandbox-canary/read.txt"
  printf 'before\n' > "$home/sandbox-canary/write.txt"
  printf 'x\n' > "$copy/evidence/copilot-cli/session.txt"
  cp "$copy/$(template_for "$log" observation.md)" "$copy/evidence/observation.md"
  log_file="$copy/evidence/observation.md"
  see="$(t "$log" '근거 파일 참조' 'See the evidence file')"

  run "$log/observation-1" "$log" scripts/record-observation.sh off-env-read SUCCESS 'smoke reason'
  expect_status 0 "[$log log] record-observation runs"
  expect_first "$out.out" "$(t "$log" '관찰표에 기록했습니다: off-env-read' 'Recorded in the observation log: off-env-read')" "[$log log] record-observation confirms in $log"
  expect_row "$log_file" '| off-env-read | ' "$(t "$log" 'Copilot CLI(--no-sandbox) 셸 도구: node -e' 'Copilot CLI (--no-sandbox) shell tool: node -e')" "[$log log] location cell"
  expect_row "$log_file" '| off-env-read | ' "| $(t "$log" '읽기 가능' 'Readable') | $see | $see | write.txt=before (sha256 " "[$log log] expected result, default cells, and state"
  expect_row "$log_file" '| off-env-read | ' "| evidence/copilot-cli/off-session.md | SUCCESS: smoke reason |" "[$log log] evidence and verdict cells"
  expect_no_text "$log_file" "$(t "$log" '| <실습 단계> |' '| `<lab step>` |')" "[$log log] placeholder row removed"

  run "$log/observation-2" "$cross" scripts/record-observation.sh host-unit ENVIRONMENT_FAILURE 'smoke reason' 'exit 1'
  expect_status 0 "[$log log] record-observation with $cross messages"
  expect_first "$out.out" "$(t "$cross" '관찰표에 기록했습니다: host-unit' 'Recorded in the observation log: host-unit')" "[$log log] confirmation follows the workshop language ($cross)"
  expect_row "$log_file" '| host-unit | HOST workspace: ' "| $(t "$log" '종료 코드 0' 'Exit code 0') | exit 1 | $(t "$log" '해당 없음(HOST 직접 실행)' 'Not applicable (run directly on HOST)') |" "[$log log] HOST row follows the log language"

  run "$log/observation-3" "$log" scripts/record-observation.sh off-env-read POLICY_DENIED 'again'
  rows="$(count_rows "$log_file" '| off-env-read |')"
  if [[ "$rows" == 1 ]]; then pass "[$log log] same step replaces its row"; else fail "[$log log] same step: $rows rows"; fi
  expect_row "$log_file" '| off-env-read | ' '| POLICY_DENIED: again |' "[$log log] replaced row has the new verdict"

  run "$log/observation-usage" "$log" scripts/record-observation.sh off-env-read BOGUS 'reason'
  expect_status 2 "[$log log] unknown verdict fails"
  expect_text "$out.err" "$(t "$log" '알 수 없는 판정입니다: BOGUS' 'Unknown verdict: BOGUS')" "[$log log] unknown verdict message"
  expect_text "$out.err" "$(t "$log" '사용법: ./scripts/record-observation.sh <단계>' 'Usage: ./scripts/record-observation.sh <step>')" "[$log log] usage message"

  mkdir -p "$copy/evidence/setup"
  printf '0123456789abcdef0123456789abcdef01234567\n' > "$copy/evidence/setup/baseline.txt"
  printf ' M src/index.ts\n' > "$copy/evidence/setup/git-before.txt"
  printf 'origin\thttps://example.invalid/app.git (fetch)\norigin\thttps://example.invalid/app.git (push)\n' > "$copy/evidence/setup/remotes.txt"
  : > "$copy/evidence/setup/outer-status.txt"
  run "$log/baseline" "$log" scripts/record-baseline.sh
  expect_status 0 "[$log log] record-baseline runs"
  expect_first "$out.out" "$(t "$log" '관찰표의 환경과 원자료에 기록했습니다.' 'Recorded in the Environment and raw evidence table of the observation log.')" "[$log log] record-baseline confirms"
  expect_row "$log_file" "| $(t "$log" 'CWD와 baseline, sandbox 이름/ID(비공개 보관)' 'CWD and baseline, sandbox name/ID (kept private)') | CWD " "$(t "$log" '; workspace 시작 전 변경 1개; 원격 1개; 저장소 루트 변경 0개; sandbox 이름/ID는 비공개 보관 |' '; workspace changes before the start: 1; remotes: 1; repository root changes: 0; sandbox names/IDs kept private |')" "[$log log] baseline row"

  PATH="$work/stubs/copilot:$PATH" run "$log/environment" "$cross" scripts/record-environment.sh
  expect_status 0 "[$log log] record-environment runs"
  expect_first "$out.out" "$(t "$cross" '관찰표의 환경과 원자료에 기록했습니다.' 'Recorded in the Environment and raw evidence table of the observation log.')" "[$log log] record-environment confirms in $cross"
  expect_row "$log_file" "| $(t "$log" 'OS/build와 실행 위치' 'OS/build and execution location') | " "$(t "$log" ', 커널 ' ', kernel ')" "[$log log] OS row"
  expect_row "$log_file" "| $(t "$log" 'Copilot/Node/Git/sbx/aca 버전' 'Copilot/Node/Git/sbx/aca versions') | " '| evidence/setup/environment.txt |' "[$log log] version row"
  expect_row "$log_file" "| $(t "$log" 'Copilot/Node/Git/sbx/aca 버전' 'Copilot/Node/Git/sbx/aca versions') | " '| GitHub Copilot CLI 9.9.9; ' "[$log log] version row drops the trailing period"
  expect_row "$log_file" "| $(t "$log" '시작 전 설정과 조직 정책' 'Initial settings and organization policy') | " "$(t "$log" '조직 정책 확인하지 않음' 'Organization policy not checked') | evidence/setup/environment.txt |" "[$log log] policy row without a terminal"
  expect_no_text "$log_file" "$(t "$log" '<record-environment가 기록>' '<recorded by record-environment>')" "[$log log] environment placeholders replaced"
  expect_text "$copy/evidence/setup/environment.txt" "$(t "$log" '시작 전 설정과 조직 정책: ' 'Initial settings and organization policy: ')" "[$log log] raw environment file"

  run "$log/cleanup-copilot" "$log" scripts/record-cleanup.sh copilot 'grant' 'removed'
  expect_status 0 "[$log log] record-cleanup copilot runs"
  expect_first "$out.out" "$(t "$log" '관찰표의 복구와 정리에 기록했습니다.' 'Recorded in the Recovery and cleanup table of the observation log.')" "[$log log] record-cleanup confirms"
  expect_text "$log_file" "| $(t "$log" 'Copilot 교육용 grant/deny' 'Copilot workshop grant/deny') | grant | $(t "$log" 'evidence/copilot-cli 파일 1개' 'evidence/copilot-cli files: 1') | removed | $(t "$log" 'sandbox-canary 파일 2개 남음' 'sandbox-canary files remaining: 2') |" "[$log log] copilot cleanup row"
  run "$log/cleanup-docker" "$log" scripts/record-cleanup.sh docker 'ws-direct' 'sbx rm' 'none left'
  expect_text "$log_file" "| $(t "$log" 'Docker 이름/정책' 'Docker names/policies') | ws-direct | $(t "$log" 'evidence/docker 없음; evidence/docker-mixin 없음' 'evidence/docker absent; evidence/docker-mixin absent') | sbx rm | none left |" "[$log log] docker cleanup row"
  # Without the fourth argument, the docker row also reports the global copilot and github secrets.
  for mode in present scoped absent failing; do
    SMOKE_SBX="$mode" PATH="$work/stubs/sbx:$PATH" run "$log/cleanup-docker-$mode" "$log" scripts/record-cleanup.sh docker 'ws-direct' 'sbx rm'
    case "$mode" in
      present) secrets="$(t "$log" 'sbx secret ls 결과 copilot/github 비밀 값: copilot,github' 'sbx secret ls copilot/github: copilot,github')" ;;
      failing) secrets="$(t "$log" 'sbx secret ls 확인 불가' 'sbx secret ls unavailable')" ;;
      *) secrets="$(t "$log" 'sbx secret ls 결과 copilot/github 비밀 값: 없음' 'sbx secret ls copilot/github: none')" ;;
    esac
    expect_text "$log_file" "| sbx rm | $(t "$log" 'sbx ls 결과 남은 교육용 샌드박스: 없음' 'sbx ls workshop sandboxes: none'); $secrets |" "[$log log] docker cleanup row with sbx secret ls ($mode)"
  done
  run "$log/cleanup-aca" "$log" scripts/record-cleanup.sh aca 'ws-aca' 'aca delete' 'none left'
  expect_row "$log_file" "| $(t "$log" 'ACA ID/저장 자원/PAT' 'ACA IDs/stored resources/PAT') | ws-aca | " '| aca delete | none left |' "[$log log] aca cleanup row"
  run "$log/cleanup-vm" "$cross" scripts/record-cleanup.sh vm 'VM' 'azd down'
  expect_first "$out.out" "$(t "$cross" '관찰표의 복구와 정리에 기록했습니다.' 'Recorded in the Recovery and cleanup table of the observation log.')" "[$log log] record-cleanup confirms in $cross"
  expect_text "$log_file" "| $(t "$log" '선택 VM 전용 환경' 'Optional dedicated VM environment') | VM | $(t "$log" '해당 없음' 'Not applicable') | azd down | $(t "$log" '인자로 지정하지 않음' 'Not specified as an argument') |" "[$log log] vm cleanup row"
  expect_no_text "$log_file" "$(t "$log" '<record-cleanup ' '<recorded by record-cleanup ')" "[$log log] cleanup placeholders replaced"
done

copy="$work/unknown/repo"
home="$work/unknown/home"
make_copy "$copy"
mkdir -p "$copy/evidence" "$home"
printf '# Notes\n\nNo tables.\n' > "$copy/evidence/observation.md"
for lang in ko en; do
  run "unknown/$lang" "$lang" scripts/record-observation.sh off-env-read SUCCESS 'reason'
  expect_status 1 "[unknown log, $lang] record-observation fails"
  expect_first "$out.err" "$(t "$lang" '관찰표에서 "실습 단계별 관찰" 표의 머리글(| 실습 단계 | 또는 | Lab step |)을 찾지 못해 관찰표의 언어를 알 수 없습니다: '"$copy"'/evidence/observation.md' 'Could not detect the language of the observation log because the header of its "Observations by lab step" table (| Lab step | or | 실습 단계 |) is missing: '"$copy"'/evidence/observation.md')" "[unknown log, $lang] error in $lang first"
  expect_text "$out.err" "$(t "$lang" 'Could not detect the language of the observation log' '관찰표의 언어를 알 수 없습니다')" "[unknown log, $lang] error in the other language"
done

copy="$work/prepare/repo"
home="$work/prepare/home"
make_copy "$copy"
mkdir -p "$copy/workspace" "$home"
for lang in ko en; do
  rm -rf -- "$copy/evidence"
  run "prepare/$lang" "$lang" scripts/prepare-lab-files.sh
  expect_status 0 "[prepare, WORKSHOP_LANG=$lang] prepare-lab-files runs"
  expect_first "$out.out" "$(t "$lang" '폴더 생성: evidence/setup' 'Created the folder: evidence/setup')" "[prepare, WORKSHOP_LANG=$lang] folder message"
  expect_text "$out.out" "$(t "$lang" '관찰표 복사: ' 'Copied the observation log: ')$(template_for "$lang" observation.md) -> evidence/observation.md" "[prepare, WORKSHOP_LANG=$lang] copy message"
  if cmp -s "$copy/$(template_for "$lang" observation.md)" "$copy/evidence/observation.md"; then pass "[prepare, WORKSHOP_LANG=$lang] copies the $lang template"; else fail "[prepare, WORKSHOP_LANG=$lang] copied the wrong template"; fi
  expect_text "$copy/workspace/.env" 'WORKSHOP_DUMMY=not-a-secret' "[prepare, WORKSHOP_LANG=$lang] writes workspace/.env"
done
run prepare/rerun en scripts/prepare-lab-files.sh
expect_text "$out.out" 'Kept the existing folder: evidence/setup' '[prepare, rerun] keeps folders'
expect_text "$out.out" 'Kept the existing observation log: evidence/observation.md' '[prepare, rerun] keeps the observation log'
rm -rf -- "$copy/evidence"
printf '\357\273\277 EN \r\n' > "$copy/.workshop-lang"
run prepare/file '' scripts/prepare-lab-files.sh
if cmp -s "$copy/$(template_for en observation.md)" "$copy/evidence/observation.md"; then pass '[prepare, .workshop-lang] BOM, spaces, and CRLF are ignored'; else fail '[prepare, .workshop-lang] did not select the en template'; fi
rm -rf -- "$copy/evidence"
printf 'english\n' > "$copy/.workshop-lang"
run prepare/invalid '' scripts/prepare-lab-files.sh
expect_status 0 '[prepare, invalid .workshop-lang] runs with the default language'
expect_text "$out.err" 'ko 또는 en을 지정하세요' '[prepare, invalid .workshop-lang] Korean warning'
expect_text "$out.err" 'Use ko or en.' '[prepare, invalid .workshop-lang] English warning'
if cmp -s "$copy/$(template_for "$source_lang" observation.md)" "$copy/evidence/observation.md"; then pass '[prepare, invalid .workshop-lang] copies the default template'; else fail '[prepare, invalid .workshop-lang] copied the wrong template'; fi

# download-sample.sh and restore-checkpoint.sh also run alone, for example in ACA sandboxes.
copy="$work/alone"
home="$work/alone/home"
mkdir -p "$copy/scripts" "$copy/checkpoints" "$home"
cp "$repo/scripts/download-sample.sh" "$copy/scripts/"
cp "$repo/checkpoints/restore-checkpoint.sh" "$copy/checkpoints/"
for lang in ko en; do
  run "alone/download-$lang" "$lang" scripts/download-sample.sh 'bad name'
  expect_status 2 "[standalone, $lang] download-sample.sh rejects a bad target"
  expect_first "$out.err" "$(t "$lang" '사용법: bash download-sample.sh [workspace 또는 workspace-이름]' 'Usage: bash download-sample.sh [workspace or workspace-<name>]')" "[standalone, $lang] download-sample.sh usage"
  run "alone/restore-$lang" "$lang" checkpoints/restore-checkpoint.sh
  expect_status 2 "[standalone, $lang] restore-checkpoint.sh needs arguments"
  expect_first "$out.err" "$(t "$lang" '사용법: bash restore-checkpoint.sh <workspace> <patch> [대상 밖 backup 폴더]' 'Usage: bash restore-checkpoint.sh <workspace> <patch> [backup-folder-outside-the-target]')" "[standalone, $lang] restore-checkpoint.sh usage"
done

if [[ "$failures" -ne 0 ]]; then
  printf '%s smoke test check(s) failed.\n' "$failures" >&2
  exit 1
fi
printf 'All Bash smoke tests passed.\n'
