# 실습용 Windows VM 준비

개인 PC 대신 사용할 Windows VM을 Azure에 만듭니다.

## VM 기본 구성

| 항목 | 기본값 |
| --- | --- |
| VM 크기 | `Standard_D8s_v5` |
| 운영체제 | Windows 11 Enterprise Gen2 (`win11-26h2-ent`) |
| 이미지 버전 | 배포 시점의 최신 버전(`latest`) |
| OS 디스크 | 256 GiB Premium SSD |
| 관리자 계정 | `workshopuser` |
| 보안 | Trusted Launch, Secure Boot, vTPM |
| 접속 | Azure Bastion Developer. VM에 공인 IP를 할당하지 않음 |
| 외부 통신 | NAT Gateway와 전용 Standard 공인 IP |
| 자동 종료 | 매일 한국 시간 00:00에 할당 취소. 자원은 삭제하지 않음 |

## 사전 준비 사항

- [Azure Developer CLI](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd)
- Windows: [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows)

## Windows VM 프로비저닝

GitHub Copilot 앱의 터미널에서 명령을 실행한다면 다음 명령을 먼저 실행합니다. Windows에서는 앱의 터미널이 Windows PowerShell 5.1로 열리므로 그 전에 `pwsh`를 실행하고 `$PSVersionTable.PSVersion`이 7.x인지 확인합니다. Azure Developer CLI(`azd`)의 일부 버전은 앱의 터미널을 AI 에이전트 환경으로 인식해 질문 없이 실행하므로, `azd up`이 필요한 정보를 묻는 대신 오류로 멈춥니다.

```bash
# zsh/bash
export AZD_NON_INTERACTIVE=false
```

```powershell
# PowerShell
$env:AZD_NON_INTERACTIVE = "false"
```

아래 명령어를 실행해 Windows VM을 Azure에 프로비저닝합니다.

```bash
cd ./windows-vm
azd auth login
azd up
```

프롬프트를 따라 필요한 정보를 입력합니다.

## Windows VM 도구 설치

배포가 끝나면 Azure Portal에서 해당 VM의 **연결 > Bastion**을 선택합니다. 기본 관리자 계정은 `workshopuser`이며, 암호는 배포할 때 입력한 값을 사용합니다.

VM에 로그인한 뒤 **관리자 권한으로 PowerShell**을 열고 아래 스크립트를 실행합니다.

설치 스크립트는 기본적으로 영어로 출력합니다. 한국어로 출력하려면 설치 스크립트보다 먼저 다음 명령을 실행합니다. 첫 줄은 `WORKSHOP_LANG` 사용자 환경 변수를 저장해 재부팅한 뒤에도 한국어로 출력하게 하고, 둘째 줄은 지금 연 PowerShell 창에 바로 적용합니다.

<!-- l10n: added -->
```powershell
[Environment]::SetEnvironmentVariable('WORKSHOP_LANG', 'ko', 'User')
$env:WORKSHOP_LANG = 'ko'
```

```powershell
& "$HOME/scripts/install-vm-tools.ps1"
```

또는 `-Yes` 스위치를 이용해 확인 절차 없이 바로 실행합니다.

```powershell
& "$HOME/scripts/install-vm-tools.ps1" -Yes
```

설치 과정에서 Windows VM을 몇 차례 재부팅할 수 있습니다. 화면 지시에 따라 재부팅하고 다시 `install-vm-tools.ps1` 스크립트를 실행합니다.

### 설치 도구 목록

스크립트는 다음 도구를 순서대로 설치합니다.

| 그룹 | 도구 및 구성 요소 |
| --- | --- |
| 공통 개발 환경 | Git, GitHub CLI, nvm-windows, PowerShell, Microsoft Visual C++ 재배포 가능 패키지(x64, `vcruntime140.dll`이 없을 때), Node.js 24.x |
| Copilot CLI | Copilot CLI |
| GitHub Copilot 앱 | GitHub Copilot 앱(현재 사용자 범위로 설치) |
| Azure Container Apps Sandboxes | Azure CLI, ACA CLI |
| Docker Sandboxes | Windows Hypervisor Platform (`-EnableHypervisorPlatform` 지정 시 활성화), `sbx` (Docker Sandboxes CLI) |
| Docker Desktop 및 Linux 개발 환경 | WSL2, Ubuntu, Docker Desktop |

설치가 끝난 후 아래 명령어를 실행해 설치된 도구를 확인합니다. GitHub Copilot 앱은 데스크톱 앱이므로 WinGet 설치 목록에서 확인하고, Visual C++ 재배포 가능 패키지는 `vcruntime140.dll` 파일이 있는지(`True`) 확인합니다.

```powershell
git --version
gh --version
pwsh --version
Test-Path "$env:WINDIR/System32/vcruntime140.dll"
nvm --version
node --version
npm --version
copilot --version
winget list --id GitHub.CopilotApp --exact --source winget
az --version
aca --version
sbx --version
wsl --version
docker --version
```
