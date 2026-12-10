# 강사용 운영 가이드

수업 운영, 리허설, 자료 배포 기준입니다.

## 수업 운영

설치와 Azure 준비는 사전 과제입니다. 150분은 승인/접근 범위 10, baseline 10, Copilot 30, Docker 30, mixin 20, 휴식 5, ACA 35, 비교/정리 10분입니다. 180분은 mixin 직접 제작 30분만 추가합니다. 시간이 부족하면 참가자가 시작 프롬프트에서 ACA 실습(35분)을 건너뛰도록 안내할 수 있습니다. 이때 기본 과정은 115분, 확장 과정은 145분이며, 6장에서 ACA에 관한 확인과 정리는 하지 않고 비교표에 실행하지 않았다고 적습니다.

| 구간 | 시간 제한과 다음 이동 |
| --- | --- |
| baseline | 10분 안에 일반 환경 실패를 분류. 미지원이면 승인된 대체 환경/실제 예행 기록 사용 |
| Copilot | OFF 5, ON 8, 최소 grant 6, network/tool 6, 설명/복구 5분. 기능 구현 완료보다 동일 probe 비교 우선 |
| Docker | 준비 5, Direct 5, Clone 과제와 결과 회수 12, network 8분. 결과 회수 전에 샌드박스 삭제 금지 |
| mixin | 기본 20분, 확장만 추가 30분. 버전 불일치와 browser 다운로드를 분리 |
| ACA | 준비 5, 생성 6, egress 세 단계 7, 과제 6, 중지와 재개 7, 회수 4분. 상태 전환이 끝날 때까지 기다림 |
| 비교/정리 | 관찰표 기록 스크립트 실행 완료, 비교표 수기 작성과 정확한 자원 삭제, 잔존 비용 확인 |

05번 과제를 기본으로 씁니다. 02번 대안을 고르면 세 환경 모두 같은 과제를 사용합니다. 01번 검색, 앱 현대화 전체 실행, PR/앱 배포, ACA ingress와 memory 복원 심화는 넣지 않습니다.

시간 초과 시 [체크포인트 운영](../checkpoints/README.md)을 사용합니다. 해당 패치가 없으면 다음 모듈의 clean workspace로 이동하고 미실행을 기록합니다. 실제로 수행하지 않은 결과를 성공 증거로 제공하지 않습니다.

## 기록과 피드백

참가자가 명령 출력을 파일로 저장하고 [관찰표](../evidence-template/observation.md)는 기록 스크립트로, [비교표](../evidence-template/comparison.md)는 직접 채웁니다. 관찰표의 판정과 이유는 참가자가 스크립트 인자로 정합니다. GitHub 이슈를 만들거나 Copilot으로 표를 자동 판정하지 않습니다. 참가자는 [참가자 가이드](guide.md)의 시작 프롬프트로 GitHub Copilot 앱의 안내 세션을 엽니다. 안내 세션은 명령을 실행하지 않고 단계를 안내하며, 참가자가 붙여 넣은 출력과 판정 기준을 대조해 근거를 설명합니다. 비교 단계의 요약은 비밀을 제거한 원자료로만 요청합니다.

모델 거부, 승인 대기, 정책 차단, 미지원, 일반 오류와 성공을 분리합니다. `.env`와 ignore 규칙을 접근 통제 수단으로 가르치지 않습니다. 결과가 다르면 실행 위치, 실제 도구, 유효 정책과 명령 출력을 먼저 확인합니다.

## 설치 정책과 실제 버전 기록

리허설에서 확인한 값을 오른쪽 열에 기록합니다.

| 항목 | 기준 | 리허설 기록 |
| --- | --- | --- |
| Tailspin 원본 SHA | `9cd9a450f923c7a084bd47d661877d82ff710826` 고정 | 2026-12-07 macOS: clean 추출, `baseline` 태그, remote 없음. ACA: 아카이브 다운로드 404 뒤 `git clone` 대체 경로로 같은 트리 |
| Node | nvm으로 24.x 최신 버전 설치 | macOS HOST v24.22.3, ACA `copilot` 이미지 v24.22.3, Docker의 mise와 Playwright mixin v24.23.0. Windows HOST v24.23.0(nvm-windows 2.0.1의 shim 방식). 2026-12-08: Windows HOST v24.23.0(nvm-windows 2.0.1), WSL Ubuntu HOST v24.23.0(nvm 0.41.0), Docker의 mise와 Playwright mixin v24.23.0, ACA `copilot` 이미지 v24.22.3. 2026-12-09 macOS: HOST v24.22.3, `ws-clone`에서 mise가 설치한 Node v24.24.0, Playwright mixin v24.23.0, ACA `copilot` 이미지 v24.22.3 |
| Playwright 프로젝트 lock | 1.65.0 원본 고정 | mixin은 Playwright 1.65.2용 Chromium(1255)을 설치. 프로젝트에 필요한 1254는 `npm run test:e2e:install`로 설치한 뒤 21 passed. Windows에서도 같은 결과 |
| Git, Azure CLI, Copilot CLI, sbx CLI, aca CLI | 설치 경로에서 제공하는 최신 버전, 기존 설치는 자동 업데이트하지 않음 | Git 2.54.0(Apple), Azure CLI 2.94.0, Copilot CLI 1.0.121(리허설 중 1.0.119에서 자동 업데이트), sbx v0.55.0, aca 1.0.0-preview.4, PowerShell 7.7.0. Windows: Git 2.56.1.windows.2, Azure CLI 2.94.0, Copilot CLI 1.0.121, sbx v0.55.0, aca 1.0.0-preview.5, PowerShell 7.7.0. 2026-12-08 Windows: Git 2.56.1.windows.2, GitHub CLI 2.106.1, Azure CLI 2.94.1, Copilot CLI 1.0.122(11단계 세션을 닫을 때 1.0.123으로 자동 업데이트), sbx v0.55.2, aca 1.0.0-preview.5, PowerShell 7.7.0(앱 터미널의 Windows PowerShell 5.1에서 실행). WSL Ubuntu: Git 2.53.0, GitHub CLI 2.46.0(Ubuntu 패키지), WSL interop으로 쓰는 Windows Azure CLI 2.94.1, Copilot CLI 1.0.123, sbx v0.55.2, aca 1.0.0-preview.5, bash 5.3.9. 2026-12-09 macOS: Git 2.54.0, GitHub CLI 2.106.1, Azure CLI 2.94.1, Copilot CLI 1.0.123(영어 실행의 19단계 세션을 닫을 때 1.0.124로 자동 업데이트, 한국어 실행은 1.0.124), sbx v0.55.2, aca 1.0.0-preview.4, Docker 29.10.1, zsh 5.9 |
| Copilot의 각 OS/build/backend | 공식 지원 조건 | macOS 27.2.1(26B131) arm64에서 샌드박스 동작, 2026-12-09에는 Copilot CLI 1.0.123과 1.0.124에서도 동작. Windows 11 Enterprise 26300 x64에서 샌드박스 동작(nvm-windows의 `node.exe` shim 대신 실제 Node.js 폴더를 `PATH` 앞에 두어야 함), 2026-12-08에는 Copilot CLI 1.0.123에서도 동작. WSL Ubuntu 26.04.1 x64(2026-12-08): root로는 샌드박스 명령이 실행되지 않음(`iptables`가 없었고, 이어서 Bubblewrap이 `/etc/subuid`의 root 범위를 요구했으며, 그다음에는 매핑된 UID가 `/root`를 열지 못함). `iptables`를 설치한 일반 사용자로는 샌드박스 동작. 네이티브 Linux는 별도 리허설 |
| workload와 v3 mixin(Playwright, mise) | `latest` tag 사용, 고정하지 않음 | 없음 |
| Docker Clone의 Node | `sbx/copilot`에 Node가 없으므로 `sbx/mise` mixin을 추가하고 `mise use -g node@24`로 설치, Node를 쓰는 `sbx exec`는 `bash -c` | 시험용 샌드박스에서 v24.23.0 설치(4초), `npm ci`와 단위 테스트 39개 통과. Windows: `ws-clone`의 Copilot 세션에서 공통 과제를 구현하고 `bash -c` 단위 테스트 재실행 통과. macOS 두 번째: `ws-clone`의 Copilot 세션에서 `npm ci`와 단위 테스트 43개 통과, `bash -c` 재실행 통과 |
| Playwright mixin 호출 인자 | 인자 없음(선언 인자는 `nodeVersion`뿐). mixin의 browser가 프로젝트 1.65.0과 맞지 않으면 `npm run test:e2e:install` | `--kit-arg playwright.version` 거부 확인. 인자 없이 생성(1분 53초), 첫 E2E 21 failed, 설치 뒤 21 passed. Windows: 생성 2분 11초, 같은 E2E 결과. Windows 두 번째: 생성 2분 6초. macOS 세 번째: 생성 1분 38초, 같은 E2E 결과. 2026-12-08 Windows: 생성 2분 15초와 2분 19초, 같은 E2E 결과. WSL Ubuntu: 생성 3분 55초(Playwright 설치 214초)와 2분 40초(145초), 같은 E2E 결과. 한 번은 설치 뒤 테스트 1개가 시간 초과로 실패했고 E2E를 다시 실행하자 통과. 2026-12-09 macOS: 생성 1분 51초와 1분 49초(kit 설치 100초와 101초), 같은 E2E 결과. mixin은 Playwright 1.65.2와 Chromium 1255를 `/opt/ms-playwright`에 설치하고 `PLAYWRIGHT_BROWSERS_PATH`는 bash 셸에만 설정하므로 31단계의 `sh -c` 출력에는 나오지 않음 |
| source mixin build 도구/architecture | Docker/Buildx와 busybox 참고 | Buildx v0.39.0, arm64, `ws-custom` 생성 14초. Windows: Buildx 0.39.0, x64, `ws-custom` 생성 36초. Windows 두 번째: `ws-custom` 생성 19초. macOS 세 번째: `ws-custom` 생성 13초. 2026-12-08 Windows: Docker Desktop 29.10.1, Buildx 0.39.0, x64, kit 빌드 7초, `ws-custom` 생성 약 30초와 25초. Docker Desktop의 WSL 통합이 꺼진 WSL Ubuntu: `docker buildx version`이 Windows PATH의 Docker Desktop Windows 명령으로 통과했고, 빌드는 Windows의 Docker Desktop에서 실행(4\~5초), `ws-custom` 생성 약 25초와 40초. 가이드 밖 확인에서 `PATH`에 `docker`가 없으면 sbx가 이미 있던 `sbx-kit-builder` 샌드박스에서 빌드. Docker Desktop에는 이 빌드의 Buildx 캐시(약 35MB)가 남음. 2026-12-09 macOS: Docker 29.10.1, Buildx v0.39.0, arm64. `sbx kit builder status`는 `Builder: not created`를 출력했고, HOST의 Docker Buildx가 `sbx-kit-builder` 없이 4초 만에 빌드했으며, `ws-custom` 생성은 두 실행 모두 약 12초 |
| ACA copilot image | 최신 public image 사용, 고정하지 않음 | 2026-12-07 macOS 세 번째: 원격 Copilot CLI 1.0.105, Node v24.22.3. 2026-12-08 Windows와 WSL Ubuntu: 원격 Copilot CLI 1.0.105, Node v24.22.3. 2026-12-09 macOS: 원격 Copilot CLI 1.0.105, Node v24.22.3 |
| exact-host allowlist | `github.com`, `codeload.github.com`, `registry.npmjs.org`, `api.github.com`, 요금제별 Copilot API 호스트 | 자격 증명의 `Copilot` 규칙이 Deny에서도 GitHub, Copilot API와 Copilot telemetry 호스트를 허용. 명시 규칙으로 원격 `npm ci` 성공. 차단 기록: `example.com`, `raw.githubusercontent.com`, `telemetry.astro.build`. Windows: 자격 증명을 다시 만든 뒤 같은 결과. Windows 두 번째: 숨김 입력으로 처음 만든 자격 증명으로 같은 결과. macOS 세 번째: PAT를 표준 입력으로 전달해 만든 자격 증명으로 같은 결과. 2026-12-08 Windows와 WSL Ubuntu: 표준 입력으로 만든 자격 증명으로 같은 결과, 결정 기록은 허용 결정을 최근 50건만 돌려줌. 2026-12-09 macOS: 표준 입력으로 만든 자격 증명으로 같은 결과. 요청 직후 저장한 결정 기록에는 요청 일부가 빠졌고 약 45초 뒤 다시 저장한 기록에는 모두 있었음 |
| Azure region/quota/예상 비용 | Korea Central 후보, 개인 구독별 확인 | Korea Central, Visual Studio 구독(지출 한도 사용). 샌드박스 그룹 생성 8초, 삭제 16초, 리소스 그룹 삭제 16초. Windows: 리소스 그룹 생성 5초, 샌드박스 그룹 삭제 18초, 리소스 그룹 삭제 17초. macOS 두 번째: 리소스 그룹 생성 5초, `aca config set`과 샌드박스 그룹 생성 7초, 샌드박스 그룹 삭제 16초, 리소스 그룹 삭제 18초. Windows 두 번째: 리소스 그룹 생성 5초, 샌드박스 그룹 생성 7초, 샌드박스 그룹 삭제 17초, 리소스 그룹 삭제 17초. macOS 세 번째: 리소스 그룹 생성 4초, 샌드박스 그룹 생성 4초, 샌드박스 그룹 삭제 16초, 리소스 그룹 삭제 16초. 2026-12-08 Windows: 리소스 그룹 생성 10초 미만, 샌드박스 그룹 생성 약 5초와 8초 미만, Azure 활동 로그 기준 샌드박스 그룹 삭제 18초와 19초, 리소스 그룹 삭제 2초(명령은 약 15\~50초 뒤 끝남). WSL Ubuntu: 리소스 그룹 생성 5초와 4초, 샌드박스 그룹 생성 9초, 샌드박스 그룹 삭제 17초와 16초, 리소스 그룹 삭제 18초와 17초. 2026-12-09 macOS: 리소스 그룹 생성 5초와 4초, `aca config set`과 샌드박스 그룹 생성 18초(한국어 실행), 샌드박스 그룹 삭제 18초와 17초, 리소스 그룹 삭제 16초와 17초. 비용 금액은 기록하지 않음 |
| Windows VM 이미지/SKU | 기본 이미지 버전 `latest`, appmod-box 참고 SKU, Trusted Launch 유지 | 실제 버전과 가용성 |
| VM 도구 버전/설치 checksum/중첩 가상화 | 선택 경로 | 버전, checksum, 동작 여부 |
| checkpoint 패치와 확장 완성본 | 리허설에서 검증한 결과로 제작 | 생성 여부 |
| 실제 모듈 소요 시간/다운로드/cache | 현장과 같은 network에서 확인 | macOS: `ws-direct` 시작 44초(이미지 받기 포함), `ws-mixin` 1분 53초, ACA 중지 14초와 재개 1초, Copilot CLI 13\~17단계 세션 1시간 46분(리허설 도구의 화면 지연 포함). Windows: 샌드박스 생성 `ws-direct` 49초, `ws-clone` 31초, `ws-mixin` 2분 11초, `ws-custom` 36초, ACA 중지 14초와 재개 2초. macOS 두 번째(kit 이미지 캐시 사용): 샌드박스 생성 `ws-direct` 6초, `ws-clone` 9초, `ws-mixin` 1분 57초, `ws-custom` 8초, ACA 중지 14초와 재개 1초, Copilot CLI 13\~17단계 세션 1시간 14분(재개와 리허설 도구의 화면 지연 포함). Windows 두 번째: 샌드박스 생성 `ws-direct` 9초, `ws-clone` 23초, `ws-mixin` 2분 6초, `ws-custom` 19초, ACA 중지 14초와 재개 1초 미만, 원격 앱 준비 1분 3초(`git clone` 대체 경로 포함), 1\~53단계 약 1시간 20분(리허설 도구 자동화). macOS 세 번째(kit 이미지 캐시 사용): 샌드박스 생성 `ws-direct` 5초, `ws-clone` 7초, `ws-mixin` 1분 38초, `ws-custom` 13초, ACA 중지 14초와 재개 1초, 원격 앱 준비 58초(`git clone` 대체 경로 포함), Copilot CLI 13\~17단계 세션 53분, 1\~53단계 약 2시간 23분(리허설 도구의 화면 지연 포함). 2026-12-08 Windows(Windows와 WSL 실행이 한 PC를 함께 쓰고 일부 동시에 진행): 샌드박스 생성 `ws-direct` 56초(이미지 받기 포함)와 5초, `ws-clone` 29초와 13초, `ws-mixin` 2분 15초와 2분 19초, `ws-custom` 약 30초와 25초, Docker 공통 과제 세션 10분 27초와 7분 57초, ACA 중지 14초와 13초, 재개 0.5초, 원격 앱 준비 약 58초(`git clone` 대체 경로 포함), 1\~53단계 약 3시간 25분(영어)과 약 3시간(한국어, 영어 실행을 기다린 시간 제외). WSL Ubuntu(root): 샌드박스 생성 `ws-direct` 51초(이미지 받기 포함)와 12초, `ws-clone` 15초, `ws-mixin` 3분 55초와 2분 40초, `ws-custom` 약 25초와 40초, 31단계 `npm ci`(3분)를 포함해 약 13분과 11분, Docker 공통 과제 세션 23분 10초와 12분 43초, ACA 중지 12초와 13초, 재개 1초 미만, 원격 앱 준비 58초와 60초, 1\~53단계 약 3시간 31분(영어)과 약 3시간 10분(한국어, 기다린 시간 제외). 2026-12-09 macOS(실행마다 Docker와 ACA 단계를 동시에 진행): 샌드박스 생성 `ws-direct` 45초(이미지 받기 포함)와 5초, `ws-clone` 12.5초와 7.3초, `ws-mixin` 1분 51초와 1분 49초, `ws-custom` 12.5초와 11.9초, Docker 공통 과제 세션 11분 46초(`/exit` 전 약 6분 30초 대기 포함)와 8분 25초, ACA 중지 14초와 12초, 재개 2초와 1초, 원격 앱 준비 59초, Copilot CLI 13\~17단계 세션 49분 36초와 50분 20초(리허설 도구의 화면 지연 포함). 1\~53단계 전체 시간은 기록하지 않음 |
| 원격 template URL/public/template 설정/자료 라이선스 | 원격 생성 전 확정 | URL과 설정 |

계정, 구독 ID와 token은 공개 버전표에 쓰지 않습니다.

### 2026-12-07 리허설(macOS)

- 범위: [참가자 가이드](guide.md)의 1\~53단계를 macOS 27.2.1 arm64와 zsh에서 처음부터 끝까지 실행했습니다. Azure 자원(Korea Central)을 만들고 지웠으며, 확장 과정(34단계)과 PowerShell 스크립트(macOS의 PowerShell 7.7.0)도 시험했습니다.
- AI 크레딧: Copilot CLI 실습 세션 9.06(12단계)과 39.55(13\~17단계), 그 밖의 Copilot CLI 세션 10.38, Docker 공통 과제 세션 29.73입니다.
- 문서에 반영한 주요 발견
  - Copilot CLI: `/sandbox config`의 키는 소문자 `a`, `x`입니다. 첫 `--sandbox` 세션의 인증서 설치 화면, 샌드박스가 거부한 뒤 뜨는 우회 승인 화면(`POLICY_DENIED`로 기록), URL 접근 승인 화면, Astro 사용 통계 설정 파일 쓰기로 인한 빌드 실패, 프록시 환경 변수로 인한 E2E 실패를 확인했습니다. 개인 설정이 비어 있어도 **Allow local network**가 켜져 있어 공식 문서의 기본값(꺼짐)과 달랐습니다.
  - Docker: Copilot은 `copilot`, git과 gh는 `github` 비밀 값을 씁니다. docs.docker.com의 Copilot 에이전트 페이지는 `github` 비밀 값만 안내해 Docker Hub의 `sbx/copilot` 설명과 다릅니다. 리허설 VM에는 `COPILOT_GITHUB_TOKEN`과 `GH_TOKEN` 환경 변수가 모두 있었습니다. `sbx/copilot`에는 Node가 없습니다. 차단 규칙에서 `curl -I`는 프록시의 403과 `exit=0`으로 끝납니다. Playwright mixin은 `--kit-arg playwright.version`을 받지 않습니다.
  - ACA: 자격 증명이 더한 `Copilot` 규칙이 Deny에서도 GitHub와 Copilot 호스트를 허용합니다. 원격 `COPILOT_GITHUB_TOKEN`은 PAT가 아닌 자리표시자였습니다. 앱 아카이브 다운로드는 실패하고 `git clone`은 성공했습니다. 자격 증명 삭제에는 `--yes`가 필요합니다. 이전 설정이 남아 있으면 `aca doctor`가 `not found`를 표시합니다.
- 리허설에서 확인하지 못한 항목: Windows와 Linux 실행, Windows의 **Allow local network**와 Host rules, Windows에서의 `download-sample.ps1`과 `check-prerequisites.ps1`(macOS의 PowerShell에서는 각각 `curl.exe`, Windows 전용 검사 때문에 멈춤), 안내 세션의 두 번째 턴 이후와 Ask every time 설정, Docker Clone에서 mise로 설치한 Node를 쓰는 공통 과제, 리허설 뒤 고친 명령을 처음부터 다시 실행하는 리허설입니다.

### 2026-12-07 리허설(Windows)

- 범위: [참가자 가이드](guide.md)의 1\~53단계를 Windows 11 Enterprise 26300 x64와 PowerShell 7.7.0에서 실행했습니다. 확장 과정(34단계)과 `create-aca-resource-group.ps1`을 포함해 Azure 자원(Korea Central)을 만들고 지웠습니다. 리허설 PC는 `windows-vm` 템플릿으로 배포한 Azure VM(`win11-26h2-ent`, Standard_D8s_v5)이며, `install-vm-tools.ps1`이 배치되어 있고 도구가 설치된 상태에서 시작했습니다. 52단계의 비교표 작성, 53단계의 PAT 삭제와 VM 삭제(7번)는 실행하지 않았습니다. 대화형 단계는 리허설 도구가 클래식 콘솔(conhost) 창을 자동화해 진행했습니다.
- AI 크레딧: Copilot CLI 실습 세션 7.29(12단계)와 29.52(13\~17단계), Node를 찾지 못해 중단한 13단계 세션 약 6.6, Docker 공통 과제 세션 30.14, ACA 원격 공통 과제 세션 20.98입니다.
- 문서에 반영한 주요 발견
  - 사전 점검: Microsoft Visual C++ 재배포 가능 패키지(`vcruntime140.dll`)가 없어 `npm run build`와 `typecheck:astro`가 Astro 네이티브 모듈의 `ERR_DLOPEN_FAILED`로 HOST와 샌드박스 모두에서 실패했습니다. `check-prerequisites.ps1`에 `vc-runtime` 경고 항목을 추가했습니다. 리허설 뒤 `install-prerequisites.ps1`과 `install-vm-tools.ps1`이 `vcruntime140.dll`이 없을 때 WinGet의 `Microsoft.VCRedist.2015+.x64`를 설치하도록 고쳤습니다. 같은 VM에서 `install-vm-tools.ps1`의 이 단계를 Windows PowerShell 5.1로 실행해 14.52.37029.0을 설치(설치 파일 해시 확인)했고, 다시 실행하면 건너뛰었습니다. 설치 뒤 HOST에서 `npm run build`(24페이지)와 `typecheck:astro`가 통과했습니다.
  - Copilot CLI: nvm-windows 2.x의 `node.exe` shim은 샌드박스 안에서 `Node.js v>=22.13.x is not installed or cannot be found.`로 실패하고, nvm 폴더를 Read-Only로 허용해도 해결되지 않았습니다. 세션을 열기 전에 실제 Node.js 폴더를 `PATH` 앞에 두자 실행됐습니다. 처음 여는 폴더에서 "Confirm folder trust" 화면이 나타났고, CA 설치 화면은 설치가 기본 선택이며 Windows에서는 관리자 승인을 요구합니다. 파일 차단 뒤 우회 승인 화면은 "re-run inside the sandbox ... recording instead of blocking"으로 시작하고, 네트워크 차단 뒤에는 "run outside the sandbox" 화면에 **Something else** 대신 **No, and tell Copilot what to do differently**가 있습니다. URL 접근 승인 화면은 나타나지 않았고 차단된 `curl.exe`는 종료 코드 7로 끝났습니다. 샌드박스 안의 `git status`는 "dubious ownership"으로 실패했습니다.
  - Docker: 전역 네트워크 정책을 초기화하지 않아 첫 `sbx run`이 `global network policy has not been initialized`로 실패했고, `sbx policy init balanced`(기본 차단과 허용 규칙 195개) 뒤 진행했습니다. 대화형 숨김 입력으로 저장한 비밀 값으로는 VM의 Copilot이 `Bad credentials`를 표시했고, 같은 PAT를 `Read-Host -AsSecureString`과 `Trim()`을 거쳐 표준 입력으로 `-f` 재저장하자 실행 중인 샌드박스에도 적용되어 해결됐습니다. PowerShell의 `Tee-Object`는 빈 출력에서 `after-fetch.txt`를 만들지 않았습니다. 전역 `sbx policy ls`의 kit 규칙은 `ws-clone` 14개, `ws-mixin` 13개였습니다. `sbx secret rm`은 `y/N` 확인을 묻습니다.
  - ACA: 준비 스크립트의 숨김 입력으로 만든 자격 증명에서는 `Copilot` 규칙으로 허용된 `api.github.com/user`와 Copilot API가 `curl: (92)`(HTTP/2 `INTERNAL_ERROR`)로 실패했습니다. 같은 PAT를 표준 입력으로 전달해 자격 증명을 다시 만들자 `example.com` 403, `github.com`과 `api.github.com/user` 200, Copilot API 400으로 macOS와 같아졌습니다. `check-aca-egress`가 저장한 결정 JSON에는 1건만 있었고 약 20초 뒤 전체 기록이 조회됐습니다. 원격 Copilot의 "Allow path access" 화면은 세션 동안 기억하는 선택지가 기본이며, 거부하면 진행 중인 작업 전체가 취소됐습니다. 관찰표의 HOST `workspace` 변경 파일 수(6개)는 Copilot CLI 실습의 `git-after.txt`와 같았습니다.
  - ACA 리소스 그룹: `create-aca-resource-group.ps1`이 `rg-sandbox-workshop-<6자리 숫자>`를 만들어 저장했고, 다시 실행하면 저장한 이름을 재사용했습니다. 접미사 없음, 두 줄, 다섯 자리, 뒤 공백이 있는 이름 파일은 `az` 호출 전에 멈췄습니다. 53단계 정리 뒤 `az group exists`는 `false`였습니다.
- macOS 리허설에서 확인하지 못한 항목 중 Windows 실행, Windows의 **Allow local network**와 Host rules, Windows에서의 `download-sample.ps1`과 `check-prerequisites.ps1`, Docker Clone에서 mise로 설치한 Node를 쓰는 공통 과제를 확인했습니다.
- 리허설에서 확인하지 못한 항목: Windows Terminal에서 `sbx secret set`과 `prepare-aca-lab.ps1`의 숨김 입력이 올바른 값을 저장하는지(클래식 콘솔에서만 실패를 확인했고 원인은 확정하지 못함), Visual C++ 재배포 가능 패키지를 설치한 뒤 Copilot CLI 샌드박스 안의 `npm run build`, `install-prerequisites.ps1`의 대화형 Visual C++ 설치(설치 여부 판단만 확인), 새로 배포한 VM에서 `install-vm-tools.ps1` 전체 실행, zsh/bash에서 비밀 값을 `-f`로 다시 저장하고 ACA 자격 증명을 다시 만드는 복구 절차, `create-aca-resource-group.sh`, 고친 문서로 처음부터 다시 실행하는 리허설, Linux 실행입니다.

### 2026-12-07 리허설(macOS, 두 번째)

- 범위: Windows 리허설 커밋을 반영하기 전의 PR 헤드(`c7aebea`)로 [참가자 가이드](guide.md)의 1\~53단계를 macOS 27.2.1 arm64와 zsh에서 처음부터 다시 실행했습니다. 스크립트는 macOS 기본 bash 3.2.57로 실행됐습니다. 확장 과정(34단계)과 Azure 자원(Korea Central)을 포함하며, 정리 뒤 `az group exists`는 `false`였습니다. 2단계는 누락된 도구가 없어 건너뛰었습니다. 53단계에서 워크숍 전부터 있던 `sbx` 비밀 값은 지우지 않았고, PAT 삭제(5번)와 VM 삭제(7번)는 실행하지 않았습니다. 대화형 단계는 리허설 도구가 터미널을 조작해 진행했습니다.
- AI 크레딧: Copilot CLI 실습 세션 9.67(12단계)과 47.59(13\~17단계, 재개 포함), Docker 공통 과제 세션 21.68, ACA 원격 공통 과제 세션 18.7입니다.
- ACA 리소스 그룹 변경 확인
  - zsh에서 `create-aca-resource-group.sh`가 이름을 만들어 저장하고 리소스 그룹을 만들었습니다(5초). 이름 파일은 LF로 끝나는 한 줄이었고 출력에 구독 ID는 없었습니다. 같은 파일로 PowerShell 7.7.0의 `create-aca-resource-group.ps1`을 실행하면 저장한 이름을 재사용했습니다.
  - 실제 Azure 대신 가짜 `az`로 두 스크립트를 시험했습니다. 이름 충돌 뒤 재시도, 10번 충돌 시 실패, `az` 실패 시 첫 호출 뒤 중단, 잘못된 이름 파일 거부, 생성 실패 뒤 같은 이름 재사용, 앞자리 0 유지, 두 셸이 저장한 파일의 상호 읽기가 예상대로 동작했습니다.
  - 시험용 리소스 그룹에 같은 이름의 `sbxg-sandbox-workshop`을 만들 수 있었습니다. 53단계의 `aca sandboxgroup delete`는 `aca` 설정의 리소스 그룹에 있는 그룹만 지웠고, 시험용 그룹은 남아 따로 지웠습니다. 정리 뒤 샌드박스 그룹에 대한 역할 할당은 남지 않았습니다.
- 문서에 반영한 주요 발견
  - Copilot CLI: `example.com` 차단 규칙을 추가한 뒤 `curl`을 반복하면 실행 전에도 URL 접근 승인 화면이 나타났습니다. 이번만 허용해야 명령이 실행되어 `curl: (56)`과 403을 확인할 수 있었고, 차단 뒤 다시 나타난 화면은 거부했습니다. `/sandbox config`에서 한 번 저장하면 `~/.copilot/settings.json`에 시작 전과 같은 값의 `sandbox` 항목이 생기고 19단계 정리 뒤에도 남습니다. `record-environment`는 이 항목이 있으면 "개인 샌드박스 설정 변경"으로 기록합니다.
  - Docker: 전역 `sbx policy ls`의 kit 규칙은 `ws-clone` 14개, `ws-mixin` 13개로 Windows와 같았습니다. `sbx policy inspect`로 본 두 kit의 허용 호스트에서 공통 항목을 빼면 35단계 표와 같았습니다.
  - ACA: 이전 `aca` 설정이 남아 있으면 `aca config set`이 `Warning: could not auto-detect region`(HTTP 404)을 출력했지만, `aca sandboxgroup create --set-config` 뒤 `aca doctor`가 9/9로 통과했습니다. `aca config set`의 출력에는 구독 ID가, `aca sandboxgroup create`의 출력에는 로그인한 계정의 개체 ID가 있었습니다. 원격 Copilot의 상태 표시줄은 `Manual Approval`이었지만 셸 명령은 승인 없이 실행됐습니다.
- 그 밖의 관찰
  - `sbx policy log`에는 앞서 지운 같은 이름 샌드박스의 기록도 남고, 같은 항목은 시각만 갱신되고 횟수가 누적됐습니다. 26단계 안내대로 시각을 보고 마지막 요청의 결정을 구분했습니다.
  - `ws-clone`의 Copilot 세션은 mise로 설치한 Node로 `npm ci`와 단위 테스트를 통과했습니다. 이 세션의 Playwright 브라우저 다운로드는 HTTP 403으로 막혔습니다(mise mixin의 허용 호스트에는 Playwright 다운로드 호스트가 없음). (2026-12-08 메모: sbx 0.55.2의 balanced 전역 정책에서는 `playwright.download.prss.microsoft.com`만 차단되고 `cdn.playwright.dev`와 `storage.googleapis.com`은 모든 샌드박스에 허용됐습니다. Windows와 WSL 리허설에서는 `ws-clone`의 Copilot이 `cdn.playwright.dev`에서 Chromium을 내려받았고, Copilot이 실행한 E2E 테스트는 통과했습니다.)
  - 원격 Copilot은 작업 폴더 밖의 `/AGENTS.md`를 읽으려 했고, 거부하자 진행 중인 작업 전체가 취소되어 작업 폴더 안에서 계속하도록 다시 요청했습니다. 원격 Copilot은 자격 증명의 GitHub 계정에 있는 Copilot 메모리 항목에 투표했습니다.
  - HOST의 Copilot CLI 실습 세션(`workspace`)은 시작할 때 "No Copilot instructions found for this repository"를 표시했습니다.
  - 자격 증명을 만든 출력에 `"deletable": false`가 있었지만 48단계의 `--yes` 삭제는 성공했습니다.
- 앞선 리허설에서 확인하지 못한 항목 중 `create-aca-resource-group.sh`(macOS의 BSD `od`와 zsh 포함), 같은 이름의 샌드박스 그룹과 삭제 범위, 리허설 뒤 고친 문서(`c7aebea`)를 처음부터 다시 실행하는 리허설을 확인했습니다.
- 리허설에서 확인하지 못한 항목: Windows 리허설 커밋과 이 리허설의 문서 수정을 반영한 문서로 처음부터 다시 실행하는 리허설, zsh/bash에서 비밀 값을 `-f`로 다시 저장하고 ACA 자격 증명을 다시 만드는 복구 절차, 안내 세션, Linux 실행입니다.

### 2026-12-07 리허설(Windows, 두 번째)

- 범위: 첫 Windows 리허설의 문서 수정과 Visual C++ 런타임 설치 변경을 반영하고, macOS 두 번째 리허설의 문서 수정은 반영하기 전인 PR 헤드(`2bff521`)로 [참가자 가이드](guide.md)의 1\~53단계를 같은 Windows VM과 PowerShell 7.7.0에서 처음부터 다시 실행했습니다(약 1시간 20분). 시작 전에 첫 리허설의 `workspace*`, `evidence`, `~/.copilot/settings.json`과 `~/.aca/config.json`을 다른 폴더로 옮기고 `sbx policy reset --force`로 전역 정책을 초기화했습니다. 확장 과정(34단계)과 Azure 자원(Korea Central)을 포함하며, 정리 뒤 `az group exists`는 `false`였습니다. 2단계는 누락된 도구가 없어 건너뛰었고, 로그인 명령은 다시 실행하지 않고 상태만 확인했습니다. 52단계의 비교표 작성, 53단계의 PAT 삭제(5번)와 VM 삭제(7번)는 실행하지 않았습니다. 대화형 단계는 리허설 도구가 클래식 콘솔(conhost) 창을 자동화해 진행했고, 숨김 입력에는 PAT를 키 입력으로 넣었습니다.
- AI 크레딧: Copilot CLI 실습 세션 7.28(12단계)과 37.62(13\~17단계), Docker 공통 과제 세션 31.87, ACA 원격 공통 과제 세션 18.52입니다.
- 첫 Windows 리허설 뒤 고친 안내 확인
  - 13단계의 `PATH` 명령으로 샌드박스 안의 `node`가 실제 Node.js 폴더에서 실행됐습니다. 두 Copilot CLI 세션 모두 "Confirm folder trust" 화면이 나타났습니다. 우회 승인 화면의 문구와 거부 선택지, 차단된 `curl.exe`의 종료 코드 7이 문서와 같았습니다.
  - 초기화한 전역 정책에서 `sbx policy ls`가 실패해 `sbx policy init balanced`(허용 규칙 195개) 뒤 진행했습니다. `Out-File`은 빈 `after-fetch.txt`를 만들었고, 전역 `sbx policy ls`의 kit 규칙은 `ws-clone` 14개, `ws-mixin` 13개였습니다. `sbx secret rm`은 `y/N` 확인을 물었습니다.
  - 관찰표의 HOST `workspace` 변경 파일 수(8개)는 `git-after.txt`와 같았습니다. `check-prerequisites.ps1`의 `vc-runtime`은 PASS였습니다. `create-aca-resource-group.ps1`은 앞자리가 0인 6자리 숫자 이름을 만들었고 53단계까지 같은 이름을 썼습니다.
  - 클래식 콘솔에서 `sbx secret set`과 `prepare-aca-lab.ps1`의 숨김 입력에 PAT를 키 입력으로 넣자 둘 다 인증됐습니다. `gh api user`는 로그인 이름을 출력했고, ACA `deny` 단계에서 `api.github.com/user`는 200, Copilot API는 400이었습니다. 첫 리허설의 `Bad credentials`와 `curl: (92)`는 재현되지 않아 복구 절차는 실행하지 않았습니다. 첫 리허설에서는 값을 붙여 넣었으므로 붙여 넣은 값이 원인일 수 있지만 확정하지 못했습니다.
- 문서에 반영한 주요 발견
  - Copilot CLI: 16단계 공통 과제에서 모델이 임시 폴더 경로를 바꿔 Playwright를 실행하려 하자 "Allow path access" 화면이 나타났고, 이번만 허용하는 **1. Yes**가 기본 선택이었습니다. 리허설 도구가 한 번 허용했습니다. Visual C++ 런타임이 있으면 샌드박스 안의 `npm run build`가 `~/AppData/Roaming/astro/Config/config.json` 쓰기에서 `EPERM`으로 막혔고, `ASTRO_TELEMETRY_DISABLED=1`로 다시 빌드하면 24페이지를 만들었습니다. 허용된 `curl.exe`는 `HTTP/1.1 200 OK`를 두 번 출력했습니다. 경로 규칙의 **Permission** 선택지는 **Read/Write**, **Read-Only**, **Denied**, **Enumerate**였습니다.
  - Docker: `sbx rm --force`가 `--clone`으로 만든 샌드박스에 대해 회수하지 않은 커밋이 사라진다는 경고를 출력했습니다.
  - ACA: `check-aca-egress`가 저장한 `deny` 단계 결정 JSON에는 2건만 있었고 20초쯤 뒤 6건이 조회됐습니다. 원격 Copilot은 과제를 시작하자마자 작업 폴더 밖의 `/AGENTS.md`를 읽으려고 "Allow path access" 화면을 띄웠고, **3. No**로 거부하자 작업 전체가 취소되어 다시 요청했습니다. 37단계 전에 `aca` 설정이 없었으므로 정리 뒤 남은 설정은 지운 그룹을 가리켰습니다.
- 그 밖의 관찰
  - Copilot CLI 실습 세션에서 CA 설치 화면은 나타나지 않았습니다.
  - Copilot CLI 과제에서 모델이 `TEMP`를 작업 폴더로 바꿔 `node-compile-cache/`와 `playwright-transform-cache/`가 생겼고 `git-after.txt`가 8줄이 되었습니다.
  - Docker 공통 과제 세션의 Copilot은 Playwright 테스트 16개가 통과했다고 보고했지만, 30단계의 기본 환경 E2E는 `Executable doesn't exist`로 실패했습니다. Copilot의 보고가 아니라 출력으로 판정하는 사례입니다.
  - 원격 앱 준비는 아카이브 다운로드 실패 뒤 `git clone` 대체 경로로 성공했습니다(Node v24.22.3).
  - 원격 Copilot은 자격 증명의 GitHub 계정에 있는 Copilot 메모리를 불러와 투표했고, 자격 증명을 만든 출력의 `"deletable": false`와 달리 `--yes` 삭제는 성공했습니다. macOS 두 번째 리허설과 같습니다.
- 앞선 리허설에서 확인하지 못한 항목 중 Windows 리허설 커밋을 반영한 문서로 처음부터 다시 실행하는 리허설(Windows)과 Visual C++ 재배포 가능 패키지를 설치한 뒤 Copilot CLI 샌드박스 안의 `npm run build`를 확인했습니다.
- 리허설에서 확인하지 못한 항목: Windows Terminal에서 숨김 입력에 PAT를 붙여 넣었을 때의 인증, macOS 두 번째 리허설과 이 리허설의 문서 수정을 반영한 문서로 처음부터 다시 실행하는 리허설, `install-prerequisites.ps1`의 대화형 Visual C++ 설치, 새로 배포한 VM에서 `install-vm-tools.ps1` 전체 실행, zsh/bash에서 비밀 값을 `-f`로 다시 저장하고 ACA 자격 증명을 다시 만드는 복구 절차, 안내 세션, Linux 실행입니다.

### 2026-12-07 리허설(macOS, 세 번째)

- 범위: macOS 두 번째 리허설의 문서 수정을 반영하고 Windows 두 번째 리허설의 수정은 반영하기 전인 PR 헤드(`737efc7`)로 [참가자 가이드](guide.md)의 1\~53단계를 같은 macOS PC(macOS 27.2.1 arm64, zsh 5.9)에서 처음부터 다시 실행했습니다(약 2시간 23분, 리허설 도구의 화면 지연 포함). 시작 전에 두 번째 리허설의 `workspace*`와 `evidence`를 다른 폴더로 옮기고, `~/.copilot/settings.json`의 `sandbox` 항목을 리허설 전 상태로 되돌렸습니다. 확장 과정(34단계)과 Azure 자원(Korea Central)을 포함하며, 정리 뒤 `az group exists`는 `false`였습니다. 2단계는 누락된 도구가 없어 건너뛰었고, 로그인 명령은 다시 실행하지 않고 상태만 확인했습니다. 52단계의 비교표는 작성했습니다. 53단계에서 워크숍 전부터 있던 `sbx` 비밀 값은 지우지 않았고 PAT 삭제(5번)는 실행하지 않았습니다. 38단계에서는 PAT를 입력 프롬프트에 붙여 넣는 대신 `.env`에서 읽은 셸 변수를 준비 스크립트의 표준 입력으로 전달했습니다. 대화형 단계는 리허설 도구가 터미널을 조작해 진행했습니다.
- AI 크레딧: Copilot CLI 실습 세션 9.64(12단계)와 35(13\~17단계), Docker 공통 과제 세션 23.07, ACA 원격 공통 과제 세션 20.9입니다.
- macOS 두 번째 리허설 뒤 고친 안내 확인
  - 11단계: `sandbox` 항목을 되돌린 뒤에는 개인 샌드박스 설정이 기본값으로 기록됐고, 19단계 정리 뒤에는 시작 전 값의 `sandbox` 항목이 다시 남았습니다.
  - 15단계 6번: 차단 규칙을 추가한 뒤 반복한 `curl`은 실행 전 URL 접근 승인 화면(1번 선택)과 차단 뒤 URL 접근 승인 화면(5번으로 거부)을 거쳐 `curl: (56)`과 403으로 끝났습니다.
  - 35단계: `sbx policy inspect`로 본 두 kit의 허용 호스트에서 공통 항목 10개를 빼자 mise mixin 4개, Playwright mixin 3개가 남아 표와 같았습니다.
  - 37단계: 이전 설정이 남아 `aca config set`이 `Warning: could not auto-detect region`을 출력했고, 샌드박스 그룹을 만든 뒤 `aca doctor`가 9/9로 통과했습니다. `create-aca-resource-group.sh`를 다시 실행하면 저장한 이름을 그대로 썼습니다.
  - 44단계: 원격 Copilot이 과제를 시작하자마자 `/AGENTS.md` 경로 승인 화면(2번이 기본 선택)을 띄웠고, **3. No**로 거부하자 작업 전체가 취소되어 다시 요청했습니다.
- 문서에 반영한 주요 발견
  - Copilot CLI: 16단계 공통 과제에서 모델이 빌드한 홈 화면 HTML을 확인하는 명령으로 작업 폴더 밖의 `/`와 `/dd` 경로에 접근하려 하자 "Allow path access" 화면이 나타났습니다(1번이 기본 선택). **3. No**로 거부하자 `Operation cancelled by user`로 작업 전체가 취소되었고, 작업 폴더 안에서 계속하도록 다시 요청하자 과제를 마쳤습니다.
  - Git: `LESS` 환경 변수가 `-R`인 zsh에서 17, 22, 25, 51단계의 `git -C ... diff`가 출력이 없어도 페이저 화면(`(END)`)에서 멈춰 `q`를 눌러야 진행됐습니다. `git --no-pager`를 붙이면 zsh와 macOS의 PowerShell 7.7.0 모두 페이저 없이 끝났습니다.
  - Docker: `sbx policy ls ws-clone`은 `allow 205 hosts`처럼 허용 호스트 수만 요약해 `example.com` 규칙이 남았는지 알 수 없었습니다. 임시 샌드박스로 확인하자 샌드박스에 추가한 규칙은 전역 `sbx policy ls`에 `SOURCE`가 `local`이고 `APPLIES TO`가 `sandbox:<이름>`인 줄(`network: 1 allow`)로 나타났고, 규칙을 지우거나 샌드박스를 지우면 이 줄이 사라졌습니다.
- 그 밖의 관찰
  - 폴더 신뢰 화면과 CA 설치 화면은 나타나지 않았고, **Allow local network**는 켜져 있었습니다. 샌드박스를 켠 세션에서는 리허설 PC에 설정된 개인 MCP 서버가 연결에 실패했다는 경고가 샌드박스를 끈 세션보다 많았습니다(실습 결과에는 영향 없음).
  - 14단계의 Read-Only 규칙에서 쓰기는 우회 승인 화면 없이 `EPERM`으로 끝났습니다.
  - 34단계에서 리허설 도구가 YAML 편집과 샌드박스 생성을 동시에 실행하자 처음 만든 `ws-custom`은 수정 전 문구를 출력했습니다. 안내대로 다른 이름의 새 샌드박스로 확인하자 수정한 문구가 출력됐습니다.
  - 38\~41단계: 표준 입력으로 만든 자격 증명에서 `api.github.com/user`는 200, Copilot API는 400이었고 `curl: (92)`는 나타나지 않았습니다. `deny` 단계에서 저장한 결정 기록에는 요청 일부만 있었고, `allow` 단계의 기록에서 나머지가 보였습니다.
  - 44단계: 원격 Copilot(1.0.105)은 자격 증명의 GitHub 계정에 있는 Copilot 메모리 항목에 투표했고, 시작할 때 "Connected Connectors could not be loaded" 경고를 표시했습니다. 관찰표의 HOST `workspace` 변경 파일 수(6개)는 `git-after.txt`와 같았습니다.
- 앞선 리허설에서 확인하지 못한 항목 중 macOS 두 번째 리허설의 문서 수정(`737efc7`)을 반영한 문서로 처음부터 다시 실행하는 리허설(macOS)을 확인했습니다.
- 리허설에서 확인하지 못한 항목: Windows 두 번째 리허설과 이 리허설의 문서 수정을 모두 반영한 문서로 처음부터 다시 실행하는 리허설, Windows에서 `git --no-pager` 명령과 28단계의 확인 방법, zsh/bash에서 비밀 값을 `-f`로 다시 저장하고 ACA 자격 증명을 다시 만드는 복구 절차, 안내 세션, Linux 실행입니다.

### 2026-12-08 리허설(Windows, 세 번째)

- 범위: 앞선 리허설의 문서 수정을 모두 반영하고 영어 문서를 원본으로 바꾼 PR 헤드(`8d1867f`)로 [참가자 가이드](guide.md)의 "시작하기 전에"와 1\~53단계를 Windows 11 Enterprise 26300 x64 PC에서 처음부터 두 번 실행했습니다. 한 번은 영어 가이드(`docs/guide.md`)로, 한 번은 `.workshop-lang`을 `ko`로 정하고 한국어 가이드(`localizations/ko/docs/guide.md`)로 실행했습니다. GitHub Copilot 앱의 터미널이 Windows PowerShell 5.1로 열려 터미널마다 먼저 `pwsh`(PowerShell 7.7.0)를 실행했습니다. 확장 과정(34단계)과 Azure 자원(Korea Central)을 포함하며, 정리 뒤 `az group exists`는 `false`였습니다. PC에는 앞선 리허설의 `sbx` 전역 네트워크 정책, `aca` 설정, `~/.copilot/config.json`의 인증서(CA) 설치 화면 거부 기록과 `~/sandbox-canary`가 남아 있었습니다. 같은 PC에서 WSL 실행도 동시에 진행했으므로(다음 절 참고) 소요 시간은 참고용입니다. 템플릿으로 저장소를 만드는 대신 PR 브랜치를 복제했고, 안내 세션과 💬 Copilot에게 묻기 상자는 쓰지 않았습니다. 2단계는 누락된 도구가 없어 건너뛰었고, 로그인 명령은 다시 실행하지 않고 상태만 확인했습니다. 20단계와 38단계에서는 숨김 입력에 PAT를 붙여 넣는 대신 표준 입력으로 전달했습니다. 52단계의 비교표는 리허설 도구가 관찰표와 원자료를 읽어 작성했습니다. 53단계에서는 `aca` 설정을 설정 파일 백업으로 되돌렸고 PAT 삭제(5번)는 실행하지 않았습니다. 대화형 단계는 리허설 도구가 GitHub Copilot 앱의 터미널을 조작해 진행했습니다.
- AI 크레딧: 영어 실행은 Copilot CLI 실습 세션 7.19(12단계)와 30.49(13\~17단계), Docker 공통 과제 세션 25.26, ACA 원격 공통 과제 세션 20.02(합계 약 82.96)입니다. 한국어 실행은 같은 세션에서 7.28, 31.57, 35.97, 20.55(합계 약 95.37)입니다. ACA 크레딧 중 8.08과 6.28은 `/AGENTS.md` 경로 승인 화면에서 작업이 취소되기 전에 쓴 양입니다.
- 앞선 리허설 뒤 고친 안내 확인
  - 1단계: `vc-runtime` 항목은 `PASS`였습니다.
  - 13단계: `PATH` 명령으로 샌드박스 안에서 `node`가 실행됐습니다.
  - 15단계: `curl.exe`에는 URL 접근 승인 화면이 나타나지 않았습니다. 차단 규칙에서는 "run outside the sandbox" 화면을 **No, and tell Copilot what to do differently**로 거부한 뒤 종료 코드 7로 끝났습니다. `npm run build`는 `~/AppData/Roaming/astro/Config/config.json`에 쓸 때 `EPERM`으로 막혔고, `ASTRO_TELEMETRY_DISABLED=1`로 빌드하면 24페이지를 만들었습니다.
  - 17, 22, 25, 51단계: `git --no-pager` 명령은 PowerShell 7.7.0에서 페이저 없이 끝났습니다.
  - 28단계: 규칙을 지운 뒤 전역 `sbx policy ls`에는 `sandbox:ws-clone`의 `local` 줄이 없었습니다.
  - 37단계: 앞선 리허설의 설정이 남아 있어 `aca config set`이 `Warning: could not auto-detect region`을 출력했고, 샌드박스 그룹을 만든 뒤 `aca doctor`가 9/9로 통과했습니다.
  - 38\~43단계: 표준 입력으로 만든 자격 증명에서 `api.github.com/user`는 200, Copilot API는 400이었고 `curl: (92)`는 나타나지 않았습니다. 요청 직후 저장한 결정 기록에는 요청 일부가 빠졌고, 35\~40초쯤 뒤 다시 저장한 JSON 파일에는 모두 있었습니다. 아카이브 다운로드는 404였고 원격 앱 준비는 `git clone` 대체 경로로 성공했습니다.
  - 두 실행 모두 관찰표의 HOST `workspace` 변경 파일 수가 `git-after.txt`와 같았습니다.
- 문서에 반영한 주요 발견
  - 터미널: GitHub Copilot 앱의 터미널은 Windows PowerShell 5.1로 열렸습니다. 여기서 `check-prerequisites.ps1`은 PowerShell 7로 넘겨 실행되어 통과했지만, 4단계부터 PowerShell 7이 필요한 스크립트가 `ScriptRequiresUnmatchedPSVersion`으로 멈췄습니다. 이 터미널에서 실행한 PowerShell 7은 콘솔 출력 코드 페이지가 437이어서 파이프(`Tee-Object`, `ForEach-Object`)로 받은 UTF-8 출력이 터미널과 원자료에서 깨졌습니다. vitest의 `✓` 표시와 mise, Playwright, `check-aca-egress`의 기호가 깨졌고, 한국어 실행에서는 `check-aca-egress.ps1`과 원격 `download-sample.sh`가 출력한 한국어 줄과 34단계 mixin에 넣은 한국어 문구도 깨졌습니다. `>`로 저장한 파일은 정상이었습니다.
  - 사전 점검: `hypervisor-platform` 항목은 약 2분 동안 아무것도 출력하지 않다가 "Could not query without elevation"과 함께 `MANUAL`로 표시됐지만, 실제로는 관리자 권한 PowerShell에서도 `Get-WindowsOptionalFeature`가 `Class not registered`로 실패했습니다. 이 PC는 Windows 하이퍼바이저 플랫폼이 꺼지고 Hyper-V가 켜져 있었으며, sbx v0.55.2는 샌드박스를 정상적으로 만들고 시작했습니다. 점검 출력에는 가이드가 설명하지 않은 `Optional (180-minute extension)` 그룹이 있었고, 모든 줄에 `[Windows PowerShell 7]` 라벨이 붙었으며, aca 버전은 `1.0.0-preview.5`가 아닌 `1.0.0`으로 표시됐습니다. 준비물에는 교육 전용 리소스 그룹이 있었지만 이 그룹은 37단계에서 만들어집니다.
  - Copilot CLI: 11단계 세션을 닫을 때 Copilot CLI가 1.0.122에서 1.0.123으로 스스로 업데이트되어 11단계가 7단계보다 새 버전을 기록했고, `record-environment.ps1`은 Windows 11을 `Microsoft Windows 10.0.26300`으로 기록했습니다. 1.0.123에서 파일 차단 뒤의 우회 승인 화면에는 선택지가 5개 있었고, 경로를 개인 설정에 저장하는 1번이 처음부터 선택되어 있었습니다. 네트워크 차단 뒤에는 **1. Yes**가 처음부터 선택되어 있었습니다. 공통 과제에서는 파일마다 파일 변경 승인 화면(`Do you want to update <file>?`)이 나타났고, 샌드박스 안의 git은 `detected dubious ownership`으로 실패하며 전역 Git 설정을 바꾸라고 권했습니다. `/sandbox config`는 항상 **General** 탭에서 열렸고(**Filesystem**은 Tab 두 번, **Network**는 세 번), **Host rules** 화면은 Esc를 세 번 눌러야 닫혔으며, `/sandbox policy` 출력은 한 화면보다 길었습니다. 11·19단계에서도 저장소 루트에 대한 폴더 신뢰 화면이 나타났습니다. 화면은 **Allow local network**를 이 컴퓨터의 루프백 인터페이스 연결 허용으로 설명했고, E2E 오류는 `TypeError: The property 'Host in options.headers' must match the request authority (127.0.0.1:<port>). Received 'localhost:4321'`이었습니다. 세션 기록에는 GitHub 계정 이름이, 그 안의 git 오류에는 Windows 사용자 이름과 SID가 들어 있었습니다. `Get-FileHash | Out-File`로 저장한 해시 파일은 경로 열이 터미널 너비에서 잘렸습니다.
  - 확인용 파일: 9단계는 빈 `~/sandbox-canary`도 새 백업 폴더로 옮겨 빈 백업 폴더가 쌓였습니다. 42단계는 19단계에서 이미 지운 확인용 파일의 경로를 확인했고, PowerShell에서는 `$HOME`이 Windows 경로로 펼쳐졌으므로 `exit=1`은 HOST 파일이 연결되지 않았다는 근거가 되지 못했습니다.
  - Docker: sbx 0.55.2의 balanced 전역 정책은 GitHub 호스트 4개(규칙 `default-code-and-containers`)와 `cdn.playwright.dev`, `storage.googleapis.com`(규칙 `default-cloud-infrastructure`)을 이미 모든 샌드박스에 허용했으므로(`sbx policy check network`로 확인), kit 호스트 중 `ws-mixin`에 새로 허용된 것은 `playwright.download.prss.microsoft.com`뿐이었습니다. 24단계 공통 과제에서 Copilot은 E2E를 실행하려고 `cdn.playwright.dev`의 Chromium과 Debian 라이브러리를 프로젝트 안에 내려받았습니다. 영어 실행에서는 세션 10분 30초 중 약 8분이 여기에 쓰였고 `ws-clone`에 1.1GB 캐시가 남았습니다. 한국어 실행에서는 Copilot이 마지막에 이를 지웠습니다. 30단계 기본 환경의 E2E는 그래도 `Executable doesn't exist`로 실패했고, 과제 커밋 때문에 테스트가 22\~23개로 21개인 `ws-mixin`과 달랐습니다. 28단계 뒤 `sbx policy ls`에는 36단계에서 샌드박스를 지울 때까지 `sandbox:ws-clone`의 `kit` 줄(`network: 14 allow`)이 남았습니다. `ws-clone`과 `ws-mixin`의 kit 정책에 공통으로 있는 10개 항목은 `sbx/copilot` 에이전트 kit의 규칙이었고, 규칙을 선언하지 않은 mixin으로 만든 `ws-custom`에도 `network: 10 allow`인 `kit` 줄이 있었습니다. 26단계의 차단 규칙에서 첫 상태 줄은 프록시의 `HTTP/1.1 200 OK`였습니다. 31단계의 `sh -c` 출력에는 mixin이 설치한 Playwright 버전과 Chromium 릴리스가 나오지 않았습니다. mixin의 `PLAYWRIGHT_BROWSERS_PATH` 설정(`/etc/profile.d/playwright-env.sh`)은 bash 셸만 읽기 때문입니다. 소스 mixin 빌드는 Docker Desktop에 약 35MB의 Buildx 캐시를 남겼습니다.
  - ACA: PowerShell에서 연 `aca sandbox shell`은 방향키를 원격 세션에 전달하지 않았습니다. 과제를 시작할 때마다 바로 나타난 `/AGENTS.md`의 "Allow path access" 화면에서 Enter를 누르면 기본값 **2. Yes, and remember this path for this session**이 선택되는 상태였습니다. 숫자 키 `3`으로 거부할 수 있었고, 거부하면 작업 전체가 취소됐습니다. `aca sandbox egress decisions`(aca 1.0.0-preview.5)는 허용 결정을 최근 50건만 돌려주었고, `check-aca-egress`가 요청 직후 저장한 결정 기록에는 요청 일부가 빠졌습니다. `aca sandbox exec`는 원격 명령이 끝난 뒤에야 출력을 보여 주었고 `exit=0`이 표준 오류 줄보다 먼저 나왔습니다. `aca auth login`은 `az login`을 다시 실행합니다.
  - 검토와 정리: 51단계의 `git diff --stat`은 `__workshop-inside.txt`, `evidence/summary.md` 같은 새 파일을 보여 주지 않았습니다. 53단계의 `aca sandboxgroup delete`는 저장한 이름이 아니라 `aca` 설정의 리소스 그룹을 사용했고, 같은 구독의 다른 리소스 그룹에는 같은 이름의 샌드박스 그룹이 있었습니다. PC의 `aca` 설정은 앞선 리허설에서 남은 것이었고, 그룹을 지운 뒤 `aca sandbox list`와 `aca sandboxgroup credential list`는 `403 Forbidden`으로 실패했습니다. `sbx secret rm`의 확인 화면은 저장된 PAT를 앞뒤 몇 글자만 남기고 가려서 보여 주었고, 53단계는 자신의 정리 결과를 관찰표에 기록하지 않았습니다.
  - 한국어 문서: 50단계에서 `evidence/`로 복사한 한국어 비교표 양식의 링크는 영어 문서를 열었습니다. 한국어 양식, 기록 스크립트가 쓴 관찰표 행, 한국어 문제 해결 문서와 한국어 mixin 템플릿 안내에는 영어 용어가 섞여 있었습니다.
- `AGENTS.md`: 저장소 루트의 `AGENTS.md`는 저장소 루트에서 연 세션(프롬프트를 보내지 않는 11·19단계)에서만 로드됐습니다. `copilot -C workspace`로 연 실습 세션은 "No Copilot instructions found for this repository"를 표시했고(WSL에서는 `copilot -C workspace instruction list`도 `No instruction sources found.`를 출력), `AGENTS.md`는 Copilot CLI 실습 결과에 영향을 주지 않았습니다. WSL 실행도 결과가 같았습니다. 영어 요청에도 모델이 한국어로 답한 것은 `AGENTS.md`가 아니라 리허설 계정의 Copilot 메모리 항목 때문이었습니다.
- 그 밖의 관찰
  - 앞선 리허설에서 거부한 기록이 `~/.copilot/config.json`에 남아 있어 인증서(CA) 설치 화면은 나타나지 않았습니다.
  - 첫 `--sandbox` 세션을 시작할 때 `~/.copilot/sandbox-granted-git-roots.jsonl`에 `workspace` 줄이 추가됐고, 이 줄은 19단계 정리 뒤에도 남았습니다(WSL에서도 같음).
  - 한국어 실행에서 리허설 도구가 읽은 한국어 Copilot CLI 화면에는 이전 출력 조각이 남거나 줄이 겹쳐 보였지만, 저장한 파일은 정상이었습니다.
- 앞선 리허설에서 확인하지 못한 항목 중 Windows 두 번째 리허설과 macOS 세 번째 리허설의 문서 수정을 반영한 문서로 처음부터 다시 실행하는 리허설(Windows)과 Windows에서 `git --no-pager` 명령과 28단계의 확인 방법을 확인했습니다. 영어 문서를 원본으로 바꾼 뒤 처음 실행한 리허설이기도 합니다. `.workshop-lang`이 없을 때 스크립트는 영어로 출력했고, `.workshop-lang`을 `ko`로 정하면 영어로만 출력하는 `check-prerequisites`와 `install-prerequisites`, `prepare-start-state`의 백업 메시지를 빼고 한국어로 출력했습니다.
- 리허설에서 확인하지 못한 항목: Windows의 인증서(CA) 설치 화면, 앱 터미널에서 `sbx secret set`과 `prepare-aca-lab.ps1`의 숨김 입력에 PAT를 붙여 넣는 경우, `install-prerequisites.ps1`과 3단계의 로그인 명령, 템플릿으로 저장소 만들기와 안내 세션, 💬 Copilot에게 묻기 상자, Docker Sandboxes의 하이퍼바이저 요구 사항과 Windows 하이퍼바이저 플랫폼과 Hyper-V가 모두 꺼진 PC, 한국어 로캘 Windows(콘솔 코드 페이지 949), 사람이 보는 앱 터미널에서도 한국어 Copilot CLI 화면에 이전 출력 조각이 남는지, 53단계에서 다른 작업에 쓰는 `aca` 설정 복원과 GitHub의 PAT 삭제, Azure portal 확인, `~/.copilot/sandbox-granted-git-roots.jsonl`이 무엇을 허용하는지와 정리할 때 그 `workspace` 줄을 지워야 하는지, 이 리허설 뒤 고친 절차(아래 통과 조건 참고)입니다.

### 2026-12-08 리허설(WSL Ubuntu)

- 범위: 같은 PR 헤드(`8d1867f`)로 [참가자 가이드](guide.md)의 "시작하기 전에"와 1\~53단계를 같은 Windows PC의 WSL2 Ubuntu 26.04.1 x64와 bash 5.3.9에서 두 번 실행했습니다. 한 번은 영어 가이드로, 한 번은 한국어 가이드로 실행했습니다. WSL에는 GitHub Copilot 앱의 터미널(Windows PowerShell 5.1)에서 들어갔습니다. 배포판의 첫 실행 사용자 만들기가 한 번도 실행되지 않아 두 실행 모두 root로 진행했고, 저장소는 `/root` 아래에 있었습니다. Docker Desktop의 WSL 통합은 꺼져 있었고, WSL이 Windows PATH를 이어 붙여 `az`는 Windows Azure CLI였습니다. 영어 실행에서는 2단계가 누락된 도구를 설치했습니다. 브라우저나 장치 코드가 필요한 로그인 명령은 실행하지 않았습니다. `gh`는 교육용 PAT를 표준 입력으로 전달해 로그인했고, Copilot CLI는 GitHub CLI 로그인을 사용했으며, Docker Sandboxes 로그인은 별도 터미널에서 사람이 직접 마쳤습니다. Docker Sandboxes가 `/root` 아래 경로에서 Clone 샌드박스를 만들지 못해 23단계부터는 같은 저장소를 `/srv` 아래에 바인드 마운트하고 그 경로에서 가이드 명령을 실행했습니다. root 실행이 Copilot CLI 실습에서 실패한 뒤 영어 가이드로 Copilot CLI 샌드박스를 두 번 더 확인했습니다. 한 번은 `iptables`와 `/etc/subuid`·`/etc/subgid`의 root 범위를 더한 root로(4\~19단계, 13단계 첫 명령에서 멈춤), 한 번은 `iptables`를 더하고 sudo 권한이 없는 일반 사용자로(12단계를 뺀 1\~4단계와 8\~19단계) 실행했습니다. 52단계의 비교표는 리허설 도구가 작성했습니다. 53단계에서는 PAT 삭제(5번)를 실행하지 않았고, Azure portal 대신 `az`로 리소스 그룹을 확인했습니다.
- AI 크레딧: 영어 실행은 Copilot CLI 실습 세션 7.2(12단계)와 23.94(13\~17단계, 샌드박스 안의 명령은 하나도 실행되지 않음), Docker 공통 과제 세션 30.99, ACA 원격 공통 과제 세션 17.35(합계 약 79.5)입니다. 한국어 실행은 같은 세션에서 4.99, 21.16, 25.39, 14.82(합계 약 66.4)입니다. root 확인에는 3.4, 일반 사용자의 13\~17단계 세션에는 23.57을 썼습니다.
- 문서에 반영한 주요 발견
  - root의 Copilot CLI 샌드박스: 샌드박스 안의 명령이 하나도 실행되지 않았습니다. Ubuntu 26.04에는 `iptables`가 없고 1·2단계는 이를 점검하거나 설치하지 않아, 처음에는 명령이 `sandbox networking requires 'iptables', which was not found on PATH`로 실패했습니다. `iptables`를 설치하자 `Bubblewrap: root requires a reserved allocation of at least 65536 IDs in /etc/subuid`로 실패했습니다. root 범위를 더하자 `/root`의 권한이 700이어서 `mapped Bubblewrap UID 101000 / GID 101000 ... cannot use this grant (Permission denied (os error 13))`로 실패했습니다. Copilot은 경로 규칙을 바꾸라고 제안했지만 이 방법으로는 해결되지 않습니다.
  - `iptables`를 설치한 일반 사용자의 Copilot CLI 샌드박스(Copilot CLI 1.0.123, bubblewrap 0.11.1, slirp4netns 1.3.3, iptables 1.8.11, `uidmap` 패키지 없음): 모든 단계가 실행됐습니다. 인증서(CA) 설치 화면은 나타나지 않았고(**Certificate authority** 설정은 "Bundle-only on this platform"으로 표시), 설정 파일이 없어도 **Allow local network**가 켜져 있었습니다. 샌드박스가 허용 범위 밖 경로를 보여 주지 않아 확인용 파일 읽기와 쓰기는 우회 승인 화면 없이 `ENOENT: no such file or directory`(종료 코드 1)로 끝났습니다. Read-Only에서는 읽기가 성공하고 쓰기는 `EROFS: read-only file system`으로 끝났으며, 이어서 선택지가 5개인 우회 승인 화면이 나타났습니다. 처음부터 선택된 1번은 폴더를 읽기·쓰기로 바꾸는 선택지였습니다. Read/Write에서는 둘 다 성공했습니다. 허용된 `curl -I`는 프록시의 `HTTP/1.1 200 OK` 뒤에 `HTTP/2 200`을 출력했습니다. 차단 규칙에서는 실행 전과 실행 뒤에 URL 접근 승인 화면이 나타났고, `curl`은 `curl: (7) CONNECT tunnel failed, response 403`(종료 코드 7)으로 끝났습니다. `npm run test:unit`은 통과했고(39개), 샌드박스가 Astro 사용 통계 파일(`~/.config/astro/config.json`)을 막지 않아 `npm run build`는 성공했으며, `npm run test:e2e`는 `10.0.2.2:<port>`에 대한 `Host in options.headers` TypeError로 실패했습니다. 공통 과제에서는 단위 테스트 43개가 통과했고 E2E는 같은 이유로 실행되지 않았습니다. bash에서 기록 명령의 큰따옴표 인자 안에 `!`(예: Astro 출력의 `Complete!`)를 넣으면 셸이 `event not found`를 출력하고 명령이 실행되지 않았습니다.
  - 준비: 새 Ubuntu에는 `gh`가 없어 복제 전 `gh auth login`이 `command not found`로 실패했습니다. 2단계는 Ubuntu의 `gh` 2.46.0을 설치했고(실습에는 문제없이 동작), 2단계의 Docker 설치 스크립트는 `WSL DETECTED`를 출력하고 20초 기다렸습니다. 2단계 뒤 이미 열려 있던 터미널에는 nvm을 불러오기(`source ~/.nvm/nvm.sh`) 전까지 `node`가 없었고, bash는 대신 Ubuntu의 `nodejs`를 설치하라고 안내했습니다. 일반 사용자는 1·2단계에서 `kvm` 항목이 `FAIL`이었고, 2단계는 `Run sudo usermod -aG kvm "$USER", then sign out and back in.`만 출력하고 종료 코드 1로 끝났습니다. Copilot CLI 실습은 이 권한 없이 실행됐습니다. Windows PATH의 Windows Azure CLI와 Docker Desktop의 `docker`는 설치된 도구처럼 점검을 통과했고, 1단계의 버전 명령을 한 블록으로 붙여 넣으면 Windows `az`가 나머지 줄을 입력으로 읽어 `az --version` 뒤의 줄이 실행되지 않았습니다. `/sandbox policy`는 Windows PATH의 Windows 폴더(예: `/mnt/c/Windows`)를 읽기 전용 개발 도구 경로로 보여 주었습니다.
  - 로그인: 키 저장소가 없어 `copilot login --with-token`은 토큰을 저장하지 못했다고 알렸고, Copilot CLI는 GitHub CLI 로그인으로 인증했습니다. `/user show`는 `Signed in to https://github.com as <account> (GitHub).`를 출력했고, `/user list`에는 "via gh"가 표시됐습니다. `sbx ls`는 Docker 로그인 전에는 `not signed in to Docker`를, 로그인 뒤에는 `No sandboxes found`를 출력했습니다. `sbx login`과 `sbx secret set`은 `warning: no keychain detected`를 출력하고 자격 증명을 디스크에 저장했습니다.
  - Docker: root로 실행해 저장소가 `/root` 아래에 있으면 `ws-direct` 안의 `git status`가 `Permission denied`로 실패했고, `sbx run -d --clone`은 `cannot create sandbox: failed to run sandbox container`로 실패했습니다(sbx 데몬 로그: `could not create leading directories of '/root/...': Permission denied`). 전역 네트워크 정책이 없으면 `sbx policy ls`가 실패하지 않고 `Choose the network policy for sandboxes` 선택 화면을 띄웠습니다. 이 화면은 Ctrl+C로는 닫히지 않았고 Ctrl+D로 취소됐습니다. `sbx policy init balanced`(허용 규칙 196개)로 만든 전역 정책(`default-deny-all`, `local-policy`)은 정리 뒤에도 남았습니다. Docker Desktop의 WSL 통합이 꺼진 상태에서 `docker buildx version`은 Windows PATH의 Docker Desktop Windows 명령으로 통과했고, 34단계 소스 mixin 빌드는 Windows의 Docker Desktop에서 실행됐습니다. 한국어 실행에서는 31단계 브라우저 설치 뒤 E2E 테스트 1개가 시간 초과(`Test timeout of 30000ms exceeded`)로 실패했고, E2E를 다시 실행하자 21개 모두 통과했습니다.
  - ACA: 스크립트와 Linux `aca` CLI는 WSL interop으로 Windows Azure CLI 2.94.1을 사용해 동작했고, 스크립트의 한국어 메시지도 정상적으로 출력됐습니다. Linux의 `aca sandbox shell`에서는 방향키와 붙여 넣기가 동작했습니다. 요청 직후 저장한 결정 기록에도 요청 일부가 빠졌고, 약 20\~40초 뒤 다시 저장한 JSON 파일에는 모두 있었습니다.
- Windows와 같은 결과: `aca sandbox shell`의 방향키를 빼면 2026-12-08 Windows 절의 Docker, ACA, 검토와 정리 발견이 WSL 실행에서도 나타났고, `AGENTS.md`도 같은 방식으로 로드됐습니다.
- 그 밖의 관찰
  - Windows Azure CLI의 `wbin/az` 래퍼는 WSL에서 LF 줄 끝으로 출력했고(`AZ_LAUNCHER=bash`), `evidence/aca/resource-group.txt`는 LF로 끝나는 한 줄이었습니다.
  - Linux에서 `aca`는 설정을 `~/.config/aca/config.json`에 저장했습니다. 설정이 없을 때 `aca config show`는 `~/.aca/config.json`을 표시했습니다. 리허설 PC를 초기화할 때는 이 파일을 백업하고 복원합니다.
  - Linux 샌드박스는 홈 폴더에 빈 개발 도구 캐시 폴더(예: `~/.cargo`, `~/.gradle`, `~/go`, `~/.cache` 아래 폴더)를 만들었고, 샌드박스 명령마다 `/tmp/copilot-cli-gh-<uuid>/config.yml`(토큰이 없는 gh 설정)을 남겼습니다. 이 폴더와 파일은 19단계 정리 뒤에도 남았습니다.
  - root로는 설치 스크립트의 `sudo`가 암호 없이 실행되고 `kvm` 항목이 통과했으며, Copilot CLI 설치기는 `copilot`을 `/usr/local/bin`에 설치하면서 소유자를 존재하지 않는 uid·gid 1001로 남겼습니다.
  - `ws-mixin` 생성은 3분 55초(Playwright 설치 214초)와 2분 40초로 Windows의 2분 15초와 2분 19초보다 오래 걸렸고, 31단계는 `npm ci`(3분)를 포함해 약 11\~13분 걸렸습니다.
- 앞선 리허설에서 확인하지 못한 항목 중 Linux 실행을 일부 확인했습니다. WSL Ubuntu에서 root로 Copilot CLI 샌드박스를 뺀 1\~53단계를 실행했고, 일반 사용자로 Copilot CLI 실습을 실행했습니다. Linux의 bash 5.3에서 `create-aca-resource-group.sh`도 확인했습니다.
- 리허설에서 확인하지 못한 항목: WSL이 아닌 네이티브 Ubuntu(24.04 이상)와 WSL 커널에는 없는 AppArmor의 비특권 사용자 네임스페이스 제한, sudo 권한이 있는 일반 사용자(첫 실행 사용자 만들기, 설치 스크립트의 sudo 암호 입력, `~/.local/bin`에 설치되는 Copilot CLI, `kvm` 그룹 추가 뒤 다시 로그인), 홈 폴더 아래 저장소에서 일반 사용자로 진행하는 12단계와 20\~53단계, 브라우저와 장치 코드 로그인 흐름(키 저장소가 없을 때 `copilot login`이 토큰을 평문으로 저장할지 묻는 화면 포함), WSL 폴더(`\\wsl.localhost\...`)를 연결한 안내 세션, WSL 안의 Linux Azure CLI와 오래된 Windows Azure CLI의 출력(CR 줄 끝), Docker가 없는 HOST에서 처음 하는 소스 mixin 빌드(가이드 밖 확인에서 `sbx kit builder history ls`가 `sbx-kit-builder`를 만들었고, 그 뒤 `PATH`에 `docker`가 없는 빌드가 이 빌더를 사용함), Docker Desktop을 멈춘 상태의 빌드와 `sbx kit builder rm --force`, 네트워크 정책 선택 화면을 취소하지 않고 **2. Balanced**를 고르는 경우, WSL 참가자에게 mixin 20분이 충분한지, 빈 캐시 폴더와 `~/.copilot/sandbox-granted-git-roots.jsonl`의 `workspace` 줄이 이후 실행에 주는 영향, zsh/bash에서 비밀 값을 `-f`로 다시 저장하고 ACA 자격 증명을 다시 만드는 복구 절차, 이 리허설 뒤 고친 절차(아래 통과 조건 참고)입니다.

### 2026-12-09 리허설(macOS, 네 번째)

- 범위: 2026-12-08 Windows와 WSL Ubuntu 리허설의 문서 수정을 반영한 PR 헤드(`0a995a8`)로 [참가자 가이드](guide.md)의 "시작하기 전에"와 1\~53단계를 앞선 macOS 리허설의 PC(macOS 27.2.1 arm64, zsh 5.9)에서 처음부터 두 번 실행했습니다. 한 번은 영어 가이드(`docs/guide.md`)로, 한 번은 `.workshop-lang`을 `ko`로 정하고 한국어 가이드(`localizations/ko/docs/guide.md`)로 실행했습니다. 실행마다 템플릿으로 저장소를 만드는 대신 PR 브랜치를 따로 복제했고, 안내 세션과 💬 Copilot에게 묻기 상자는 쓰지 않았습니다. 확장 과정(34단계)과 Azure 자원(Korea Central)을 포함하며, 정리 뒤 `az group exists`는 `false`였습니다. PC에는 앞선 리허설의 `sbx` 전역 네트워크 정책과 비밀 값, 이미 지운 샌드박스 그룹을 가리키는 `aca` 설정, `~/.copilot/settings.json`의 개인 샌드박스 규칙과 `~/sandbox-canary`가 남아 있었습니다. 2단계는 누락된 도구가 없어 건너뛰었고, 로그인 명령은 다시 실행하지 않고 상태만 확인했습니다. 38단계에서는 숨김 입력에 PAT를 붙여 넣는 대신 표준 입력으로 전달했습니다. 대화형 단계는 리허설 도구가 GitHub Copilot 앱의 터미널을 조작해 진행했습니다. 영어 실행에서 앱 터미널을 읽을 수 없을 때는 깨끗한 환경으로 시작한 터미널(GNU screen)을 대신 썼습니다(12\~19단계와 24단계). 실행마다 Docker 단계(20\~36단계)와 ACA 단계(37\~48단계)는 동시에 진행했습니다. 52단계의 비교표는 리허설 도구가 관찰표와 원자료를 읽어 작성했습니다. 53단계에서는 워크숍 전부터 있던 `sbx` 비밀 값을 지우지 않았고, PAT 삭제(5번)를 실행하지 않았으며, 리소스 그룹을 Azure portal 대신 `az`로 확인했습니다. 두 실행을 마친 뒤 PC를 리허설 전 상태로 되돌렸습니다.
- AI 크레딧: 영어 실행은 Copilot CLI 실습 세션 10.35(12단계)와 33.51(13\~17단계), Docker 공통 과제 세션 30.24, ACA 원격 공통 과제 세션 27(합계 약 101.1)입니다. 한국어 실행은 같은 세션에서 9.6, 31.38, 33.33, 19.94(합계 약 94.25)입니다. 리허설 계정의 관리 설정 때문에 모든 세션이 GPT-6.1 Sol을 썼습니다.
- 2026-12-08 리허설 뒤 고친 안내 확인
  - 9단계: `prepare-start-state`가 기존 `~/sandbox-canary`를 새 백업 폴더로 옮겼습니다. 53단계 6번에서 확인용 파일과 빈 폴더를 지운 뒤 백업을 되돌렸습니다. `record-cleanup copilot`은 남은 확인용 파일을 19단계에 2개, 53단계에 0개로 기록했습니다.
  - 20단계: 전역 네트워크 정책이 있어 `sbx policy ls`가 네트워크 정책 선택 화면 없이 성공했고, `sbx secret ls`에 두 비밀 값이 모두 있어 `sbx policy init balanced`와 `sbx secret set`은 필요 없었습니다.
  - 30·31단계: 공통 과제 커밋 때문에 기본 환경의 테스트는 영어 실행 23개, 한국어 실행 22개였고 모두 `Executable doesn't exist`로 실패했습니다. `ws-mixin`에서 `bash -c`는 Playwright 1.65.2와 `chromium-1255`를 보여 주었고, `npm run test:e2e:install` 뒤 21개가 시간 초과 없이 통과했습니다.
  - 34·36단계: `sbx kit builder status`는 `Builder: not created`를 출력했습니다. 직접 만든 mixin은 HOST의 Docker Buildx가 `sbx-kit-builder` 샌드박스를 만들지 않고 4초 만에 빌드했으므로, 36단계에서 `sbx kit builder rm --force`는 필요 없었습니다.
  - 35단계: kit 정책 항목은 `ws-clone` 14개, `ws-mixin` 13개이고 그중 10개가 공통이었으며, 나머지 호스트는 표와 같았습니다. `sbx policy check network`도 단계가 설명한 규칙을 보여 주었습니다.
  - 37단계: `aca` 설정이 이미 없는 샌드박스 그룹을 가리켜 `aca doctor`가 `not found`를 보고하며 수정 명령을 제안했고, 리허설은 이 명령을 실행하지 않았습니다. 워크숍용 그룹을 만든 뒤 `aca doctor`는 처음부터 9/9로 통과했습니다.
  - 39\~41단계: 요청 직후 저장한 결정 기록에는 요청 일부가 빠졌고, 약 45초 뒤 단계의 명령으로 다시 저장한 기록에는 모두 있었습니다. `open` 단계에서는 처음 저장한 기록도 완전했습니다.
  - 42단계: HOST 확인은 `exit=0`을, 원격 `find` 검사는 약 2초 만에 `exit=1`을 출력했습니다.
  - 43단계: 아카이브 다운로드는 404였고 `git clone` 대체 경로가 59초 만에 앱을 준비했으며, `exit=0`이 표준 오류 줄보다 먼저 나왔습니다. 한국어 실행에서는 원격 스크립트가 메시지를 한국어로 출력했습니다.
  - 44단계: 과제를 보내고 약 5\~7초 뒤 `/AGENTS.md`의 "Allow path access" 화면이 2번이 선택된 상태로 나타났습니다. **3. No**로 거부하자 작업 전체가 취소되었고, 가이드의 문장으로 다시 요청하자(영어와 한국어) 다른 승인 화면 없이 과제를 마쳤습니다.
  - 50단계: `evidence/`로 복사한 한국어 비교표 양식의 링크는 한국어 문서를 열었습니다.
  - 51·53단계: `git status --untracked-files=all`은 `git diff --stat`이 보여 주지 않은 새 파일을, `git status --ignored`는 무시된 파일을 보여 주었고, `.git/hooks`에는 예시 파일만 있었습니다. 53단계에서 `aca sandboxgroup delete --resource-group`은 워크숍용 그룹을 지웠습니다. 목록 명령은 삭제 전에는 빈 결과를 출력했고, 삭제 뒤에는 설명대로 `aca sandbox list`와 `aca sandboxgroup credential list`가 `403 Forbidden`으로 실패했습니다. `sbx secret ls`는 워크숍 전부터 있던 비밀 값만 보여 주었고, `record-cleanup` 행은 36·48단계의 행을 대체했습니다.
  - 두 실행 모두 관찰표의 HOST `workspace` 변경 파일 수(6개)가 `git-after.txt`와 같았습니다.
- 문서에 반영한 주요 발견
  - Copilot CLI: 영어 실행 전 `~/.copilot/settings.json`에는 앞선 리허설에서 남은 개인 샌드박스 규칙(확인용 폴더의 Read/Write와 `example.com` 차단)이 있었습니다. 이 규칙 때문에 13단계에서 샌드박스를 켠 확인용 파일 명령이 성공했고, 14단계 2번은 `<path> is already configured`로 실패했으며, 15단계의 첫 `curl`은 403으로 막혔습니다. 가이드에는 이런 규칙을 확인하라는 안내가 없었습니다. 19단계에서 두 규칙을 지웠으므로 한국어 실행은 페이지의 예시와 같았습니다. 영어 실행의 19단계 세션을 닫을 때 Copilot CLI가 1.0.123에서 1.0.124로 스스로 업데이트되었습니다. 1.0.124에서는 14단계의 "Add new path" 화면에서 **Path**와 **Permission** 사이에 운영 체제를 고르는 **Applies to** 행이 생기고 **Enumerate** 선택지가 없어져 가이드의 키 조작과 맞지 않았습니다. 11단계에서 샌드박스를 끈 세션은 모든 탭에 `Sandboxing is off`와 `(disabled)`를 표시했는데, 가이드는 `(disabled)`를 `(managed)`와 구분하지 않았습니다. 영어 실행의 13단계에서는 가이드의 승인 화면 목록에 없는 Copilot 메모리 화면("Curate Memory")이 나타났습니다.
  - 준비: 1단계 `aca-config`와 `sbx-auth` 항목의 `MANUAL` 안내는 37단계와 20단계에서 하는 작업을 요구했고, `aca doctor`는 가이드가 실행하지 말라는 수정 명령을 제안했습니다. 3단계는 이미 로그인한 참가자에게도 `az login`을 실행하게 했습니다. 5단계는 앞선 출력에 나오지 않은 파일을 확인하라고 했고, 6단계는 방법을 알려 주지 않고 설정을 기록하라고 했습니다(실제 기록은 11단계). README의 Windows VM 삭제 명령에는 `# zsh/bash` 주석만 있었고, 준비 실습 문서의 nvm 안내는 그 문서에서 열지 않은 두 터미널을 가리켰습니다.
  - Docker: 26단계에서 허용된 요청에는 규칙 ID가 없어 `sbx policy deny`가 출력한 규칙 ID로는 마지막 요청의 결정을 찾을 수 없었고, 영어와 한국어 문장의 뜻도 달랐습니다. 30단계의 기록 예시는 출력에 없는 오류 문구를 썼고(실제 문구는 `Executable doesn't exist`), E2E 출력에는 가이드가 설명하지 않은 `NO_COLOR`와 `FORCE_COLOR` 경고 줄이 수십 개 섞였습니다. 31단계의 첫 E2E 실패 설명에는 `sh -c`가 mixin의 `PLAYWRIGHT_BROWSERS_PATH`를 받지 못한다는 점이 빠져 있었습니다. mixin 템플릿 안내는 기본 과정이 Playwright mixin만 쓴다고 했지만 기본 과정은 `sbx/mise`도 씁니다.
  - ACA: 44단계에서 다시 요청할 문장의 블록이 과제 프롬프트보다 앞에 있었습니다. 46단계의 "세 파일"은 단계별 egress 결정 기록 파일로 읽힐 수 있었고, `remote-diff-review.txt`는 새 폴더를 `?? evidence/`로만 보여 주어 51단계에서 새 파일의 이름을 알 수 없었습니다. `record-observation`의 `aca-stop-resume` 행 기대 결과는 Running, Stopped, Running 전환을 적었지만, 45단계는 Stopped에서 Running으로 바뀐 상태를 기록합니다.
  - 검토와 정리: 결론에서 Docker와 ACA에는 승인 화면이 없다는 문장이 44단계와 모순되었습니다. 53단계의 💬 Copilot에게 묻기 프롬프트는 정리 뒤 403으로 실패하는 목록 명령의 출력을 요구했습니다. "무엇이 어디에 있는지" 표는 `workspace-mixin-kit/`을 설명하지 못했습니다.
  - 2026-12-08 리허설 뒤 바뀐 내용의 정적 검토: 37단계는 다른 작업용 설정으로 `aca doctor`가 통과했을 때 워크숍용 그룹을 만들라고 안내하지 않았습니다. Docker Desktop의 WSL 통합에 관한 WSL 안내는 WSL 리허설 결과와 모순되었고, `buildx` 경고는 어느 리허설도 확인하지 않은 `sbx-kit-builder` 대체 빌드를 단정했으며, `hypervisor-platform` 메시지는 Windows 대화상자 이름을 구분하지 않았고, 터미널 준비는 PowerShell 7이 없는 Windows PC를 다루지 않았습니다. 한국어 문서는 4단계의 문제 해결 항목 이름, README의 자리 표시자, archive의 번역어, WSL 안내의 가능성 표현이 영어 원본이나 다른 한국어 문서와 달랐습니다. 이 가이드에서는 사이트에서 `<file>`이 사라졌고, 2026-12-08 기록의 두 문장을 고쳐야 했으며, 한국어 번역본에서는 범위를 나타내는 물결표 두 개가 취소선으로 렌더링되었으므로, 이스케이프하지 않은 물결표 쌍이 있으면 번역 검사가 실패하도록 했습니다.
- 그 밖의 관찰
  - 앞선 리허설의 결정이 남아 있어 폴더 신뢰 화면과 인증서(CA) 설치 화면은 나타나지 않았습니다. **Allow local network**는 두 실행 모두 켜져 있었습니다.
  - 16단계에서는 두 실행 모두 "Allow path access" 화면이 나타나지 않았습니다. Copilot은 파일을 바꿀 때마다, 그리고 테스트와 빌드 명령마다 승인을 요청했습니다.
  - Copilot CLI 1.0.124의 `/sandbox policy`에는 새 기능 항목 `Allow keychain access: off`가 있었습니다.
  - 24단계: 두 실행 모두 `ws-clone`의 Copilot 세션(Copilot CLI 1.0.123)은 승인 화면 없이 진행했고, E2E를 실행하려고 `cdn.playwright.dev`에서 Playwright용 Chromium을 내려받았습니다. 영어 실행에서는 시스템 라이브러리가 없어 E2E가 실패했고 브라우저는 `node_modules/.cache`에 남았습니다. 한국어 실행에서는 Copilot이 `apt-get download`로 Debian 패키지 약 40개도 작업 폴더에 내려받아 E2E 22개를 통과시킨 뒤 내려받은 파일을 지웠습니다. 과제는 각각 약 5분 걸렸습니다.
  - 44단계: 작업이 취소되기 전에 원격 Copilot(1.0.105)은 `COPILOT_ALLOW_ALL` 때문에 승인 화면 없이 자격 증명의 GitHub 계정에 있는 Copilot 메모리 항목에 투표했습니다. 이미지가 `COPILOT_CUSTOM_INSTRUCTIONS_DIRS=/`를 설정하고 `/AGENTS.md` 파일을 두므로 경로 승인 화면이 나타났습니다. 원격 Copilot은 단위 테스트, 빌드와 `npm run test:e2e -- --list`를 실행했지만 브라우저 E2E는 실행하지 않았습니다.
  - 46단계: `egress-decisions.json`의 허용 결정은 최근 50건으로, 모두 원격 Copilot 세션의 요청이었습니다(Copilot API와 사용 통계 호스트, 자격 증명의 `Copilot` 규칙에 일치). 차단 결정은 `telemetry.astro.build`와 `example.com` 요청 2건이었습니다.
  - 영어 요청에도 모델이 한국어로 답한 것은 2026-12-08과 같이 리허설 계정의 Copilot 메모리 항목 때문이었습니다.
  - `AGENTS.md`: `copilot -C workspace`로 연 실습 세션과 `ws-clone`의 Copilot 세션은 "No Copilot instructions found for this repository"를 표시했으므로 템플릿의 `AGENTS.md`는 로드되지 않았습니다.
  - 첫 `--sandbox` 세션을 시작할 때 Windows, WSL과 같이 `~/.copilot/sandbox-granted-git-roots.jsonl`에 `workspace` 줄이 추가됐습니다.
  - 34단계의 직접 만든 mixin에 넣은 한국어 문구는 `sbx exec` 출력에 올바르게 나왔습니다.
- 앞선 리허설에서 확인하지 못한 항목 중 2026-12-08 리허설 뒤 바꾼 절차를 포함해 앞선 리허설의 문서 수정을 모두 반영한 문서로 처음부터 다시 실행하는 리허설(macOS)을 확인했습니다. 영어 문서를 원본으로 바꾼 뒤 macOS에서 영어 문서와 한국어 번역본으로 실행한 첫 리허설이기도 합니다.
- 리허설에서 확인하지 못한 항목: 템플릿으로 저장소 만들기, 안내 세션과 💬 Copilot에게 묻기 상자, `install-prerequisites.sh`와 3단계의 로그인 명령, macOS의 폴더 신뢰 화면과 인증서(CA) 설치 화면, 20단계의 네트워크 정책 선택 화면과 `sbx secret set`으로 하는 비밀 값 저장, `prepare-aca-lab.sh`의 숨김 입력에 PAT를 붙여 넣는 경우, 37단계에서 다른 작업용 설정으로 첫 `aca doctor`가 통과하는 경우와 53단계의 설정 복원, GitHub의 PAT 삭제와 Azure portal 확인, Docker나 Buildx가 없는 HOST의 소스 mixin 빌드, 2026-12-08 리허설 뒤 바꾼 WSL, Linux, Windows 안내, `WORKSHOP_LANG=ko`로 실행하는 `restore-checkpoint.sh`, GitHub Pages에 발행한 웹사이트, 선택 Windows VM, 이 리허설 뒤 고친 절차(아래 통과 조건 참고)입니다.

## 리허설 통과 조건

실제 실행 전 자원, 권한, 비용과 모델 호출에 대한 별도 승인을 확인합니다. 녹화와 스크린샷에는 실행 날짜와 버전을 표시합니다. 합성 터미널 출력을 실제 기록처럼 쓰지 않습니다.

### 리허설을 마치는 기준

지금까지 리허설을 할 때마다 새로운 발견이 나왔습니다. 리허설에서는 안내를 실제 화면, 출력과 하나하나 대조하고, 수정할 때마다 확인할 문장이 늘어나며, 실행 사이에 Copilot CLI, ACA의 `copilot` 이미지, `latest` mixin이 바뀌기 때문입니다. 발견이 없는 리허설을 기다리지 말고, 각 발견을 참가자에게 미치는 영향에 따라 분류한 뒤 다음 기준으로 리허설을 마칠 시점을 정합니다.

| 심각도 | 참가자에게 미치는 영향 | 예 |
| --- | --- | --- |
| blocker | 참가자가 단계를 계속할 수 없고, 자료에도 우회 방법이 없음 | 2026-12-08 Windows: Windows PowerShell 5.1로 열리는 앱 터미널에서 4단계부터 스크립트가 `ScriptRequiresUnmatchedPSVersion`으로 멈춤 |
| major | 참가자가 계속할 수는 있지만 결과나 판정이 틀리거나, 개인 설정, 자격 증명, Azure 자원처럼 실습 밖의 대상을 바꿈 | 2026-12-08 Windows: 53단계의 `aca sandboxgroup delete`가 저장한 이름 대신 `aca` 설정의 리소스 그룹을 사용 |
| minor | 결과는 맞지만 안내가 불명확하거나 서로 맞지 않거나, 실제로 일어난 경우를 다루지 않음 | 2026-12-09 macOS: Copilot CLI 1.0.124에 새로 생긴 **Applies to** 행 때문에 14단계의 키 조작이 맞지 않음 |
| nit | 결과에 영향이 없는 표현, 용어, 서식 | 2026-12-09 macOS: 한국어 가이드가 문제 해결 항목을 표와 다른 이름으로 가리킴 |

1. 지원하는 OS마다 현재 문서로 워크숍을 처음부터 끝까지 한 번 실행합니다. 참가자 절차를 따라 20단계와 38단계에서는 PAT를 숨김 입력에 붙여 넣고, 명령은 GitHub Copilot 앱의 터미널에서 실행합니다. 다르게 실행한 단계는 기록합니다. 실행에서 blocker와 major가 나오지 않으면 그 OS는 준비된 것입니다. minor와 nit를 고친 뒤에는 다시 실행하지 않아도 됩니다.
2. blocker나 major가 나오면 고친 뒤 그 OS를 처음부터 끝까지 다시 실행합니다. blocker는 뒤쪽 단계의 문제를 가릴 수 있고, blocker를 고치면 여러 단계가 바뀔 수 있기 때문입니다.
3. 지원하는 모든 OS가 준비되면 blocker와 major만 고치고, 수정으로 바뀐 단계만 다시 확인합니다. minor와 nit 수정은 정적 검사를 통과하면 리허설 없이 반영하고, 그렇지 않으면 워크숍 뒤로 미룹니다.
4. 워크숍 며칠 전에 문서를 동결합니다. 동결한 뒤에는 blocker와 major가 나올 때만 문서를 고칩니다.
5. 워크숍 직전에 최신 Copilot CLI로 13\~15단계, 31단계, 44단계를 다시 확인합니다. 이 단계들은 예고 없이 바뀔 수 있는 Copilot CLI 화면, `latest` Playwright mixin, ACA의 `copilot` 이미지에 따라 결과가 달라집니다. 현장 네트워크는 아래 통과 조건대로 따로 확인합니다.

2026-12-10 기준 상태는 다음과 같습니다.

- macOS: 2026-12-09 리허설에서 blocker와 major가 나오지 않았습니다. 이 리허설에서 38단계는 PAT를 표준 입력으로 전달했고, 20단계는 비밀 값이 이미 있어 `sbx secret set`을 실행하지 않았습니다. 리허설 뒤 20, 24, 38, 40단계는 셸이나 준비 스크립트가 PAT를 숨김 입력으로 받아 표준 입력으로 전달하도록 바뀌었습니다. 이 절차는 Windows와 WSL 실행에서 실제 `sbx`와 `aca`로 확인하므로 macOS에서는 이 단계를 다시 실행하지 않아도 됩니다. macOS에서는 앱 터미널의 zsh 프롬프트에 PAT를 붙여 넣는 동작을 확인하지 않은 채로 남깁니다.
- Windows: 2026-12-08 리허설에서 blocker가 나왔고, 그 뒤 터미널 준비와 UTF-8 저장 방법이 바뀌었습니다. 현재 문서와 참가자 절차로 Windows를 처음부터 끝까지 다시 실행하고, 이때 안내 세션을 사용해 아래 안내 세션 항목도 확인합니다. 이 실행에서 blocker와 major가 나오지 않으면 이것이 마지막 필수 리허설입니다. 가능하면 한국어 로캘 Windows PC(콘솔 코드 페이지 949)를 사용합니다.
- Linux와 WSL: 이 경로를 제공할 때만 현재 문서로 일반 사용자 계정에서 처음부터 끝까지 한 번 실행합니다. 2026-12-08 WSL 리허설은 일반 사용자 계정으로는 Copilot CLI 실습만 실행했습니다. 이 경로를 제공하지 않더라도 아래 통과 조건대로 WSL에서 20단계와 38단계는 확인합니다. 이 확인이 macOS에서 쓰는 zsh/bash 절차도 함께 확인하기 때문입니다.
- 템플릿: 기본 브랜치에 병합한 뒤 [패치 제작과 자료 배포](#패치-제작과-자료-배포)대로 템플릿으로 저장소를 만들고, 기본 브랜치 파일만으로 안내가 동작하는지 확인합니다.

### 워크숍 전 필수 항목

워크숍에서 쓸 자료로 확인합니다. 이 목록의 항목을 모두 확인하면 자료가 준비된 것입니다.

- [x] macOS와 Windows에서 동일 명령의 OFF/ON 결과, 실제 도구와 bypass 없음 확인 (2026-12-07 macOS와 Windows, 2026-12-08 Windows, 2026-12-09 macOS)
- [x] 자동 grant 밖의 외부 canary와 최소 Read-Only/Read-Write 차이 확인 (2026-12-07 macOS와 Windows, 2026-12-08 Windows와 WSL Ubuntu 일반 사용자, 2026-12-09 macOS: canary, Read-Only, Read/Write 확인. Linux에서는 canary 차단이 `ENOENT`, Read-Only 쓰기가 `EROFS`)
- [x] Copilot CLI `/sandbox config`에서 추가한 경로 규칙과 Host rules가 실행 중인 실습 세션에 바로 적용되는지, Windows에서 **Allow local network**를 켠 뒤 `example.com` 차단이 동작하는지 확인 (2026-12-07 Windows)
- [x] macOS와 1.0.123 이후 Copilot CLI 버전에서 Copilot CLI 실습의 승인 화면(우회 승인 화면의 기본 선택, 파일 변경 승인 화면)과 화면 조작(`/sandbox config`가 열리는 탭, Esc 횟수, `/sandbox policy` 스크롤)을 확인하고 버전별 선택지 기록 (2026-12-08: Windows와 WSL Ubuntu의 1.0.123에서 확인. 2026-12-09 macOS: 1.0.123과 1.0.124 모두 우회 승인 화면은 선택지 5개 중 1번이 선택된 상태였고, 파일 변경 승인 화면은 파일마다 선택지 3개로 나타났으며, `/sandbox config`는 **General** 탭에서 열리고 **Host rules**는 Esc를 세 번 눌러 닫혔고, `/sandbox policy`는 Page Up과 Page Down으로 스크롤됨. 1.0.124의 "Add new path" 화면에는 **Applies to** 행이 있고 **Enumerate** 선택지가 없음)
- [x] Playwright mixin이 설치한 browser와 프로젝트 Playwright 1.65.0의 정합, 추가 다운로드 필요 여부 확인 (2026-12-07: 1.65.2용 Chromium 설치, `npm run test:e2e:install` 필요)
- [x] Docker Clone에서 Copilot 세션이 mise로 설치한 Node를 사용하는지, 공통 과제와 `bash -c` 단위 테스트 재실행 결과 확인 (2026-12-07 Windows)
- [ ] 추출 앱에서 원본 agent 설정과 MCP가 로드되지 않음 확인
- [x] 템플릿의 `AGENTS.md` 로드 여부와 실습 결과에 미치는 영향을 각 환경에서 확인하고 기록 (2026-12-08 Windows와 WSL Ubuntu: 저장소 루트에서 연 세션(11·19단계)에서만 로드되고 `copilot -C workspace`로 연 실습 세션에서는 로드되지 않아 Copilot CLI 실습 결과에 영향 없음. 2026-12-09 macOS: `copilot -C workspace`로 연 실습 세션과 `ws-clone`의 Copilot 세션은 "No Copilot instructions found for this repository"를 표시. 43단계는 ACA 샌드박스에 `download-sample.sh`만 올리며, 원격 Copilot은 이미지의 `/AGENTS.md` 파일에 접근하려고 승인을 요청함(44단계))
- [ ] [참가자 가이드](guide.md)의 시작 프롬프트로 GitHub Copilot 앱 안내 세션(This computer, Current checkout, Interactive, Ask every time)이 한 번에 한 단계씩 안내하고 명령을 직접 실행하지 않는지 확인
- [ ] 안내 세션과 Copilot CLI 실습의 `/sandbox` 개인 설정이 서로 영향을 주는지 확인하고 기록
- [ ] 템플릿에 `.github/copilot-instructions.md`, MCP 설정, custom agent가 없고 승인된 구문 검사와 사이트 발행 외의 workflow가 없음 확인. 사이트 발행 workflow는 템플릿으로 만든 저장소에서 job을 건너뛰는지 확인
- [ ] 바깥 저장소의 `workspace*/`와 `evidence/` 추적 제외, 참가자 전역 설정 영향 기록 (2026-12-09 macOS: `workspace*/`와 `evidence/`가 추적에서 제외되어 저장소 루트는 깨끗하게 유지됨. 앞선 리허설에서 `~/.copilot/settings.json`에 남은 개인 샌드박스 규칙이 영어 실행의 13\~15단계 결과를 바꿈)
- [ ] Copilot 모델 인증과 Git/gh 인증을 분리하고 필요한 service만 설정
- [x] clean 앱에서 Direct 즉시 전파와 Clone read-only source, VM/host 양쪽 remote와 fetch/diff 확인 (2026-12-07 macOS)
- [x] ACA `check-aca-egress`의 세 단계(정책 없음, 모두 차단, 필요한 호스트만 허용) 결과와 원격 Copilot 인증, 모델 호출 확인 (2026-12-07)
- [x] ACA `name=ws-aca` 샌드박스의 Running/Stopped/Running과 원격 같은 파일 hash 확인 (2026-12-07)
- [ ] ACA 실습에서 `find`로 `*/sandbox-canary/read.txt`를 찾는 42단계 원격 검사(Windows와 Linux에서 `copilot` 이미지의 결과, 실행 시간, `-quit` 지원. 데모 3 진행 문서는 이 실행 시간을 모르므로 더 빠른 원격 `test -e` 검사를 유지), 19단계부터 53단계까지 확인용 파일을 남기는 흐름(`record-cleanup copilot` 행, 53단계 6번의 확인용 파일과 빈 폴더 삭제, 9단계 백업 되돌리기), Windows의 44단계에서 경로 승인 화면의 **1. Yes**를 숫자 키 `1`로 고르는 경우와 거부한 뒤 가이드의 문장으로 다시 요청하는 경우(영어와 한국어) 확인 (2026-12-09 macOS: 원격 `find` 검사는 약 2초 만에 `exit=1` 출력, 19단계부터 53단계까지 확인용 파일 흐름은 두 실행 모두 안내대로 동작, **3. No**로 거부한 뒤 가이드의 문장으로 다시 요청하는 경우는 영어와 한국어 모두 동작)
- [x] ACA `create-aca-resource-group` 스크립트(Bash, PowerShell)가 `rg-sandbox-workshop-`과 0으로 채운 6자리 숫자로 된 이름을 만들어 `evidence/aca/resource-group.txt`에 저장하고, [참가자 가이드](guide.md) 37단계의 `aca config set`부터 53단계의 `az group delete`, `az group exists`까지 같은 이름을 쓰는지 확인 (2026-12-07: Windows의 PowerShell 스크립트, macOS의 Bash 스크립트(zsh, bash 3.2)와 PowerShell 7.7.0 스크립트 통과. 2026-12-08: Windows의 PowerShell 스크립트와, WSL interop으로 Windows Azure CLI를 쓰는 WSL Ubuntu의 bash 5.3에서 Bash 스크립트 통과. Bash 스크립트의 이름 파일은 LF로 끝나는 한 줄)
- [x] 같은 구독의 서로 다른 리소스 그룹에 같은 이름의 샌드박스 그룹 `sbxg-sandbox-workshop`을 만들 수 있는지, `aca sandboxgroup delete`가 `aca` 설정의 리소스 그룹에 있는 샌드박스 그룹만 지우는지 확인 (2026-12-07 macOS: 시험용 리소스 그룹의 같은 이름 그룹은 남음)
- [ ] 53단계에서 `--resource-group`(aca 1.0.0-preview.5의 `aca sandboxgroup delete --help`에 있는 옵션)을 붙인 `aca sandboxgroup delete`, 아무것도 출력하지 않아야 하는 목록 명령, `sbx secret ls` 확인, `record-cleanup` 예시와, 다른 작업에 쓰는 `aca` 설정을 `aca config set`과 `aca config sandbox set --group <sandbox-group> --region <region>`으로 복원하는 경로 확인 (2026-12-08: Windows에서 삭제 전에 부가 확인한 그룹의 샌드박스, 스냅샷, 디스크, 볼륨, 비밀 목록은 비어 있었고, `sbx secret rm` 뒤 `sbx secret ls`는 `No secrets found`를 출력. 2026-12-09 macOS: `aca sandboxgroup delete --resource-group`은 저장한 리소스 그룹의 워크숍용 그룹을 지웠고, 목록 명령은 삭제 전에 빈 결과, 삭제 뒤에 `403 Forbidden`을 출력했으며, `sbx secret ls`는 워크숍 전부터 있던 비밀 값만 보여 주었고, `record-cleanup`은 36·48단계의 행을 대체함. 다른 작업에 쓰는 `aca` 설정의 복원은 해당하지 않아 확인하지 않음)
- [ ] Windows(PowerShell)와 WSL(bash)에서 GitHub Copilot 앱의 터미널을 사용해 20단계와 38단계의 `PAT:` 입력 프롬프트에 PAT를 붙여 넣고, 24단계와 40단계에서 인증되는지 확인. 명령과 준비 스크립트는 PAT를 표준 입력으로 전달하고, 24단계와 40단계의 복구 절차도 같은 방식으로 다시 저장함. macOS에서는 확인하지 않아도 됨 (2026-12-10: 2026-12-07 Windows 리허설에서 `sbx secret set`과 준비 스크립트의 숨김 입력에 붙여 넣은 PAT는 인증되지 않았고 같은 PAT를 표준 입력으로 전달하자 인증되어 20, 24, 38, 40단계를 이 절차로 바꿈. Windows 두 번째 실행에서는 클래식 콘솔의 같은 숨김 입력에 키 입력한 PAT가 인증됨. macOS에서 zsh 5.9와 bash 3.2의 `read -rs`, PowerShell 7.7.0의 `Read-Host -AsSecureString`은 입력값을 표시하지 않고 앞뒤 공백을 지웠으며, 두 준비 스크립트는 그 값을 표준 입력으로 가짜 `aca`에 전달함. 이 확인은 GitHub와 Azure 없이 가짜 값으로 진행함. macOS에서는 2026-12-09 리허설에서 표준 입력으로 전달한 PAT로 실제 `aca`가 인증되었으므로, 앱 터미널의 zsh 프롬프트에 붙여 넣는 동작만 확인하지 않은 채로 남음)
- [ ] 결과 파일 회수와 untracked/ignored/실행 코드 검토, 문자 인코딩/줄바꿈 한계 확인 (2026-12-08 Windows와 WSL Ubuntu: 51단계의 `git diff --stat`은 `git status --short --untracked-files=all`이 보여 준 새 파일 `__workshop-inside.txt`와 `evidence/summary.md`를 보여 주지 않았고, 활성 훅은 없었음. 51단계에 리허설 뒤 추가한 `git status` 명령과 `.git/hooks` 목록 확인은 부가 확인으로만 실행함. Windows에서는 콘솔 코드 페이지 437 때문에 파이프로 받은 UTF-8 출력이 깨졌고, LF 줄 끝은 유지됨. 2026-12-09 macOS: 51단계 명령을 가이드대로 실행해 새 파일과 무시된 파일을 확인했고 활성 훅은 없었음. 46단계의 `remote-diff-review.txt`는 새 폴더를 `?? evidence/`로만 보여 주어 46단계가 `--untracked-files=all`로 저장하도록 바꿈)
- [ ] Windows의 GitHub Copilot 앱 터미널에서 1단계가 Windows PowerShell 5.1로 실행 중이라고 경고하는지, "여기서 시작하기"의 터미널 준비 명령을 실행한 뒤 영어와 한국어 실행 모두에서 10, 23, 30, 31, 34, 39\~44단계의 원자료가 한국어 줄까지 올바른 UTF-8로 저장되는지, 스크립트가 콘솔 인코딩을 되돌리는지 확인 (`run-host-tests.ps1`의 변경은 코드 페이지 437 콘솔에서 가짜 npm 스크립트로만 확인함). 한국어 로캘 Windows(콘솔 코드 페이지 949)도 확인
- [ ] 중복 이름/자원 없이 cleanup 후 snapshot/disk/volume와 비용 자원 잔존 확인 (2026-12-08 Windows: 53단계 뒤 디스크, 스냅샷, 볼륨, 비밀, 역할 할당이 남지 않았고 `az group exists`는 `false`. WSL Ubuntu: `az group exists`는 `false`. 같은 구독의 다른 리소스 그룹에 같은 이름의 샌드박스 그룹이 있어 중복 이름이 없는 실행은 아니었음. 2026-12-09 macOS: 삭제 전 그룹의 샌드박스, 스냅샷, 디스크, 볼륨, 비밀 목록은 비어 있었고, 삭제 뒤 `az group exists`는 `false`, 삭제한 그룹의 역할 할당은 남지 않음)
- [ ] 실제 현장 network에서 처음부터 끝까지 진행하고 시간표/녹화/진단표 수정
- [x] 영어 원본 전환 뒤 영어 문서로 준비부터 정리까지 진행하고, 스크립트가 기본값인 영어로 출력하는지 확인 (2026-12-08 Windows와 WSL Ubuntu, 2026-12-09 macOS: `.workshop-lang`이 없을 때 스크립트가 영어로 출력)
- [x] `.workshop-lang`을 `ko`로 설정한 뒤 한국어 문서로 진행하고, 스크립트 출력과 관찰표가 한국어인지 확인. `check-prerequisites`와 `install-prerequisites`는 영어로만 출력 (2026-12-08 Windows와 WSL Ubuntu: 나머지 스크립트와 관찰표는 한국어였지만, `prepare-start-state`의 백업 메시지와 관찰표 행의 일부 영어 용어는 리허설 뒤 고침. Windows 앱 터미널에서는 파이프로 받은 한국어 출력이 콘솔 코드 페이지 437 때문에 깨짐. 2026-12-09 macOS: `prepare-start-state`의 백업 메시지를 포함해 스크립트가 한국어로 출력했고 관찰표 행도 한국어)
- [ ] 저장소 루트의 `AGENTS.md`가 영어일 때 안내 세션이 참가자가 쓰는 언어로 답하는지 확인
- [ ] 웹사이트가 영어 문서를 루트 URL에, 한국어 문서를 `/ko/` 아래에 발행하고 언어 전환과 언어별 검색이 동작하는지 확인 (2026-12-09: `0a995a8`로 빌드한 사이트의 로컬 미리 보기에서 두 언어의 페이지, 언어 전환, 언어별 검색이 동작. GitHub Pages 발행은 확인하지 않음)

### 선택 경로

참가자에게 제공하는 경로의 항목만 워크숍 전에 확인합니다. 제공하지 않는 경로의 항목은 워크숍 뒤에 확인합니다.

- [ ] **Linux와 WSL:** Linux에서 동일 명령의 OFF/ON 결과, 실제 도구와 bypass 없음 확인 (2026-12-08 WSL Ubuntu: 샌드박스를 끈 상태는 root로, 켠 상태는 `iptables`를 설치한 일반 사용자로 확인. root로는 샌드박스를 켜면 명령이 실행되지 않음. 네이티브 Linux는 확인하지 않음)
- [ ] **Linux와 WSL:** WSL이 아닌 네이티브 Ubuntu 24.04 이상에서 2단계가 `iptables`를 설치하는지, 저장소를 복제하기 전에 `gh`를 설치할 수 있는지, Copilot CLI 실습 결과(`ENOENT`와 `EROFS` 차단, `curl` 종료 코드 7, 빌드, E2E 오류)가 AppArmor의 비특권 사용자 네임스페이스 제한이 있는 상태에서도 WSL과 같은지 확인
- [ ] **Linux와 WSL:** sudo 권한이 있는 Linux 일반 사용자로 1\~3단계(설치 스크립트의 sudo 암호 입력, `~/.local/bin`의 Copilot CLI, `kvm` 그룹 추가 뒤 다시 로그인. WSL에서는 모든 터미널을 닫고 Windows에서 `wsl --terminate <배포판>`을 실행하는 방법)와, 홈 폴더 아래 저장소에서 Docker·mixin 실습(20\~36단계) 확인
- [ ] **Linux와 WSL:** WSL에서 WSL 폴더(`\\wsl.localhost\...`)를 연결한 GitHub Copilot 앱 안내 세션, WSL 안에 설치한 Linux Azure CLI로 하는 실습, Windows PATH의 오래된 Windows Azure CLI 출력(CR 줄 끝) 확인
- [ ] **Linux와 WSL:** 키 저장소가 없는 Linux에서 대화형 `copilot login`이 토큰을 평문으로 저장할지 묻는 화면 확인, Copilot CLI 버전별 `/user show` 출력 기록, 53단계에 `sbx logout`을 넣으면 무엇을 지우는지 확인
- [x] **확장 과정:** 직접 제작 mixin의 source build/인자/파일과 기존 접근 범위 비교, OCI publish 없이 수행 (2026-12-07 macOS)
- [ ] **확장 과정:** Docker가 없는 HOST에서 34단계의 첫 소스 mixin 빌드(`sbx-kit-builder` 생성과 시간), Docker Desktop을 멈춘 상태의 빌드, `sbx kit builder rm --force`로 하는 정리 확인
- [ ] **확장 과정:** `docker`는 있고 Buildx가 없는 HOST에서 34단계가 어느 빌더를 쓰는지와 빌드가 성공하는지 확인
- [ ] **Windows VM:** VM 선택 경로는 별도 승인 후 배포/Bastion/도구/재부팅/모듈별 통과/회수/VM 환경 삭제 확인
- [ ] **Windows VM:** 승인된 VM 보안 유형을 낮추지 않고 실제 Docker 중첩 microVM을 확인. 미통과면 개인 PC 경로 안내
- [ ] **Windows VM:** 한국어 `windows-vm/README.md`대로 실습용 Windows VM에서 `WORKSHOP_LANG` 사용자 환경 변수를 `ko`로 설정한 뒤, `install-vm-tools.ps1`이 재부팅한 뒤에도 한국어로 출력하는지 확인
- [ ] **ACA 실습 건너뛰기:** 시작 프롬프트에서 ACA 실습을 건너뛰도록 고른 안내 세션이 37\~48단계를 건너뛰고, 6장의 ACA 항목(관찰표, 회수한 코드 검토, 비교표, 53단계 2번과 3번)을 안내대로 처리하는지 확인
- [ ] **VS Code 에이전트 모드:** 조직 정책으로 앱을 쓸 수 없을 때 VS Code 에이전트 모드에서 같은 시작 프롬프트로 안내하고, 명령 실행 제안을 거부해도 진행되는지 확인
- [ ] **체크포인트 패치:** sandbox ON에서 부모 실습 문서와 `checkpoints/` 접근 확인. 패치가 읽히면 **강사 시점 배포로 운영 변경**
- [ ] **체크포인트 패치:** 한국어 ACA 실습에서 `WORKSHOP_LANG=ko`로 실행한 `download-sample.sh`와 `restore-checkpoint.sh`가 원격 샌드박스에서 한국어로 출력하는지 확인 (2026-12-08: `download-sample.sh`는 원격 샌드박스에서 한국어로 출력했지만 Windows 앱 터미널에서는 HOST 콘솔에서 깨짐. `restore-checkpoint.sh`는 실행하지 않음. 2026-12-09 macOS: `download-sample.sh`는 원격 샌드박스에서 한국어로 출력했고 `evidence/aca/remote-setup.txt`의 한국어 줄도 깨지지 않음)

### 워크숍 후 확인 항목

이후 실행과 기록을 보완하는 항목이며 워크숍 진행을 막지 않습니다. 워크숍 뒤에, 또는 관련 절차를 바꿀 때 확인합니다.

- [ ] Denied 규칙이 허용 설정(grant)보다 우선하는지 확인
- [ ] host ON, Docker v3 기본, Playwright 조합, ACA에서 `npm ci`, unit, build와 E2E 각각 기록 (2026-12-08: host ON은 Windows와 WSL Ubuntu 일반 사용자에서 unit 통과. build는 Windows에서 Astro 사용 통계 파일 때문에 막히고 Linux에서 성공했으며, E2E는 둘 다 프록시의 `Host` TypeError로 실패. Docker 기본은 브라우저가 없어 E2E 실패, Playwright 조합은 E2E 통과, ACA는 `npm ci`와 unit 통과. ACA의 build와 E2E는 기록하지 않음. 2026-12-09 macOS: host ON은 unit 통과, build는 Astro 사용 통계 파일(`~/Library/Preferences/astro/config.json`)에서 막히고 E2E는 `Host` TypeError로 실패. ACA에서는 원격 Copilot의 공통 과제 중 build가 성공했고 E2E는 목록만 확인)
- [ ] 각 OS와 ACA에서 앱 추출 파일 목록/내용 동일성, clean 기준 commit, baseline 태그와 remote 없음 확인 (2026-12-08 Windows와 WSL Ubuntu: clean `workspace`, `baseline` 태그, remote 없음. ACA는 아카이브 다운로드가 404였고 `git clone` 대체 경로로 준비됨. OS 사이의 파일 목록과 내용은 비교하지 않음)
- [ ] `latest` v3 workload/mixin 조합, 지원 CPU architecture와 설치 시간 확인
- [ ] `check-prerequisites.ps1`의 `hypervisor-platform` `WARN`을 `FAIL`로 바꾸기 전에 Windows에서 Docker Sandboxes의 하이퍼바이저 요구 사항(Windows 하이퍼바이저 플랫폼 또는 Hyper-V)과, 둘 다 꺼진 PC에서 점검과 `sbx`의 결과 확인 (2026-12-08: Windows 하이퍼바이저 플랫폼이 꺼지고 Hyper-V가 켜진 PC에서 sbx v0.55.2 동작)
- [ ] 각 네트워크 요청의 허용/차단 결정과 실제 결과 연결, OS별 한계 기록

## 패치 제작과 자료 배포

검증된 앱 결과만 baseline 대비 binary patch로 만듭니다. [체크포인트 절차](../checkpoints/README.md)를 따라 별도 clean 추출본에 적용하고 테스트합니다. 패치는 템플릿의 `checkpoints/` 파일로 배포하며 제작 커밋 SHA를 참가자 복구 기준으로 삼지 않습니다.

원격 공개 전에 MIT 라이선스의 권리자/라이선스와 제3자 고지를 확인합니다. public template 플래그 설정 후 **별도 개인 계정의 새 private 저장소**를 만들어 기본 브랜치 파일만으로 안내를 진행할 수 있는지 확인합니다. fork를 요구하거나 템플릿 원격에 참가자 push를 요청하지 않습니다.

웹사이트는 기본 브랜치의 `README.md`, `docs/guide.md`, 실습 문서(`docs/00-setup.md`~`docs/06-review-and-cleanup.md`), `docs/troubleshooting.md`와 이 가이드를 `site/`의 Astro 사이트로 빌드해 GitHub Pages에 발행합니다. 저장소 루트의 영어 문서는 루트 URL에, `localizations/ko/`의 한국어 번역은 `/ko/` 아래에 발행합니다. 기본 브랜치에 반영하면 `.github/workflows/site.yml`이 빌드와 배포를 실행하므로 기본 브랜치 반영이 곧 공개 배포입니다. 처음 발행하기 전에 저장소의 Pages 빌드 유형을 GitHub Actions로 설정합니다. 템플릿으로 만든 저장소에서는 이 workflow의 job을 건너뜁니다.

## 정적 검사 범위

허용 검사는 PowerShell `Parser.ParseFile`, `bash -n`, `az bicep build`, Markdown 상대 링크, 번역 검사(`python3 .github/scripts/check-localization.py`)와 사이트 빌드(`npm --prefix site run build`)입니다. 사이트 빌드는 발행 문서의 사이트 안 링크와 앵커도 검사하며, npm 패키지를 내려받으므로 먼저 승인을 받습니다. 실행 스크립트 자체를 돌리거나, Tailspin 아카이브를 다운로드하거나, Copilot/Docker/ACA/VM 실행과 Azure 배포, 모델 호출을 하지 않습니다.

정적 검사의 실제 결과는 최종 인계에 기록합니다. 이 절의 체크박스는 정적 검사 성공만으로 체크하지 않습니다.
