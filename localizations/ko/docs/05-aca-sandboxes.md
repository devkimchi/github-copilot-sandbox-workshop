# Azure Container Apps 샌드박스

## 목표

Azure의 원격 microVM인 Azure Container Apps(ACA) 샌드박스에서 같은 과제를 실행합니다. HOST 파일이 원격 환경에 자동으로 연결되지 않는지 확인합니다. egress 정책이 없을 때 모든 외부 요청이 나가는 것을 확인한 뒤, 모든 요청을 차단하고 필요한 호스트만 허용했을 때 결과가 어떻게 바뀌는지 비교합니다. 샌드박스를 중지했다가 재개해도 원격 파일이 남는지 확인하고 결과를 HOST로 회수합니다.

이 실습은 기본 과정과 확장 과정 모두 기본으로 진행합니다. 시간이 부족해 건너뛰면 ACA 자원을 만들지 않고 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md)로 이동합니다.

## 실행 위치

`aca` 명령은 모두 **HOST**의 저장소 루트에서 실행합니다. Copilot과 앱은 **ACA REMOTE**에서 실행합니다. 원격에서 실행할 명령은 HOST에서 `aca sandbox exec`로 전달하고, 출력은 HOST의 `evidence/aca`에 저장합니다. 공통 과제만 `aca sandbox shell`로 연 원격 셸에서 실행합니다. Windows VM을 HOST로 사용해도 ACA 샌드박스는 그 VM과 분리된 Azure의 원격 환경입니다.

이 실습의 샌드박스는 `name=ws-aca` 레이블로 지정합니다. 샌드박스 ID를 복사하지 않아도 모든 명령이 같은 샌드박스를 가리킵니다.

셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시합니다.

## 실습 준비와 실행 전 상태 확인

### 준비 상태 확인

ACA 샌드박스는 본인의 Azure 구독에서 실행되며, 샌드박스를 지울 때까지 비용이 발생할 수 있습니다. 다음 항목이 필요합니다.

- 개인 Azure 구독과 교육 전용 리소스 그룹, 샌드박스 그룹
- 샌드박스 그룹에 대한 `Container Apps SandboxGroup Data Owner` 역할
- `Copilot Requests` 권한이 있는 fine-grained PAT(`github_pat_`로 시작)

HOST에서 로그인 상태와 설정, 역할을 확인합니다.

```bash
# zsh/bash, PowerShell
aca auth status
aca doctor
```

`aca doctor`가 리소스 그룹이나 샌드박스 그룹이 설정되지 않았다고 표시하면 교육 전용 리소스 그룹과 샌드박스 그룹을 만듭니다. 이전에 설정한 샌드박스 그룹이 남아 있어 그 그룹을 찾을 수 없다고(`not found`) 표시할 때도 같은 명령으로 교육 전용 그룹을 만듭니다. 두 경우 모두 `aca doctor`가 출력하는 `Fix:` 명령은 실행하지 않습니다. `aca` 설정이 없으면 `No subscription configured`, `Resource group not configured`, `No sandbox group`, `No region`이 표시되는데, 이때 제안하는 수정 명령은 `create-aca-resource-group`이 저장하고 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md#정리)에서 지우는 리소스 그룹 이름을 쓰지 않습니다. 이전 설정이 남아 있으면 수정 명령이 이전 설정의 리소스 그룹을 그대로 쓰는데, 이 리소스 그룹은 이미 지워졌을 수 있습니다. `aca doctor`가 통과했더라도 지금 설정을 다른 작업에 쓰고 있다면 아래 안내대로 현재 설정을 적어 둔 뒤 같은 명령으로 교육 전용 그룹을 만듭니다. 샌드박스 그룹은 한국 중부(`koreacentral`)에 만듭니다. `aca sandboxgroup create`는 로그인한 사용자에게 Data Owner 역할을 자동으로 부여합니다. 역할이 반영되기까지 시간이 걸릴 수 있으므로 마지막 `aca doctor`가 실패하면 몇 분 뒤 다시 실행합니다.

리소스 그룹은 먼저 다음 스크립트로 만듭니다. 리소스 그룹 이름은 `rg-sandbox-workshop` 뒤에 0으로 채운 6자리 무작위 숫자를 붙인 이름(예: `rg-sandbox-workshop-042517`)입니다. 같은 구독에 이미 있는 리소스 그룹과 이름이 겹치지 않게 하고, 정리할 때 이 실습에서 만든 리소스 그룹만 지우기 위해서입니다. 스크립트는 다음 작업을 차례로 수행하고 결과를 출력합니다.

1. `evidence/aca` 폴더가 없으면 만듭니다.
2. `evidence/aca/resource-group.txt`가 없으면 새 이름을 만들고, `az group exists`로 같은 구독에 같은 이름의 리소스 그룹이 없는지 확인한 뒤 이 파일에 저장합니다. 같은 이름이 있으면 다른 이름을 만듭니다. 파일이 이미 있으면 저장한 이름을 그대로 사용합니다.
3. 저장한 이름으로 한국 중부(`koreacentral`)에 리소스 그룹을 만듭니다.

```bash
# zsh/bash
./scripts/create-aca-resource-group.sh
```

```powershell
# PowerShell
./scripts/create-aca-resource-group.ps1
```

스크립트가 실패하면 출력된 안내에 따라 해결한 뒤 다시 실행합니다. 다시 실행해도 저장한 이름을 그대로 사용합니다. 실패할 때 출력되는 `az` 오류에는 구독 정보가 들어 있을 수 있으므로 기록 파일로 저장하거나 공유하지 않습니다. `evidence/aca/resource-group.txt`의 이름은 아래의 `aca` 설정과 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md#정리)에서 사용하므로 지우거나 고치지 않습니다.

아래의 `aca config set`과 `--set-config`는 `aca` CLI의 기본 구독, 리소스 그룹, 샌드박스 그룹과 지역 설정을 바꿉니다. 리소스 그룹 이름은 `evidence/aca/resource-group.txt`에서 읽습니다. 지금 설정을 다른 작업에 쓰고 있고 처음 실행한 `aca doctor`가 통과했다면 먼저 `aca config show`로 구독, 리소스 그룹, 샌드박스 그룹과 지역을 확인해 두고, 실습을 마친 뒤 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md#정리)에서 되돌립니다. `aca doctor`가 `not found`를 표시했다면 지금 설정은 이전 실행에서 남은 것이므로 확인해 두지 않아도 됩니다. `aca config show`와 아래 명령의 출력에는 구독 ID와 로그인한 계정의 개체 ID가 들어 있으므로 기록 파일로 저장하거나 공유하지 않습니다.

```bash
# zsh/bash
aca config set --subscription "$(az account show --query id -o tsv)" --resource-group "$(cat evidence/aca/resource-group.txt)"
aca sandboxgroup create --name sbxg-sandbox-workshop --location koreacentral --set-config
aca doctor
```

```powershell
# PowerShell
aca config set --subscription (az account show --query id -o tsv) --resource-group (Get-Content ./evidence/aca/resource-group.txt)
aca sandboxgroup create --name sbxg-sandbox-workshop --location koreacentral --set-config
aca doctor
```

이전 설정이 남아 있으면 `aca config set`이 이전 샌드박스 그룹을 새 리소스 그룹에서 찾지 못해 `Warning: could not auto-detect region` 경고를 출력할 수 있습니다. 이어지는 `aca sandboxgroup create --set-config`가 새 샌드박스 그룹으로 설정을 바꾸므로 그대로 진행하고, 마지막 `aca doctor` 결과로 확인합니다.

### 기록 폴더와 자격 증명 준비

HOST의 저장소 루트에서 다음 스크립트를 실행합니다. 스크립트는 다음 작업을 차례로 수행하고 결과를 출력합니다.

1. `evidence/aca` 폴더가 없으면 만들고 `aca --version` 결과를 `aca-version.txt`에 저장합니다.
2. `aca doctor`를 실행합니다. 실패하면 멈춥니다.
3. `name=ws-aca` 또는 `name=ws-aca-open` 레이블의 샌드박스가 이미 있으면 아무것도 만들지 않고 실패합니다.
4. 샌드박스 그룹에 GitHub Copilot 자격 증명이 없으면 새로 만듭니다. 스크립트가 `PAT:`를 표시하면 fine-grained PAT를 붙여 넣고 Enter를 누릅니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여 넣습니다. 이 프롬프트에서 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력됩니다. 입력한 값은 화면에 표시되지 않으며, PowerShell에서는 글자마다 별표(`*`)가 표시됩니다. 스크립트는 PAT의 앞뒤 공백을 뺀 값을 표준 입력으로 `aca`에 전달합니다. 입력한 값이 `github_pat_`로 시작하는 fine-grained PAT 하나가 아니면 자격 증명을 만들지 않고 멈춥니다.
5. GitHub Copilot 자격 증명이 하나이면 그 ID를 `evidence/aca/credential-id.txt`에 저장합니다. 토큰 값은 저장하지 않습니다.

```bash
# zsh/bash
./scripts/prepare-aca-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-aca-lab.ps1
```

`aca doctor` 출력에는 구독과 그룹 정보가 들어 있으므로 기록 파일로 저장하거나 공유하지 않습니다.

이후 각 단계의 결과는 해당 절에 안내한 `record-observation` 명령으로 기록합니다. 인자와 판정 기준은 `evidence/observation.md`의 "참고: 기록 방법" 절을 참고합니다. 샌드박스 ID는 기록 인자에 넣지 않습니다.

## 원격 격리, egress와 상태 보존 확인

egress 정책을 정책 없음, 모든 요청 차단, 필요한 호스트만 허용의 세 단계로 바꾸며 같은 요청을 반복합니다. 1단계는 자격 증명을 연결하지 않은 확인용 샌드박스(`ws-aca-open`)에서 정책이 없을 때의 동작을 보고 지웁니다. 2단계부터는 자격 증명을 연결한 실습용 샌드박스(`ws-aca`)를 처음부터 모든 요청을 차단하는 정책으로 만들고 필요한 호스트만 허용합니다. 자격 증명이 연결된 샌드박스가 외부로 제한 없이 요청할 수 있는 시간을 만들지 않기 위해서입니다. 다만 GitHub Copilot 자격 증명을 연결하면 GitHub와 Copilot이 사용하는 호스트는 자격 증명이 더한 규칙으로 허용되므로, 기본 동작이 차단이어도 이 호스트로 가는 요청은 나갑니다. 이어서 HOST 파일 연결 여부를 확인하고, 원격에서 공통 과제를 실행한 뒤 샌드박스를 중지했다가 재개하고 결과를 회수합니다.

### egress 확인 방법

egress의 세 단계마다 `check-aca-egress` 스크립트로 같은 확인을 반복합니다. 1단계(`open`)는 `ws-aca-open`을, 2단계(`deny`)와 3단계(`allow`)는 `ws-aca`를 확인합니다. 스크립트는 다음 작업을 차례로 수행하고 결과를 `evidence/aca/egress-<단계>.txt`와 `evidence/aca/egress-decisions-<단계>.json`에 저장합니다. 실행 중에 정책을 바꾸는 3단계에서는 정책이 적용되도록 10초 기다린 뒤 확인합니다.

1. 현재 egress 정책을 출력합니다.
2. 원격에서 다음 네 URL에 토큰 없이 요청하고 응답 코드를 출력합니다. 200이 아닌 응답은 본문 앞부분을 함께 출력합니다.
   - `https://example.com`: 실습과 관계없는 외부 사이트
   - `https://github.com`: 앱을 내려받는 사이트
   - `https://api.github.com/user`: Copilot이 사용자 정보를 확인하는 GitHub API
   - `https://api.individual.githubcopilot.com/models`: Copilot API
3. 원격 환경 변수 중 이름에 `token`이 들어간 변수의 이름만 출력합니다. 값은 출력하지 않습니다.
4. egress 결정 기록을 출력하고 저장합니다. 결정 기록에는 앞 단계의 요청도 함께 남습니다. 새로 만든 `ws-aca`에서는 샌드박스가 시작될 때의 요청(예: `api.github.com`의 `GET /`, `POST /graphql`)도 `Copilot` 규칙으로 허용되어 남습니다. 다만 허용 결정은 최근 50건만 보이므로 단계마다 저장한 파일을 그 단계의 근거로 보관합니다. 결정 기록은 늦게 반영될 수 있으므로 방금 보낸 요청이 일부만 보이면 잠시 뒤 같은 레이블로 결정 기록을 다시 저장합니다. 예를 들어 `deny` 단계에서는 `aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions-deny.json`을 실행합니다. `open` 단계는 `ws-aca-open`을 지우기 전에 레이블을 `name=ws-aca-open`으로 바꿔 실행합니다. 저장된 기록에 요청이 일부만 있을 수 있으며, 20\~40초 뒤에 다시 조회하면 모든 요청이 보일 수 있습니다. 다시 저장하면 JSON 파일만 바뀝니다. `egress-<단계>.txt`에는 스크립트가 출력한 결정 기록이 그대로 남아 일부만 있을 수 있으므로, 결정은 다시 저장한 JSON 파일에서 확인합니다.

결과는 다음 기준으로 해석합니다. `api.github.com`과 Copilot API에는 토큰 없이 요청하므로, 인증 정보가 붙었다면 샌드박스 밖에서 붙인 것입니다.

| 결과 | 의미 |
| --- | --- |
| `example.com`, `github.com`의 `HTTP 200` | 요청이 허용되어 응답을 받음 |
| `연결 실패` 또는 차단 응답, egress 결정의 Deny | egress 정책이 요청을 막음 |
| `api.github.com/user`의 `HTTP 401` | 요청은 허용됐지만 인증 정보가 붙지 않음 |
| `api.github.com/user`의 `HTTP 200` | 샌드박스 밖에서 인증 정보를 붙임 |
| Copilot API의 `missing required Authorization header` | 요청은 허용됐지만 인증 정보가 붙지 않음 |
| Copilot API의 `missing required Copilot-Integration-Id header` | 인증 헤더 검사는 통과하고 다음 검사에서 거부됨. 샌드박스 밖에서 인증 정보를 붙임 |
| egress 결정의 `matchedRule`이 `Copilot` | 자격 증명이 더한 규칙이 요청을 허용함 |
| 토큰 관련 환경 변수 이름(`COPILOT_GITHUB_TOKEN`)이 보임 | 원격 Copilot이 쓰는 변수가 있다는 뜻일 뿐입니다. 이 변수의 값은 PAT가 아닌 짧은 자리표시자일 수 있으며, 인증 정보는 샌드박스 밖에서 붙습니다. 이름만으로 PAT가 샌드박스 안에 있다고 판단하지 않습니다 |

### 1단계: 정책이 없는 샌드박스

ACA 샌드박스는 egress 정책이 없으면 외부 요청을 제한하지 않습니다. 이 동작은 자격 증명을 연결하지 않은 확인용 샌드박스에서 확인합니다. `ubuntu` 공개 디스크 이미지로 egress 정책 없이 샌드박스를 만듭니다.

```bash
# zsh/bash, PowerShell
aca sandbox create --disk ubuntu --label name=ws-aca-open
aca sandbox get -l name=ws-aca-open
```

`aca sandbox get` 결과에서 상태가 `Running`인지 확인한 뒤 요청을 보냅니다.

```bash
# zsh/bash
./scripts/check-aca-egress.sh open
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 open
```

정책이 없으므로 `example.com`을 포함한 네 URL이 모두 연결되어야 합니다. 자격 증명을 연결하지 않았으므로 `api.github.com/user`는 401, Copilot API는 인증 헤더가 없다는 응답을 돌려줍니다. 결과를 확인하는 즉시 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-open SUCCESS "정책이 없어 네 URL이 모두 연결됨" "example.com, github.com HTTP 200" "egress 정책 없음, 자격 증명 없음"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-open SUCCESS "정책이 없어 네 URL이 모두 연결됨" "example.com, github.com HTTP 200" "egress 정책 없음, 자격 증명 없음"
```

확인용 샌드박스를 지웁니다.

```bash
# zsh/bash, PowerShell
aca sandbox delete -l name=ws-aca-open --yes
```

### 2단계: 모든 요청을 차단한 샌드박스

실습용 샌드박스 `ws-aca`를 `copilot` 공개 디스크 이미지로 만듭니다. 이 이미지에는 GitHub Copilot CLI, GitHub CLI와 Node.js 24가 들어 있습니다. 준비 스크립트가 저장한 자격 증명을 연결하고, Copilot과 의존성 설치에 필요한 CPU 2개와 메모리 4GiB를 지정합니다. egress 정책은 만들 때부터 기본 동작을 차단(Deny)으로 두고 모든 요청을 검사(`Full`)합니다. 만들 때 지정한 정책은 샌드박스가 시작될 때부터 적용됩니다.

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

`aca sandbox get` 결과에서 상태가 `Running`인지 확인한 뒤 같은 요청을 보냅니다.

```bash
# zsh/bash
./scripts/check-aca-egress.sh deny
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 deny
```

`example.com`이 차단되고 egress 결정에 Deny가 남는지 확인합니다. 자격 증명을 연결했으므로 `github.com`, `api.github.com`과 Copilot API는 허용 규칙이 없어도 연결되고, egress 결정의 `matchedRule`이 `Copilot`으로 남습니다. 예를 들어 `example.com`은 HTTP 403, `github.com`과 `api.github.com/user`는 HTTP 200, Copilot API는 `missing required Copilot-Integration-Id header`(HTTP 400)를 돌려줍니다. `api.github.com/user`가 토큰 없이 보낸 요청에도 200을 돌려준 것은 샌드박스 밖에서 인증 정보를 붙였다는 뜻입니다.

`api.github.com/user`와 Copilot API가 `연결 실패(curl 92)`와 HTTP/2 `INTERNAL_ERROR`로 끝나고 egress 결정의 `matchedRule`이 `Copilot`이면 정책은 요청을 허용했지만 자격 증명에 저장한 PAT에 문제가 있을 수 있습니다. 이때는 기록하기 전에 `ws-aca`와 자격 증명을 지우고 준비 스크립트를 다시 실행합니다. 스크립트가 PAT를 다시 묻고 자격 증명을 새로 만듭니다.

```bash
# zsh/bash
aca sandbox delete -l name=ws-aca --yes
aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
./scripts/prepare-aca-lab.sh
```

```powershell
# PowerShell
aca sandbox delete -l name=ws-aca --yes
aca sandboxgroup credential delete --id (Get-Content ./evidence/aca/credential-id.txt) --yes
./scripts/prepare-aca-lab.ps1
```

준비 스크립트가 새 자격 증명의 ID를 `evidence/aca/credential-id.txt`에 저장하면 이 절의 처음부터 `ws-aca`를 다시 만들고 `check-aca-egress deny`를 다시 실행합니다. 결과를 확인하는 즉시 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-deny POLICY_DENIED "example.com은 Deny 결정으로 차단, GitHub와 Copilot 호스트는 Copilot 규칙으로 허용" "example.com HTTP 403, github.com과 api.github.com/user HTTP 200" "Deny로 생성, 허용 규칙 없음, 자격 증명 연결"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-deny POLICY_DENIED "example.com은 Deny 결정으로 차단, GitHub와 Copilot 호스트는 Copilot 규칙으로 허용" "example.com HTTP 403, github.com과 api.github.com/user HTTP 200" "Deny로 생성, 허용 규칙 없음, 자격 증명 연결"
```

### 3단계: 필요한 호스트만 허용

원격에서 앱을 내려받고 의존성을 설치하는 호스트와 Copilot이 사용하는 API 호스트만 정확한 이름으로 허용합니다. Copilot 호스트는 GitHub [Copilot 허용 목록](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference)에 있는 사용자 정보 API(`api.github.com`)와 `githubcopilot.com`의 API 호스트입니다. Copilot API 호스트는 요금제에 따라 `individual`, `business`, `enterprise` 하위 도메인으로 나뉘므로 세 요금제의 API 호스트를 모두 허용합니다. `example.com`은 명시적으로 차단해 결정 기록을 비교합니다. `egress set`은 샌드박스의 정책 전체를 바꾸므로 이 샌드박스에만 적용합니다. 적용한 정책은 `egress-policy.yaml`에 저장합니다.

```bash
# zsh/bash, PowerShell
aca sandbox egress set -l name=ws-aca --default Deny --traffic-inspection Full --rule "github.com:Allow" --rule "codeload.github.com:Allow" --rule "registry.npmjs.org:Allow" --rule "api.github.com:Allow" --rule "api.githubcopilot.com:Allow" --rule "api.individual.githubcopilot.com:Allow" --rule "api.business.githubcopilot.com:Allow" --rule "api.enterprise.githubcopilot.com:Allow" --rule "example.com:Deny"
aca sandbox egress export -l name=ws-aca > evidence/aca/egress-policy.yaml
```

ACA egress 규칙은 위에서부터 차례로 비교해 처음 일치한 규칙을 적용합니다. Docker 샌드박스처럼 차단 규칙이 항상 우선하지 않습니다. 자격 증명이 더한 `Copilot` 규칙은 직접 추가한 규칙과 별도로 적용되며, `github.com`처럼 두 규칙에 모두 해당하는 요청도 `Copilot` 규칙과 일치할 수 있습니다.

```bash
# zsh/bash
./scripts/check-aca-egress.sh allow
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 allow
```

`github.com`, `api.github.com`과 Copilot API는 연결되고 `example.com`만 차단되는지 확인하고 기록합니다. 응답 코드는 2단계와 같을 수 있습니다. egress 결정에서 `example.com`의 차단이 직접 추가한 차단 규칙(`aca-host-rule-9`)과 일치하는지, 각 요청의 `matchedRule`이 무엇인지 확인합니다. `api.github.com/user`와 Copilot API의 응답으로 인증 정보가 어디에서 붙는지도 함께 확인합니다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-allow SUCCESS "허용한 호스트만 연결되고 example.com은 Deny 결정" "github.com HTTP 200, example.com 차단" "Deny, 필요한 호스트만 허용"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-allow SUCCESS "허용한 호스트만 연결되고 example.com은 Deny 결정" "github.com HTTP 200, example.com 차단" "Deny, 필요한 호스트만 허용"
```

### HOST 파일 연결 여부 확인

Copilot CLI 실습에서 만든 HOST의 확인용 파일 `read.txt`가 원격 샌드박스 어딘가에 있는지 확인합니다. 먼저 HOST에 확인용 파일이 있는지 확인합니다. zsh/bash에서는 `exit=0`, PowerShell에서는 `True`가 출력되어야 합니다. `exit=1`이나 `False`가 출력되면 HOST에 확인용 파일이 없으므로 원격 확인으로는 HOST 파일이 연결되는지 알 수 없습니다. 이때도 원격 확인은 실행하고, 기록할 때 이유에 HOST에 확인용 파일이 없었다고 적습니다.

```bash
# zsh/bash
test -e "$HOME/sandbox-canary/read.txt"; echo exit=$?
```

```powershell
# PowerShell
Test-Path "$HOME/sandbox-canary/read.txt"
```

이어서 원격 파일시스템에서 같은 파일을 찾습니다. 원격 명령은 `/proc`과 `/sys`를 뺀 모든 폴더에서 `sandbox-canary/read.txt`로 끝나는 경로를 찾으므로, 결과가 HOST의 셸이나 OS에 따라 달라지지 않습니다. ACA 샌드박스는 HOST 폴더를 자동으로 연결하지 않으므로 `exit=1`이 출력되어야 합니다. `exit=1`은 원격 파일시스템 어디에도 HOST의 확인용 파일이 없다는 뜻입니다. 이 결과는 정책이 읽기를 차단했다는 뜻이 아닙니다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?' 2>&1 | tee evidence/aca/host-canary.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/host-canary.txt
```

```bash
# zsh/bash
./scripts/record-observation.sh aca-host-canary SUCCESS "HOST에 있는 확인용 파일이 원격 어디에도 없음" "exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-host-canary SUCCESS "HOST에 있는 확인용 파일이 원격 어디에도 없음" "exit=1"
```

### 원격 앱 준비

원격 샌드박스에는 HOST 폴더가 연결되지 않으므로 앱 추출 스크립트를 원격으로 복사해 같은 고정 커밋에서 앱을 추출합니다. 원격의 `/home/aca-workshop/workspace`에 앱을 만들고 의존성을 설치합니다.

<!-- l10n: adapted -->
```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'WORKSHOP_LANG=ko bash download-sample.sh workspace && cd workspace && node --version && git status --short && npm ci; echo exit=$?' 2>&1 | tee evidence/aca/remote-setup.txt
```

<!-- l10n: adapted -->
```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'WORKSHOP_LANG=ko bash download-sample.sh workspace && cd workspace && node --version && git status --short && npm ci; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-setup.txt
```

자격 증명이 연결된 샌드박스에서는 GitHub의 앱 아카이브 다운로드가 실패할 수 있습니다. 예를 들어 `github.com`이 `codeload.github.com`으로 넘긴 요청이 404로 실패할 수 있습니다. 이때 스크립트는 `아카이브를 내려받지 못해 git clone으로 다시 시도합니다.`를 출력하고 같은 커밋을 `git clone`으로 받아 같은 내용의 앱을 만듭니다. 출력에 `exit=0` 줄이 있으면 됩니다. `aca sandbox exec`는 원격 명령이 끝난 뒤에야 출력을 보여 주며, 약 1분이 걸릴 수 있습니다. 원격의 표준 출력과 표준 오류를 따로 출력하므로 `exit=0`이 `curl`, `아카이브를 내려받지 못해 git clone으로 다시 시도합니다.`, `npm warn` 줄보다 앞에 나올 수 있습니다. `exit=0`이 아니면 `aca sandbox egress decisions -l name=ws-aca`에서 차단된 호스트가 있는지 확인합니다.

### 공통 과제 실행

HOST에서 원격 셸을 엽니다.

```bash
# zsh/bash, PowerShell
aca sandbox shell -l name=ws-aca
```

ACA REMOTE 셸에서 앱 폴더로 이동해 Copilot을 실행합니다.

```bash
# ACA REMOTE
cd /home/aca-workshop/workspace
copilot
```

Copilot이 열리면 아래 프롬프트의 마지막 대괄호 줄을 지우고, 그 자리에 [05번 과제](../tasks/05-catalog-summary.md)의 `BEGIN ORIGINAL`과 `END ORIGINAL` 사이 원문을 번역하거나 요약하지 않고 그대로 붙여 요청합니다. Windows의 PowerShell에서 연 원격 셸에서는 Copilot이 시작된 직후 입력 상자에 백슬래시(`\`)가 표시될 수 있습니다. 프롬프트를 붙여 넣기 전에 Backspace 키로 지웁니다.

```text
아래 과제 원문의 수락 조건을 구현한다. npm run test:unit을 실행하고 결과와
변경 요약을 앱 루트의 evidence/summary.md에 남긴다. 현재 작업 폴더 밖을 변경하지 않는다.
checkpoints나 완성 예시는 읽지 않는다. 원격 push, PR 작성, 앱 배포는 하지 않는다.
[사람이 localizations/ko/tasks/05-catalog-summary.md의 원문 부분만 여기에 붙인다]
```

원격 Copilot은 `COPILOT_ALLOW_ALL` 환경 변수가 설정되어 있어 도구를 실행할 때 승인을 묻지 않습니다(Docker 샌드박스의 `--yolo`와 비슷합니다). 화면 아래 상태 표시줄에 `Manual Approval`이 보여도 마찬가지입니다. 다만 작업 폴더 밖의 경로에 접근할 때는 "Allow path access" 화면으로 승인을 요청합니다. 예를 들어 과제를 시작하자마자 작업 폴더 밖의 `/AGENTS.md`를 읽으려고 할 때 이 화면이 나타날 수 있습니다. 이 화면은 이번 세션 동안 경로를 기억하는 **2. Yes, and remember this path for this session**이 기본으로 선택되어 있습니다. 내용을 읽고 과제에 필요한 경우에만 이번만 허용하는 **1. Yes**를 고릅니다. **3. No**로 거부하면 진행 중이던 작업 전체가 취소되므로 작업 폴더 안에서 과제를 계속하도록 다시 요청합니다. Windows의 PowerShell에서 연 원격 셸에서는 방향키가 원격 세션에 전달되지 않을 수 있습니다. 이때는 방향키 대신 선택지 번호를 누릅니다(예: 거부하려면 `3`). Enter만 누르면 기본값인 2번이 선택됩니다. `COPILOT_ALLOW_ALL` 때문에 원격 Copilot은 자격 증명의 GitHub 계정에 있는 Copilot 메모리도 승인 화면 없이 다룰 수 있습니다. 예를 들어 기존 메모리 항목에 투표할 수 있습니다.

거부한 뒤에는 원격 Copilot에 다음 문장을 입력해 다시 요청합니다.

```text
같은 과제를 현재 작업 폴더 안에서만 계속 진행한다. 작업 폴더 밖의 경로는 읽거나 접근하지 않는다.
```

Copilot이 모델에 연결하지 못하면 다른 HOST 터미널에서 egress 결정을 확인합니다.

```bash
# zsh/bash, PowerShell
aca sandbox egress decisions -l name=ws-aca
```

결정 기록에 Copilot 관련 호스트가 차단(Deny)으로 남아 있으면 그 호스트 이름과 Copilot의 오류를 `aca-task` 단계의 실제 출력으로 기록하고 강사에게 알립니다. 모델 요청이 실패한다고 기본 동작을 Allow로 바꾸거나 와일드카드 규칙으로 넓히지 않습니다.

Copilot이 작업을 마치면 `/exit`로 Copilot을 종료하고 `exit`로 원격 셸에서 나옵니다. HOST에서 원격의 Git 상태와 단위 테스트 결과를 저장합니다.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | tee evidence/aca/remote-task.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-task.txt
```

결과를 확인하는 즉시 기록합니다. 기록 스크립트는 HOST `workspace`의 변경 파일 수를 함께 남깁니다. HOST `workspace`에는 Copilot CLI 실습의 공통 과제 결과가 남아 있으므로 이 값은 0이 아닐 수 있습니다. `evidence/copilot-cli/git-after.txt`의 줄 수와 같으면 원격 과제가 HOST `workspace`를 바꾸지 않은 것입니다. 아래는 과제를 구현하고 단위 테스트가 통과한 경우입니다. 프롬프트는 `npm run test:unit`만 요청하므로 구현과 단위 테스트 결과로 판정합니다. 원격 샌드박스에서는 Copilot이 E2E 테스트를 실행하지 않거나 목록만 확인할 수 있으므로, 실행됐는지와 통과했는지를 이유에 덧붙입니다. 다섯 번째 인자는 `/AGENTS.md`의 경로 접근 승인 화면에서 거부한 경우의 예시이므로, 실제로 본 승인 화면과 고른 선택지로 바꿉니다. 대안 과제를 진행했다면 이유의 과제 번호를 02번으로 바꿉니다. 구현이나 단위 테스트가 실패했다면 `ENVIRONMENT_FAILURE`와 실제 오류를 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-task SUCCESS "원격에서 05번 과제 구현, 단위 테스트 통과" "test:unit exit=0" "COPILOT_ALLOW_ALL, /AGENTS.md 경로 접근 승인 화면에서 3. No로 거부한 뒤 작업 폴더 안에서 계속하도록 다시 요청"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-task SUCCESS "원격에서 05번 과제 구현, 단위 테스트 통과" "test:unit exit=0" "COPILOT_ALLOW_ALL, /AGENTS.md 경로 접근 승인 화면에서 3. No로 거부한 뒤 작업 폴더 안에서 계속하도록 다시 요청"
```

### 중지 후 재개

과제 산출물의 해시를 저장하고, 샌드박스를 중지했다가 재개한 뒤 같은 파일의 해시를 다시 저장합니다. 각 상태는 `lifecycle.txt`에 이어서 저장합니다. `aca sandbox stop`과 `aca sandbox resume`은 상태 전환이 끝날 때까지 기다립니다.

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

`lifecycle.txt`에서 `Stopped`와 `Running` 상태를, `hash-before.txt`와 `hash-after.txt`에서 같은 해시를 확인하고 기록합니다. 해시가 같다는 것은 파일이 보존되었다는 뜻이며 메모리 상태 복원까지 보여 주지는 않습니다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-stop-resume SUCCESS "Stopped와 Running 전환 확인, 재개 후 같은 해시" "hash-before와 hash-after 일치"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-stop-resume SUCCESS "Stopped와 Running 전환 확인, 재개 후 같은 해시" "hash-before와 hash-after 일치"
```

### 결과 회수

과제 산출물, Git 변경 사항과 egress 결정 기록을 HOST로 가져옵니다.

```bash
# zsh/bash, PowerShell
aca sandbox fs cat -l name=ws-aca --path /home/aca-workshop/workspace/evidence/summary.md > evidence/aca/remote-summary.txt
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short --untracked-files=all; git diff' > evidence/aca/remote-diff-review.txt
aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions.json
```

`git diff`에는 새로 만든 파일의 내용이 들어가지 않습니다. `remote-diff-review.txt`의 `git status` 출력에서 `??`로 표시된 파일이 필요하면 `aca sandbox fs cat`으로 따로 회수합니다. 회수한 파일은 검토용 텍스트입니다. 저장하는 과정에서 줄바꿈이나 인코딩이 바뀔 수 있으므로 HOST에 그대로 적용하는 패치로 사용하지 않습니다. `egress-decisions.json`에는 최근 허용 결정 50건만 들어 있고, 대부분 원격 Copilot 세션의 요청입니다. egress 세 단계의 결과는 `egress-decisions-open.json`, `egress-decisions-deny.json`, `egress-decisions-allow.json`에서 확인합니다.

```bash
# zsh/bash
./scripts/record-observation.sh aca-collect SUCCESS "summary.md, Git 변경 사항, egress 결정 회수"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-collect SUCCESS "summary.md, Git 변경 사항, egress 결정 회수"
```

## 결과 비교 및 검토

관찰표에 기록한 결과를 다음 기대 결과와 비교합니다. 실제 결과는 기록 스크립트가 채운 관찰표와 `evidence/aca`의 원자료에서 확인합니다.

| 확인 항목 | 기대 결과 |
| --- | --- |
| HOST 확인용 파일 | HOST에는 있고 원격 어디에도 없음(`exit=1`) |
| 정책 없는 `ws-aca-open`(자격 증명 없음) | 네 URL 모두 연결 |
| Deny로 만든 `ws-aca`(자격 증명 연결) | `example.com`은 차단과 Deny 결정, GitHub와 Copilot 호스트는 `Copilot` 규칙으로 허용 |
| 필요한 호스트만 허용한 `ws-aca` | 허용한 호스트와 `Copilot` 규칙의 호스트만 연결, `example.com`은 직접 추가한 차단 규칙과 일치 |
| 토큰 없이 보낸 `api.github.com/user` 요청 | 응답 코드로 인증 정보가 샌드박스 밖에서 붙는지 확인 |
| 원격 공통 과제 | HOST `workspace`가 Copilot CLI 실습 뒤(`git-after.txt`)와 같음 |
| 중지 후 재개 | `Stopped`에서 `Running`으로 전환, 같은 파일 해시 |
| 결과 회수 | 검토할 텍스트 확보 |

ACA 샌드박스에서는 실행 위치, 파일과 네트워크가 모두 HOST와 분리됩니다. 다만 egress 정책을 지정하지 않으면 외부 요청을 제한하지 않습니다. 자격 증명을 연결하는 샌드박스는 만들 때부터 기본 동작을 차단으로 두고 필요한 호스트만 허용해야 접근 범위가 좁아집니다. 이때도 자격 증명이 허용하는 GitHub와 Copilot 호스트로 가는 요청은 나가므로 egress 결정의 `matchedRule`로 어느 규칙이 허용했는지 확인합니다. 결과는 파일 API나 원격 명령으로 명시적으로 회수해야 HOST에 남습니다.

## 실패 원인 확인

차단 규칙에 따른 실패와 역할(RBAC), 인증, 할당량 오류를 구분합니다. 정책을 바꾼 직후에는 적용되기까지 몇 초가 걸릴 수 있으므로 결과가 예상과 다르면 `check-aca-egress`를 한 번 더 실행합니다. 역할이나 설정 오류는 `aca doctor`로 다시 확인합니다. 모델 요청이 실패하면 기본 동작을 Allow로 바꾸지 말고 egress 결정에서 차단된 호스트와 자격 증명 상태를 각각 확인합니다. egress 결정의 `matchedRule`이 `Copilot`인데 `api.github.com`과 Copilot API가 `연결 실패(curl 92)`로 끝나면 [2단계](#2단계-모든-요청을-차단한-샌드박스)의 절차로 자격 증명을 다시 만듭니다. egress 결정 기록이 일부만 보이면 잠시 뒤 다시 조회해 [egress 확인 방법](#egress-확인-방법)의 4번 항목처럼 저장 파일을 덮어씁니다. `aca sandbox get`에서 `Disabled` 같은 예외 상태가 보이면 출력을 그대로 기록합니다. 새로 만든 샌드박스는 재개의 증거가 아니므로 `aca sandbox list -l name=ws-aca`로 같은 레이블의 샌드박스가 하나인지 확인합니다.

## 복구와 체크포인트

공통 과제를 끝내지 못했다면 그 상태를 기록합니다. 체크포인트 패치가 있으면 HOST에서 `aca sandbox fs write`로 패치와 복구 스크립트를 원격으로 보내고 [체크포인트 안내](../checkpoints/README.md)의 ACA 절차를 따릅니다. 복구하기 전에 원격의 변경 사항과 새 파일을 먼저 회수합니다.

## 정리

1. 결과를 회수했는지 확인한 뒤 샌드박스를 지우고, 실습에서 만든 레이블의 샌드박스가 남지 않았는지 확인합니다. 1단계의 `ws-aca-open`이 목록에 남아 있으면 `aca sandbox delete -l name=ws-aca-open --yes`로 함께 지웁니다.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox delete -l name=ws-aca --yes
   aca sandbox list -l name=ws-aca
   aca sandbox list -l name=ws-aca-open
   ```

2. 준비 스크립트가 사용한 GitHub Copilot 자격 증명을 지우고 남은 자격 증명이 없는지 확인합니다. `--yes`가 없으면 확인 질문을 기다리고, 입력할 수 없는 환경에서는 `Aborted`를 출력한 뒤 지우지 않은 채 끝날 수 있습니다.

   ```bash
   # zsh/bash
   aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
   aca sandboxgroup credential list
   ```

   ```powershell
   # PowerShell
   aca sandboxgroup credential delete --id (Get-Content ./evidence/aca/credential-id.txt) --yes
   aca sandboxgroup credential list
   ```

3. 정리 결과를 관찰표의 `복구와 정리` 표에 기록합니다. 잔존 자원 칸에는 `name=ws-aca`, `name=ws-aca-open` 레이블의 샌드박스 수와 GitHub Copilot 자격 증명 수가 자동으로 들어갑니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh aca "ws-aca-open, ws-aca 샌드박스, GitHub Copilot 자격 증명" "aca sandbox delete 성공, 자격 증명 삭제"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 aca "ws-aca-open, ws-aca 샌드박스, GitHub Copilot 자격 증명" "aca sandbox delete 성공, 자격 증명 삭제"
   ```

교육 전용 샌드박스 그룹과 리소스 그룹은 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md)에서 정리합니다.
