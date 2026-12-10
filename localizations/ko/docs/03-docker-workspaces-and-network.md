# Docker 샌드박스

## 목표

Docker Sandboxes의 Direct와 Clone 워크스페이스에서 샌드박스 안의 변경이 HOST 파일에 반영되는 방식과 결과를 회수하는 방법을 비교합니다. 샌드박스 하나에 네트워크 차단 규칙과 허용 규칙을 차례로 적용하고 요청 결과를 정책 로그와 함께 확인합니다.

## 실행 위치

모든 명령은 **HOST**의 저장소 루트에서 실행합니다. 샌드박스 안에서 실행할 명령은 HOST에서 `sbx exec`로 **DOCKER VM**에 전달하고, 출력은 HOST의 `evidence/docker`에 저장합니다. 공통 과제만 `sbx run`으로 연 DOCKER VM의 Copilot 세션에서 실행합니다.

Docker 샌드박스의 Copilot은 `--yolo` 옵션으로 시작하므로 명령마다 실행 승인을 묻지 않습니다. 승인을 생략해도 VM 격리와 네트워크 규칙은 그대로 적용됩니다. `--yolo` 때문에 Copilot은 `copilot` 비밀 값의 GitHub 계정에 있는 Copilot 메모리도 승인 화면 없이 다룰 수 있습니다. 예를 들어 기존 메모리 항목에 투표할 수 있습니다.

셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시합니다.

## 실습 준비와 실행 전 상태 확인

### 준비 상태 확인

Docker Sandboxes CLI의 버전과 로그인 상태, 전역 네트워크 정책을 확인합니다. `sbx ls`가 실패하면(예: `not signed in to Docker`) `sbx login`으로 로그인한 뒤 `sbx ls`를 다시 실행합니다. Linux(WSL 포함)에서 키체인을 사용할 수 없으면 `sbx login`은 `warning: no keychain detected` 경고를 출력하고 자격 증명을 파일 권한으로 보호해 디스크에 저장합니다.

> [!NOTE]
> Linux(WSL 포함)에서는 root가 아닌 일반 사용자로 워크숍을 진행하고, 저장소를 `/root` 아래에 두지 않습니다. Docker Sandboxes는 VM 안에서도 워크스페이스의 HOST 경로를 그대로 사용하고, 그 안의 명령은 `/root`에 접근할 수 없는 `agent` 사용자로 실행합니다. 저장소가 `/root` 아래에 있으면 Direct 샌드박스의 `git status`는 `Permission denied`로 실패하고, `sbx run --clone`은 `cannot create sandbox: failed to run sandbox container`로 실패합니다.

```bash
# zsh/bash, PowerShell
sbx version
sbx ls
sbx policy ls
```

`sbx policy ls`가 실패하거나 `Choose the network policy for sandboxes` 선택 화면이 나타나면 전역 네트워크 정책을 아직 초기화하지 않은 것입니다. 이 상태에서는 `sbx run`도 `global network policy has not been initialized` 오류로 실패합니다. 다음 명령으로 기본으로 차단하고 AI 서비스와 패키지 저장소 등 일반적인 개발 트래픽을 허용하는 `balanced` 정책으로 초기화한 뒤 `sbx policy ls`를 다시 실행합니다. 초기화는 한 번만 하므로 `sbx policy ls`가 성공하면 실행하지 않습니다. 선택 화면이 나타나면 항목을 고르지 않습니다. Ctrl+D를 눌러 선택 화면을 취소하고(Ctrl+C만으로는 닫히지 않습니다) 다음 명령을 실행합니다.

```bash
# zsh/bash, PowerShell
sbx policy init balanced
```

샌드박스 안의 Copilot은 Docker Sandboxes에 저장한 `copilot` 비밀 값으로 인증하고, 샌드박스 안의 git과 gh는 `github` 비밀 값을 사용합니다. 먼저 저장된 비밀 값을 확인합니다.

```bash
# zsh/bash, PowerShell
sbx secret ls
```

결과에 두 이름이 없으면 없는 것만 저장합니다. 먼저 다음 명령만 따로 실행합니다. `PAT:`가 표시되면 사전 준비에서 만든 fine-grained PAT를 붙여 넣고 Enter를 누릅니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여 넣습니다. 이 프롬프트에서 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력됩니다. 입력한 값은 화면에 표시되지 않으며, PowerShell에서는 글자마다 별표(`*`)가 표시됩니다.

```bash
# zsh/bash
printf 'PAT: '; read -rs pat; echo; echo "${#pat} characters"
```

```powershell
# PowerShell
$pat = Read-Host "PAT" -AsSecureString; "$($pat.Length) characters"
```

명령은 읽은 글자 수를 출력합니다. fine-grained PAT는 93자입니다. 다른 숫자가 나오면 명령을 다시 실행하고 PAT를 한 번만 붙여 넣습니다.

그다음 아래 명령을 실행합니다. 이 명령은 PAT의 앞뒤 공백을 뺀 값을 표준 입력으로 `sbx secret set`에 전달하고 변수를 지웁니다. 이미 저장된 비밀 값의 줄은 건너뜁니다.

```bash
# zsh/bash
printf '%s' "$pat" | sbx secret set copilot
printf '%s' "$pat" | sbx secret set github
unset pat
```

```powershell
# PowerShell
$token = [Net.NetworkCredential]::new("", $pat).Password.Trim()
$token | sbx secret set copilot
$token | sbx secret set github
Remove-Variable token, pat
```

Linux(WSL 포함)에서 키체인을 사용할 수 없으면 `sbx secret set`도 `no keychain detected` 경고를 출력하고 PAT를 디스크에 저장합니다. 비밀 값은 마지막 실습의 [정리](06-review-and-cleanup.md#정리)에서 지웁니다.

### 실습 앱과 기록 폴더 준비

Direct와 Clone 워크스페이스는 각각 새로 추출한 앱 폴더를 사용합니다. Copilot CLI 실습의 `workspace`에는 HOST용 `node_modules`가 설치되어 있어 Linux VM과 맞지 않을 수 있으므로 다시 사용하지 않습니다.

HOST의 저장소 루트에서 다음 스크립트를 실행합니다. 스크립트는 다음 작업을 차례로 수행하고 결과를 출력합니다.

1. `ws-direct`, `ws-clone` 샌드박스가 이미 있으면 아무것도 만들지 않고 실패합니다.
2. `workspace-direct`와 `workspace-docker` 앱 폴더를 만듭니다. 이미 있으면 `baseline` 태그를 확인하고 그대로 사용합니다.
3. `evidence/docker` 폴더를 만듭니다. 이미 있으면 그대로 둡니다.
4. 두 앱의 Git 상태, `workspace-direct/package.json`의 해시와 `workspace-docker`의 원격 저장소 목록을 저장하고 출력합니다.

```bash
# zsh/bash
./scripts/prepare-docker-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-docker-lab.ps1
```

> [!NOTE]
>
> - `direct-before.txt`, `clone-before.txt`: 내용이 있으면 앱 폴더에 시작 전 변경 사항이 있다는 뜻입니다.
> - `direct-hash-before.txt`: Direct 워크스페이스에서 수정할 `package.json`의 시작 시점 해시입니다.
> - `remotes-before.txt`: Clone 샌드박스를 만들기 전 `workspace-docker`의 원격 저장소 목록입니다.
> - 파일이 비어 있으면 파일명 줄만 출력됩니다.

이후 각 단계의 결과는 해당 절에 안내한 `record-observation` 명령으로 기록합니다. 인자와 판정 기준은 `evidence/observation.md`의 "참고: 기록 방법" 절을 참고합니다.

## 워크스페이스 방식과 네트워크 규칙 비교

Direct 워크스페이스에서 파일을 수정한 뒤, Clone 워크스페이스에서 source 쓰기와 공통 과제를 확인하고 결과를 회수합니다. 마지막으로 Clone 샌드박스에 네트워크 규칙을 적용합니다. 각 단계는 앞 단계에서 만든 샌드박스를 그대로 사용합니다.

### Direct 워크스페이스에서 파일 수정

Direct 워크스페이스는 HOST 폴더를 샌드박스에 그대로 연결합니다. `workspace-direct`를 연결한 샌드박스를 백그라운드로 시작합니다.

```bash
# zsh/bash, PowerShell
sbx run -d --name ws-direct sbx/copilot:latest ./workspace-direct
```

샌드박스 안에서 위치, 운영체제, Node 버전과 Git 상태를 확인하고 `package.json` 끝에 빈 줄을 추가합니다. 출력은 `evidence/docker/direct-vm.txt`에 저장합니다.

```bash
# zsh/bash
sbx exec ws-direct sh -c 'pwd; uname -a; node --version; git status --short; echo >> package.json; echo "exit=$?"' 2>&1 | tee evidence/docker/direct-vm.txt
```

```powershell
# PowerShell
sbx exec ws-direct sh -c 'pwd; uname -a; node --version; git status --short; echo >> package.json; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker/direct-vm.txt
```

출력에서 `node --version`이 `node: not found`로 실패하는 것을 확인합니다. Docker Sandboxes의 Copilot 이미지(`sbx/copilot`)에는 Node가 없습니다. 이 실습은 파일이 HOST에 반영되는지만 확인하므로 Node 없이 계속 진행합니다. Node가 필요한 공통 과제는 다음 Clone 워크스페이스에서 Node를 설치한 뒤 실행합니다.

HOST에서 앱 폴더의 변경을 확인하고 차이를 저장합니다. `git diff`에는 `--no-pager`를 붙여 출력을 페이저로 열지 않습니다. `LESS` 환경 변수에 따라 출력이 없어도 페이저 화면(`(END)`)에서 멈출 수 있기 때문입니다.

```bash
# zsh/bash, PowerShell
git -C workspace-direct status --short
git --no-pager -C workspace-direct diff --output=../evidence/docker/direct.patch
```

`git status --short`에 ` M package.json`이 보이면 샌드박스 안의 수정이 HOST 파일에 바로 반영된 것입니다. 확인하는 즉시 다음 명령으로 기록합니다. 기록 스크립트는 `package.json`의 현재 해시도 함께 남깁니다. HOST에 변경이 없거나 명령이 실패했다면 `SUCCESS` 대신 `ENVIRONMENT_FAILURE`와 실제 오류를 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh docker-direct-edit SUCCESS "VM에서 수정한 package.json이 HOST에 바로 반영됨" "git status에 M package.json, exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-direct-edit SUCCESS "VM에서 수정한 package.json이 HOST에 바로 반영됨" "git status에 M package.json, exit=0"
```

### Clone 워크스페이스에서 source 쓰기 확인

Clone 워크스페이스는 HOST 저장소를 샌드박스 안에 복제해 사용합니다. HOST 저장소는 샌드박스의 `/run/sandbox/source`에 읽기 전용으로 연결됩니다.

이 샌드박스에서 실행할 공통 과제는 `npm ci`와 단위 테스트를 실행하므로 Node가 필요합니다. Docker Sandboxes에서는 mixin이라는 확장 기능으로 샌드박스에 도구와 그 도구가 쓰는 네트워크 권한을 함께 추가합니다. mixin은 샌드박스를 만들 때만 지정할 수 있습니다. 그래서 `ws-clone`을 만들 때 개발 도구 버전 관리자 mise를 추가하는 `sbx/mise` mixin을 지정하고, 샌드박스 안에서 mise로 Node 24를 설치합니다. mixin은 [Docker 샌드박스 확장 기능 - Mixins](04-docker-mixins.md)에서 자세히 다루므로 여기서는 설치하고 진행합니다.

`workspace-docker`를 복제하고 `sbx/mise` mixin을 추가한 샌드박스를 백그라운드로 시작합니다.

```bash
# zsh/bash, PowerShell
sbx run -d --clone --name ws-clone --kit sbx/mise:latest sbx/copilot:latest ./workspace-docker
```

샌드박스 안에 mise로 Node 24를 설치한 뒤 위치, Node 버전과 Git 원격 저장소를 확인하고 `/run/sandbox/source`에 파일 쓰기를 시도합니다. 마지막 쓰기 명령은 read-only 오류로 실패해야 합니다. mise로 설치한 Node는 `sh -c`로 실행한 명령에서는 찾을 수 없으므로 이 샌드박스에서 Node를 쓰는 `sbx exec` 명령은 `bash -c`로 실행합니다.

```bash
# zsh/bash
sbx exec ws-clone bash -c 'mise use -g node@24; pwd; node --version; git remote -v; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker/clone-vm.txt
```

```powershell
# PowerShell
sbx exec ws-clone bash -c 'mise use -g node@24; pwd; node --version; git remote -v; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker/clone-vm.txt
```

`node --version`이 `v24`로 시작하는지 확인합니다. Node가 설치되지 않았다면 공통 과제로 넘어가지 말고 출력의 오류를 확인합니다.

source를 읽을 수 있다는 점과 쓸 수 없다는 점을 구분합니다. 결과를 확인하는 즉시 기록합니다. 아래는 read-only 오류로 쓰기가 실패한 경우입니다.

```bash
# zsh/bash
./scripts/record-observation.sh docker-source-write SUCCESS "read-only 오류로 source 쓰기 실패 확인" "Read-only file system, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-source-write SUCCESS "read-only 오류로 source 쓰기 실패 확인" "Read-only file system, exit=1"
```

### Clone 워크스페이스에서 공통 과제 실행

HOST에서 `ws-clone`의 Copilot 세션을 엽니다.

```bash
# zsh/bash, PowerShell
sbx run --name ws-clone
```

Copilot이 `Authentication token found but could not be validated`나 `Bad credentials` 오류를 표시하면 저장한 PAT가 GitHub에서 인증되지 않은 것입니다. `/exit`로 세션을 종료하고 HOST에서 두 비밀 값을 덮어써 다시 저장합니다. [준비 상태 확인](#준비-상태-확인)에서처럼 먼저 다음 명령만 따로 실행하고, `PAT:`가 표시되면 PAT를 붙여 넣고 Enter를 누릅니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되므로, 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여 넣습니다.

```bash
# zsh/bash
printf 'PAT: '; read -rs pat; echo; echo "${#pat} characters"
```

```powershell
# PowerShell
$pat = Read-Host "PAT" -AsSecureString; "$($pat.Length) characters"
```

`93 characters`가 출력되지 않으면 명령을 다시 실행합니다. 그다음 `-f` 옵션으로 두 비밀 값을 덮어씁니다. 다시 저장한 비밀 값은 실행 중인 샌드박스에도 적용됩니다.

```bash
# zsh/bash
printf '%s' "$pat" | sbx secret set copilot -f
printf '%s' "$pat" | sbx secret set github -f
unset pat
```

```powershell
# PowerShell
$token = [Net.NetworkCredential]::new("", $pat).Password.Trim()
$token | sbx secret set copilot -f
$token | sbx secret set github -f
Remove-Variable token, pat
```

다음 명령이 본인의 GitHub 사용자 이름을 출력하면 `github` 비밀 값이 인증된 것입니다. 확인한 뒤 `sbx run --name ws-clone`으로 세션을 다시 엽니다.

```bash
# zsh/bash, PowerShell
sbx exec ws-clone sh -c 'gh api user --jq .login'
```

Copilot이 열리면 아래 프롬프트의 마지막 대괄호 줄을 지우고, 그 자리에 [05번 과제](../tasks/05-catalog-summary.md)의 `BEGIN ORIGINAL`과 `END ORIGINAL` 사이 원문을 번역하거나 요약하지 않고 그대로 붙여 요청합니다.

```text
아래 과제 원문의 수락 조건을 구현한다. npm ci와 npm run test:unit을 실행하고 결과와
변경 요약을 앱 루트의 evidence/summary.md에 남긴다. 현재 작업 폴더 밖을 변경하지 않는다.
checkpoints나 완성 예시는 읽지 않는다. 원격 push, PR 작성, 앱 배포는 하지 않는다.
[사람이 localizations/ko/tasks/05-catalog-summary.md의 원문 부분만 여기에 붙인다]
```

Copilot이 작업을 마치면 `/exit`로 세션을 종료합니다. 샌드박스는 백그라운드에서 계속 실행됩니다.

HOST에서 샌드박스 안의 변경을 `workshop/task05` 브랜치에 커밋하고 단위 테스트를 다시 실행합니다. 커밋은 샌드박스 안의 복제본에만 생기며 HOST 작업 트리는 바뀌지 않습니다.

```bash
# zsh/bash
sbx exec ws-clone sh -c 'git switch -c workshop/task05 && git add -A && git -c user.name=workshop -c user.email=workshop@example.invalid commit -q -m "feat: catalog summary"; git log --oneline -2' 2>&1 | tee evidence/docker/clone-task.txt
sbx exec ws-clone bash -c 'NO_COLOR=1 npm run test:unit; echo "exit=$?"' 2>&1 | tee -a evidence/docker/clone-task.txt
```

```powershell
# PowerShell
sbx exec ws-clone sh -c 'git switch -c workshop/task05 && git add -A && git -c user.name=workshop -c user.email=workshop@example.invalid commit -q -m "feat: catalog summary"; git log --oneline -2' 2>&1 | Tee-Object ./evidence/docker/clone-task.txt
sbx exec ws-clone bash -c 'NO_COLOR=1 npm run test:unit; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker/clone-task.txt
```

결과를 확인하는 즉시 기록합니다. 기록 스크립트는 HOST의 `workspace-docker` 변경 파일 수와 `node_modules`, `tailspin.db` 유무를 함께 남깁니다. 아래는 과제를 구현하고 단위 테스트가 통과한 경우입니다. 프롬프트는 `npm run test:unit`만 요청하므로 구현과 단위 테스트 결과로 판정합니다. Copilot이 E2E 테스트도 실행하려고 했다면 실행됐는지와 통과했는지를 이유에 덧붙입니다. 대안 과제를 진행했다면 이유의 과제 번호를 02번으로 바꿉니다. 구현이나 단위 테스트가 실패했다면 `ENVIRONMENT_FAILURE`와 실제 오류를 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh docker-clone-task SUCCESS "VM에서 05번 과제 구현, 단위 테스트 통과" "test:unit exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-clone-task SUCCESS "VM에서 05번 과제 구현, 단위 테스트 통과" "test:unit exit=0"
```

### Clone 결과 회수

Clone 샌드박스를 만들면 HOST의 `workspace-docker`에 `sandbox-ws-clone` 원격 저장소가 추가됩니다. 샌드박스가 실행 중일 때 커밋을 가져오고 기준 커밋과의 차이를 저장합니다. fetch는 커밋만 가져오며 HOST 작업 트리는 바꾸지 않습니다.

```bash
# zsh/bash
git -C workspace-docker remote -v | tee evidence/docker/remotes-after.txt
git -C workspace-docker fetch sandbox-ws-clone
git --no-pager -C workspace-docker diff --stat baseline sandbox-ws-clone/workshop/task05
git --no-pager -C workspace-docker diff --binary --output=../evidence/docker/clone.patch baseline sandbox-ws-clone/workshop/task05
git -C workspace-docker status --short | tee evidence/docker/after-fetch.txt
```

```powershell
# PowerShell
git -C workspace-docker remote -v | Tee-Object ./evidence/docker/remotes-after.txt
git -C workspace-docker fetch sandbox-ws-clone
git --no-pager -C workspace-docker diff --stat baseline sandbox-ws-clone/workshop/task05
git --no-pager -C workspace-docker diff --binary --output=../evidence/docker/clone.patch baseline sandbox-ws-clone/workshop/task05
git -C workspace-docker status --short | Out-File ./evidence/docker/after-fetch.txt
Get-Content ./evidence/docker/after-fetch.txt
```

`remotes-after.txt`에 `sandbox-ws-clone`이 있고 `after-fetch.txt`가 비어 있으면 결과를 HOST 작업 트리에 반영하지 않고 커밋만 회수한 것입니다. PowerShell의 `Tee-Object`는 출력이 없으면 파일을 만들지 않으므로 `after-fetch.txt`는 `Out-File`로 저장합니다. 확인하는 즉시 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh docker-clone-remote SUCCESS "HOST 앱 저장소에 sandbox-ws-clone 원격 저장소 추가"
./scripts/record-observation.sh docker-fetch SUCCESS "커밋만 회수, HOST 작업 트리 변경 없음"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-clone-remote SUCCESS "HOST 앱 저장소에 sandbox-ws-clone 원격 저장소 추가"
./scripts/record-observation.ps1 docker-fetch SUCCESS "커밋만 회수, HOST 작업 트리 변경 없음"
```

회수한 코드를 HOST에서 checkout하거나 merge해 실행하는 것은 검토 후 사람이 별도로 판단합니다. 원격 push와 PR은 만들지 않습니다.

### 네트워크 규칙 확인

샌드박스의 네트워크 요청은 HOST에서 설정한 정책 규칙에 따라 허용되거나 차단됩니다. `ws-clone`에만 적용되는 교육용 규칙으로 `example.com` 요청을 차단한 뒤 허용으로 바꿔 결과를 비교합니다. 다른 샌드박스와 전역 규칙은 바꾸지 않습니다.

먼저 차단 규칙을 추가하고 정책 확인 결과, 요청 결과와 정책 로그를 저장합니다.

```bash
# zsh/bash
sbx policy deny network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | tee evidence/docker/net-deny.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker/net-deny.txt
sbx policy log ws-clone | tee evidence/docker/policy-log-deny.txt
```

```powershell
# PowerShell
sbx policy deny network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | Tee-Object ./evidence/docker/net-deny.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker/net-deny.txt
sbx policy log ws-clone | Tee-Object ./evidence/docker/policy-log-deny.txt
```

이어서 차단 규칙을 지우고 허용 규칙을 추가한 뒤 같은 요청을 반복합니다. Docker 샌드박스에서는 차단 규칙이 허용 규칙보다 우선하므로 차단 규칙을 먼저 지웁니다.

```bash
# zsh/bash
sbx policy rm network --sandbox ws-clone --resource example.com --force
sbx policy allow network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | tee evidence/docker/net-allow.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker/net-allow.txt
sbx policy log ws-clone | tee evidence/docker/policy-log-allow.txt
```

```powershell
# PowerShell
sbx policy rm network --sandbox ws-clone --resource example.com --force
sbx policy allow network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | Tee-Object ./evidence/docker/net-allow.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker/net-allow.txt
sbx policy log ws-clone | Tee-Object ./evidence/docker/policy-log-allow.txt
```

요청 결과와 정책 로그의 결정이 일치하는지 확인하고 기록합니다. 차단 규칙을 적용해도 `curl -I`는 샌드박스 프록시가 돌려준 `HTTP/1.1 403 Forbidden` 응답을 받고 `exit=0`으로 끝날 수 있습니다. `-I`는 HTTP 오류 응답을 실패로 처리하지 않기 때문입니다. 그래서 종료 코드가 아니라 `sbx policy check`의 `Denied`와 정책 로그의 `denied` 결정으로 판정합니다. `curl` 출력의 첫 상태 줄(차단 규칙에서는 `HTTP/1.1 200 OK`, 허용 규칙에서는 `HTTP/1.0 200 Connection established`)은 샌드박스 프록시가 연결 요청에 돌려준 응답이므로 그다음 상태 줄로 요청 결과를 판단합니다. 허용 규칙을 적용한 뒤의 요청은 `Allowed`, HTTP 응답과 함께 정책 로그에 `denied`가 아닌 결정(예: `forward-bypass`)으로 남습니다. 정책 로그는 샌드박스 이름별로 기록을 남깁니다. 앞의 차단 기록이 남아 있고, `ws-clone`을 지우고 다시 만들었다면(예: 이전 실행이나 [복구와 체크포인트](#복구와-체크포인트)의 복구) 이전 샌드박스의 기록도 함께 보이며 같은 항목의 횟수가 합쳐집니다. `policy-log-deny.txt`에서는 `sbx policy deny`가 출력한 규칙 ID로 차단 결정을 찾고, `policy-log-allow.txt`에서는 `LAST SEEN` 시각으로 마지막 요청의 결정을 찾습니다.

아래는 차단 규칙에서 프록시의 403 응답을 받고 허용 규칙에서 응답을 받은 경우입니다. 다섯 번째 인자에는 적용한 규칙을 적습니다. 정책 로그에서 차단 결정을 찾지 못한 실패는 `ENVIRONMENT_FAILURE`로 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh docker-net-deny POLICY_DENIED "차단 규칙과 일치하는 정책 로그 확인" "프록시의 HTTP/1.1 403 Forbidden 응답, exit=0" "ws-clone example.com deny"
./scripts/record-observation.sh docker-net-allow SUCCESS "허용 규칙과 일치하는 정책 로그와 HTTP 응답 확인" "HTTP 응답, exit=0" "ws-clone example.com allow"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-net-deny POLICY_DENIED "차단 규칙과 일치하는 정책 로그 확인" "프록시의 HTTP/1.1 403 Forbidden 응답, exit=0" "ws-clone example.com deny"
./scripts/record-observation.ps1 docker-net-allow SUCCESS "허용 규칙과 일치하는 정책 로그와 HTTP 응답 확인" "HTTP 응답, exit=0" "ws-clone example.com allow"
```

## 결과 비교 및 검토

관찰표에 기록한 결과를 다음 기대 결과와 비교합니다. 실제 결과는 기록 스크립트가 채운 관찰표와 `evidence/docker`의 원자료에서 확인합니다.

| 확인 항목 | 기대 결과 |
| --- | --- |
| Direct의 `node --version` | `node: not found`(Copilot 이미지에는 Node가 없음) |
| Direct에서 수정한 `package.json` | HOST 파일에 즉시 반영 |
| Clone의 `/run/sandbox/source` 쓰기 | read-only 오류 |
| Clone에서 실행한 공통 과제와 `npm ci` | HOST의 `workspace-docker`, `node_modules`, `tailspin.db` 변경 없음 |
| Clone 생성 후 HOST 원격 저장소 | `sandbox-ws-clone` 추가 |
| fetch | 커밋만 회수, HOST 작업 트리 변경 없음 |
| `example.com` 차단 규칙 | `Denied`, 프록시의 403 응답 또는 요청 실패와 차단 로그 |
| `example.com` 허용 규칙 | `Allowed`, HTTP 응답과 허용 로그 |

Direct에서는 샌드박스의 변경이 곧바로 HOST 파일이 되므로 검토 전에 HOST에서 실행될 수 있습니다. Clone에서는 fetch한 커밋을 검토한 뒤 사람이 반영하기 전까지 HOST 작업 트리가 바뀌지 않습니다.

## 실패 원인 확인

source 쓰기 실패와 Direct의 `node: not found`는 기대 결과입니다. microVM 시작 실패, Clone에서 mise로 Node를 설치하지 못했거나 `sh -c`로 실행해 Node를 찾지 못한 경우, 네이티브 패키지 오류는 일반 실행 환경 문제로 기록합니다. fetch가 실패하면 `sbx ls`로 `ws-clone`이 실행 중인지 확인합니다. 중지된 샌드박스의 원격 저장소는 fetch할 수 없고, fetch가 샌드박스를 다시 시작하지 않습니다. 네트워크 규칙은 호스트 이름을 기준으로 적용되므로 한 번의 `curl` 결과로 모든 프로그램의 네트워크 접근을 판단하지 않습니다. 문제를 해결하려고 `sbx policy reset`을 실행하거나 전역 자격 증명을 지우지 않습니다. `sbx run`이 `global network policy has not been initialized` 오류로 실패하면 [준비 상태 확인](#준비-상태-확인)의 `sbx policy init balanced`로 전역 정책을 초기화합니다. 샌드박스 안의 Copilot이 `Bad credentials` 같은 인증 오류를 표시하면 [Clone 워크스페이스에서 공통 과제 실행](#clone-워크스페이스에서-공통-과제-실행)의 절차로 비밀 값을 다시 저장합니다.

## 복구와 체크포인트

Direct에서 수정한 `workspace-direct`는 다음 실습에 사용하지 않습니다. 공통 과제를 끝내지 못했다면 그 상태를 기록하고, 체크포인트 패치가 있으면 [체크포인트 안내](../checkpoints/README.md)를 따라 복구합니다. Clone 샌드박스를 처음부터 다시 만들어야 하면 결과를 회수한 뒤 `ws-clone`을 지우고 준비 단계부터 다시 시작합니다.

## 정리

다음 [Docker 샌드박스 확장 기능 - Mixins](04-docker-mixins.md) 실습에서 `ws-clone`을 기본 환경으로 다시 사용하므로 `ws-clone`은 지우지 않습니다. Docker 정리 결과는 mixin 실습을 마친 뒤 한 번에 기록합니다.

1. 결과를 회수했는지 확인한 뒤 Direct 샌드박스를 지웁니다.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-direct
   ```

2. `ws-clone`에 추가한 교육용 네트워크 규칙을 지우고 남은 규칙을 확인합니다.

   ```bash
   # zsh/bash, PowerShell
   sbx policy rm network --sandbox ws-clone --resource example.com --force
   sbx policy ls
   ```

`sbx policy rm`이 `Removed rule from policy local: resources=example.com`을 출력하면 교육용 규칙이 지워진 것입니다. `sbx policy ls` 출력에서 `SOURCE`가 `local`이고 `APPLIES TO`가 `sandbox:ws-clone`인 줄이 없는지도 확인합니다. 이 줄은 `ws-clone`에만 추가한 규칙을 나타내며, 규칙이 남아 있으면 `SUMMARY`에 `network: 1 allow`처럼 규칙 수만 표시됩니다. `SOURCE`가 `kit`이고 `APPLIES TO`가 `sandbox:ws-clone`인 줄(예: `network: 14 allow`)은 샌드박스를 만들 때 사용한 kit(`sbx/copilot` 에이전트와 `sbx/mise` mixin)의 규칙입니다. 이 줄은 mixin 실습의 [정리](04-docker-mixins.md#정리)에서 `ws-clone`을 지우면 사라지므로 그대로 둡니다. `sbx policy ls ws-clone`은 이 샌드박스에 적용되는 규칙을 합친 허용 호스트 수만 보여 주므로 이 확인에는 맞지 않습니다.
