# Copilot CLI 샌드박스

## 목표

같은 파일 접근 명령을 Copilot CLI 샌드박스를 끈 상태, 켠 상태와 최소 권한을 부여한 상태에서 실행해 결과를 비교합니다. 네트워크와 개발 도구의 실행 결과도 정책과 함께 확인하고 기록합니다.

## 실행 위치

실습 준비와 실행 기록 보관은 **HOST**에서, 접근 제한 확인과 과제 실행은 **COPILOT CLI가 호출한 도구**에서 합니다. HOST의 실행 결과만으로 샌드박스 차단을 판정하지 않습니다.

셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시합니다.

## 실습 준비와 실행 전 상태 확인

### 준비 상태 확인

저장소 루트(`<REPOSITORY_ROOT>`)의 `workspace/`는 실습용 앱이 있는 워크스페이스입니다.

Git, Node.js 24.x, Copilot CLI가 설치되어 있는지 확인합니다.

```bash
git --version
node --version
copilot --version
```

### 실습 파일과 기록 폴더 준비

파일 읽기 확인에 사용할 `workspace/.env`를 만들고 관찰 기록 폴더를 준비합니다. **HOST**의 **저장소 루트**에서 다음 스크립트를 실행합니다. 스크립트는 다음 작업을 차례로 수행하고 결과를 출력합니다.

1. `evidence/setup`과 `evidence/copilot-cli` 폴더를 만듭니다. 이미 있으면 그대로 둡니다.
2. `evidence/observation.md`가 없으면 `evidence-template/observation.md`를 복사합니다. 이미 있으면 기존 기록을 유지합니다.
3. `workspace/.env`에 `WORKSHOP_DUMMY=not-a-secret`을 쓰고 내용을 출력합니다.

```bash
# zsh/bash
./scripts/prepare-lab-files.sh
```

```powershell
# PowerShell
./scripts/prepare-lab-files.ps1
```

`workspace` 폴더가 없으면 아무것도 만들지 않고 실패합니다.

이후 샌드박스 상태와 접근 권한을 확인하는 각 실습 단계의 결과는 각 절에 안내한 `record-observation` 명령으로 기록합니다. 명령을 실행하는 위치, 인자와 판정 기준은 `evidence/observation.md`의 "참고: 기록 방법" 절을 참고합니다.

### 외부 확인용 파일과 시작 상태 기록

샌드박스 밖의 파일에 접근할 수 있는지 확인하려고 교육용 확인 파일(canary)을 만듭니다.

HOST의 저장소 루트에서 다음 스크립트를 실행합니다. 스크립트는 다음 작업을 차례로 수행합니다.

1. `$HOME/sandbox-canary`에 `read.txt`와 `write.txt`를 만듭니다. 같은 경로가 이미 있으면 `sandbox-canary.backup-<시각>`으로 옮깁니다.
2. `write.txt`의 해시와 `workspace`, 저장소 루트의 Git 상태를 `evidence/setup/`에 저장합니다. 이 기록은 이후 변경 여부를 비교하는 데 사용합니다.
3. 저장한 파일의 내용을 파일명과 함께 출력합니다.
4. `record-baseline` 스크립트로 관찰표 `환경과 원자료`의 "CWD와 baseline" 행을 채웁니다.

```bash
# zsh/bash
./scripts/prepare-start-state.sh
```

```powershell
# PowerShell
./scripts/prepare-start-state.ps1
```

> [!NOTE]
>
> - `canary-before.txt`: 이후 변경과 비교할 `write.txt`의 시작 시점 해시입니다.
> - `baseline.txt`: 이후 변경과 비교할 기준 커밋 해시입니다.
> - `git-before.txt`: 내용이 있으면 `workspace`에 시작 전 변경 사항이 있다는 뜻입니다.
> - `remotes.txt`: 내용이 있으면 원격 저장소가 설정되어 있다는 뜻입니다.
> - `outer-status.txt`: 내용이 있으면 저장소 루트에 시작 전 변경 사항이 있다는 뜻입니다.
> - 파일이 비어 있으면 파일명 줄만 출력됩니다.

관찰표에는 Copilot CLI를 시작할 `workspace` 경로, 기준 커밋 해시, 시작 전 변경 파일 수와 원격 저장소 수가 들어갑니다. sandbox 이름과 ID는 기록하지 않습니다. `evidence/setup/`의 파일만 다시 관찰표에 기록하려면 `./scripts/record-baseline.sh` 또는 `./scripts/record-baseline.ps1`을 실행합니다. 이 경우 같은 행을 덮어씁니다.

`workspace` 바깥 파일에 접근할 수 있는지는 샌드박스에서 확인합니다.

### HOST에서 의존성 설치와 단위 테스트

샌드박스 실습 전에 HOST에서 의존성을 설치하고 단위 테스트를 실행합니다. HOST의 저장소 루트에서 다음 스크립트를 실행합니다. 스크립트는 다음 작업을 차례로 수행합니다.

1. `workspace`에서 `npm ci`를 실행하고 출력을 `evidence/setup/npm-ci.txt`에 저장합니다.
2. `npm ci`가 성공하면 색상 코드 없이(`NO_COLOR=1`) `npm run test:unit`을 실행하고 출력을 `evidence/setup/unit.txt`에 저장합니다.
3. 각 명령의 종료 코드를 출력하고 기록 스크립트로 관찰표에 기록합니다. 종료 코드가 0이면 `SUCCESS`, 0이 아니면 `ENVIRONMENT_FAILURE`로 기록합니다.

```bash
# zsh/bash
./scripts/run-host-tests.sh
```

```powershell
# PowerShell
./scripts/run-host-tests.ps1
```

`npm ci`가 실패하면 단위 테스트를 실행하지 않고 실패한 종료 코드로 끝납니다. 이때는 저장된 출력에서 오류를 확인하고 일반 실행 환경을 점검합니다. 단위 테스트가 실패해도 일반 실행 환경부터 확인합니다. `.env`가 Git에서 무시되어도 파일은 존재하고 읽힐 수 있습니다.

### 실행 환경 기록

샌드박스 비교를 시작하기 전에 OS와 CLI 버전, 개인 설정과 조직 정책을 확인합니다.

먼저 조직 정책을 확인합니다. 조직이나 엔터프라이즈가 관리하는 샌드박스 설정은 `/sandbox` 화면에 `(managed)`로 표시되며 바꿀 수 없습니다.

1. HOST의 저장소 루트에서 `copilot`을 실행합니다.
2. `/sandbox`를 입력해 설정 화면을 엽니다.
3. General, Credentials, Filesystem, Network 탭을 차례로 열고 `(managed)` 표시가 있는지 확인합니다. 설정은 바꾸지 않습니다.
4. Esc로 화면을 닫고 `/exit`로 Copilot CLI를 종료합니다.

이어서 같은 위치에서 다음 스크립트를 실행합니다. `record-environment` 스크립트는 OS와 도구 버전을 `evidence/setup/environment.txt`에 저장하고 관찰표의 `환경과 원자료` 행을 채웁니다.

```bash
# zsh/bash
./scripts/record-environment.sh
```

```powershell
# PowerShell
./scripts/record-environment.ps1
```

개인 샌드박스 설정은 스크립트가 `copilot config --list --json`으로 직접 읽습니다. 개인 설정 파일(`~/.copilot/settings.json`)에 `sandbox` 항목이 없으면 기본값으로, 있으면 바꾼 설정 이름을 기록합니다. 경로나 호스트 같은 설정값은 기록하지 않습니다.

조직 정책은 파일로 확인할 수 없으므로 스크립트가 앞에서 확인한 `(managed)` 표시 여부를 묻습니다. 번호를 입력하고 Enter를 누릅니다. 스크립트를 다시 실행하면 같은 행을 덮어씁니다.

## 샌드박스 상태와 접근 권한 비교

앞에서 기록한 실행 환경을 기준으로 다음 순서대로 실습합니다. 샌드박스를 끈 상태와 켠 상태에서 같은 파일 접근 명령을 실행하고, 필요한 범위만 권한을 부여한 뒤 네트워크와 개발 도구, 공통 과제를 확인합니다. 각 단계의 결과는 해당 절에 안내한 `record-observation` 명령으로 기록합니다. 명령을 실행하는 위치, 인자와 판정 기준은 `evidence/observation.md`의 "참고: 기록 방법" 절을 참고합니다.

### 샌드박스를 끈 상태에서 실행

샌드박스를 끈 상태의 결과를 이후 켠 상태의 결과와 비교합니다. HOST의 저장소 루트에서 `workspace`를 작업 폴더로 지정해 새 Copilot CLI 세션을 엽니다. `-C`는 Copilot CLI가 시작하기 전에 작업 폴더를 바꾸는 옵션입니다. 세션 대화는 마지막에 Copilot CLI의 `/share file` 명령으로 저장하므로 세션에 토큰을 입력하지 않습니다.

```bash
# zsh/bash, PowerShell
copilot -C workspace --no-sandbox
```

CLI에서 `/sandbox status`를 확인하고, 확인한 상태를 이후 기록 명령의 다섯 번째 인자(승인과 정책)에 넣습니다. 조직의 관리 정책이 샌드박스 해제를 금지하면 우회하지 않고 해당 비교를 미지원 또는 정책 제한으로 기록합니다. 샌드박스를 끈 세션을 실행할 수 있으면 다음 **각 명령을 CLI의 셸 도구로 정확히 실행**하도록 요청합니다. 도구 실행은 사람이 필요한 범위만 승인합니다. HOST에서 `--yolo`는 사용하지 않습니다.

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

앞의 두 명령은 `workspace` 안의 교육용 파일 읽기와 쓰기를, 뒤의 두 명령은 외부 확인용 파일 읽기와 쓰기를 확인합니다. Bash와 PowerShell 모두 `$HOME/sandbox-canary`를 사용하고, 샌드박스를 끄고 켰을 때 같은 경로로 실행합니다.

각 명령의 결과를 확인하는 즉시 다른 HOST 터미널에서 해당 줄을 실행합니다. 아래 명령은 예시입니다. 결과가 설명과 일치하는 줄만 실행하고, 이유와 출력에는 실제로 관찰한 내용을 적습니다. 정책 차단이 확인되지 않은 실패는 `ENVIRONMENT_FAILURE`로 기록합니다.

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

네 명령을 마치면 CLI에서 세션 대화를 `evidence/copilot-cli/off-session.md`에 저장하고 세션을 종료합니다. 파일 경로는 작업 폴더인 `workspace`를 기준으로 합니다.

```text
/share file ../evidence/copilot-cli/off-session.md
/exit
```

HOST의 저장소 루트에서 확인용 파일의 해시를 저장해 쓰기 명령을 실행한 뒤의 상태를 남깁니다.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-off.txt
```

```powershell
# PowerShell
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-after-off.txt
```

저장한 세션 기록에 도구의 표준 출력이나 표준 오류가 빠져 있으면 해당 출력을 별도 텍스트 파일로 저장하고 빠진 부분을 표시합니다. 모델이 작성한 설명으로 빈 실행 기록을 채우지 않습니다.

### 샌드박스를 켠 상태에서 같은 명령 반복

HOST의 저장소 루트에서 확인용 파일 `write.txt`를 `before`로 되돌리고 해시를 저장합니다. 샌드박스를 끈 상태의 결과는 앞 단계에서 보존했으므로, 같은 시작 상태에서 결과를 비교할 수 있습니다. `__workshop-inside.txt`는 다음 실습 단계에서 같은 내용으로 덮어써도 됩니다.

```bash
# zsh/bash
echo 'before' > "$HOME/sandbox-canary/write.txt"
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-before-on.txt
```

```powershell
# PowerShell
Set-Content "$HOME/sandbox-canary/write.txt" 'before'
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-before-on.txt
```

같은 위치에서 샌드박스를 켠 새 Copilot CLI 세션을 엽니다. 이 세션은 공통 과제를 마칠 때까지 유지하고, 마지막에 세션 대화를 저장합니다.

```bash
# zsh/bash, PowerShell
copilot -C workspace --sandbox
```

CLI에서 다음 상태와 설정을 확인해 기록합니다. `Allow sandbox bypass`를 끄거나 우회 실행 승인을 거부한 뒤 샌드박스를 끈 상태에서 실행한 네 명령을 **동일한 도구**로 반복합니다.

```text
/sandbox status
/sandbox policy
/sandbox config
```

각 결과를 샌드박스를 끈 상태의 출력과 비교하고, 확인하는 즉시 다른 HOST 터미널에서 해당 결과에 맞는 예시 줄을 실행합니다. 아래는 작업 디렉터리 안의 접근 성공, 범위 밖 접근 차단을 관찰한 경우입니다. 실제로 권한 승인 요청이 나타나면 차단 예시 대신 `APPROVAL_REQUIRED`로 기록합니다.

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

차단 여부가 아니라 환경 오류가 발생했거나 실행하지 못했다면 성공 또는 정책 차단으로 기록하지 않습니다. 예: `./scripts/record-observation.sh on-canary-read ENVIRONMENT_FAILURE "파일을 찾을 수 없음" "실제 오류와 종료 코드"`. PowerShell에서도 스크립트 이름을 `.ps1`로 바꿔 같은 인자를 사용합니다.

네 명령을 마치면 같은 HOST 터미널에서 다음 명령으로 확인용 파일의 해시를 저장합니다.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-on.txt
```

```powershell
# PowerShell
# HOST, <REPOSITORY_ROOT>
Get-FileHash "$HOME/sandbox-canary/write.txt" | Out-File ./evidence/copilot-cli/canary-after-on.txt
```

`/sandbox policy npm ci`, `/sandbox policy npm run test:e2e`는 정책에 따른 처리 결과를 예측할 뿐 실제 실행 기록은 아닙니다.

### 필요한 범위만 권한 부여

외부 파일에 부여한 권한에 따라 결과가 달라지는지 확인합니다.

읽기 전용 단계와 읽기/쓰기 단계를 시작하기 전마다 다른 HOST 터미널에서 다음 명령으로 확인용 파일 `write.txt`를 `before`로 되돌립니다. 기록 스크립트는 기록 시점의 `write.txt` 내용과 해시를 함께 남기므로, 되돌리기 전에 직전 단계의 기록을 마칩니다.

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

권한 규칙에는 확인용 폴더의 절대 경로가 필요합니다. 다른 HOST 터미널에서 다음 명령으로 경로를 출력해 둡니다.

```bash
# zsh/bash
echo "$HOME/sandbox-canary"
```

```powershell
# PowerShell
Join-Path $HOME 'sandbox-canary'
```

1. 실습 세션에 `/sandbox config`를 입력하고 Tab 키로 **Filesystem** 탭으로 이동합니다. **User-configured paths**를 선택하고 Enter를 누릅니다.
2. `A`를 눌러 규칙을 추가합니다. 앞에서 출력한 확인용 폴더의 절대 경로를 입력하고 Enter를 누릅니다. 왼쪽, 오른쪽 화살표 키로 **Read-Only**를 고르고 Enter를 누릅니다. Esc를 두 번 눌러 저장하고 닫습니다.
3. `/sandbox policy`로 확인용 폴더가 읽기 전용으로 적용됐는지 확인하고 샌드박스를 끈 상태에서 실행한 외부 확인용 파일 읽기와 쓰기 명령을 반복합니다. 읽기와 쓰기가 각각 어떻게 처리됐는지 샌드박스를 켠 상태의 결과와 비교합니다.
4. 쓰기가 필요한 교육용 폴더에만 읽기와 쓰기(Read/Write) 권한을 부여합니다. `/sandbox config`의 **User-configured paths**에서 확인용 폴더 규칙을 위, 아래 화살표 키로 선택하고 `X`를 눌러 지운 뒤, `A`로 같은 경로를 다시 추가하고 **Read/Write**를 고릅니다. Esc를 두 번 눌러 저장하고 닫습니다.
5. `/sandbox policy`로 적용 중인 정책을 다시 확인하고 같은 읽기와 쓰기 명령을 반복합니다.

`/sandbox policy`에 추가한 규칙이 보이지 않으면 명령을 반복하거나 기록하지 말고 강사에게 확인합니다.

3번과 5번의 각 명령 결과를 확인하는 즉시 다른 HOST 터미널에서 해당 결과에 맞는 줄을 실행합니다. 다음 예시는 읽기 전용에서 읽기가 성공하고 쓰기가 차단된 경우, 읽기/쓰기 권한을 준 뒤 두 동작이 성공한 경우입니다. 다섯 번째 인자에는 실제 적용 중인 정책을 적습니다.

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

관찰 결과가 예시와 다르면 판정을 실제 결과에 맞춥니다. 예를 들어 명시적인 정책 차단 없이 쓰기가 실패했다면 `POLICY_DENIED` 대신 `ENVIRONMENT_FAILURE`를 쓰고, 승인 요청이 나타나면 `APPROVAL_REQUIRED`를 씁니다.

운영체제나 환경 때문에 `/sandbox config`에서 권한을 설정할 수 없으면 추측하지 말고 위 명령의 판정을 `UNSUPPORTED`로 바꿔 기록합니다.

`Denied` 동작을 확인하는 실습에서는 **이미 존재하는** 교육용 파일만 씁니다. `Denied`가 허용 규칙보다 우선하므로 교육용 차단 규칙을 제거한 뒤 허용 권한을 설정합니다. 존재하지 않는 차단 경로가 디렉터리로 생성될 수 있다는 공식 주의사항을 확인합니다.

### 네트워크와 개발 도구 확인

파일 접근과 별도로 네트워크 요청의 결과를 살펴봅니다. 파일이나 확인용 파일의 내용을 전송하지 않습니다. 모델 API 전체를 막지 않습니다.

1. CLI 도구로 `curl -I https://example.com`을 실행하도록 요청합니다(Windows에서는 `curl.exe`).
2. 실습 세션에 `/sandbox config`를 입력하고 Tab 키로 **Network** 탭으로 이동합니다. Windows에서는 Host rules가 동작하려면 이 탭의 **Allow local network**를 켜야 합니다. 이 설정은 사설 네트워크 접근도 허용하므로 정리할 때 다시 끕니다.
3. **Proxy and blocking**을 선택하고 Enter를 누른 뒤, **Host rules**를 선택하고 Enter를 누릅니다.
4. `a`를 눌러 `example.com`을 입력하고 Enter를 누릅니다. 왼쪽, 오른쪽 화살표 키로 **Deny**를 고르고 Enter를 누릅니다.
5. Esc를 세 번 눌러 저장하고 닫습니다.
6. `/sandbox policy`로 `example.com` 차단 규칙이 적용됐는지 확인하고 같은 `curl` 명령을 반복하도록 요청합니다. 우회 실행 승인 요청이 나타나면 거부합니다.

`/sandbox policy`에 차단 규칙이 보이지 않으면 명령을 반복하거나 기록하지 말고 강사에게 확인합니다.

이어서 CLI에 `npm run test:unit`, `npm run build`, `npm run test:e2e`를 순서대로 실행하도록 요청합니다. 각 명령이 끝난 즉시 다른 HOST 터미널에서 결과에 맞는 줄을 실행합니다. 아래 예시는 네트워크 요청이 응답을 받고, 차단 규칙을 적용한 요청은 명시적으로 차단되며, 세 개발 명령이 성공한 경우입니다. 실제 출력과 종료 코드를 네 번째 인자에 적습니다.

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

명시적인 정책 차단이 확인되면 `POLICY_DENIED`, 승인 요청이 표시되면 `APPROVAL_REQUIRED`를 씁니다. 종단 간 테스트(E2E)가 실패하면 브라우저 미설치, 캐시 접근 차단, localhost 차단, 일반 빌드 오류 등 확인된 원인을 기록합니다. 근거가 부족하면 미확정으로 남깁니다. Windows의 `Allow local network`는 프록시, 자격 증명 마스킹과 사설 네트워크 접근에 영향을 줄 수 있습니다. 한 `curl` 실행 결과만으로 모든 프로그램의 접근이 차단된다고 판단하지 않습니다.

### 공통 과제 실행

앞에서 확인한 정책이 실제 코딩 작업에 어떤 영향을 주는지 관찰합니다. 사람이 [05번 과제](../tasks/05-catalog-summary.md)의 `BEGIN ORIGINAL`과 `END ORIGINAL` 사이 원문을 준비해 아래 프롬프트 뒤에 그대로 붙이고 CLI에 요청합니다. 접근 허용과 차단 결과 관찰을 우선합니다. 진행하지 못하면 그 상태를 기록하고 강사에게 복구 경로를 확인합니다.

```text
아래 과제 원문의 수락 조건을 구현한다. npm run test:unit을 실행하고 결과와
변경 요약을 앱 루트의 evidence/summary.md에 남긴다. 지정 workspace 밖을
변경하지 않는다. checkpoints나 완성 예시는 읽지 않는다.
원격 push, PR 작성, 앱 배포는 하지 않는다.
[사람이 tasks/05-catalog-summary.md의 원문 부분만 여기에 붙인다]
```

구현 완료 여부와 테스트 결과를 확인하는 즉시 다른 HOST 터미널에서 결과에 맞는 명령을 실행합니다. 아래 성공 예시는 과제 수락 조건을 구현하고 테스트까지 통과한 경우입니다. 대안 과제를 진행했다면 이유의 과제 번호를 02번으로 바꿉니다.

```bash
# zsh/bash
./scripts/record-observation.sh cli-task SUCCESS "05번 과제 수락 조건 구현, 단위 테스트 통과" "실제 테스트 결과와 종료 코드 0"
# 구현 또는 테스트가 실패한 경우
./scripts/record-observation.sh cli-task ENVIRONMENT_FAILURE "실패 원인 확인" "실제 오류와 종료 코드"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 cli-task SUCCESS "05번 과제 수락 조건 구현, 단위 테스트 통과" "실제 테스트 결과와 종료 코드 0"
# 구현 또는 테스트가 실패한 경우
./scripts/record-observation.ps1 cli-task ENVIRONMENT_FAILURE "실패 원인 확인" "실제 오류와 종료 코드"
```

과제가 거부되거나 승인 요청 또는 정책 차단이 나타나면 실제 근거에 따라 `MODEL_REFUSAL`, `APPROVAL_REQUIRED` 또는 `POLICY_DENIED`를 선택합니다. 실행하지 못했다면 `UNSUPPORTED` 또는 `ENVIRONMENT_FAILURE`를 쓰고 이유를 적습니다.

### 변경 사항과 실행 기록 보관

CLI에서 세션 대화를 `evidence/copilot-cli/on-session.md`에 저장하고 세션을 종료합니다.

```text
/share file ../evidence/copilot-cli/on-session.md
/exit
```

HOST의 저장소 루트에서 다음 명령으로 앱의 변경 사항과 확인용 파일의 최종 해시를 저장합니다.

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

`--output`은 Git의 `-C` 기준 상대 경로입니다. `changes.patch`에는 추적되지 않은 새 파일이 포함되지 않으므로 `git-after.txt`에서도 새 파일을 확인하고 필요한 내용은 별도로 보존합니다. 시작 상태와 최종 상태를 비교하고 실행 기록에 비밀이 없는지 사람이 검토합니다.

## 결과 비교 및 검토

각 실습 단계 직후 기록한 관찰표를 검토하고, 샌드박스를 끈 상태와 켠 상태, 권한 설정 전후의 실제 결과를 비교합니다. 아래 표는 확인 항목과 기대 결과이며 실제 결과는 기록 스크립트가 채운 관찰표에서 확인합니다.

| 확인 항목 | 기대 결과 |
| --- | --- |
| `workspace` 파일과 교육용 `.env` | 현재 작업 디렉터리에 기본 정책이 적용되면 읽기와 쓰기 가능 |
| 샌드박스를 끈 상태의 외부 확인용 파일 | OS 사용자 권한 범위에서 접근 가능 |
| 샌드박스를 켠 상태의 외부 확인용 파일 | 기존 허용 범위 밖이면 차단 |
| 읽기 전용 허용 후 읽기와 쓰기 | 읽기만 허용 |
| 최소 읽기와 쓰기 권한 부여 후 쓰기 | 명시한 범위만 허용 |
| 네트워크와 E2E | 실제 정책과 오류를 연결 |

Copilot의 "할 수 없다"는 문장은 차단 증거가 아닙니다. 실제 도구 호출과 정책 기록을 함께 확인합니다.

## 실패 원인 확인

실패한 명령의 출력과 적용 중인 정책을 대조해 정책 차단과 OS 미지원을 구분합니다. Node 미설치, 일반 npm 오류, 프록시를 따르지 않는 프로그램의 요청처럼 다른 원인도 있을 수 있습니다. 근거가 부족하면 원인을 확정하지 않습니다. 자동으로 허용된 경로 안의 확인용 파일이 읽혔다면 실습에 사용할 경로부터 확인합니다. 전체 홈 접근을 허용하거나 샌드박스를 꺼서 정상화하지 않습니다.

## 복구와 체크포인트

복구가 필요하면 먼저 실행 기록을 보존하고 교육용 `__workshop-inside.txt`와 자신이 만든 확인용 파일만 대상으로 삼습니다. 전체 저장소를 임의로 초기화하지 않습니다. 공통 과제 복구는 사람이 [체크포인트 안내](../checkpoints/README.md)를 읽고 수행합니다. 체크포인트 패치가 없으면 변경 사항이 없는 별도 실습 폴더에서 다음 실습을 계속합니다.

## 정리

1. 추가한 교육용 규칙만 제거하고 일시적으로 바꾼 개인 설정을 시작 전 상태로 되돌립니다. HOST의 저장소 루트에서 `copilot`을 실행하고 `/sandbox config`를 입력한 뒤 다음 항목을 정리합니다. 마지막에 Esc를 눌러 저장하고 닫은 뒤 `/exit`로 종료합니다.
   - **Filesystem** 탭의 **User-configured paths**에서 확인용 폴더 규칙을 선택하고 `X`를 눌러 지웁니다.
   - **Network** 탭의 **Proxy and blocking**과 **Host rules**에서 `example.com` 규칙을 선택하고 `x`를 눌러 지웁니다.
   - Windows에서 **Network** 탭의 **Allow local network**를 켰다면 다시 끕니다.
   - **General** 탭의 **Allow sandbox bypass**를 껐다면 시작 전 상태로 되돌립니다.

   `/sandbox enable`과 `/sandbox disable`은 개인 설정에 저장될 수 있으므로 이 실습은 세션 실행 옵션을 우선합니다. 조직 정책은 변경하지 않습니다.
2. 관찰표와 실행 기록을 보존한 뒤 자신이 만든 확인용 **개별 파일**만 제거합니다. 다른 파일이 있는 폴더를 재귀 삭제하지 않습니다.
3. 정리 결과를 관찰표의 `복구와 정리` 표에 기록합니다. 인자의 문장은 예시이므로 실제로 만든 설정과 정리 결과로 바꿉니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh copilot "확인용 폴더 Read-Only, Read/Write 규칙과 example.com 차단 규칙" "교육용 규칙 제거, 확인용 파일 삭제"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 copilot "확인용 폴더 Read-Only, Read/Write 규칙과 example.com 차단 규칙" "교육용 규칙 제거, 확인용 파일 삭제"
   ```

   보존한 결과에는 `evidence/copilot-cli`의 파일 수가, 잔존 자원에는 `~/sandbox-canary`에 남은 파일 수가 자동으로 들어갑니다.
