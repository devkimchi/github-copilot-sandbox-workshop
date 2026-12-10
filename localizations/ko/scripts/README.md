# 스크립트

## 출력 언어

`check-prerequisites`와 `install-prerequisites`는 영어로만 출력합니다. 나머지 스크립트는 메시지를 영어(`en`)나 한국어(`ko`)로 출력하며, 기본 언어는 영어입니다. 저장소 루트의 `.workshop-lang` 파일에 언어를 저장하면 이후에 실행하는 스크립트가 그 언어를 사용합니다. 한국어로 출력하려면 다음 명령의 `<언어>`를 `ko`로 바꿔 실행합니다. `.workshop-lang` 파일은 Git에서 추적하지 않습니다.

```powershell
Set-Content -Path ./.workshop-lang -Value <언어>
```

```bash
echo <언어> > .workshop-lang
```

현재 터미널에서만 언어를 바꾸려면 `WORKSHOP_LANG` 환경 변수를 지정합니다. 예를 들어 zsh/bash에서는 `export WORKSHOP_LANG=ko`, PowerShell에서는 `$env:WORKSHOP_LANG = 'ko'`를 실행합니다. 환경 변수는 `.workshop-lang` 파일보다 우선합니다. `en`이나 `ko`가 아닌 값을 지정하면 스크립트는 두 언어로 경고를 출력하고 기본 언어를 사용합니다. 언어 선택은 `workshop-language.sh`와 `workshop-language.ps1`이 처리합니다.

`prepare-lab-files` 스크립트는 언어에 맞는 관찰표 양식을 복사합니다. 영어는 `evidence-template/observation.md`, 한국어는 `localizations/ko/evidence-template/observation.md`입니다. 기록 스크립트는 `evidence/observation.md`의 표 머리글로 관찰표의 언어를 판단해 그 언어로 행을 기록하고, 콘솔 메시지는 스크립트 언어로 출력합니다.

ACA 샌드박스에서 단독으로 실행하는 `download-sample.sh`와 `checkpoints/restore-checkpoint.sh`, 실습용 Windows VM에서 실행하는 `windows-vm/scripts/install-vm-tools.ps1`과 `update-vm-tools.ps1`은 `.workshop-lang` 파일을 읽지 않고 `WORKSHOP_LANG` 환경 변수만 확인합니다.

## 사전 준비 확인과 설치

저장소 루트에서 실행합니다. 두 스크립트는 영어로만 출력하므로 이 절의 그룹 이름도 출력에 나오는 영어 이름 그대로 적습니다. 점검은 Host, Core tools, GitHub Copilot CLI, Azure Container Apps Sandboxes, Docker Sandboxes, Optional (extended track) 순으로 진행합니다. 설치는 Core tools, GitHub Copilot CLI, Azure Container Apps Sandboxes, Docker Sandboxes 순으로 진행합니다. Linux에서는 Docker Sandboxes 다음에 Local sandbox packages도 점검하고 설치합니다. 점검의 마지막 그룹인 Optional (extended track)은 [Docker 샌드박스 확장 기능 - Mixins](../docs/04-docker-mixins.md)의 확장 과정에서 직접 만든 mixin을 sbx가 빌드할 때 쓸 수 있는 Docker와 Buildx를 확인합니다. 이 그룹의 `WARN`은 다른 실습을 막지 않습니다. 상태와 그룹 안내는 PASS, FAIL, WARN, MANUAL, INFO에 따라 색으로 구분합니다.

| 스크립트 | 동작 |
| --- | --- |
| `check-prerequisites.ps1`, `check-prerequisites.sh` | 읽기 전용으로 OS, Windows의 PowerShell 7, Windows의 Microsoft Visual C++ 재배포 가능 패키지(x64), Git, GitHub CLI, Node.js 관리자와 버전, npm, Copilot CLI, `sbx`, Azure CLI, `aca`와 로그인 상태를 확인합니다. GitHub 로그인은 `gh auth status`로 직접 확인하도록 표시합니다. Windows에서는 Windows Hypervisor Platform이나 Hyper-V가 켜져 있는지도 확인합니다. Linux에서는 root가 아닌 일반 사용자로 실행했는지와 `bubblewrap`, `slirp4netns`, `iptables`, KVM 접근도 확인합니다. WSL에서는 `az`나 `docker`가 Windows PATH에 있는 Windows 명령이면 알려 줍니다. 필수 항목이 실패하면 0이 아닌 코드로 끝납니다. |
| `install-prerequisites.ps1`, `install-prerequisites.sh` | 대화형 터미널에서 그룹별로 항목을 확인하고 PATH에 없는 도구만 설치합니다. GitHub CLI와 Windows의 PowerShell 7도 설치하고, Windows에서 `vcruntime140.dll`이 없으면 Microsoft Visual C++ 재배포 가능 패키지(x64)를 설치합니다. Linux에서는 로컬 샌드박스 패키지(`bubblewrap`, `slirp4netns`, `iptables`)를 설치합니다. 마지막에 check 스크립트를 다시 실행합니다. macOS와 Linux에서는 이어서 nvm이나 Node.js를 설치한 뒤 새 터미널을 여는 일, Linux에서 사용자를 `kvm` 그룹에 추가하는 일처럼 남은 수동 작업을 다시 알려 줍니다. 비대화형 환경에서는 설치하지 않고 실패합니다. |

```powershell
# Windows, PowerShell 7
./scripts/check-prerequisites.ps1
./scripts/install-prerequisites.ps1
```

```bash
# macOS, Linux
./scripts/check-prerequisites.sh
./scripts/install-prerequisites.sh
```

Git, GitHub CLI, Azure CLI, Copilot CLI, `sbx`와 `aca`는 설치 시점에 패키지 저장소나 공식 설치 프로그램에서 제공하는 버전을 설치합니다. 기존 설치는 자동 업데이트하지 않으며 필요한 업데이트는 원래 설치 경로로 직접 수행합니다. check 스크립트는 설치 여부와 최소 요구 사항을 검사하며 최신 버전인지 판정하지 않습니다.

Node.js는 macOS와 Linux에서 nvm으로, Windows에서 nvm-windows 2.x로 24.x 최신 버전을 설치합니다. nvm 밖에서 설치한 Node.js는 자동 제거하지 않습니다. Windows는 WinGet, macOS는 Homebrew, Linux는 Ubuntu 계열의 apt를 사용합니다. Windows Hypervisor Platform과 Hyper-V가 모두 꺼져 있으면 Windows Hypervisor Platform을 직접 켜고 컴퓨터를 다시 시작합니다. `terminal-output.sh`와 `powershell-bootstrap.ps1`은 공통 출력과 초기화 도우미입니다.

## 앱 추출

PowerShell 7 이상 또는 Bash에서 저장소 루트를 현재 위치로 사용합니다. Git, curl과 tar가 필요합니다. Windows PowerShell 5.1의 `curl` 별칭을 피하려고 `.ps1`은 `curl.exe`와 `tar.exe`를 명시합니다.

```powershell
pwsh -File ./scripts/download-sample.ps1
```

```bash
bash scripts/download-sample.sh
```

기본 대상은 현재 폴더 바로 아래 `workspace`입니다. Docker 샌드박스 실습처럼 별도 폴더가 필요하면 `-Target workspace-이름` 또는 첫 번째 인자로 `workspace-이름`을 지정합니다. 기존 대상은 덮어쓰지 않습니다. 다운로드/추출 임시 폴더만 자동 정리합니다. Git 단계에서 실패해 생긴 부분 workspace는 보존하며 오류를 보고합니다. 실패한 대상은 사람이 확인하고 **다른 이름으로 다시 시작**합니다.

고정 SHA `9cd9a450f923c7a084bd47d661877d82ff710826`의 아카이브를 받고 명시 목록만 추출합니다. 네트워크에서는 전체 스냅샷 아카이브를 받지만 최종 폴더에는 앱 파일만 남습니다. 아카이브를 받지 못하면 같은 저장소를 `git clone`으로 받아 고정 SHA를 `git archive`로 묶은 뒤 같은 목록을 추출합니다. 자격 증명을 연결한 ACA 샌드박스처럼 아카이브 다운로드가 막힌 환경을 위한 경로입니다. `.github/`, `.vscode/`, `.devcontainer/`와 원본 문서는 제외합니다. 원본 `.gitignore`와 MIT `LICENSE`는 유지합니다.

새 독립 Git 저장소의 `main`에 기준 커밋과 `baseline` 태그를 만들고 remote는 추가하지 않습니다. 원본 SHA와 로컬 기준 commit SHA는 다르며 참가자끼리 로컬 SHA를 같게 만들 필요는 없습니다. `core.autocrlf=false`는 새 workspace 로컬 설정입니다. 원본 내용은 고정 SHA로 고정하며 아카이브의 checksum은 검사하지 않습니다.

추출이 끝나면 다음 명령으로 결과를 확인합니다.

```powershell
git -C ./workspace status --short
git -C ./workspace remote -v
git -C ./workspace ls-files
git -C ./workspace rev-parse baseline
git status --short --ignored
```

정상이면 workspace에 변경 사항과 remote가 없고 앱 파일만 추적됩니다. 바깥 저장소에서는 `workspace/`가 무시된 항목으로 표시됩니다.

`npm ci`, 테스트, Copilot, Docker와 Azure는 실행하지 않습니다. [Copilot CLI 샌드박스 실습](../docs/02-copilot-cli-sandbox.md)에서 다음 절차를 확인합니다.

## 관찰 기록

Copilot CLI, Docker Sandboxes, ACA Sandboxes 실습([02](../docs/02-copilot-cli-sandbox.md)\~[05](../docs/05-aca-sandboxes.md))에서 명령 하나를 실행한 직후, HOST 터미널의 저장소 루트에서 실행합니다. `evidence/observation.md`의 "실습 단계별 관찰" 표에 단계마다 행 하나를 기록합니다. 같은 단계의 행이 있으면 그 행을 바꾸고, 없으면 표 끝에 추가합니다.

```powershell
./scripts/record-observation.ps1 <단계> <판정> "<이유>" ["<실제 출력과 종료 코드>"] ["<승인과 정책>"]
```

```bash
./scripts/record-observation.sh <단계> <판정> "<이유>" ["<실제 출력과 종료 코드>"] ["<승인과 정책>"]
```

판정과 이유는 참가자가 인자로 정합니다. 스크립트는 단계에 맞는 위치와 명령, 기대 결과와 근거 파일 경로를 채웁니다. 단계 이름은 `host-`, `off-`, `on-`, `ro-`, `rw-`, `net-`, `tool-`(Copilot CLI), `cli-task`(Copilot CLI 공통 과제), `docker-`(Docker), `mixin-`(mixin), `aca-`(ACA)로 시작하며 인자 없이 실행하면 전체 목록을 출력합니다.

전후 상태 칸은 실습에 따라 다르게 채웁니다.

| 단계 | 기록하는 HOST 상태 |
| --- | --- |
| Copilot CLI | `~/sandbox-canary/write.txt` 내용과 SHA-256 앞부분, `workspace/__workshop-inside.txt` 유무, `workspace` 변경 파일 수 |
| `docker-direct-edit` | `workspace-direct/package.json` SHA-256 앞부분과 변경 파일 수 |
| 그 밖의 `docker-`, `mixin-` | `workspace-docker` 변경 파일 수, `node_modules`와 `tailspin.db` 유무 |
| `aca-` | 대상이 원격 샌드박스라는 표시와 HOST `workspace` 변경 파일 수 |

선택 인자를 생략하면 "근거 파일 참조"로 기록합니다. 표 구분 문자 `|`는 이스케이프합니다. 단계나 판정이 목록에 없으면 기록하지 않고 실패합니다.

실습 파일과 기록 폴더는 "실습 파일과 기록 폴더 준비" 절에서 준비합니다.

```powershell
./scripts/prepare-lab-files.ps1
```

```bash
./scripts/prepare-lab-files.sh
```

스크립트는 `evidence/setup`과 `evidence/copilot-cli` 폴더를 만들고, `evidence/observation.md`가 없을 때만 양식을 복사합니다. `workspace/.env`를 쓴 뒤 각 작업 결과와 `.env` 내용을 출력합니다. `workspace` 폴더가 없으면 아무것도 만들지 않고 실패합니다.

시작 상태는 "외부 확인용 파일과 시작 상태 기록" 절에서 한 번에 준비하고 기록합니다.

```powershell
./scripts/prepare-start-state.ps1
```

```bash
./scripts/prepare-start-state.sh
```

스크립트는 `$HOME/sandbox-canary`에 확인용 파일을 만듭니다. 이 경로가 빈 폴더면 그대로 사용하고, 빈 폴더가 아닌 경로가 이미 있으면 먼저 `sandbox-canary.backup-<시각>`으로 옮긴 뒤 백업 경로를 출력합니다. 백업에는 실습 전에 그 경로에 있던 내용이 들어 있으므로 출력된 경로를 적어 두고, 워크숍을 마칠 때 [정리](../docs/06-review-and-cleanup.md#정리)에서 되돌려 놓습니다. `write.txt` 해시와 `workspace`, 저장소 루트의 Git 상태를 `evidence/setup/`에 저장하고 내용을 출력합니다. 마지막으로 `record-baseline` 스크립트를 실행합니다. `workspace` 저장소나 `baseline` 태그가 없으면 아무것도 만들지 않고 실패합니다.

`record-baseline` 스크립트는 `evidence/observation.md`의 `환경과 원자료` 표에서 "CWD와 baseline" 행을 채웁니다. 저장한 파일만 다시 기록할 때는 단독으로 실행합니다.

```powershell
./scripts/record-baseline.ps1
```

```bash
./scripts/record-baseline.sh
```

스크립트는 `workspace` 경로, `baseline.txt`의 기준 커밋 해시, `git-before.txt`와 `outer-status.txt`의 변경 파일 수, `remotes.txt`의 원격 저장소 수를 기록합니다. 다시 실행하면 같은 행을 덮어씁니다. sandbox 이름과 ID는 기록하지 않습니다. 시작 상태 파일이 없거나 기준 커밋 해시가 비어 있으면 실패합니다.

HOST 의존성 설치와 단위 테스트는 "HOST에서 의존성 설치와 단위 테스트" 절에서 실행합니다.

```powershell
./scripts/run-host-tests.ps1
```

```bash
./scripts/run-host-tests.sh
```

스크립트는 `workspace`에서 `npm ci`와 `NO_COLOR=1 npm run test:unit`을 차례로 실행하고 출력을 `evidence/setup/npm-ci.txt`, `evidence/setup/unit.txt`에 저장합니다. 종료 코드에 따라 `host-npm-ci`, `host-unit` 단계를 `SUCCESS` 또는 `ENVIRONMENT_FAILURE`로 관찰표에 기록합니다. `npm ci`가 실패하면 단위 테스트를 건너뛰고 실패한 종료 코드로 끝납니다. `workspace/package.json`이나 `evidence/observation.md`가 없으면 실행하지 않고 실패합니다.

OS와 도구 버전, 시작 전 설정은 `record-environment` 스크립트로 `환경과 원자료` 표에 기록합니다.

```powershell
./scripts/record-environment.ps1
```

```bash
./scripts/record-environment.sh
```

스크립트는 OS와 아키텍처, HOST 셸, `copilot`, `node`, `npm`, `git`, `sbx`, `aca`의 버전을 수집해 `evidence/setup/environment.txt`에 저장하고 세 행을 덮어씁니다. 설치하지 않은 도구는 "설치 안 됨"으로 기록합니다. 개인 샌드박스 설정은 `copilot config --list --json`에서 `sandbox` 항목을 읽어, 항목이 없으면 기본값으로, 있으면 항목에 저장된 설정 이름을 기록합니다. 원래 값으로 되돌려도 항목이 남아 있으면 설정을 바꾼 것으로 기록합니다. 켬과 끔 값만 기록하고 경로나 호스트 같은 값은 설정 이름만 남깁니다. 조직 정책은 Copilot CLI의 `/sandbox` 화면에 `(managed)` 표시가 있었는지 번호로 선택받습니다. 입력을 받을 수 없으면 "조직 정책 확인하지 않음"으로 기록합니다.

실습을 정리한 뒤에는 `record-cleanup` 스크립트로 `복구와 정리` 표의 대상 행을 덮어씁니다.

```powershell
./scripts/record-cleanup.ps1 <copilot|docker|aca|vm> "<내가 만든 자원/설정>" "<정리/복구 명령과 실제 결과>" ["<잔존 자원 확인>"]
```

```bash
./scripts/record-cleanup.sh <copilot|docker|aca|vm> "<내가 만든 자원/설정>" "<정리/복구 명령과 실제 결과>" ["<잔존 자원 확인>"]
```

보존한 결과 칸에는 대상별 `evidence/` 폴더의 파일 수를 자동으로 기록합니다. 잔존 자원 확인을 생략하면 `copilot`은 `~/sandbox-canary`에 남은 파일 수를, `docker`는 `sbx ls -q` 결과 중 교육용 샌드박스 이름(`ws-direct`, `ws-clone`, `ws-mixin`, `ws-custom`)과 mixin 빌더 샌드박스(`sbx-kit-builder`), `sbx secret ls` 결과의 전역 `copilot`, `github` 비밀 값을, `aca`는 `name=ws-aca`, `name=ws-aca-open` 레이블의 샌드박스 수와 GitHub Copilot 자격 증명 수를 기록합니다. `vm`은 자동으로 확인하지 않으므로 인자로 넘깁니다. sandbox ID, 구독 ID와 토큰은 인자에 넣지 않습니다.

## Docker와 ACA 실습 준비

각 실습의 "실습 준비와 실행 전 상태 확인" 절에서 HOST의 저장소 루트에서 실행합니다. 세 스크립트 모두 `evidence/observation.md`가 없으면 실패합니다.

| 스크립트 | 실습 | 동작 |
| --- | --- | --- |
| `prepare-docker-lab.ps1`, `prepare-docker-lab.sh` | [Docker 샌드박스](../docs/03-docker-workspaces-and-network.md) | `ws-direct`, `ws-clone` 샌드박스가 이미 있으면 실패합니다. `workspace-direct`, `workspace-docker`가 없으면 앱 추출 스크립트로 만들고, 있으면 `baseline` 태그를 확인해 다시 사용합니다. `evidence/docker`에 두 앱의 Git 상태, `workspace-direct/package.json` 해시와 `workspace-docker`의 원격 저장소 목록을 저장하고 출력합니다. |
| `prepare-mixin-lab.ps1`, `prepare-mixin-lab.sh` | [Docker 샌드박스 확장 기능 - Mixins](../docs/04-docker-mixins.md) | `ws-mixin`, `ws-custom` 샌드박스가 이미 있으면 실패합니다. `evidence/docker-mixin`에 `workspace-docker`의 Playwright 패키지 버전과 `sbx policy ls` 결과를 저장하고 출력합니다. `ws-clone`이 없으면 경고합니다. |
| `prepare-aca-lab.ps1`, `prepare-aca-lab.sh` | [Azure Container Apps 샌드박스](../docs/05-aca-sandboxes.md) | `aca --version`을 `evidence/aca`에 저장하고 `aca doctor`를 실행합니다. `name=ws-aca` 또는 `name=ws-aca-open` 레이블의 샌드박스가 이미 있으면 실패합니다. 샌드박스 그룹에 GitHub Copilot 자격 증명이 없으면 `aca sandboxgroup credential create`로 만듭니다. 이때 PAT를 숨김 입력으로 받아 앞뒤 공백을 뺀 값을 표준 입력으로 전달합니다. PAT를 파이프로 스크립트에 넘기면 묻지 않고 그 값을 사용합니다. 자격 증명이 하나일 때만 ID를 `evidence/aca/credential-id.txt`에 저장합니다. 토큰 값은 저장하거나 출력하지 않습니다. |

```powershell
./scripts/prepare-docker-lab.ps1
./scripts/prepare-mixin-lab.ps1
./scripts/prepare-aca-lab.ps1
```

```bash
./scripts/prepare-docker-lab.sh
./scripts/prepare-mixin-lab.sh
./scripts/prepare-aca-lab.sh
```

ACA 실습의 [준비 상태 확인](../docs/05-aca-sandboxes.md#준비-상태-확인)에서 교육 전용 리소스 그룹을 만들 때는 `create-aca-resource-group` 스크립트를 실행합니다. 이 스크립트는 `prepare-aca-lab`보다 먼저 실행하며, `evidence/observation.md`가 없어도 실행됩니다.

```powershell
./scripts/create-aca-resource-group.ps1
```

```bash
./scripts/create-aca-resource-group.sh
```

스크립트는 `evidence/aca` 폴더가 없으면 만들고, `rg-sandbox-workshop` 뒤에 0으로 채운 6자리 무작위 숫자를 붙여 리소스 그룹 이름을 만듭니다(예: `rg-sandbox-workshop-042517`). 숫자는 Bash에서 `/dev/urandom`, PowerShell에서 `Get-Random`으로 만듭니다. `az group exists`로 같은 구독에 같은 이름의 리소스 그룹이 없는지 확인하고, 있으면 최대 10번까지 다른 이름을 만듭니다. 이름을 `evidence/aca/resource-group.txt`에 저장한 뒤 `az group create`로 한국 중부(`koreacentral`)에 리소스 그룹을 만들며, 구독 ID가 든 `az group create` 결과는 출력하지 않습니다. 파일이 이미 있으면 새 이름을 만들지 않고 저장한 이름을 다시 사용하므로, 리소스 그룹을 만들지 못해 다시 실행해도 같은 이름을 씁니다. 파일에 `rg-sandbox-workshop-`과 6자리 숫자로 된 이름 하나만 있지 않거나, `az group exists`로 이름을 확인하지 못했거나, 10번 모두 이름이 겹치면 실패합니다. 이후 `aca config set --resource-group`과 정리 명령은 이 파일에서 이름을 읽습니다.

ACA 실습의 egress 단계마다 `check-aca-egress` 스크립트로 같은 확인을 반복합니다. 인자는 `open`(자격 증명과 egress 정책 없이 만든 `ws-aca-open`), `deny`(Deny 정책으로 만든 `ws-aca`), `allow`(필요한 호스트만 허용한 `ws-aca`) 중 하나입니다.

```powershell
./scripts/check-aca-egress.ps1 <open|deny|allow>
```

```bash
./scripts/check-aca-egress.sh <open|deny|allow>
```

스크립트는 인자에 맞는 샌드박스의 egress 정책을 출력하고, 원격에서 `https://example.com`, `https://github.com`, `https://api.github.com/user`, `https://api.individual.githubcopilot.com/models`에 토큰 없이 요청한 응답 코드를 출력합니다. 200이 아닌 응답은 본문 앞 120바이트를 함께 출력하고, 이름에 `token`이 들어간 원격 환경 변수는 이름만 출력합니다. 결과와 egress 결정 기록은 `evidence/aca/egress-<단계>.txt`, `evidence/aca/egress-decisions-<단계>.json`에 저장합니다. 실행 중에 정책을 바꾸는 `allow` 단계에서는 정책이 적용되도록 10초 기다린 뒤 확인합니다.
