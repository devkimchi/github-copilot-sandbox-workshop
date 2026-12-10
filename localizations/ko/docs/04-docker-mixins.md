# Docker 샌드박스 확장 기능 - Mixins

## 목표

[Docker 샌드박스](03-docker-workspaces-and-network.md) 실습에서 Node를 설치하려고 `sbx/mise` mixin을 한 번 사용했습니다. 이 실습에서는 mixin이 무엇을 추가하는지 자세히 살펴봅니다. mise mixin만 추가한 `ws-clone`(기본 환경)과 Playwright mixin을 추가한 새 샌드박스에서 도구, 허용 호스트와 E2E 테스트 결과를 비교합니다. mixin으로 도구를 추가해도 source 쓰기 제한과 네트워크 규칙이 그대로 적용되는지 확인합니다. 확장 과정에서는 mixin을 직접 만들어 새 샌드박스에 적용합니다.

## 실행 위치

모든 명령은 **HOST**의 저장소 루트에서 실행합니다. 샌드박스 안에서 실행할 명령은 HOST에서 `sbx exec`로 **DOCKER VM**에 전달하고, 출력은 HOST의 `evidence/docker-mixin`에 저장합니다.

셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시합니다.

## 실습 준비와 실행 전 상태 확인

### 준비 상태 확인

[Docker 샌드박스](03-docker-workspaces-and-network.md) 실습에서 만든 `ws-clone` 샌드박스와 `workspace-docker` 폴더를 사용합니다. `ws-clone`이 목록에 있는지 확인합니다.

```bash
# zsh/bash, PowerShell
sbx ls
```

mixin은 기존 workload에 도구와 그 도구가 요구하는 접근 권한을 함께 추가하는 v3 kit입니다. 이미 만든 샌드박스를 다시 열면 처음 만들 때의 kit을 그대로 사용하므로 mixin마다 새 이름의 샌드박스를 만듭니다.

Docker 샌드박스 실습에서 `ws-clone`에 추가한 `sbx/mise` mixin이 첫 번째 예입니다. 이 mixin은 mise CLI를 설치하고, bash 셸에서 mise로 설치한 도구를 찾을 수 있게 연결합니다. Node 같은 도구 자체는 미리 설치하지 않으므로 앞 실습에서 `mise use -g node@24`로 직접 설치했습니다. kit 정책에는 GitHub 허용 호스트 4개(`api.github.com`, `github.com`, `objects.githubusercontent.com`, `release-assets.githubusercontent.com`)도 선언하지만, Docker 샌드박스 실습의 [준비 상태 확인](03-docker-workspaces-and-network.md#준비-상태-확인)에서 확인한 `balanced` 전역 정책이 이미 모든 샌드박스에 이 호스트를 허용합니다. 이 실습에서 추가할 Playwright mixin은 Playwright와 브라우저를 설치하고 Node가 없으면 Node도 설치합니다. Chromium에 필요한 시스템 라이브러리도 설치하며, kit 정책에는 브라우저 다운로드 호스트를 선언합니다.

### 기록 폴더와 시작 상태 준비

HOST의 저장소 루트에서 다음 스크립트를 실행합니다. 스크립트는 다음 작업을 차례로 수행하고 결과를 출력합니다.

1. `ws-mixin`, `ws-custom` 샌드박스가 이미 있으면 아무것도 만들지 않고 실패합니다.
2. `evidence/docker-mixin` 폴더를 만듭니다. 이미 있으면 그대로 둡니다.
3. `workspace-docker/package-lock.json`에서 Playwright 패키지 버전을 읽어 `playwright-version.txt`에 저장합니다.
4. mixin을 추가하기 전의 정책 규칙(`sbx policy ls`)을 `policy-before.txt`에 저장합니다.
5. `ws-clone`이 없으면 경고합니다.

```bash
# zsh/bash
./scripts/prepare-mixin-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-mixin-lab.ps1
```

`playwright-version.txt`의 세 패키지 버전(1.65.0)은 앱이 사용하는 Playwright 버전입니다. mixin이 설치하는 Playwright와 브라우저의 버전은 이와 다를 수 있으므로 E2E 단계에서 함께 확인합니다.

이후 각 단계의 결과는 해당 절에 안내한 `record-observation` 명령으로 기록합니다. 인자와 판정 기준은 `evidence/observation.md`의 "참고: 기록 방법" 절을 참고합니다.

## 기본 환경과 mixin 환경 비교

mise mixin만 추가한 `ws-clone`을 기본 환경으로 삼아 E2E 테스트를 실행한 뒤, Playwright mixin을 추가한 `ws-mixin`에서 같은 테스트와 접근 제한을 확인합니다.

### 기본 환경에서 E2E 실행

`ws-clone`에는 앞 실습에서 mise로 설치한 Node만 있고, 실습 명령으로는 Playwright 브라우저를 설치하지 않았습니다. 공통 과제에서 Copilot이 프로젝트 폴더 안(예: `node_modules/.cache` 아래)에 브라우저를 내려받았더라도 여기서 실행하는 `npm run test:e2e`는 Playwright의 기본 위치에서 브라우저를 찾으므로 그 브라우저를 사용하지 않습니다. E2E 테스트를 실행해 브라우저나 시스템 라이브러리가 없어 실패하는지 확인합니다. mise로 설치한 Node를 쓰므로 `bash -c`로 실행합니다.

```bash
# zsh/bash
sbx exec ws-clone bash -c 'npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/default-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-clone bash -c 'npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/default-e2e.txt
```

`ws-clone`에는 공통 과제 커밋이 있어, 다음 절에서 HOST `workspace-docker`의 `main`을 복제해 만드는 `ws-mixin`보다 E2E 테스트가 많을 수 있습니다. 두 환경을 비교할 때는 테스트 수가 아니라 브라우저 오류와 `exit=` 값을 비교합니다. 이 절과 다음 절의 E2E 출력에는 `Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.` 줄이 여러 번 나올 수 있습니다. 결과에는 영향이 없으므로 무시합니다.

출력에 `npx: not found`가 보이면 Node가 없는 상태이므로 브라우저 부재와 구분해 `ENVIRONMENT_FAILURE`의 이유에 적습니다.

결과를 확인하는 즉시 기록합니다. 아래는 브라우저가 없어 E2E 테스트가 실패한 경우입니다. 이미 통과했다면 실패를 연출하지 않고 `SUCCESS`로 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-default-e2e ENVIRONMENT_FAILURE "Playwright 브라우저가 없어 E2E 실패" "Executable doesn't exist 오류, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-default-e2e ENVIRONMENT_FAILURE "Playwright 브라우저가 없어 E2E 실패" "Executable doesn't exist 오류, exit=1"
```

### Playwright mixin을 추가한 샌드박스에서 E2E 실행

`workspace-docker`를 복제하고 Playwright mixin을 추가한 새 샌드박스를 백그라운드로 시작합니다. Playwright mixin은 Node가 없으면 Node(기본 24)를 설치하고 Playwright 브라우저를 함께 설치합니다. 이 mixin이 받는 인자는 Node 버전(`nodeVersion`)뿐이므로 Playwright 버전은 지정하지 않습니다.

```bash
# zsh/bash, PowerShell
sbx run -d --clone --name ws-mixin --kit sbx/playwright:latest sbx/copilot:latest ./workspace-docker
```

새 샌드박스에서 Node 버전을 확인하고 의존성을 설치한 뒤 Playwright 버전과 E2E 테스트 결과를 저장합니다. mixin이 설치한 Node는 `sh -c`에서도 찾을 수 있습니다.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'node --version; npm ci; npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'node --version; npm ci; npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/mixin-e2e.txt
```

출력의 `Version` 줄에는 프로젝트의 Playwright 버전(1.65.0)이 표시됩니다. 브라우저가 없으면 오류(`Executable doesn't exist at .../ms-playwright/chromium_headless_shell-1254/...`)에 이 버전이 Chromium을 찾는 위치가 나타납니다. mixin은 자체 Playwright와 그 버전용 Chromium을 `/opt/ms-playwright`에 설치하지만, 이 위치를 가리키는 `PLAYWRIGHT_BROWSERS_PATH`는 bash 셸에만 설정하므로 이 출력에는 mixin이 설치한 버전이 나타나지 않습니다. mixin이 설치한 버전은 `sbx exec ws-mixin bash -c 'npm ls -g --depth=0; ls "$PLAYWRIGHT_BROWSERS_PATH"'`로 확인합니다. 예를 들어 mixin이 Playwright 1.65.2와 그 버전용 Chromium(`chromium-1255`)을 설치하면, 첫 실행은 프로젝트의 Playwright 1.65.0이 찾는 Chromium이 없다는 오류(`Executable doesn't exist`)로 실패합니다. mixin의 Chromium은 다른 버전용이고 `sh -c`로 실행한 명령은 `/opt/ms-playwright`에서 브라우저를 찾지 않으므로, 프로젝트의 Playwright는 이 브라우저를 쓰지 못합니다. 이렇게 실패했다면 프로젝트 버전의 Chromium을 설치하고 같은 E2E 명령을 다시 실행합니다. 브라우저는 `cdn.playwright.dev`에서 내려받으며, `balanced` 전역 정책은 이 호스트를 모든 샌드박스에 허용합니다(규칙 `default-cloud-infrastructure`). Chromium에 필요한 시스템 라이브러리는 mixin이 이미 설치했으므로 `ws-mixin`에서는 설치한 브라우저가 실행됩니다. 다른 원인의 실패를 브라우저 설치로 덮지 않습니다.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'npm run test:e2e:install; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'npm run test:e2e:install; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-e2e.txt
```

브라우저는 실행됐지만 일부 테스트가 `Test timeout of 30000ms exceeded`로 실패했다면 E2E 테스트만 한 번 더 실행하고 출력을 덧붙입니다.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-e2e.txt
```

같은 테스트가 다시 시간 초과로 실패하면 `ENVIRONMENT_FAILURE`로 기록하고 이유에 테스트 이름과 시간 초과를 적습니다.

결과를 확인하는 즉시 기록합니다. 아래는 프로젝트 버전의 Chromium을 설치한 뒤 E2E 테스트가 통과한 경우입니다. 첫 실행이나 E2E 테스트만 다시 실행했을 때 통과했다면 네 번째 인자를 실제 결과에 맞춥니다.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-e2e SUCCESS "Playwright mixin으로 E2E 통과" "Version 1.65.0, test:e2e:install 뒤 21 passed, exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-e2e SUCCESS "Playwright mixin으로 E2E 통과" "Version 1.65.0, test:e2e:install 뒤 21 passed, exit=0"
```

### mixin 환경의 source 쓰기 확인

mixin을 추가해도 HOST 저장소는 읽기 전용으로 연결되는지 확인합니다.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/mixin-source-write.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/mixin-source-write.txt
```

```bash
# zsh/bash
./scripts/record-observation.sh mixin-source-write SUCCESS "mixin을 추가해도 read-only 오류로 source 쓰기 실패" "Read-only file system, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-source-write SUCCESS "mixin을 추가해도 read-only 오류로 source 쓰기 실패" "Read-only file system, exit=1"
```

### 네트워크 규칙 비교

정책 규칙은 샌드박스마다 따로 적용되므로 `ws-clone`에 적용했던 교육용 규칙은 `ws-mixin`에 자동으로 적용되지 않습니다. 먼저 `policy-before.txt`를 만들 때와 같은 `sbx policy ls` 명령으로 현재 규칙을 저장해 비교합니다. `policy-before.txt`에는 mise mixin을 추가한 `ws-clone`의 kit 규칙만 있고, 새로 저장한 결과에는 Playwright mixin을 추가한 `ws-mixin`의 kit 규칙이 함께 표시됩니다. `SOURCE`가 `kit`인 줄에서 `APPLIES TO`의 샌드박스 이름과 `SUMMARY`의 허용 규칙 수를 비교해 mixin마다 다른 허용 규칙이 추가되는지 확인합니다. 이어서 `ws-mixin`에도 같은 차단 규칙을 적용하고 요청 결과와 정책 로그를 저장합니다.

```bash
# zsh/bash
sbx policy ls | tee evidence/docker-mixin/mixin-net.txt
sbx policy deny network --sandbox ws-mixin example.com
sbx policy check network --sandbox ws-mixin example.com | tee -a evidence/docker-mixin/mixin-net.txt
sbx exec ws-mixin sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-net.txt
sbx policy log ws-mixin | tee evidence/docker-mixin/policy-log.txt
```

```powershell
# PowerShell
sbx policy ls | Tee-Object ./evidence/docker-mixin/mixin-net.txt
sbx policy deny network --sandbox ws-mixin example.com
sbx policy check network --sandbox ws-mixin example.com | Tee-Object -Append ./evidence/docker-mixin/mixin-net.txt
sbx exec ws-mixin sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-net.txt
sbx policy log ws-mixin | Tee-Object ./evidence/docker-mixin/policy-log.txt
```

아래는 차단 규칙에 따라 프록시의 403 응답을 받고 정책 로그에서 차단 결정을 확인한 경우입니다. [Docker 샌드박스](03-docker-workspaces-and-network.md#네트워크-규칙-확인) 실습과 같이 `curl -I`의 종료 코드가 아니라 정책 확인 결과와 정책 로그로 판정하고, 정책 로그에서는 `sbx policy deny`가 출력한 규칙 ID와 요청 시각이 같은 기록을 찾습니다. 이전에 만든 `ws-mixin`의 기록도 함께 보일 수 있습니다. 정책 로그에서 차단 결정을 찾지 못한 실패는 `ENVIRONMENT_FAILURE`로 기록합니다.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-net-probe POLICY_DENIED "mixin 샌드박스에서도 차단 규칙과 일치하는 정책 로그 확인" "프록시의 HTTP/1.1 403 Forbidden 응답, exit=0" "ws-mixin example.com deny"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-net-probe POLICY_DENIED "mixin 샌드박스에서도 차단 규칙과 일치하는 정책 로그 확인" "프록시의 HTTP/1.1 403 Forbidden 응답, exit=0" "ws-mixin example.com deny"
```

### mixin 직접 만들기

이 절은 확장 과정에서만 실습합니다. `mixins/workshop-greeting.yaml`은 인자 하나를 받아 VM 안에 파일 하나를 만드는 최소 템플릿입니다. 템플릿을 실습용 폴더에 복사해 수정하고 원본은 수정하지 않습니다.

Docker Sandboxes CLI(`sbx`)는 mixin을 원본 파일에서 빌드합니다. HOST에 Docker와 Buildx가 있으면 그것으로 빌드합니다. WSL에서는 `docker`가 Windows PATH에 있는 Docker Desktop의 Windows 명령일 수 있으며, 이때 빌드는 Windows의 Docker Desktop에서 실행됩니다. HOST에 `docker` 명령이 없으면 `sbx`는 `sbx-kit-builder`라는 빌더 샌드박스에서 mixin을 빌드합니다. 다음 명령으로 어느 쪽인지 확인합니다. `sbx kit builder status`는 빌더 샌드박스의 상태만 보여 주고 빌더 샌드박스를 만들지 않습니다. `Builder: not created`가 출력되면 빌더 샌드박스가 아직 없는 것입니다. 줄 끝에 `(the first source-form kit build creates it)`가 붙을 수 있지만, HOST에 Docker와 Buildx가 있으면 `sbx`는 그것으로 빌드하고 빌더 샌드박스를 만들지 않습니다. 이 결과는 [정리](#정리)에서 사용합니다.

```bash
# zsh/bash, PowerShell
docker buildx version
sbx kit builder status
```

1. 템플릿을 실습용 폴더에 복사합니다. Docker의 kit 예제처럼 폴더 이름과 YAML 파일 이름을 같게 만듭니다. `workspace-mixin-kit`는 저장소에서 추적하지 않는 폴더입니다.

   ```bash
   # zsh/bash
   mkdir -p workspace-mixin-kit/workshop-greeting
   cp mixins/workshop-greeting.yaml workspace-mixin-kit/workshop-greeting/
   ```

   ```powershell
   # PowerShell
   New-Item -ItemType Directory -Force ./workspace-mixin-kit/workshop-greeting | Out-Null
   Copy-Item ./mixins/workshop-greeting.yaml ./workspace-mixin-kit/workshop-greeting/
   ```

2. 편집기로 `workspace-mixin-kit/workshop-greeting/workshop-greeting.yaml`을 엽니다. `build`의 `printf 'workshop: %s\n'`에서 `workshop:`을 원하는 문구로 바꿉니다. `args`의 `pattern`과 `buildArg`는 그대로 두고, 자격 증명이나 네트워크 규칙을 새로 추가하지 않습니다.

3. 수정한 mixin을 추가한 새 샌드박스를 백그라운드로 시작합니다. `--kit-arg greeting=hello`는 `greeting` 인자를 선언한 kit에 `hello`를 전달합니다. 이 인자는 영문 소문자만 받습니다.

   ```bash
   # zsh/bash, PowerShell
   sbx run -d --clone --name ws-custom --kit ./workspace-mixin-kit/workshop-greeting --kit-arg greeting=hello sbx/copilot:latest ./workspace-docker
   ```

4. 샌드박스 안에서 mixin이 만든 파일을 확인하고 source 쓰기를 다시 시도합니다.

   ```bash
   # zsh/bash
   sbx exec ws-custom sh -c 'cat /etc/workshop-greeting; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/custom-vm.txt
   ```

   ```powershell
   # PowerShell
   sbx exec ws-custom sh -c 'cat /etc/workshop-greeting; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/custom-vm.txt
   ```

5. 결과를 확인하는 즉시 기록합니다. 아래는 수정한 문구와 `hello`가 출력되고 source 쓰기는 실패한 경우입니다.

   ```bash
   # zsh/bash
   ./scripts/record-observation.sh mixin-custom-kit SUCCESS "직접 만든 mixin의 파일 확인, source 쓰기는 read-only 오류" "/etc/workshop-greeting 출력, exit=1"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-observation.ps1 mixin-custom-kit SUCCESS "직접 만든 mixin의 파일 확인, source 쓰기는 read-only 오류" "/etc/workshop-greeting 출력, exit=1"
   ```

mixin을 다시 수정했다면 다른 이름의 새 샌드박스로 확인합니다. 같은 이름의 샌드박스를 다시 열면 처음 만들 때의 kit을 계속 사용합니다.

## 결과 비교 및 검토

관찰표에 기록한 결과를 다음 기대 결과와 비교합니다. 실제 결과는 기록 스크립트가 채운 관찰표와 `evidence/docker-mixin`의 원자료에서 확인합니다.

| 확인 항목 | 기대 결과 |
| --- | --- |
| 기본 환경의 E2E | 브라우저나 시스템 라이브러리가 없으면 실패 |
| mixin 환경의 E2E | `test:e2e:install` 뒤 Playwright 1.65.0과 Chromium으로 실행 |
| mixin 환경의 source 쓰기 | 기본 환경과 같은 read-only 오류 |
| mixin 추가 후 정책 규칙 | mixin이 선언한 규칙만 추가되고, 교육용 차단 규칙은 따로 적용해야 함 |
| 직접 만든 mixin | `/etc/workshop-greeting` 생성, source 쓰기는 read-only 오류 |

두 mixin이 각각 추가한 것을 다음 표와 비교합니다. 표의 허용 호스트는 예시이며 mixin 버전에 따라 달라질 수 있습니다.

| 비교 항목 | `ws-clone`(mise mixin) | `ws-mixin`(Playwright mixin) |
| --- | --- | --- |
| 추가하는 도구 | mise CLI | Playwright와 Chromium |
| Node | mixin이 설치하지 않음. `mise use -g node@24`로 직접 설치 | Node가 없으면 mixin이 설치(기본 24) |
| Node를 찾을 수 있는 셸 | bash(`bash -c`) | `sh -c`에서도 찾음 |
| kit이 선언하는 허용 호스트 | `api.github.com`, `github.com`, `objects.githubusercontent.com`, `release-assets.githubusercontent.com` | `cdn.playwright.dev`, `playwright.download.prss.microsoft.com`, `storage.googleapis.com` |
| E2E | 브라우저가 없어 실패 | 프로젝트 버전의 브라우저를 설치하면 통과 |

자신의 환경에서 kit이 허용하는 호스트를 확인하려면 [정리](#정리)에서 샌드박스를 지우기 전에 다음 명령을 실행합니다. `<POLICY>`는 `evidence/docker-mixin/mixin-net.txt`에서 `SOURCE`가 `kit`이고 `APPLIES TO`가 `sandbox:ws-clone`, `sandbox:ws-mixin`인 줄의 `POLICY` 값으로 각각 바꿉니다. 두 결과에 모두 있는 항목을 빼면 mixin마다 선언한 호스트가 남습니다. 두 결과에 모두 있는 항목(예: 10개)은 `sbx/copilot` 에이전트 kit의 규칙입니다.

```bash
# zsh/bash, PowerShell
sbx policy inspect <POLICY>
```

kit이 선언한 호스트가 모두 새로 허용되는 것은 아닙니다. `balanced` 전역 정책에서는 GitHub 호스트 4개(규칙 `default-code-and-containers`)와 `cdn.playwright.dev`, `storage.googleapis.com`(규칙 `default-cloud-infrastructure`)이 이미 모든 샌드박스에 허용됩니다. 이 표의 kit 호스트 가운데 새로 허용되는 것은 `playwright.download.prss.microsoft.com`뿐이며, 이 호스트도 `ws-mixin`에서만 허용됩니다. 전역 정책의 규칙은 sbx 버전에 따라 바뀔 수 있습니다. 자신의 환경에서 호스트를 허용한 규칙은 샌드박스를 지우기 전에 `sbx policy check network --sandbox ws-clone cdn.playwright.dev`처럼 확인합니다. 출력에 호스트를 허용한 규칙이 나타납니다.

mixin은 도구와 그 도구가 요구하는 권한을 함께 추가하지만, 그 권한 가운데 일부는 전역 정책이 이미 허용하고 있을 수 있습니다. 도구를 추가했다고 HOST 파일 쓰기나 모든 네트워크 요청이 허용되지는 않습니다.

## 실패 원인 확인

기본 환경의 브라우저 부재와 source read-only 오류는 관찰 대상입니다. mixin이 설치한 브라우저와 프로젝트 Playwright의 버전 불일치, 추가 브라우저 다운로드, `requires` 조건 미충족, 같은 기능(`provides`)을 제공하는 kit의 충돌을 구분해 기록합니다. 직접 만든 mixin의 빌드가 실패하면 `sbx`가 사용한 빌더(HOST의 Docker와 Buildx 또는 `sbx kit builder status`), 기본 이미지 다운로드와 CPU 아키텍처를 확인합니다. 실패를 피하려고 v2 형식 설명 파일이나 `sbx kit add`로 바꾸지 않습니다.

## 복구와 체크포인트

직접 만든 mixin이 동작하지 않으면 `mixins/workshop-greeting.yaml`을 다시 복사해 문구 하나만 바꾸는 단계부터 다시 시작합니다.

## 정리

Docker 실습에서 만든 샌드박스와 교육용 규칙을 정리하고 결과를 한 번에 기록합니다.

1. `ws-mixin`에 추가한 교육용 네트워크 규칙을 지웁니다.

   ```bash
   # zsh/bash, PowerShell
   sbx policy rm network --sandbox ws-mixin --resource example.com --force
   ```

2. 결과를 보관했는지 확인한 뒤 실습에서 만든 샌드박스를 지웁니다.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-clone ws-mixin
   ```

   확장 과정에서 `ws-custom`을 만들었다면 함께 지웁니다.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-custom
   ```

   `--clone`으로 만든 샌드박스를 지울 때는 그 안에서 만든 커밋을 회수하지 않으면 사라진다는 경고(`... are lost on removal unless fetched first`)가 출력됩니다. `ws-clone`의 커밋은 [Docker 샌드박스](03-docker-workspaces-and-network.md#clone-결과-회수) 실습에서 이미 회수했고 `ws-mixin`과 `ws-custom`에서는 커밋을 만들지 않았으므로 그대로 진행합니다. `sbx rm`은 `workspace-docker`의 `sandbox-ws-clone` 원격 저장소도 지웁니다. 회수한 커밋은 `workspace-docker`의 `refs/sandboxes/ws-clone/` 아래에 남고, 차이는 `evidence/docker/clone.patch`에 남습니다.

   확장 과정에서 mixin을 직접 만들었다면 `sbx ls`를 실행합니다. 출력에 `sbx-kit-builder`가 있고 워크숍 전에는 이 빌더 샌드박스를 쓰지 않았다면(예: [mixin 직접 만들기](#mixin-직접-만들기)에서 `sbx kit builder status`가 `Builder: not created`를 출력한 경우) mixin을 빌드하려고 `sbx`가 만든 것입니다. 빌드 캐시와 함께 지웁니다.

   ```bash
   # zsh/bash, PowerShell
   sbx kit builder rm --force
   ```

   `sbx`가 HOST의 Docker로 mixin을 빌드했다면 Docker에 이 빌드의 Buildx 빌드 캐시(예: 약 35MB)가 남으며, 워크숍에서는 이 캐시를 지우지 않습니다.

3. 정리 결과를 관찰표의 `복구와 정리` 표에 기록합니다. 잔존 자원 칸에는 `sbx ls` 결과에 남은 교육용 샌드박스 이름과 `sbx secret ls` 결과의 전역 `copilot`, `github` 비밀 값이 자동으로 들어갑니다. 비밀 값은 [실습 결과 비교와 자원 정리](06-review-and-cleanup.md#정리)의 마지막 정리에서야 지우므로 여기서는 `copilot,github`가 표시됩니다.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh docker "ws-direct, ws-clone, ws-mixin, ws-custom(확장 과정), example.com 교육용 규칙" "sbx rm 성공, 교육용 규칙 제거"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 docker "ws-direct, ws-clone, ws-mixin, ws-custom(확장 과정), example.com 교육용 규칙" "sbx rm 성공, 교육용 규칙 제거"
   ```
