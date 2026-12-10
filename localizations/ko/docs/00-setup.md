# 준비: 저장소 생성부터 샘플 다운로드까지

[워크숍 개요](../README.md) | [다음: 실습 공통 기준](01-workshop-guidelines.md) | [문제 해결](troubleshooting.md)

## 실행 환경

Windows에서는 **PowerShell 7**, macOS와 Linux에서는 **Bash** 또는 **Zsh**를 사용합니다. Windows에서 GitHub Copilot 앱의 터미널은 Windows PowerShell 5.1로 열리므로 터미널을 열 때마다 `pwsh`를 먼저 실행하고 `$PSVersionTable.PSVersion`이 7.x인지 확인합니다. `pwsh`를 찾을 수 없으면 `winget install --id Microsoft.PowerShell --exact --source winget`으로 PowerShell 7을 설치한 뒤 새 터미널을 엽니다. 실습에 쓰는 모든 PowerShell 7 터미널에서는 `[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)`도 실행합니다. 그래야 npm, sbx, aca, mise의 UTF-8 출력을 파일에 저장할 때 PowerShell이 올바르게 읽습니다. 터미널 준비 전체는 참가자 가이드의 [여기서 시작하기](guide.md#여기서-시작하기-github-copilot-앱의-안내-받기)에 있는 "터미널 준비"를 참고합니다.

Linux(WSL 포함)에서는 root가 아닌 일반 사용자로 로그인해 실습하고, 저장소도 그 사용자의 홈 폴더 아래에 복제합니다. Windows에서는 WSL(Ubuntu 24.04 이상)에서 Linux 경로를 따라 진행할 수도 있습니다. 이때는 모든 명령을 WSL 셸에서 일반 Linux 사용자로 실행하고, `# zsh/bash` 블록을 사용하며, 저장소를 Linux 파일 시스템(예: `~` 아래)에 복제합니다. GitHub Copilot 앱의 터미널에서는 `wsl`을 먼저 실행합니다.

### 사전 설치 항목

| 도구 | 용도와 준비 방법 |
| --- | --- |
| [Git](https://git-scm.com/downloads) | 저장소 복제와 샘플의 기준 커밋 생성 |
| [GitHub CLI](https://cli.github.com/) (`gh`) | 개인 저장소 인증과 복제 |
| [nvm](https://github.com/nvm-sh/nvm) | Node.js 버전 관리. Windows에서는 [nvm-windows 2.x](https://github.com/nvm-windows/nvm) 사용 |
| [Node.js 24.x](https://nodejs.org/) | 샘플 앱 실행. nvm으로 설치 |
| [Copilot CLI](https://github.com/github/copilot-cli) | Copilot 자체 샌드박스 실습 |
| [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) | 개인 Azure 계정 인증과 구독 선택 |
| [ACA CLI](https://sandboxes.azure.com/docs/sandboxes/quickstart/setup-cli) (`aca`) | Azure Container Apps Sandboxes 실습 |
| [Docker Sandboxes CLI](https://docs.docker.com/ai/sandboxes/install/) (`sbx`) | Docker 샌드박스 실습 |
| Windows: [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows) | Windows용 스크립트 실행 |

## 템플릿으로 저장소 만들고 복제하기

1. [워크숍 템플릿](https://github.com/devkimchi/github-copilot-sandbox-workshop)에서 **Use this template > Create a new repository**를 선택하거나 [![GitHub에서 템플릿으로 저장소 만들기](https://img.shields.io/badge/GitHub-Create%20repository%20from%20template-2ea44f?style=flat&logo=github&logoColor=white)](https://github.com/new?template_name=github-copilot-sandbox-workshop&template_owner=devkimchi)을 클릭합니다.
2. 소유자는 **개인 계정**, 공개 범위는 **Private**을 권장합니다. **Include all branches**는 선택하지 않습니다.
3. 터미널에서 개인 GitHub 계정으로 로그인하고 만든 저장소를 복제합니다. `gh`가 없으면 먼저 설치합니다. Ubuntu에서는 `sudo apt-get update && sudo apt-get install -y gh`, macOS에서는 `brew install gh`, Windows에서는 `winget install --id GitHub.cli --exact --source winget`을 실행합니다. `<...>`는 본인의 계정과 저장소 이름으로 바꿉니다(예: `octocat/github-copilot-sandbox-workshop`).

```bash
gh auth login
gh repo clone "<본인-계정>/<저장소-이름>"
cd "<저장소-이름>"
```

> [!NOTE]
> 복제한 폴더가 **저장소 루트**이며, 실습 문서의 `<REPOSITORY_ROOT>`는 이 폴더를 가리킵니다. 이 폴더 안의 `workspace/`는 실습 앱을 담은 별도의 Git 저장소입니다. 이후 명령은 별도 안내가 없으면 저장소 루트에서 실행합니다. 원본 템플릿을 직접 복제하거나 포크하지 않습니다. 템플릿으로 만든 저장소에는 원본의 변경 사항이 자동으로 반영되지 않습니다.

스크립트는 기본적으로 영어로 출력합니다. 저장소 루트에서 다음 명령을 실행해 스크립트의 출력 언어를 한국어로 설정합니다. 설정은 저장소 루트의 `.workshop-lang` 파일에 저장되며, 이후에 실행하는 스크립트에 계속 적용됩니다. 단, 도구 점검과 설치 스크립트(`check-prerequisites`, `install-prerequisites`)는 영어로만 출력합니다.

<!-- l10n: added -->
```bash
# zsh/bash
echo ko > .workshop-lang
```

<!-- l10n: added -->
```powershell
# PowerShell
Set-Content -Path ./.workshop-lang -Value ko
```

## 필수 도구 점검과 설치

### 설치 여부 점검

저장소 루트에서 운영체제에 맞는 명령을 실행합니다.

```bash
# zsh/bash
./scripts/check-prerequisites.sh
```

```powershell
# PowerShell
./scripts/check-prerequisites.ps1
```

| 결과 | 의미와 후속 조치 |
| --- | --- |
| ![PASS](https://img.shields.io/badge/PASS-green) | 해당 점검 통과. 앱 실행이나 모델 요청까지 확인한 것은 아님 |
| ![FAIL](https://img.shields.io/badge/FAIL-red) | 누락된 도구나 설정을 보완한 뒤 다시 점검 |
| ![WARN](https://img.shields.io/badge/WARN-yellow) | 권장 버전이나 선택 도구 등 경고 내용 확인 |
| ![MANUAL](https://img.shields.io/badge/MANUAL-cyan) | 로그인, 라이선스와 권한 등 직접 확인할 항목 |
| ![INFO](https://img.shields.io/badge/INFO-blue) | 참고 정보 |

점검 스크립트는 영어로만 출력합니다. 점검 결과는 호스트(`Host`), 기본 도구(`Core tools`), Copilot CLI(`GitHub Copilot CLI`), `Azure Container Apps Sandboxes`, `Docker Sandboxes`, 확장 과정용 선택 도구(`Optional (extended track)`) 순으로 표시합니다. 선택 도구는 [mixin 직접 만들기](04-docker-mixins.md#mixin-직접-만들기)에 쓰는 Docker와 Buildx이며, 여기의 `WARN`은 다른 실습을 막지 않습니다. Linux에서는 선택 도구 앞에서 로컬 샌드박스 패키지(`Local sandbox packages`)도 확인합니다. Node.js는 24.x 이상이어야 하며, 이보다 낮으면 `FAIL`로 표시하고 설치 스크립트로 24.x 최신 버전을 설치하도록 안내합니다. Windows에서는 Microsoft Visual C++ 재배포 가능 패키지(x64)가 없으면 `vc-runtime` 항목을 `WARN`으로 표시합니다. 이 패키지가 없으면 Copilot CLI 실습의 `npm run build`가 `ERR_DLOPEN_FAILED` 오류로 실패하므로 다음 "누락된 도구 설치"의 설치 스크립트로 설치합니다. 직접 설치하려면 Microsoft의 [최신 지원 Visual C++ 재배포 가능 패키지](https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist) 페이지에서 x64용 패키지를 내려받습니다. Windows에서 `hypervisor-platform`이 `WARN`이나 `MANUAL`로 표시되면 **Windows 기능 켜기/끄기**(Turn Windows features on or off)를 열고 **Windows 하이퍼바이저 플랫폼**(Windows Hypervisor Platform)이나 **Hyper-V**가 선택되어 있는지 확인합니다. Windows에서 첫 줄에 `[WARN] This terminal runs Windows PowerShell 5.1. The other workshop scripts need PowerShell 7, so run pwsh first.`가 표시되면 `pwsh`를 먼저 실행하지 않고 점검한 것입니다. 스크립트가 PowerShell 7로 점검을 대신 실행했으므로 `powershell7` 항목에는 PowerShell 7 버전이 표시되지만, 터미널은 여전히 Windows PowerShell 5.1이고 여기서는 다른 워크숍 스크립트가 실행되지 않습니다. 참가자 가이드의 [여기서 시작하기](guide.md#여기서-시작하기-github-copilot-앱의-안내-받기)에 있는 "터미널 준비"의 `pwsh`와 나머지 명령을 실행한 뒤 점검을 다시 실행합니다.

WSL에서는 Windows Azure CLI나 Docker Desktop의 `docker`처럼 Windows PATH에 있는 도구가 설치된 것으로 보일 수 있습니다. ACA 실습은 Windows Azure CLI로도 진행할 수 있습니다. Docker Desktop의 WSL 통합이 꺼져 있어도 Docker Desktop의 `docker`가 확장 과정에서 직접 만든 mixin을 Windows의 Docker Desktop에서 빌드할 수 있습니다.

필요하면 도구별 버전을 다음 명령으로 직접 확인합니다. 명령은 한 줄씩 실행하고, 앞의 명령이 끝난 뒤에 다음 명령을 입력합니다. WSL에서는 `az --version`이 실행되는 동안 입력한 내용을 Windows Azure CLI가 읽으므로, 그동안 입력한 명령은 실행되지 않습니다.

```bash
git --version
gh --version
nvm --version
node --version
npm --version
copilot --version
az --version
aca --version
sbx --version
pwsh --version    # Windows
```

### 누락된 도구 설치

다음 스크립트는 대화형 터미널에서 항목마다 승인을 받고 도구를 설치합니다. 다운로드와 시스템 변경 내용을 확인한 뒤 필요한 항목만 승인합니다.

```bash
# zsh/bash
./scripts/install-prerequisites.sh
```

```powershell
# PowerShell
./scripts/install-prerequisites.ps1
```

스크립트가 설치하는 도구는 다음과 같습니다.

| 구분 | 설치 도구 | 설치 방법 |
| --- | --- | --- |
| Windows 호스트 | PowerShell 7.x | Windows에 PowerShell 7이 없으면 WinGet으로 먼저 설치 |
| Windows 호스트 | Microsoft Visual C++ 재배포 가능 패키지(x64) | `vcruntime140.dll`이 없으면 WinGet으로 설치 |
| 기본 도구 | Git, GitHub CLI (`gh`) | Windows: WinGet, macOS: Homebrew, Linux: apt(`gh`는 Ubuntu 저장소의 버전이라 오래된 버전일 수 있음. 실습은 gh 2.46.0으로도 동작함) |
| 기본 도구 | nvm, Node.js 24.x 최신 버전 | Windows: WinGet으로 nvm-windows 2.x 설치, macOS와 Linux: nvm 공식 설치 스크립트 |
| Copilot CLI | GitHub Copilot CLI | Windows: WinGet, macOS와 Linux: 공식 설치 스크립트 |
| Azure Container Apps Sandboxes | Azure CLI, ACA CLI (`aca`) | Azure CLI: Windows WinGet, macOS Homebrew, Linux 공식 설치 스크립트. ACA CLI: 공식 설치 스크립트 |
| Docker Sandboxes | Docker Sandboxes CLI (`sbx`) | Windows: WinGet, macOS: Homebrew, Linux: Docker apt 저장소 |
| Linux 로컬 샌드박스 | bubblewrap, slirp4netns, iptables | apt |

WSL에서는 Docker 설치 스크립트가 `WSL DETECTED`를 출력하고 Windows용 Docker Desktop을 권장한 뒤, Ctrl+C로 중단할 수 있도록 20초 동안 기다립니다. Ctrl+C를 누르지 않습니다. sbx에는 Docker Desktop이 필요하지 않습니다.

zsh/bash에서 설치 뒤 터미널의 `node --version`이 v24.x를 출력하지 않으면 그 터미널에 아직 nvm이 로드되지 않은 것입니다. 열려 있는 터미널을 닫고 저장소 루트에서 새 터미널을 열거나, 열려 있는 각 터미널에서 `source ~/.nvm/nvm.sh`를 실행합니다.

Linux에서 점검 결과의 `kvm`이 `FAIL`(`/dev/kvm exists but is not accessible`)이면 설치 스크립트로는 고쳐지지 않습니다. `sudo usermod -aG kvm "$USER"`를 실행하고 로그아웃했다가 다시 로그인한 뒤 점검을 다시 실행합니다. WSL에서는 로그아웃하는 대신 새 WSL 터미널을 엽니다. 명령을 실행하기 전에 열려 있던 터미널에는 이 권한이 적용되지 않으므로 그 터미널은 닫습니다. nvm 때문에도 터미널을 새로 열어야 한다면 이 명령을 먼저 실행해 터미널을 한 번만 새로 엽니다. 이 권한은 Docker Sandboxes에 필요합니다. Copilot CLI 실습은 이 권한 없이도 실행됩니다.

### 인증과 권한 확인

#### GitHub 로그인 상태 확인

```bash
gh auth status
```

#### Azure 로그인 및 상태 확인

이미 로그인했다면 `az login`은 건너뜁니다.

```bash
az login
az account show
```

#### GitHub Copilot CLI 로그인

이미 로그인했다면 이 명령은 건너뜁니다.

```bash
copilot login
```

Copilot CLI 로그인 상태를 확인합니다. `copilot`을 실행하고, 폴더 신뢰 화면("Confirm folder trust")이 나타나면 이번 세션에서만 신뢰하는 **1. Yes**를 고릅니다. `/user show`를 입력해 `Signed in to https://github.com as <본인-계정>`이 출력되는지 확인한 뒤 `/exit`를 입력합니다. Linux(WSL 포함)에서 사용할 수 있는 키링이 없으면 Copilot CLI가 `copilot login` 뒤에 토큰을 저장하지 못할 수 있습니다. 이때 Copilot CLI는 GitHub CLI 로그인을 대신 사용하므로 `gh` 로그인을 유지합니다.

#### Docker 샌드박스 로그인

이미 로그인했다면 이 명령은 건너뜁니다.

```bash
sbx login
```

`sbx ls`로 Docker Sandboxes 로그인 상태를 확인합니다. 로그인되어 있으면 샌드박스 목록이나 `No sandboxes found`가 출력됩니다. `not signed in to Docker`가 출력되면 `sbx login`을 실행합니다. Linux(WSL 포함)에서 사용할 수 있는 키체인이 없으면 `sbx login`과 `sbx secret set`은 `warning: no keychain detected`를 출력하고, 자격 증명을 파일 권한으로 보호해 디스크에 저장합니다.

#### Azure Container Apps 샌드박스 로그인

Azure Container Apps 샌드박스의 로그인 상태를 확인합니다. ACA CLI는 Azure CLI 로그인을 사용합니다.

```bash
aca auth status
```

ARM이나 Data plane 항목에 ✓가 표시되지 않으면 `aca auth login`을 실행한 뒤 `aca auth status`를 다시 실행합니다. `aca auth login`은 `az login`을 다시 실행하므로, 이 명령을 실행했다면 `az account show`로 선택된 구독을 다시 확인합니다.

## 샘플 다운로드하기

샘플 앱을 내려받아 `workspace` 디렉터리에 저장합니다.

```bash
# zsh/bash
./scripts/download-sample.sh
```

```powershell
# PowerShell
./scripts/download-sample.ps1
```

`workspace`에는 독립 Git 저장소와 기준 커밋, `baseline` 태그를 만듭니다. 원격 저장소는 연결하지 않습니다. 스크립트는 `package.json`과 `LICENSE`를 비롯한 필수 파일이 모두 추출되었는지 확인한 뒤에만 `앱 준비 완료:`로 시작하는 메시지를 출력합니다. 다음 명령으로 상태를 확인합니다.

```bash
git -C workspace status --short
git -C workspace remote -v
git -C workspace rev-parse --verify baseline
```

## 완료 및 다음 단계

### 저장소와 도구

- [ ] 개인 계정에 템플릿으로 저장소를 만들고 복제했습니다.
- [ ] 도구 점검에서 `FAIL` 항목이 없고 Node.js가 24.x 이상입니다.
- [ ] GitHub CLI에서 `gh auth status`로 로그인 상태를 확인했습니다.
- [ ] Copilot CLI에서 `/user show`로 로그인 상태를 확인했습니다.
- [ ] Azure CLI에서 로그인과 구독 상태를 확인했습니다.
- [ ] Docker Sandboxes에서 `sbx ls`로 로그인 상태를 확인했습니다.
- [ ] ACA CLI에서 `aca auth status`로 로그인 상태를 확인했습니다.

### 샘플 준비

- [ ] `workspace/package.json`과 `workspace/LICENSE`가 있습니다.
- [ ] `workspace`의 작업 트리가 깨끗하고 `baseline` 태그가 있으며 원격 저장소는 없습니다.

준비를 마쳤다면 [1. 실습 공통 기준](01-workshop-guidelines.md)으로 이동합니다.
