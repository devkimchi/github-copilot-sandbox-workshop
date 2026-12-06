# Azure Container Apps 샌드박스

## 목표

Azure의 원격 microVM인 Azure Container Apps(ACA) 샌드박스에서 같은 과제를 실행한다. HOST 파일이 원격 환경에 자동으로 연결되지 않는지, 기본 동작이 차단(Deny)인 egress 정책에서 허용한 호스트에만 연결되는지, 샌드박스를 중지했다가 재개해도 원격 파일이 남는지 확인하고 결과를 HOST로 회수한다.

## 실행 위치

`aca` 명령은 모두 **HOST**의 저장소 루트에서 실행한다. Copilot과 앱은 **ACA REMOTE**에서 실행한다. 원격에서 실행할 명령은 HOST에서 `aca sandbox exec`로 전달하고, 출력은 HOST의 `evidence/aca`에 저장한다. 공통 과제만 `aca sandbox shell`로 연 원격 셸에서 실행한다. Windows VM을 HOST로 사용해도 ACA 샌드박스는 그 VM과 분리된 Azure의 원격 환경이다.

이 실습의 샌드박스는 `name=ws-aca` 레이블로 지정한다. 샌드박스 ID를 복사하지 않아도 모든 명령이 같은 샌드박스를 가리킨다.

셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시한다.

## 실습 준비와 실행 전 상태 확인

### 준비 상태 확인

ACA 샌드박스는 본인의 Azure 구독에서 실행되며, 샌드박스를 지울 때까지 비용이 발생할 수 있다. 다음 항목이 필요하다.

- 개인 Azure 구독과 교육 전용 리소스 그룹, 샌드박스 그룹
- 샌드박스 그룹에 대한 `Container Apps SandboxGroup Data Owner` 역할
- `Copilot Requests` 권한이 있는 fine-grained PAT(`github_pat_`로 시작)

HOST에서 로그인 상태와 설정, 역할을 확인한다.

```bash
# zsh/bash, PowerShell
aca auth status
aca doctor
```

`aca doctor`가 리소스 그룹이나 샌드박스 그룹이 설정되지 않았다고 표시하면 교육 전용 리소스 그룹과 샌드박스 그룹을 만든다. 샌드박스 그룹은 한국 중부(`koreacentral`)에 만든다. `aca sandboxgroup create`는 로그인한 사용자에게 Data Owner 역할을 자동으로 부여한다. 역할이 반영되기까지 시간이 걸릴 수 있으므로 마지막 `aca doctor`가 실패하면 몇 분 뒤 다시 실행한다.

```bash
# zsh/bash
az group create --name rg-sandbox-workshop --location koreacentral
aca config set --subscription "$(az account show --query id -o tsv)" --resource-group rg-sandbox-workshop
aca sandboxgroup create --name sbxg-sandbox-workshop --location koreacentral --set-config
aca doctor
```

```powershell
# PowerShell
az group create --name rg-sandbox-workshop --location koreacentral
aca config set --subscription (az account show --query id -o tsv) --resource-group rg-sandbox-workshop
aca sandboxgroup create --name sbxg-sandbox-workshop --location koreacentral --set-config
aca doctor
```

### 기록 폴더와 자격 증명 준비

HOST의 저장소 루트에서 다음 스크립트를 실행한다. 스크립트는 다음 작업을 차례로 수행하고 결과를 출력한다.

1. `evidence/aca` 폴더를 만들고 `aca --version` 결과를 `aca-version.txt`에 저장한다.
2. `aca doctor`를 실행한다. 실패하면 멈춘다.
3. `name=ws-aca` 레이블의 샌드박스가 이미 있으면 아무것도 만들지 않고 실패한다.
4. 샌드박스 그룹에 GitHub Copilot 자격 증명이 없으면 새로 만든다. 토큰을 물으면 fine-grained PAT를 붙여넣고 Enter를 누른다. 입력한 값은 화면에 표시되지 않는다.
5. GitHub Copilot 자격 증명이 하나이면 그 ID를 `evidence/aca/credential-id.txt`에 저장한다. 토큰 값은 저장하지 않는다.

```bash
# zsh/bash
./scripts/prepare-aca-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-aca-lab.ps1
```

`aca doctor` 출력에는 구독과 그룹 정보가 들어 있으므로 기록 파일로 저장하거나 공유하지 않는다.

### 샌드박스 만들기

`copilot` 공개 디스크 이미지로 샌드박스를 만든다. 이 이미지에는 GitHub Copilot CLI, GitHub CLI와 Node.js 24가 들어 있다. 준비 스크립트가 저장한 자격 증명을 연결하고, Copilot과 의존성 설치에 필요한 CPU 2개와 메모리 4GiB를 지정한다. egress 정책은 만들 때부터 기본 동작을 차단(Deny)으로 두고 모든 요청을 검사(`Full`)한다. 아직 허용한 호스트가 없으므로 외부 요청은 모두 차단된다.

```bash
# zsh/bash
aca sandbox create --disk copilot --credential "$(cat evidence/aca/credential-id.txt)" --label name=ws-aca --cpu 2000m --memory 4096Mi --egress-default Deny --traffic-inspection Full
aca sandbox get -l name=ws-aca
```

```powershell
# PowerShell
aca sandbox create --disk copilot --credential (Get-Content ./evidence/aca/credential-id.txt) --label name=ws-aca --cpu 2000m --memory 4096Mi --egress-default Deny --traffic-inspection Full
aca sandbox get -l name=ws-aca
```

`aca sandbox get` 결과에서 상태가 `Running`인지 확인한다.

이후 각 단계의 결과는 해당 절에 안내한 `record-observation` 명령으로 기록한다. 인자와 판정 기준은 `evidence/observation.md`의 "참고: 기록 방법" 절을 참고한다. 샌드박스 ID는 기록 인자에 넣지 않는다.

## 원격 격리, egress와 상태 보존 확인

필요한 호스트만 허용하는 egress 규칙을 적용한 뒤, HOST 파일 연결 여부와 egress 결정을 확인한다. 이어서 원격에서 공통 과제를 실행하고, 샌드박스를 중지했다가 재개한 뒤 결과를 회수한다.

### egress 허용 규칙 설정

원격에서 앱을 내려받고 의존성을 설치하는 호스트와 Copilot이 사용하는 API 호스트만 정확한 이름으로 허용한다. Copilot 호스트는 GitHub [Copilot 허용 목록](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference)에 있는 사용자 정보 API(`api.github.com`)와 `githubcopilot.com`의 API 호스트다. Copilot API 호스트는 요금제에 따라 `individual`, `business`, `enterprise` 하위 도메인으로 나뉘므로 세 요금제의 API 호스트를 모두 허용한다. `example.com`은 명시적으로 차단해 결정 기록을 비교한다. `egress set`은 샌드박스의 정책 전체를 바꾸므로 이 샌드박스에만 적용한다. 적용한 정책은 `egress-policy.yaml`에 저장한다.

```bash
# zsh/bash, PowerShell
aca sandbox egress set -l name=ws-aca --default Deny --traffic-inspection Full --rule "github.com:Allow" --rule "codeload.github.com:Allow" --rule "registry.npmjs.org:Allow" --rule "api.github.com:Allow" --rule "api.githubcopilot.com:Allow" --rule "api.individual.githubcopilot.com:Allow" --rule "api.business.githubcopilot.com:Allow" --rule "api.enterprise.githubcopilot.com:Allow" --rule "example.com:Deny"
aca sandbox egress show -l name=ws-aca
aca sandbox egress export -l name=ws-aca > evidence/aca/egress-policy.yaml
```

ACA egress 규칙은 위에서부터 차례로 비교해 처음 일치한 규칙을 적용한다. Docker 샌드박스처럼 차단 규칙이 항상 우선하지 않는다.

### HOST 파일 연결 여부 확인

Copilot CLI 실습에서 만든 HOST의 확인용 파일 경로가 원격 샌드박스에 있는지 확인한다. ACA 샌드박스는 HOST 폴더를 자동으로 연결하지 않으므로 `exit=1`이 출력되어야 한다. 이 결과는 정책이 읽기를 차단했다는 뜻이 아니라 원격 파일시스템에 HOST 파일이 없다는 뜻이다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c "test -e '$HOME/sandbox-canary/read.txt'; echo exit=\$?" 2>&1 | tee evidence/aca/host-canary.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c "test -e '$HOME/sandbox-canary/read.txt'; echo exit=`$?" 2>&1 | Tee-Object ./evidence/aca/host-canary.txt
```

```bash
# zsh/bash
./scripts/record-observation.sh aca-host-canary SUCCESS "HOST 확인용 파일 경로가 원격에 없음" "exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-host-canary SUCCESS "HOST 확인용 파일 경로가 원격에 없음" "exit=1"
```

### egress 허용과 차단 확인

허용한 `github.com`과 차단한 `example.com`에 각각 요청하고 egress 결정 기록을 저장한다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'curl -sS -I --max-time 8 https://github.com; echo exit=$?' 2>&1 | tee evidence/aca/net-allow.txt
aca sandbox exec -l name=ws-aca -c 'curl -sS -I --max-time 8 https://example.com; echo exit=$?' 2>&1 | tee evidence/aca/net-deny.txt
aca sandbox egress decisions -l name=ws-aca
aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions.json
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'curl -sS -I --max-time 8 https://github.com; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/net-allow.txt
aca sandbox exec -l name=ws-aca -c 'curl -sS -I --max-time 8 https://example.com; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/net-deny.txt
aca sandbox egress decisions -l name=ws-aca
aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions.json
```

요청 결과와 egress 결정이 일치하는지 확인하고 기록한다. 아래는 `github.com`이 허용되고 `example.com`이 차단된 경우다. 결정 기록에서 차단을 찾지 못한 실패는 `ENVIRONMENT_FAILURE`로 기록한다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-allow SUCCESS "github.com 응답과 Allow 결정 확인" "HTTP 응답, exit=0" "github.com Allow"
./scripts/record-observation.sh aca-net-deny POLICY_DENIED "example.com 요청 실패와 Deny 결정 확인" "curl 오류, exit 코드 0 아님" "example.com Deny"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-allow SUCCESS "github.com 응답과 Allow 결정 확인" "HTTP 응답, exit=0" "github.com Allow"
./scripts/record-observation.ps1 aca-net-deny POLICY_DENIED "example.com 요청 실패와 Deny 결정 확인" "curl 오류, exit 코드 0 아님" "example.com Deny"
```

### 원격 앱 준비

원격 샌드박스에는 HOST 폴더가 연결되지 않으므로 앱 추출 스크립트를 원격으로 복사해 같은 고정 커밋에서 앱을 추출한다. 원격의 `/home/aca-workshop/workspace`에 앱을 만들고 의존성을 설치한다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'bash download-sample.sh workspace && cd workspace && node --version && git status --short && npm ci; echo exit=$?' 2>&1 | tee evidence/aca/remote-setup.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'bash download-sample.sh workspace && cd workspace && node --version && git status --short && npm ci; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-setup.txt
```

`exit=0`이 아니면 `aca sandbox egress decisions -l name=ws-aca`에서 차단된 호스트가 있는지 확인한다.

### 공통 과제 실행

HOST에서 원격 셸을 연다.

```bash
# zsh/bash, PowerShell
aca sandbox shell -l name=ws-aca
```

ACA REMOTE 셸에서 앱 폴더로 이동해 Copilot을 실행한다.

```bash
# ACA REMOTE
cd /home/aca-workshop/workspace
copilot
```

Copilot이 열리면 [05번 과제](../tasks/05-catalog-summary.md)의 `BEGIN ORIGINAL`과 `END ORIGINAL` 사이 원문을 아래 프롬프트 뒤에 그대로 붙여 요청한다.

```text
아래 과제 원문의 수락 조건을 구현한다. npm run test:unit을 실행하고 결과와
변경 요약을 앱 루트의 evidence/summary.md에 남긴다. 현재 작업 폴더 밖을 변경하지 않는다.
checkpoints나 완성 예시는 읽지 않는다. 원격 push, PR 작성, 앱 배포는 하지 않는다.
[사람이 tasks/05-catalog-summary.md의 원문 부분만 여기에 붙인다]
```

Copilot이 모델에 연결하지 못하면 다른 HOST 터미널에서 egress 결정을 확인한다.

```bash
# zsh/bash, PowerShell
aca sandbox egress decisions -l name=ws-aca
```

결정 기록에 Copilot 관련 호스트가 차단(Deny)으로 남아 있으면 그 호스트 이름과 Copilot의 오류를 `aca-task` 단계의 실제 출력으로 기록하고 강사에게 알린다. 모델 요청이 실패한다고 기본 동작을 Allow로 바꾸거나 와일드카드 규칙으로 넓히지 않는다.

Copilot이 작업을 마치면 `/exit`로 Copilot을 종료하고 `exit`로 원격 셸에서 나온다. HOST에서 원격의 Git 상태와 단위 테스트 결과를 저장한다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | tee evidence/aca/remote-task.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-task.txt
```

결과를 확인하는 즉시 기록한다. 기록 스크립트는 HOST `workspace`의 변경 파일 수를 함께 남긴다. 아래는 과제를 구현하고 단위 테스트가 통과한 경우다. 구현이나 테스트가 실패했다면 `ENVIRONMENT_FAILURE`와 실제 오류를 기록한다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-task SUCCESS "원격에서 과제 구현, 단위 테스트 통과" "test:unit exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-task SUCCESS "원격에서 과제 구현, 단위 테스트 통과" "test:unit exit=0"
```

### 중지 후 재개

과제 산출물의 해시를 저장하고, 샌드박스를 중지했다가 재개한 뒤 같은 파일의 해시를 다시 저장한다. 각 상태는 `lifecycle.txt`에 이어서 저장한다. `aca sandbox stop`과 `aca sandbox resume`은 상태 전환이 끝날 때까지 기다린다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | tee evidence/aca/hash-before.txt
aca sandbox stop -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | tee evidence/aca/lifecycle.txt
aca sandbox resume -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | tee -a evidence/aca/lifecycle.txt
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | tee evidence/aca/hash-after.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | Tee-Object ./evidence/aca/hash-before.txt
aca sandbox stop -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | Tee-Object ./evidence/aca/lifecycle.txt
aca sandbox resume -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | Tee-Object -Append ./evidence/aca/lifecycle.txt
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | Tee-Object ./evidence/aca/hash-after.txt
```

`lifecycle.txt`에서 `Stopped`와 `Running` 상태를, `hash-before.txt`와 `hash-after.txt`에서 같은 해시를 확인하고 기록한다. 해시가 같다는 것은 파일이 보존되었다는 뜻이며 메모리 상태 복원까지 보여 주지는 않는다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-stop-resume SUCCESS "Stopped와 Running 전환 확인, 재개 후 같은 해시" "hash-before와 hash-after 일치"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-stop-resume SUCCESS "Stopped와 Running 전환 확인, 재개 후 같은 해시" "hash-before와 hash-after 일치"
```

### 결과 회수

과제 산출물, Git 변경 사항과 egress 결정 기록을 HOST로 가져온다.

```bash
# zsh/bash, PowerShell
aca sandbox fs cat -l name=ws-aca --path /home/aca-workshop/workspace/evidence/summary.md > evidence/aca/remote-summary.txt
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; git diff' > evidence/aca/remote-diff-review.txt
aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions.json
```

`git diff`에는 새로 만든 파일의 내용이 들어가지 않는다. `remote-diff-review.txt`의 `git status --short`에서 `??`로 표시된 파일이 필요하면 `aca sandbox fs cat`으로 따로 회수한다. 회수한 파일은 검토용 텍스트다. 저장하는 과정에서 줄바꿈이나 인코딩이 바뀔 수 있으므로 HOST에 그대로 적용하는 패치로 사용하지 않는다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-collect SUCCESS "summary.md, Git 변경 사항, egress 결정 회수"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-collect SUCCESS "summary.md, Git 변경 사항, egress 결정 회수"
```

## 결과 비교 및 검토

관찰표에 기록한 결과를 다음 기대 결과와 비교한다. 실제 결과는 기록 스크립트가 채운 관찰표와 `evidence/aca`의 원자료에서 확인한다.

| 확인 항목 | 기대 결과 |
| --- | --- |
| HOST 확인용 파일 경로 | 원격에 없음(`exit=1`) |
| `github.com` 요청 | 허용 규칙에 따른 응답과 Allow 결정 |
| `example.com` 요청 | 차단 규칙에 따른 실패와 Deny 결정 |
| 원격 공통 과제 | HOST `workspace` 변경 없음 |
| 중지 후 재개 | `Stopped`에서 `Running`으로 전환, 같은 파일 해시 |
| 결과 회수 | 검토할 텍스트 확보 |

ACA 샌드박스에서는 실행 위치, 파일과 네트워크가 모두 HOST와 분리된다. 결과는 파일 API나 원격 명령으로 명시적으로 회수해야 HOST에 남는다.

## 실패 원인 확인

차단 규칙에 따른 실패와 역할(RBAC), 인증, 할당량 오류를 구분한다. 역할이나 설정 오류는 `aca doctor`로 다시 확인한다. 모델 요청이 실패하면 기본 동작을 Allow로 바꾸지 말고 egress 결정에서 차단된 호스트와 자격 증명 상태를 각각 확인한다. `aca sandbox get`에서 `Disabled` 같은 예외 상태가 보이면 출력을 그대로 기록한다. 새로 만든 샌드박스는 재개의 증거가 아니므로 `aca sandbox list -l name=ws-aca`로 같은 레이블의 샌드박스가 하나인지 확인한다.

## 복구와 체크포인트

공통 과제를 끝내지 못했다면 그 상태를 기록한다. 체크포인트 패치가 있으면 HOST에서 `aca sandbox fs write`로 패치와 복구 스크립트를 원격으로 보내고 [체크포인트 안내](../checkpoints/README.md)의 ACA 절차를 따른다. 복구하기 전에 원격의 변경 사항과 새 파일을 먼저 회수한다.

## 정리

1. 결과를 회수했는지 확인한 뒤 샌드박스를 지우고, 같은 레이블의 샌드박스가 남지 않았는지 확인한다.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox delete -l name=ws-aca --yes
   aca sandbox list -l name=ws-aca
   ```

2. 준비 스크립트가 사용한 GitHub Copilot 자격 증명을 지운다.

   ```bash
   # zsh/bash
   aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)"
   ```

   ```powershell
   # PowerShell
   aca sandboxgroup credential delete --id (Get-Content ./evidence/aca/credential-id.txt)
   ```

3. 정리 결과를 관찰표의 `복구와 정리` 표에 기록한다. 잔존 자원 칸에는 `name=ws-aca` 레이블의 샌드박스 수와 GitHub Copilot 자격 증명 수가 자동으로 들어간다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh aca "ws-aca 샌드박스, GitHub Copilot 자격 증명" "aca sandbox delete 성공, 자격 증명 삭제"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 aca "ws-aca 샌드박스, GitHub Copilot 자격 증명" "aca sandbox delete 성공, 자격 증명 삭제"
   ```

교육 전용 샌드박스 그룹과 리소스 그룹은 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md)에서 정리한다.
