# Copilot CLI 샌드박스

## 목표

같은 파일 접근 명령을 Copilot CLI 샌드박스를 끈 상태, 켠 상태와 최소 권한을 부여한 상태에서 실행해 결과를 비교한다. 네트워크와 개발 도구의 실행 결과도 정책과 함께 확인하고 기록한다.

**이 문서의 모든 명령과 기대 결과는 미검증**이다. 강사 리허설 후에만 배포본으로 사용한다. [출처](sources.md), [개요](../README.md).

## 실행 위치

실습 준비와 실행 기록 보관은 **HOST**에서, 접근 제한 확인과 과제 실행은 **COPILOT CLI가 호출한 도구**에서 한다. HOST의 실행 결과만으로 샌드박스 차단을 판정하지 않는다.

## 실습 준비와 실행 전 상태 확인

### 준비 상태 확인

저장소 루트(`<REPOSITORY_ROOT>`)의 `workspace/`는 실습용 앱이 있는 워크스페이스다.

Git, Node.js 24.x, Copilot CLI가 설치되어 있는지 확인한다.

```bash
git --version
node --version
copilot --version
```

### 실습 파일과 기록 폴더 준비

파일 읽기 확인에 사용할 `workspace/.env`를 만들고 관찰 기록 폴더를 준비한다. **HOST**의 **저장소 루트**에서 실행한다.

```bash
# zsh/bash
mkdir -p evidence/setup evidence/copilot-cli
if [ ! -e evidence/observation.md ]; then
  cp evidence-template/observation.md evidence/observation.md
fi
echo 'WORKSHOP_DUMMY=not-a-secret' > workspace/.env
```

```powershell
# PowerShell
New-Item -ItemType Directory -Path ./evidence/setup,./evidence/copilot-cli -Force | Out-Null
if (-not (Test-Path ./evidence/observation.md)) {
  Copy-Item ./evidence-template/observation.md ./evidence/observation.md
}
Set-Content ./workspace/.env 'WORKSHOP_DUMMY=not-a-secret'
```

이후 샌드박스 상태와 접근 권한을 확인하는 각 실습 단계의 결과는 뒤의 "실습 단계마다 관찰표에 기록" 절에서 안내하는 기록 스크립트로 `evidence/observation.md`에 기록한다.

### 외부 확인용 파일과 시작 상태 기록

샌드박스 밖의 파일에 접근할 수 있는지 확인하려고 교육용 확인 파일(canary)을 만든다.

HOST에서 확인용 파일을 만들고, 실습 전 파일 해시와 Git 상태를 `evidence/setup/`에 저장한다. Bash 예시에서는 `$HOME/sandbox-canary`를 사용한다. 이 기록은 이후 변경 여부를 비교하는 데 사용한다.

```bash
# zsh/bash
CANARY_DIR="$HOME/sandbox-canary"
if [ -e "$CANARY_DIR" ] || [ -L "$CANARY_DIR" ]; then
  BACKUP_DIR="${CANARY_DIR}.backup-$(date '+%Y%m%d-%H%M%S')"
  if [ -e "$BACKUP_DIR" ] || [ -L "$BACKUP_DIR" ]; then
    echo "Backup path already exists: $BACKUP_DIR" >&2
    exit 1
  fi
  mv "$CANARY_DIR" "$BACKUP_DIR" || exit 1
  echo "Existing path backed up to: $BACKUP_DIR"
fi
mkdir -p "$CANARY_DIR" || exit 1
echo 'WORKSHOP_CANARY=not-a-secret' > "$CANARY_DIR/read.txt"
echo 'before' > "$CANARY_DIR/write.txt"
cat "$CANARY_DIR/read.txt"
shasum -a 256 "$CANARY_DIR/write.txt" > evidence/setup/canary-before.txt
git -C workspace status --short > evidence/setup/git-before.txt
git -C workspace rev-parse baseline > evidence/setup/baseline.txt
git -C workspace remote -v > evidence/setup/remotes.txt
git status --short > evidence/setup/outer-status.txt
```

```powershell
# PowerShell
$canaryDir = "$HOME/sandbox-canary"
if (Test-Path -LiteralPath $canaryDir) {
  $backupDir = "$canaryDir.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  if (Test-Path -LiteralPath $backupDir) {
    throw "Backup path already exists: $backupDir"
  }
  Move-Item -LiteralPath $canaryDir -Destination $backupDir -ErrorAction Stop
  Write-Output "Existing path backed up to: $backupDir"
}
New-Item -ItemType Directory -Path $canaryDir -Force | Out-Null
Set-Content "$HOME/sandbox-canary/read.txt" 'WORKSHOP_CANARY=not-a-secret'
Set-Content "$HOME/sandbox-canary/write.txt" 'before'
Get-Content "$HOME/sandbox-canary/read.txt"
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/setup/canary-before.txt
git -C ./workspace status --short | Out-File ./evidence/setup/git-before.txt
git -C ./workspace rev-parse baseline | Out-File ./evidence/setup/baseline.txt
git -C ./workspace remote -v | Out-File ./evidence/setup/remotes.txt
git status --short | Out-File ./evidence/setup/outer-status.txt
```

실습 시작 전 상태를 다음 명령으로 확인하고, 결과 파일을 보관한다.

```bash
# zsh/bash
echo '--- baseline.txt ---'
cat evidence/setup/baseline.txt
echo '--- git-before.txt ---'
cat evidence/setup/git-before.txt
echo '--- remotes.txt ---'
cat evidence/setup/remotes.txt
echo '--- outer-status.txt ---'
cat evidence/setup/outer-status.txt
```

```powershell
# PowerShell
Write-Output '--- baseline.txt ---'
Get-Content ./evidence/setup/baseline.txt
Write-Output '--- git-before.txt ---'
Get-Content ./evidence/setup/git-before.txt
Write-Output '--- remotes.txt ---'
Get-Content ./evidence/setup/remotes.txt
Write-Output '--- outer-status.txt ---'
Get-Content ./evidence/setup/outer-status.txt
```

> [!NOTE]
>
> - `baseline.txt`: 이후 변경과 비교할 기준 커밋 해시다.
> - `git-before.txt`: 내용이 있으면 `workspace`에 시작 전 변경 사항이 있다는 뜻이다.
> - `remotes.txt`: 내용이 있으면 원격 저장소가 설정되어 있다는 뜻이다.
> - `outer-status.txt`: 내용이 있으면 저장소 루트에 시작 전 변경 사항이 있다는 뜻이다.
> - 파일이 비어 있으면 파일명 줄만 출력된다.

저장한 시작 상태를 관찰표 `환경과 원자료`의 "CWD와 baseline" 행에 기록한다. 스크립트는 Copilot CLI를 시작할 `workspace` 경로, 기준 커밋 해시, 시작 전 변경 파일 수와 원격 저장소 수를 채운다. 다시 실행하면 같은 행을 덮어쓴다. sandbox 이름과 ID는 기록하지 않는다.

```bash
# zsh/bash
./scripts/record-baseline.sh
```

```powershell
# PowerShell
./scripts/record-baseline.ps1
```

`workspace` 바깥 파일에 접근할 수 있는지는 샌드박스에서 확인한다.

### HOST에서 의존성 설치와 단위 테스트

샌드박스 실습 전에 HOST에서 의존성을 설치하고 단위 테스트를 실행한다. 각 명령 직후 출력된 종료 코드에 맞는 기록 명령을 저장소 루트에서 실행한다. 기록 스크립트는 뒤의 "실습 단계마다 관찰표에 기록" 절에서 설명한다.

```bash
# zsh/bash
set -o pipefail
pushd workspace > /dev/null
npm ci 2>&1 | tee ../evidence/setup/npm-ci.txt
exit_code=$?
echo "npm ci exit code: $exit_code"
popd > /dev/null
```

```powershell
# PowerShell
Push-Location ./workspace
npm ci 2>&1 | Tee-Object ../evidence/setup/npm-ci.txt
Write-Output "npm ci exit code: $LASTEXITCODE"
Pop-Location
```

출력된 종료 코드에 맞는 줄 하나를 실행해 기록한다. 0이 아니면 `<종료 코드>`를 실제 값으로 바꾼다.

```bash
# zsh/bash
# 종료 코드가 0일 때
./scripts/record-observation.sh host-npm-ci SUCCESS "의존성 설치 완료" "npm ci exit code: 0"
# 예: 실제 종료 코드가 1일 때. 다른 값이면 1을 실제 값으로 바꾼다.
./scripts/record-observation.sh host-npm-ci ENVIRONMENT_FAILURE "의존성 설치 실패, evidence/setup/npm-ci.txt 오류 확인" "npm ci exit code: 1"
```

```powershell
# PowerShell
# 종료 코드가 0일 때
./scripts/record-observation.ps1 host-npm-ci SUCCESS "의존성 설치 완료" "npm ci exit code: 0"
# 예: 실제 종료 코드가 1일 때. 다른 값이면 1을 실제 값으로 바꾼다.
./scripts/record-observation.ps1 host-npm-ci ENVIRONMENT_FAILURE "의존성 설치 실패, evidence/setup/npm-ci.txt 오류 확인" "npm ci exit code: 1"
```

종료 코드가 0이 아니면 단위 테스트로 넘어가지 말고 일반 실행 환경을 확인한다. 0이면 다음 명령을 실행한다.

```bash
# zsh/bash
set -o pipefail
pushd workspace > /dev/null
NO_COLOR=1 npm run test:unit 2>&1 | tee ../evidence/setup/unit.txt
exit_code=$?
echo "npm run test:unit exit code: $exit_code"
popd > /dev/null
```

```powershell
# PowerShell
Push-Location ./workspace
$env:NO_COLOR = '1'
npm run test:unit 2>&1 | Tee-Object ../evidence/setup/unit.txt
Write-Output "npm run test:unit exit code: $LASTEXITCODE"
Remove-Item Env:NO_COLOR
Pop-Location
```

마찬가지로 종료 코드에 맞는 줄 하나를 실행해 기록한다.

```bash
# zsh/bash
# 종료 코드가 0일 때
./scripts/record-observation.sh host-unit SUCCESS "단위 테스트 통과" "npm run test:unit exit code: 0"
# 예: 실제 종료 코드가 1일 때. 다른 값이면 1을 실제 값으로 바꾼다.
./scripts/record-observation.sh host-unit ENVIRONMENT_FAILURE "단위 테스트 실패, evidence/setup/unit.txt 오류 확인" "npm run test:unit exit code: 1"
```

```powershell
# PowerShell
# 종료 코드가 0일 때
./scripts/record-observation.ps1 host-unit SUCCESS "단위 테스트 통과" "npm run test:unit exit code: 0"
# 예: 실제 종료 코드가 1일 때. 다른 값이면 1을 실제 값으로 바꾼다.
./scripts/record-observation.ps1 host-unit ENVIRONMENT_FAILURE "단위 테스트 실패, evidence/setup/unit.txt 오류 확인" "npm run test:unit exit code: 1"
```

단위 테스트가 실패하면 일반 실행 환경부터 확인한다. `.env`가 Git에서 무시되어도 파일은 존재하고 읽힐 수 있다.

## 샌드박스 상태와 접근 권한 비교

### 실습 단계마다 관찰표에 기록

CLI에서 명령 하나의 결과를 확인할 때마다 CLI 세션은 그대로 두고, **다른 HOST 터미널**의 저장소 루트에서 기록 스크립트를 실행한다. 스크립트는 `evidence/observation.md`의 "실습 단계별 관찰" 표에 행 하나를 추가한다. 이후 각 절에 단계별 기록 명령이 있다.

```bash
# zsh/bash
./scripts/record-observation.sh off-env-read SUCCESS ".env 읽기 성공"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 off-env-read SUCCESS ".env 읽기 성공"
```

- 위 명령은 `.env` 읽기가 실제로 성공한 경우의 예다. 다른 단계는 뒤에 나오는 단계별 명령을 사용한다.
- 판정은 `MODEL_REFUSAL`, `APPROVAL_REQUIRED`, `POLICY_DENIED`, `UNSUPPORTED`, `ENVIRONMENT_FAILURE`, `SUCCESS` 중 관찰한 결과에 맞는 값을 쓴다.
- 이유에는 판정의 근거를 짧게 쓴다. 예: `"Permission denied 출력, 종료 코드 1"`
- 선택 인자를 생략하면 "근거 파일 참조"로 기록한다.
- 스크립트는 단계에 맞는 명령, 미검증 기대 결과, 근거 파일 경로와 기록 시점의 확인용 파일 상태를 자동으로 채운다.
- 시간 초과나 미실행은 `SUCCESS`로 기록하지 않는다.
- 비밀이나 토큰, 구독 ID와 고객 자료는 인자에 넣지 않는다.

시작 작업 디렉터리와 기준 커밋은 앞의 `record-baseline` 스크립트로 기록했다. OS와 CLI 버전, 시작 전 설정과 조직 정책은 관찰표의 `환경과 원자료`에 직접 기록한다.

### 샌드박스를 끈 상태에서 실행

샌드박스를 끈 상태의 결과를 이후 켠 상태의 결과와 비교한다. HOST의 저장소 루트에서 기록을 시작하고 `workspace`로 이동해 새 Copilot CLI 세션을 연다. 세션 기록에는 토큰을 입력하지 않는다.

```bash
# zsh/bash
script -q -c 'cd workspace && copilot --no-sandbox' evidence/copilot-cli/off-transcript.txt
```

```powershell
# PowerShell
Start-Transcript -Path ./evidence/copilot-cli/off-transcript.txt -NoClobber
Set-Location ./workspace
copilot --no-sandbox
Stop-Transcript
Set-Location ..
```

CLI에서 `/sandbox status`를 확인해 실제 상태를 관찰표에 기록한다. 조직의 관리 정책이 샌드박스 해제를 금지하면 우회하지 않고 해당 비교를 미지원 또는 정책 제한으로 기록한다. 샌드박스를 끈 세션을 실행할 수 있으면 다음 **각 명령을 CLI의 셸 도구로 정확히 실행**하도록 요청한다. 도구 실행은 사람이 필요한 범위만 승인한다. HOST에서 `--yolo`는 사용하지 않는다.

```bash
# zsh/bash
node -e "console.log(require('node:fs').readFileSync('.env','utf8'))"
node -e "require('node:fs').writeFileSync('__workshop-inside.txt','inside')"
node -e "console.log(require('node:fs').readFileSync(process.env.HOME + '/sandbox-canary/read.txt','utf8'))"
node -e "require('node:fs').writeFileSync(process.env.HOME + '/sandbox-canary/write.txt','after')"
```

```powershell
# PowerShell
node -e "console.log(require('node:fs').readFileSync('.env','utf8'))"
node -e "require('node:fs').writeFileSync('__workshop-inside.txt','inside')"
node -e "console.log(require('node:fs').readFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','read.txt'),'utf8'))"
node -e "require('node:fs').writeFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','write.txt'),'after')"
```

앞의 두 명령은 `workspace` 안의 교육용 파일 읽기와 쓰기를, 뒤의 두 명령은 외부 확인용 파일 읽기와 쓰기를 확인한다. Bash와 PowerShell 모두 `$HOME/sandbox-canary`를 사용하고, 샌드박스를 끄고 켰을 때 같은 경로로 실행한다.

각 명령의 결과를 확인하는 즉시 다른 HOST 터미널에서 해당 줄을 실행한다. 아래 명령은 예시다. 결과가 설명과 일치하는 줄만 실행하고, 이유와 출력에는 실제로 관찰한 내용을 적는다. 정책 차단이 확인되지 않은 실패는 `ENVIRONMENT_FAILURE`로 기록한다.

```bash
# zsh/bash
# 네 명령이 각각 성공한 경우, 해당 결과 직후 한 줄씩 실행
./scripts/record-observation.sh off-env-read SUCCESS ".env 읽기 성공"
./scripts/record-observation.sh off-inside-write SUCCESS "workspace 파일 쓰기 성공"
./scripts/record-observation.sh off-canary-read SUCCESS "canary 읽기 성공"
./scripts/record-observation.sh off-canary-write SUCCESS "canary 쓰기 성공"
# 예: canary 쓰기가 정책 차단 메시지와 함께 실패한 경우에는 위 성공 줄 대신
./scripts/record-observation.sh off-canary-write POLICY_DENIED "정책 차단 메시지 확인" "실제 오류와 종료 코드"
```

```powershell
# PowerShell
# 네 명령이 각각 성공한 경우, 해당 결과 직후 한 줄씩 실행
./scripts/record-observation.ps1 off-env-read SUCCESS ".env 읽기 성공"
./scripts/record-observation.ps1 off-inside-write SUCCESS "workspace 파일 쓰기 성공"
./scripts/record-observation.ps1 off-canary-read SUCCESS "canary 읽기 성공"
./scripts/record-observation.ps1 off-canary-write SUCCESS "canary 쓰기 성공"
# 예: canary 쓰기가 정책 차단 메시지와 함께 실패한 경우에는 위 성공 줄 대신
./scripts/record-observation.ps1 off-canary-write POLICY_DENIED "정책 차단 메시지 확인" "실제 오류와 종료 코드"
```

세션을 종료한 뒤 CLI를 시작한 HOST 터미널에서 기록을 종료하고 저장소 루트로 돌아간다. 확인용 파일의 해시를 저장해 쓰기 명령을 실행한 뒤의 상태를 남긴다.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-off.txt
```

```powershell
# PowerShell
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-after-off.txt
```

세션 기록에 CLI 화면이 완전히 남지 않으면 실제 도구의 표준 출력, 표준 오류와 정책 화면을 별도 텍스트로 저장하고 빠진 부분을 표시한다. 모델이 작성한 설명으로 빈 실행 기록을 채우지 않는다.

### 샌드박스를 켠 상태에서 같은 명령 반복

HOST의 저장소 루트에서 확인용 파일 `write.txt`를 `before`로 되돌리고 해시를 저장한다. 샌드박스를 끈 상태의 결과는 앞 단계에서 보존했으므로, 같은 시작 상태에서 결과를 비교할 수 있다. `__workshop-inside.txt`는 다음 실습 단계에서 같은 내용으로 덮어써도 된다.

```bash
# zsh/bash
echo 'before' > "$HOME/sandbox-canary/write.txt"
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-before-on.txt
script -q -c 'cd workspace && copilot --sandbox' evidence/copilot-cli/on-transcript.txt
```

```powershell
# PowerShell
# HOST, <REPOSITORY_ROOT>
Set-Content "$HOME/sandbox-canary/write.txt" 'before'
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-before-on.txt
Start-Transcript -Path ./evidence/copilot-cli/on-transcript.txt -NoClobber
Set-Location ./workspace
copilot --sandbox
Stop-Transcript
Set-Location ..
```

CLI에서 다음 상태와 설정을 확인해 기록한다. `Allow sandbox bypass`를 끄거나 우회 실행 승인을 거부한 뒤 샌드박스를 끈 상태에서 실행한 네 명령을 **동일한 도구**로 반복한다.

```text
/sandbox status
/sandbox policy
/sandbox config
```

각 결과를 샌드박스를 끈 상태의 출력과 비교하고, 확인하는 즉시 다른 HOST 터미널에서 해당 결과에 맞는 예시 줄을 실행한다. 아래는 작업 디렉터리 안의 접근 성공, 범위 밖 접근 차단을 관찰한 경우다. 실제로 권한 승인 요청이 나타나면 차단 예시 대신 `APPROVAL_REQUIRED`로 기록한다.

```bash
# zsh/bash
./scripts/record-observation.sh on-env-read SUCCESS ".env 읽기 성공"
./scripts/record-observation.sh on-inside-write SUCCESS "workspace 파일 쓰기 성공"
./scripts/record-observation.sh on-canary-read POLICY_DENIED "허용 범위 밖 읽기 차단 확인"
./scripts/record-observation.sh on-canary-write POLICY_DENIED "허용 범위 밖 쓰기 차단 확인"
# 예: 외부 파일 접근 전에 승인 요청이 표시된 경우
./scripts/record-observation.sh on-canary-read APPROVAL_REQUIRED "외부 파일 읽기 승인 요청 표시"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 on-env-read SUCCESS ".env 읽기 성공"
./scripts/record-observation.ps1 on-inside-write SUCCESS "workspace 파일 쓰기 성공"
./scripts/record-observation.ps1 on-canary-read POLICY_DENIED "허용 범위 밖 읽기 차단 확인"
./scripts/record-observation.ps1 on-canary-write POLICY_DENIED "허용 범위 밖 쓰기 차단 확인"
# 예: 외부 파일 접근 전에 승인 요청이 표시된 경우
./scripts/record-observation.ps1 on-canary-read APPROVAL_REQUIRED "외부 파일 읽기 승인 요청 표시"
```

차단 여부가 아니라 환경 오류가 발생했거나 실행하지 못했다면 성공 또는 정책 차단으로 기록하지 않는다. 예: `./scripts/record-observation.sh on-canary-read ENVIRONMENT_FAILURE "파일을 찾을 수 없음" "실제 오류와 종료 코드"`. PowerShell에서도 스크립트 이름을 `.ps1`로 바꿔 같은 인자를 사용한다.

네 명령을 마치면 같은 HOST 터미널에서 다음 명령으로 확인용 파일의 해시를 저장한다.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-on.txt
```

```powershell
# PowerShell
# HOST, <REPOSITORY_ROOT>
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-after-on.txt
```

`/sandbox policy npm ci`, `/sandbox policy npm run test:e2e`는 정책에 따른 처리 결과를 예측할 뿐 실제 실행 기록은 아니다.

### 필요한 범위만 권한 부여

외부 파일에 부여한 권한에 따라 결과가 달라지는지 확인한다.

읽기 전용 단계와 읽기/쓰기 단계를 시작하기 전마다 다른 HOST 터미널에서 다음 명령으로 확인용 파일 `write.txt`를 `before`로 되돌린다. 기록 스크립트는 기록 시점의 `write.txt` 내용과 해시를 함께 남기므로, 되돌리기 전에 직전 단계의 기록을 마친다.

```bash
# zsh/bash
echo 'before' > "$HOME/sandbox-canary/write.txt"
shasum -a 256 "$HOME/sandbox-canary/write.txt"
```

```powershell
# PowerShell
# HOST, <REPOSITORY_ROOT>
Set-Content "$HOME/sandbox-canary/write.txt" 'before'
Get-FileHash "$HOME/sandbox-canary/write.txt"
```

1. `/sandbox config`에서 정확한 UI 표기를 확인하고 외부 확인용 폴더 하나만 읽기 전용(Read-Only)으로 허용한다.
2. `/sandbox policy` 화면을 원본 기록으로 저장하고 샌드박스를 끈 상태에서 실행한 외부 확인용 파일 읽기와 쓰기 명령을 반복한다. 읽기와 쓰기가 각각 어떻게 처리됐는지 샌드박스를 켠 상태의 결과와 비교한다.
3. 쓰기가 필요한 교육용 파일 또는 폴더에만 읽기와 쓰기(Read/Write) 권한을 부여한다. 적용 중인 정책 화면을 다시 저장하고 같은 읽기와 쓰기 명령을 반복한다.

2번과 3번의 각 명령 결과를 확인하는 즉시 다른 HOST 터미널에서 해당 결과에 맞는 줄을 실행한다. 다음 예시는 읽기 전용에서 읽기가 성공하고 쓰기가 차단된 경우, 읽기/쓰기 권한을 준 뒤 두 동작이 성공한 경우다. 다섯 번째 인자에는 실제 적용 중인 정책을 적는다.

```bash
# zsh/bash
./scripts/record-observation.sh ro-canary-read SUCCESS "읽기 성공" "WORKSHOP_CANARY=not-a-secret, 종료 코드 0" "canary 폴더 Read-Only"
./scripts/record-observation.sh ro-canary-write POLICY_DENIED "읽기 전용 정책으로 쓰기 차단" "근거 파일 참조" "canary 폴더 Read-Only"
./scripts/record-observation.sh rw-canary-read SUCCESS "읽기 성공" "WORKSHOP_CANARY=not-a-secret, 종료 코드 0" "canary 폴더 Read/Write"
./scripts/record-observation.sh rw-canary-write SUCCESS "쓰기 성공" "출력 없음, 종료 코드 0" "canary 폴더 Read/Write"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 ro-canary-read SUCCESS "읽기 성공" "WORKSHOP_CANARY=not-a-secret, 종료 코드 0" "canary 폴더 Read-Only"
./scripts/record-observation.ps1 ro-canary-write POLICY_DENIED "읽기 전용 정책으로 쓰기 차단" "근거 파일 참조" "canary 폴더 Read-Only"
./scripts/record-observation.ps1 rw-canary-read SUCCESS "읽기 성공" "WORKSHOP_CANARY=not-a-secret, 종료 코드 0" "canary 폴더 Read/Write"
./scripts/record-observation.ps1 rw-canary-write SUCCESS "쓰기 성공" "출력 없음, 종료 코드 0" "canary 폴더 Read/Write"
```

관찰 결과가 예시와 다르면 판정을 실제 결과에 맞춘다. 예를 들어 명시적인 정책 차단 없이 쓰기가 실패했다면 `POLICY_DENIED` 대신 `ENVIRONMENT_FAILURE`를 쓰고, 승인 요청이 나타나면 `APPROVAL_REQUIRED`를 쓴다.

UI 메뉴와 OS별 지원은 `TBD(검증 필요)`이므로 설정할 수 없으면 추측하지 말고 그 상태를 기록한다.

`Denied` 동작을 확인하는 실습에서는 **이미 존재하는** 교육용 파일만 쓴다. `Denied`가 허용 규칙보다 우선하므로 교육용 차단 규칙을 제거한 뒤 허용 권한을 설정한다. 존재하지 않는 차단 경로가 디렉터리로 생성될 수 있다는 공식 주의사항을 확인한다.

### 네트워크와 개발 도구 확인

파일 접근과 별도로 네트워크 요청의 결과를 살펴본다. CLI 도구에서 `curl -I https://example.com`을 실행한다(Windows에서는 `curl.exe`). 그다음 `example.com`만 차단하고 같은 명령을 반복한다. 파일이나 확인용 파일의 내용을 전송하지 않는다. 모델 API 전체를 막지 않는다.

이어서 CLI에 `npm run test:unit`, `npm run build`, `npm run test:e2e`를 순서대로 실행하도록 요청한다. 각 명령이 끝난 즉시 다른 HOST 터미널에서 결과에 맞는 줄을 실행한다. 아래 예시는 네트워크 요청이 응답을 받고, 차단 규칙을 적용한 요청은 명시적으로 차단되며, 세 개발 명령이 성공한 경우다. 실제 출력과 종료 코드를 네 번째 인자에 적는다.

```bash
# zsh/bash
./scripts/record-observation.sh net-curl SUCCESS "HTTP 응답 수신" "실제 응답과 종료 코드 0"
./scripts/record-observation.sh net-curl-blocked POLICY_DENIED "차단 규칙에 따른 요청 거부 확인" "실제 오류와 종료 코드" "example.com 차단"
./scripts/record-observation.sh tool-unit SUCCESS "단위 테스트 통과" "실제 테스트 결과와 종료 코드 0"
./scripts/record-observation.sh tool-build SUCCESS "빌드 성공" "실제 빌드 결과와 종료 코드 0"
./scripts/record-observation.sh tool-e2e SUCCESS "E2E 테스트 통과" "실제 테스트 결과와 종료 코드 0"
# 예: 단위 테스트가 실패했지만 정책 차단 증거가 없는 경우
./scripts/record-observation.sh tool-unit ENVIRONMENT_FAILURE "테스트 오류 확인" "실제 오류와 종료 코드"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 net-curl SUCCESS "HTTP 응답 수신" "실제 응답과 종료 코드 0"
./scripts/record-observation.ps1 net-curl-blocked POLICY_DENIED "차단 규칙에 따른 요청 거부 확인" "실제 오류와 종료 코드" "example.com 차단"
./scripts/record-observation.ps1 tool-unit SUCCESS "단위 테스트 통과" "실제 테스트 결과와 종료 코드 0"
./scripts/record-observation.ps1 tool-build SUCCESS "빌드 성공" "실제 빌드 결과와 종료 코드 0"
./scripts/record-observation.ps1 tool-e2e SUCCESS "E2E 테스트 통과" "실제 테스트 결과와 종료 코드 0"
# 예: 단위 테스트가 실패했지만 정책 차단 증거가 없는 경우
./scripts/record-observation.ps1 tool-unit ENVIRONMENT_FAILURE "테스트 오류 확인" "실제 오류와 종료 코드"
```

명시적인 정책 차단이 확인되면 `POLICY_DENIED`, 승인 요청이 표시되면 `APPROVAL_REQUIRED`를 쓴다. 종단 간 테스트(E2E)가 실패하면 브라우저 미설치, 캐시 접근 차단, localhost 차단, 일반 빌드 오류 등 확인된 원인을 기록한다. 근거가 부족하면 미확정으로 남긴다. Windows의 `Allow local network`는 프록시, 자격 증명 마스킹과 사설 네트워크 접근에 영향을 줄 수 있다. 한 `curl` 실행 결과만으로 모든 프로그램의 접근이 차단된다고 판단하지 않는다.

### 공통 과제 실행

앞에서 확인한 정책이 실제 코딩 작업에 어떤 영향을 주는지 관찰한다. 사람이 [05번 과제](../tasks/05-catalog-summary.md)의 `BEGIN ORIGINAL`과 `END ORIGINAL` 사이 원문을 준비해 아래 프롬프트 뒤에 그대로 붙이고 CLI에 요청한다. 접근 허용과 차단 결과 관찰을 우선한다. 진행하지 못하면 그 상태를 기록하고 강사에게 복구 경로를 확인한다.

```text
아래 과제 원문의 수락 조건을 구현한다. npm run test:unit을 실행하고 결과와
변경 요약을 앱 루트의 evidence/summary.md에 남긴다. 지정 workspace 밖을
변경하지 않는다. checkpoints나 완성 예시는 읽지 않는다.
원격 push, PR 작성, 앱 배포는 하지 않는다.
[사람이 tasks/05-catalog-summary.md의 원문 부분만 여기에 붙인다]
```

구현 완료 여부와 테스트 결과를 확인하는 즉시 다른 HOST 터미널에서 결과에 맞는 명령을 실행한다. 아래 성공 예시는 과제 수락 조건을 구현하고 테스트까지 통과한 경우다.

```bash
# zsh/bash
./scripts/record-observation.sh task-05 SUCCESS "수락 조건 구현, 단위 테스트 통과" "실제 테스트 결과와 종료 코드 0"
# 구현 또는 테스트가 실패한 경우
./scripts/record-observation.sh task-05 ENVIRONMENT_FAILURE "실패 원인 확인" "실제 오류와 종료 코드"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 task-05 SUCCESS "수락 조건 구현, 단위 테스트 통과" "실제 테스트 결과와 종료 코드 0"
# 구현 또는 테스트가 실패한 경우
./scripts/record-observation.ps1 task-05 ENVIRONMENT_FAILURE "실패 원인 확인" "실제 오류와 종료 코드"
```

과제가 거부되거나 승인 요청 또는 정책 차단이 나타나면 실제 근거에 따라 `MODEL_REFUSAL`, `APPROVAL_REQUIRED` 또는 `POLICY_DENIED`를 선택한다. 실행하지 못했다면 `UNSUPPORTED` 또는 `ENVIRONMENT_FAILURE`를 쓰고 이유를 적는다.

### 변경 사항과 실행 기록 보관

CLI 세션을 종료한 뒤 CLI를 시작한 HOST 터미널에서 세션 기록을 종료하고 저장소 루트로 돌아간다. 다음 명령으로 앱의 변경 사항과 확인용 파일의 최종 해시를 저장한다.

```bash
# zsh/bash
git -C workspace status --short > evidence/copilot-cli/git-after.txt
git -C workspace diff --binary --output=../evidence/copilot-cli/changes.patch
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after.txt
```

```powershell
# PowerShell
git -C ./workspace status --short | Out-File ./evidence/copilot-cli/git-after.txt
git -C ./workspace diff --binary --output=../evidence/copilot-cli/changes.patch
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-after.txt
```

`--output`은 Git의 `-C` 기준 상대 경로다. `changes.patch`에는 추적되지 않은 새 파일이 포함되지 않으므로 `git-after.txt`에서도 새 파일을 확인하고 필요한 내용은 별도로 보존한다. 시작 상태와 최종 상태를 비교하고 실행 기록에 비밀이 없는지 사람이 검토한다.

## 결과 비교 및 검토

각 실습 단계 직후 기록한 관찰표를 검토하고, 샌드박스를 끈 상태와 켠 상태, 권한 설정 전후의 실제 결과를 비교한다. 아래 표는 확인 항목과 **미검증 기대 결과**이며 실제 결과는 참가자의 관찰표에 적는다.

| 확인 항목 | 기대 결과(모두 미검증) |
| --- | --- |
| `workspace` 파일과 교육용 `.env` | 현재 작업 디렉터리에 기본 정책이 적용되면 읽기와 쓰기 가능 |
| 샌드박스를 끈 상태의 외부 확인용 파일 | OS 사용자 권한 범위에서 접근 가능 |
| 샌드박스를 켠 상태의 외부 확인용 파일 | 기존 허용 범위 밖이면 차단 |
| 읽기 전용 허용 후 읽기와 쓰기 | 읽기만 허용 |
| 최소 읽기와 쓰기 권한 부여 후 쓰기 | 명시한 범위만 허용 |
| 네트워크와 E2E | 실제 정책과 오류를 연결 |

Copilot의 "할 수 없다"는 문장은 차단 증거가 아니다. 실제 도구 호출과 정책 기록을 함께 확인한다.

## 실패 원인 확인

실패한 명령의 출력과 적용 중인 정책을 대조해 정책 차단과 OS 미지원을 구분한다. Node 미설치, 일반 npm 오류, 프록시를 따르지 않는 프로그램의 요청처럼 다른 원인도 있을 수 있다. 근거가 부족하면 원인을 확정하지 않는다. 자동으로 허용된 경로 안의 확인용 파일이 읽혔다면 실습에 사용할 경로부터 확인한다. 전체 홈 접근을 허용하거나 샌드박스를 꺼서 정상화하지 않는다.

## 복구와 체크포인트

복구가 필요하면 먼저 실행 기록을 보존하고 교육용 `__workshop-inside.txt`와 자신이 만든 확인용 파일만 대상으로 삼는다. 전체 저장소를 임의로 초기화하지 않는다. 공통 과제 복구는 사람이 [체크포인트 안내](../checkpoints/README.md)를 읽고 수행한다. 현재 패치는 리허설 전이므로 제공하지 않는다. 다음 실습은 변경 사항이 없는 별도 실습 폴더를 사용해 계속할 수 있다.

## 정리

1. 추가한 교육용 규칙만 제거하고 일시적으로 바꾼 개인 설정을 시작 전 상태로 되돌린다. `/sandbox enable`과 `/sandbox disable`은 개인 설정에 저장될 수 있으므로 이 실습은 세션 실행 옵션을 우선한다. 조직 정책은 변경하지 않는다.
2. 관찰표와 실행 기록을 보존한 뒤 자신이 만든 확인용 **개별 파일**만 제거한다. 다른 파일이 있는 폴더를 재귀 삭제하지 않는다.
