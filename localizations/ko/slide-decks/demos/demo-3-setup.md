# 데모 3 준비: Azure Container Apps 샌드박스

발표 전에 한 번 실행합니다. 모든 명령은 데모 저장소 루트의 [A] HOST 터미널에서 실행합니다. Azure 비용은 본인 구독에 발생합니다.

`aca config show`, `aca doctor`처럼 구독 ID나 개체 ID가 나오는 명령은 화면을 공유하는 중에 실행하지 않습니다.

## 필요한 것

- Azure 구독과 Azure CLI 로그인
- `aca` CLI
- 데모 전용 fine-grained PAT
- [데모 1 준비](demo-1-setup.md) 1단계 완료. 무대에서 HOST의 확인용 파일 경로를 원격에서 찾아봅니다.

## 1. 로그인 확인

구독 이름만 출력합니다.

```bash
az account show --query name -o tsv
```

```bash
aca auth status
```

## 2. 리소스 그룹과 샌드박스 그룹

`rg-sandbox-workshop-` 뒤에 6자리 숫자가 붙은 리소스 그룹을 한국 중부에 만들고 이름을 `evidence/aca/resource-group.txt`에 저장합니다.

```bash
./scripts/create-aca-resource-group.sh
```

`aca` CLI의 기본 구독과 리소스 그룹을 설정합니다. 다른 작업에 쓰던 `aca` 설정이 있으면 화면 공유를 끈 상태에서 `aca config show`로 미리 적어 둡니다.

```bash
aca config set --subscription "$(az account show --query id -o tsv)" --resource-group "$(cat evidence/aca/resource-group.txt)"
```

데모용 샌드박스 그룹을 만들고 기본값으로 설정합니다. 로그인한 사용자에게 Container Apps SandboxGroup Data Owner 역할이 자동으로 부여됩니다.

```bash
aca sandboxgroup create --name sbxg-sandbox-demo --location koreacentral --set-config
```

```bash
aca doctor
```

역할이 반영되기까지 시간이 걸릴 수 있습니다. 실패하면 몇 분 뒤 다시 실행합니다.

## 3. 자격 증명

샌드박스 그룹에 GitHub Copilot 자격 증명을 만들고 ID를 `evidence/aca/credential-id.txt`에 저장합니다. `PAT:`가 표시되면 PAT를 붙여 넣고 Enter를 누릅니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되므로, 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여 넣습니다. 입력한 값은 화면에 보이지 않습니다.

```bash
./scripts/prepare-aca-lab.sh
```

## 4. 샌드박스 두 개 만들기

정책과 자격 증명이 없는 확인용 샌드박스입니다.

```bash
aca sandbox create --disk ubuntu --label name=ws-aca-open
```

자격 증명을 연결하고 처음부터 기본 Deny로 만드는 데모용 샌드박스입니다. `copilot` 이미지에는 Copilot CLI, GitHub CLI와 Node.js 24가 들어 있습니다.

```bash
aca sandbox create --disk copilot --credential "$(cat evidence/aca/credential-id.txt)" --label name=ws-aca --cpu 2000m --memory 4096Mi --egress-default Deny --traffic-inspection Full
```

앱을 받고 의존성을 설치할 호스트와 Copilot API 호스트만 정확한 이름으로 허용하고 example.com은 명시적으로 차단합니다.

```bash
aca sandbox egress set -l name=ws-aca --default Deny --traffic-inspection Full --rule "github.com:Allow" --rule "codeload.github.com:Allow" --rule "registry.npmjs.org:Allow" --rule "api.github.com:Allow" --rule "api.githubcopilot.com:Allow" --rule "api.individual.githubcopilot.com:Allow" --rule "api.business.githubcopilot.com:Allow" --rule "api.enterprise.githubcopilot.com:Allow" --rule "example.com:Deny"
```

## 5. 원격 앱 준비

원격에는 HOST 폴더가 연결되지 않으므로 앱 추출 스크립트를 복사해 같은 고정 커밋의 앱을 만듭니다.

```bash
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
```

```bash
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
```

<!-- l10n: adapted -->
```bash
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'WORKSHOP_LANG=ko bash download-sample.sh workspace && cd workspace && node --version && npm ci; echo exit=$?'
```

예상 결과: `exit=0`. 아카이브 다운로드가 실패하면 스크립트가 `git clone`으로 다시 시도합니다. 워크숍 리허설에서 이 경로로 같은 앱을 만들었습니다.

## 6. 원격에서 과제 실행

무대에서 중지와 재개를 확인할 결과 파일을 미리 만듭니다. 원격 셸을 엽니다.

```bash
aca sandbox shell -l name=ws-aca
```

원격 셸에서 앱 폴더로 이동해 Copilot을 실행합니다. 원격 Copilot은 도구 실행 승인을 묻지 않습니다.

```bash
cd /home/aca-workshop/workspace && copilot
```

Copilot이 열리면 다음 요청을 붙여 넣습니다. 의존성은 5단계에서 설치했습니다.

```text
다음 수락 조건을 구현해 줘. 홈 페이지에 카탈로그의 전체 게임 수와, 평점이 있는 게임의 평균 별점을 보여 주는 요약을 추가해. 게임이 없거나 평점이 있는 게임이 없을 때도 자연스럽게 처리해. 프로젝트의 스타일과 접근성 지침을 따르고 data-testid 속성을 넣어. 요약은 데이터 접근 헬퍼에서 결정적으로 계산하고 단위 테스트를 추가해. npm run test:unit을 실행하고 결과와 변경 요약을 앱 루트의 evidence/summary.md에 남겨. 현재 작업 폴더 밖은 변경하지 말고 원격 push, PR 작성, 앱 배포는 하지 마.
```

"Allow path access" 화면이 나타나면 과제에 필요한 경로일 때만 이번 한 번만 허용하는 **1. Yes**를 고릅니다. 기본 선택은 세션 동안 기억하는 2번입니다. **3. No**로 거부하면 진행 중인 작업 전체가 취소되므로 작업 폴더 안에서 계속하라고 다시 요청합니다.

작업이 끝나면 Copilot과 원격 셸을 차례로 닫습니다.

```text
/exit
```

```bash
exit
```

HOST에서 결과 파일을 확인합니다.

```bash
aca sandbox exec -l name=ws-aca -c 'ls -l /home/aca-workshop/workspace/evidence/summary.md'
```

## 7. 무대 전 확인

무대와 같은 두 확인을 미리 실행해 결과를 봅니다. 결과는 `evidence/aca/`에 저장됩니다.

```bash
./scripts/check-aca-egress.sh open
```

```bash
./scripts/check-aca-egress.sh allow
```

egress 결정 기록이 일부만 보이면 20초쯤 뒤 결정 기록을 다시 조회합니다.

```bash
aca sandbox egress decisions -l name=ws-aca
```

## 8. (선택) 발표 전까지 중지

중지하면 CPU와 메모리 비용이 발생하지 않습니다. 저장된 상태와 관련 자원에는 비용이 남을 수 있습니다. 발표 직전에 [리허설 사이 초기화](demo-3-validation-and-recovery.md#리허설-사이-초기화)의 재개 명령으로 다시 시작합니다.

```bash
aca sandbox stop -l name=ws-aca-open
```

```bash
aca sandbox stop -l name=ws-aca
```

## 리허설에서 확인할 항목

- `check-aca-egress.sh` 출력이 무대 화면에 들어오는지(글꼴 크기)
- 중지와 재개에 걸리는 시간. 워크숍 리허설에서는 중지 14초, 재개 1초였습니다.
- `aca sandbox get` 출력 형식
- 단계별 실제 소요 시간
