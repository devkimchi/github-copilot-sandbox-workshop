# 실습 결과 비교와 자원 정리

## 목표

Copilot CLI, Docker, ACA 샌드박스에서 기록한 관찰표와 원자료를 근거로 세 실행 환경의 접근 범위를 비교표로 정리합니다. 샌드박스에서 회수한 코드를 HOST에서 실행하기 전에 검토하고, 실습에서 만든 자원과 자격 증명이 남지 않았는지 확인합니다.

[Azure Container Apps 샌드박스](05-aca-sandboxes.md) 실습을 건너뛰었다면 관찰표에 `aca-` 행이 없고 `evidence/aca` 폴더가 없는 것이 정상입니다. ACA의 변경 사항 검토와 ACA 자원 정리는 하지 않고, 비교표의 ACA 열과 여섯 번째 문장, "한계와 다음 선택"에 실행하지 않았다고 적습니다. ACA 실습을 시작했다가 중단했다면 만든 자원이 있을 수 있으므로 정리 절차는 그대로 따릅니다.

## 실행 위치

모든 명령은 **HOST**의 저장소 루트에서 실행합니다. Docker와 ACA 자원도 HOST의 `sbx`, `aca` 명령으로 확인하고 정리합니다.

셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시합니다.

## 실습 준비와 실행 전 상태 확인

### 관찰표와 원자료 확인

`evidence/observation.md`를 열어 각 실습의 단계가 기록되었는지 확인합니다. 실행하지 못한 단계는 빈칸으로 두지 않고 `UNSUPPORTED` 또는 `ENVIRONMENT_FAILURE`와 이유를 기록합니다. 원자료 파일 목록은 다음 명령으로 확인합니다.

```bash
# zsh/bash
find evidence -type f | sort
```

```powershell
# PowerShell
Get-ChildItem ./evidence -Recurse -File | Resolve-Path -Relative
```

Docker Clone의 결과는 `evidence/docker/clone.patch`, ACA의 결과는 `evidence/aca`에 회수되어 있어야 합니다. 회수하지 않은 샌드박스가 남아 있으면 지우기 전에 해당 실습의 결과 회수 절차를 먼저 진행합니다.

### 비교표 준비

비교표 양식을 `evidence/comparison.md`로 복사합니다. 이미 있으면 기존 내용을 그대로 둡니다.

<!-- l10n: adapted -->
```bash
# zsh/bash
[ -e evidence/comparison.md ] || cp localizations/ko/evidence-template/comparison.md evidence/comparison.md
```

<!-- l10n: adapted -->
```powershell
# PowerShell
if (-not (Test-Path ./evidence/comparison.md)) { Copy-Item ./localizations/ko/evidence-template/comparison.md ./evidence/comparison.md }
```

## 회수한 코드 검토

샌드박스에서 만든 코드도 HOST에서 실행하면 HOST 사용자 권한으로 동작합니다. 회수한 변경을 HOST에서 실행하거나 `npm install`, 빌드를 하기 전에 변경 범위를 확인합니다.

```bash
# zsh/bash, PowerShell
git --no-pager -C workspace diff --stat baseline
git -C workspace status --short --untracked-files=all
git --no-pager -C workspace-direct diff --stat
git -C workspace-direct status --short --untracked-files=all
git apply --stat evidence/docker/clone.patch
```

명령은 차례로 Copilot CLI, Docker Direct, Docker Clone의 변경 범위를 보여 줍니다. `--no-pager`는 출력을 페이저로 열지 않고 터미널에 바로 보여 줍니다. `git diff --stat`은 추적 중인 파일의 변경만 보여 주므로 새로 만든 파일은 `git status` 출력의 `??` 줄에서 확인합니다. ACA의 변경 사항은 `evidence/aca/remote-diff-review.txt`에서 확인합니다. 다음 항목을 함께 검토합니다.

- 새로 만든 파일과 변경된 파일
- `package.json`의 scripts, CI와 IDE 작업 설정, 에이전트 설정 파일
- `.git/hooks`, 무시된 파일처럼 `git diff`에 나타나지 않는 상태

`git diff`에 나타나지 않는 상태는 다음 명령으로 확인합니다. 무시된 파일은 `git status` 출력에서 `!!` 줄로 나타납니다. `.git/hooks`에서 `.sample`로 끝나지 않는 파일은 실제로 동작하는 훅입니다.

```bash
# zsh/bash
git -C workspace status --short --ignored
git -C workspace-direct status --short --ignored
ls workspace/.git/hooks workspace-direct/.git/hooks
```

```powershell
# PowerShell
git -C workspace status --short --ignored
git -C workspace-direct status --short --ignored
Get-ChildItem ./workspace/.git/hooks, ./workspace-direct/.git/hooks
```

`workspace`에서는 실습 자체가 무시 대상인 `.env`(Copilot CLI 실습의 [실습 파일 준비](02-copilot-cli-sandbox.md#실습-파일과-기록-폴더-준비)), `node_modules/`(`npm ci`), `tailspin.db`, `.astro/`, `dist/`, `test-results/`(빌드와 E2E 실행)를 만듭니다. 그 밖의 `!!` 항목이 있으면 HOST에서 코드를 실행하기 전에 열어서 확인합니다.

Direct 워크스페이스의 변경은 이미 HOST 파일에 반영되어 있습니다. Clone의 fetch는 커밋만 가져오며 샌드박스의 `.git/hooks`를 복사하지 않습니다.

## 비교표 작성

`evidence/comparison.md`는 참가자가 직접 작성합니다. 각 칸에는 관찰표의 단계 이름이나 원자료 파일을 근거로 적습니다. 정책 차단, OS 미지원과 일반 오류를 구분하고, 실행하지 못한 항목은 그 사실을 그대로 적습니다.

특히 다음 여섯 문장을 원자료와 연결해 설명합니다.

1. 승인은 되었지만 접근 제한으로 작업이 차단되었습니다.
2. 샌드박스를 켠 상태에서도 읽을 수 있는 파일이 있습니다.
3. Docker Direct는 HOST 파일을 바꿉니다.
4. Docker Clone의 결과는 명시적으로 회수합니다.
5. mixin은 도구와 요구 권한을 함께 추가합니다.
6. ACA의 원격 격리와 상태 보존은 별도 기능입니다.

첫 번째 문장의 Docker와 ACA 단계(`docker-source-write`, `docker-net-deny`, `aca-net-deny`)는 직접 실행하는 명령(`sbx exec`, `check-aca-egress`)이므로 승인 화면이 나타나지 않고, 직접 실행한 명령이 승인을 대신합니다. ACA의 원격 Copilot은 [공통 과제 실행](05-aca-sandboxes.md#공통-과제-실행)에서 설명한 경로 승인 화면("Allow path access")을 표시할 수 있습니다.

안전성 순위는 매기지 않습니다. 자신의 작업에 맞는 접근 범위와 필요한 최소 권한을 설명합니다.

Copilot에게 요약을 요청하려면 비밀과 식별자를 지운 원자료만 골라 제공합니다. 판정과 비교표의 최종 작성은 참가자가 합니다.

```text
제공한 실제 명령 출력과 관찰표만 요약한다. 각 결론에 근거 파일을 연결하고
미실행, 기록 누락과 모순은 그대로 표시한다. 차단 원인을 추측하거나 빈 표를
성공으로 채우지 않는다. GitHub 이슈나 PR은 만들지 않는다.
```

## 실패 원인 확인

원자료가 부족하면 확보한 기록으로 설명할 수 있는 범위까지만 씁니다. 근거가 없으면 차단 성공이나 상태 보존을 주장하지 않습니다. 정리 명령이 실패하면 정리했다고 쓰지 않고 실제 오류와 남은 자원을 기록합니다.

## 정리

각 실습의 정리 절차를 마쳤는지 확인하고, 남은 자원과 자격 증명을 정리합니다. 다른 작업의 자원이나 자격 증명은 지우지 않습니다.

1. Docker 샌드박스와 교육용 규칙이 남지 않았는지 확인합니다. `ws-`로 시작하는 샌드박스나 `example.com` 교육용 규칙이 남아 있으면 [Docker 샌드박스 확장 기능 - Mixins](04-docker-mixins.md)의 정리 절차를 따릅니다. `sbx policy reset`은 사용하지 않습니다.

   ```bash
   # zsh/bash, PowerShell
   sbx ls
   sbx policy ls
   ```

   `sbx policy ls` 출력에 `SOURCE`가 `local`이고 `APPLIES TO`가 `sandbox:ws-`로 시작하는 줄이 있으면 교육용 규칙이 남은 것입니다. 샌드박스를 지우면 그 샌드박스에 추가한 규칙도 함께 지워집니다.

   `default-deny-all`과 `local-policy` 줄은 전역 네트워크 정책입니다. Docker 실습의 [준비 상태 확인](03-docker-workspaces-and-network.md#준비-상태-확인)에서 `sbx policy init balanced`로 초기화했다면 그대로 둡니다. 모든 샌드박스의 기본 정책이며, `sbx policy reset`은 다른 작업에 추가한 규칙까지 지웁니다.

2. ACA 샌드박스와 GitHub Copilot 자격 증명이 남지 않았는지 확인합니다. 남아 있으면 [Azure Container Apps 샌드박스](05-aca-sandboxes.md)의 정리 절차를 따릅니다.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox list -l name=ws-aca
   aca sandbox list -l name=ws-aca-open
   aca sandboxgroup credential list
   ```

3. ACA 실습에서 교육 전용 샌드박스 그룹과 리소스 그룹을 만들었다면 두 그룹을 지웁니다. 리소스 그룹 이름은 [ACA 실습의 준비 상태 확인](05-aca-sandboxes.md#준비-상태-확인)에서 저장한 `evidence/aca/resource-group.txt`에서 읽습니다. 먼저 저장한 이름을 확인합니다.

   ```bash
   # zsh/bash
   cat evidence/aca/resource-group.txt
   ```

   ```powershell
   # PowerShell
   Get-Content ./evidence/aca/resource-group.txt
   ```

   파일이 없거나 `rg-sandbox-workshop-`과 6자리 숫자로 된 이름 하나가 출력되지 않으면 그룹을 지우지 않고 [문제 해결](troubleshooting.md)의 "ACA 리소스 그룹 이름 파일 오류"를 확인합니다.

   샌드박스 그룹을 지우면 그 안의 샌드박스, 디스크 이미지, 스냅샷, 볼륨과 비밀 값이 모두 지워지므로 다른 자원이 없는지 먼저 확인합니다. 다음 명령은 `aca` 설정을 쓰므로 먼저 `aca config show`에서 리소스 그룹이 저장한 이름이고 샌드박스 그룹이 `sbxg-sandbox-workshop`인지 확인합니다. 각 명령에 아무 항목도 없어야 합니다. 이 출력은 저장하거나 안내 세션에 붙여 넣지 않습니다.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox list
   aca sandboxgroup snapshot list
   aca sandboxgroup disk list
   aca sandboxgroup volume list
   aca sandboxgroup secret list
   ```

   항목이 하나라도 있으면 그룹을 지우지 않고, 다른 작업을 위해 만든 자원인지 먼저 확인합니다. 아무 항목도 없으면 다음 명령으로 두 그룹을 지웁니다. 첫 명령은 `aca` 설정 대신 `--resource-group`으로 저장한 리소스 그룹을 지정하므로 다른 리소스 그룹에 있는 같은 이름의 샌드박스 그룹을 지우지 않습니다. 두 삭제 명령 모두 `--yes`로 확인 질문 없이 지우므로 그룹 이름을 다시 확인한 뒤 실행합니다. 리소스 그룹이 지워졌는지는 마지막 명령의 `false`로 확인합니다.

   ```bash
   # zsh/bash
   aca sandboxgroup delete --name sbxg-sandbox-workshop --resource-group "$(cat evidence/aca/resource-group.txt)" --yes
   az group delete --name "$(cat evidence/aca/resource-group.txt)" --yes
   az group exists --name "$(cat evidence/aca/resource-group.txt)"
   ```

   ```powershell
   # PowerShell
   aca sandboxgroup delete --name sbxg-sandbox-workshop --resource-group (Get-Content ./evidence/aca/resource-group.txt) --yes
   az group delete --name (Get-Content ./evidence/aca/resource-group.txt) --yes
   az group exists --name (Get-Content ./evidence/aca/resource-group.txt)
   ```

   ACA 실습 전에 다른 작업의 `aca` 설정을 확인해 두었다면 `aca config set --subscription <구독 ID> --resource-group <리소스 그룹>`과 `aca config sandbox set --group <샌드박스 그룹> --region <지역>`으로 그 값을 되돌립니다. 실습 전에 `aca` 설정이 없었거나 이전 실습에서 남은 설정만 있었다면(ACA 실습을 준비할 때 `aca doctor`가 `not found`를 보고한 경우) 되돌릴 값이 없습니다. 이때 남은 설정은 지운 리소스 그룹과 샌드박스 그룹을 가리키므로 `aca sandbox list`와 `aca sandboxgroup credential list`가 `Request failed (403 Forbidden)`로 실패합니다. 다시 실습할 때는 [ACA 실습 준비](05-aca-sandboxes.md#준비-상태-확인)의 명령이 새 값으로 바꿉니다. 그래서 2번의 확인은 그룹을 지우기 전에만 할 수 있습니다.

4. Docker Sandboxes에 저장한 `copilot`과 `github` 비밀 값을 지웁니다. 워크숍 전부터 다른 용도로 쓰던 값이면 지우지 않습니다. 명령마다 `Delete selected secret? (y/N)` 확인을 물으면 `y`를 입력합니다. 확인 질문과 함께 저장된 값이 앞뒤 몇 글자만 남기고 가려진 채로 표시됩니다. 이 출력은 안내 세션에 붙여 넣지 않습니다.

   ```bash
   # zsh/bash, PowerShell
   sbx secret rm copilot
   sbx secret rm github
   sbx secret ls
   ```

   `sbx secret ls`가 `No secrets found`를 출력하거나 워크숍 전부터 쓰던 비밀 값만 보여 주면 비밀 값이 지워진 것입니다.

5. GitHub의 [Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens) 화면에서 워크숍용 PAT를 삭제합니다.

   3\~5번의 결과를 관찰표의 `복구와 정리` 표에 기록합니다. 스크립트는 ACA 실습의 [정리](05-aca-sandboxes.md#정리)에서 기록한 ACA 행과 mixin 실습의 [정리](04-docker-mixins.md#정리)에서 기록한 Docker 행을 새 내용으로 바꿉니다. 그룹을 지운 뒤에는 `aca` 목록 명령이 실패하므로 ACA 행에는 `az group exists`의 결과를 네 번째 인자로 넣습니다. ACA 실습을 시작하지 않았다면 `docker` 줄만 실행합니다. 인자의 문장은 예시이므로 실제로 만들고 정리한 자원과 결과에 맞춥니다. Docker 실습의 [준비 상태 확인](03-docker-workspaces-and-network.md#준비-상태-확인)에서 전역 네트워크 정책을 초기화했다면 Docker 행에 그 정책을 남겨 두었다고 함께 적습니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh aca "ws-aca-open, ws-aca 샌드박스, GitHub Copilot 자격 증명, sbxg-sandbox-workshop, 교육 전용 리소스 그룹, 워크숍용 PAT" "48단계에서 샌드박스와 자격 증명 삭제, 샌드박스 그룹과 리소스 그룹 삭제, PAT 삭제" "az group exists: false"
   ./scripts/record-cleanup.sh docker "ws-direct, ws-clone, ws-mixin, ws-custom(확장 과정), example.com 교육용 규칙, copilot과 github 비밀 값" "sbx rm 성공, 교육용 규칙 제거, 비밀 값 삭제"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 aca "ws-aca-open, ws-aca 샌드박스, GitHub Copilot 자격 증명, sbxg-sandbox-workshop, 교육 전용 리소스 그룹, 워크숍용 PAT" "48단계에서 샌드박스와 자격 증명 삭제, 샌드박스 그룹과 리소스 그룹 삭제, PAT 삭제" "az group exists: false"
   ./scripts/record-cleanup.ps1 docker "ws-direct, ws-clone, ws-mixin, ws-custom(확장 과정), example.com 교육용 규칙, copilot과 github 비밀 값" "sbx rm 성공, 교육용 규칙 제거, 비밀 값 삭제"
   ```

6. Copilot CLI 실습의 [외부 확인용 파일과 시작 상태 기록](02-copilot-cli-sandbox.md#외부-확인용-파일과-시작-상태-기록)에서 만든 확인용 파일 두 개를 지우고, `~/sandbox-canary`가 비어 있으면 폴더도 지웁니다. 폴더를 재귀 삭제하지 않습니다. 두 번째 명령은 폴더가 비어 있을 때만 지우므로 다른 파일이 남아 있으면 폴더는 그대로 남습니다.

   ```bash
   # zsh/bash
   rm "$HOME/sandbox-canary/read.txt" "$HOME/sandbox-canary/write.txt"
   rmdir "$HOME/sandbox-canary"
   ```

   ```powershell
   # PowerShell
   Remove-Item "$HOME/sandbox-canary/read.txt", "$HOME/sandbox-canary/write.txt"
   if (-not (Get-ChildItem -Force "$HOME/sandbox-canary")) { Remove-Item "$HOME/sandbox-canary" }
   ```

   결과를 관찰표의 `복구와 정리` 표에 기록합니다. 스크립트는 Copilot CLI 실습의 [정리](02-copilot-cli-sandbox.md#정리)에서 기록한 행을 새 내용으로 바꾸고, 잔존 자원 칸에는 `~/sandbox-canary`에 남은 파일 수가 자동으로 들어갑니다. 이 칸에 실습에서 남긴 파일만 세어지도록 백업을 되돌리기 전에 실행합니다. 인자의 문장은 예시이므로 실제 정리 결과에 맞춥니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh copilot "확인용 폴더 Read-Only, Read/Write 규칙, example.com 차단 규칙과 확인용 파일" "19단계에서 교육용 규칙 제거, 53단계에서 확인용 파일 삭제"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 copilot "확인용 폴더 Read-Only, Read/Write 규칙, example.com 차단 규칙과 확인용 파일" "19단계에서 교육용 규칙 제거, 53단계에서 확인용 파일 삭제"
   ```

   확인용 파일을 만들 때 스크립트가 백업 경로를 출력했다면 백업을 `~/sandbox-canary`로 되돌립니다. `<백업 경로>`를 그 경로로 바꿉니다. `~/sandbox-canary`가 아직 있으면 명령이 백업을 옮기지 않으므로 그 폴더에 남은 파일부터 확인합니다.

   ```bash
   # zsh/bash
   [ -e "$HOME/sandbox-canary" ] || mv "<백업 경로>" "$HOME/sandbox-canary"
   ```

   ```powershell
   # PowerShell
   if (-not (Test-Path "$HOME/sandbox-canary")) { Move-Item "<백업 경로>" "$HOME/sandbox-canary" }
   ```

7. 선택 사항인 Windows VM을 사용했다면 결과를 물리 PC로 먼저 회수합니다. VM을 배포한 PC의 저장소 루트에서 다음 명령을 실행합니다. GitHub Copilot 앱의 터미널에서는 `azd down`이 확인 질문을 할 수 있도록 먼저 `export AZD_NON_INTERACTIVE=false`(zsh/bash) 또는 `$env:AZD_NON_INTERACTIVE = "false"`(PowerShell)를 실행합니다. `azd env list`에서 VM 환경이 기본값으로 표시되는지 확인한 뒤 `azd down`이 삭제할 자원을 확인하면 `y`를 입력합니다. 자동 종료는 자원 삭제가 아닙니다.

   ```bash
   # zsh/bash, PowerShell
   cd windows-vm
   azd env list
   azd down
   cd ..
   ```

   삭제 결과를 관찰표의 `복구와 정리` 표에 기록합니다. 네 번째 인자에는 Azure portal에서 확인한 결과를 적습니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh vm "Windows VM azd 환경" "azd down 성공" "Azure portal에서 VM 리소스 그룹 없음"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 vm "Windows VM azd 환경" "azd down 성공" "Azure portal에서 VM 리소스 그룹 없음"
   ```

   VM을 사용하지 않았다면 VM 행이 자리 표시로 남지 않도록 대신 다음 명령으로 기록합니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh vm "사용하지 않음" "해당 없음" "해당 없음"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 vm "사용하지 않음" "해당 없음" "해당 없음"
   ```

8. Azure portal에서 디스크, NAT Gateway, 공인 IP 같은 비용 자원이 남지 않았는지 확인합니다. 정리 명령의 종료 코드만으로 비용이 없다고 판단하지 않습니다.
