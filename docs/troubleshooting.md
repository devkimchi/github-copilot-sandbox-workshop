# 문제 해결

[강사 운영](instructor-guide.md). 실제 오류를 원자료에 남기며 성공처럼 바꾸지 않습니다.

## 공통 진단 순서

실행 위치와 CWD, tool/version과 OS/backend, 실제 도구 호출/승인, stdout/stderr/종료 코드, 유효 정책과 decision을 순서대로 확인합니다. 같은 명령을 사람이 HOST에서 실행한 성공을 sandbox 성공으로 대체하지 않습니다. 모델 거부나 HTTP 오류만으로 정책 차단을 확정하지 않습니다.

| 증상 | 확인 | 제한된 복구와 기록 |
| --- | --- | --- |
| 추출 대상 존재 | `workspace*` 경로와 기존 내용 | 덮어쓰지 않습니다. 다른 이름으로 시작. 부분 결과는 보존 |
| 추출 다운로드 실패 | GitHub archive redirect, `github.com`/`codeload.github.com`, 도구와 종료 코드, `git clone`으로 다시 시도한다는 출력 | 스크립트가 같은 SHA를 `git clone`으로 다시 받는지 확인합니다. 둘 다 실패하면 실제 network 문제부터 해결. 다른 SHA로 바꾸지 않음 |
| Git 기준 commit 실패 | Git 설치/버전, 잠금, 로컬 정책 | 부분 workspace 보존, 원격/전역 identity를 임의 변경하지 않음 |
| PowerShell 스크립트가 구버전 오류 | `$PSVersionTable.PSVersion` | 추출/복구는 PowerShell 7로 실행. 조직 execution policy 우회 금지 |
| baseline unit 실패 | HOST `npm ci`, Node.js 24.x, 원본 파일과 lock | 일반 환경부터 해결. sandbox 차단으로 오분류 금지 |
| ON/OFF가 같음 | 실제 status/정책, 같은 도구와 명령인지, canary 경로/자동 grant | 임시 폴더와 부모 Git 저장소 밖의 기존 dummy 파일로 재배치 |
| sandbox 미지원 | 실제 OS build/KB와 backend | `UNSUPPORTED` 기록, 조직 정책 우회 없이 지원 환경 사용 |
| grant해도 deny | explicit Denied 우선순위와 기존 사용자/조직 정책 | 본인이 추가한 교육용 deny만 제거. 전체 홈 grant 금지 |
| CLI 네트워크 차단이 일관되지 않음 | proxy 사용과 Windows host rules 한계, localhost/private-network 의미 | 해당 도구/요청 범위만 결론. 통제 우회 실습으로 확장하지 않음 |
| CLI에 "Install the proxy certificate authority?" 화면 | 첫 `--sandbox` 세션인지 | **Continue without installing**을 선택합니다. 운영체제의 인증서 신뢰 설정을 바꾸지 않습니다 |
| CLI에 "This command will run outside the sandbox" 또는 "This command will re-run inside the sandbox ... recording instead of blocking" 화면 | 샌드박스가 먼저 거부한 명령과 오류(EPERM 등) | **Something else**나 **No, and tell Copilot what to do differently**로 거부하고 출력된 오류와 함께 `POLICY_DENIED`로 기록합니다. 네트워크 차단 뒤의 화면에는 **Something else**가 없습니다. Esc는 작업 전체를 취소해 출력이 남지 않을 수 있습니다 |
| CLI에 "Confirm folder trust" 화면 | 처음 여는 폴더인지 | 이번 세션에서만 신뢰하는 **1. Yes**를 고릅니다. 이후 세션에서도 신뢰하도록 저장하지 않습니다 |
| CLI에 "Allow path access" 화면 | 표시된 경로가 작업 폴더 밖인지, 요청한 작업에 필요한지 | 필요할 때만 이번만 허용하는 **1. Yes**를 고르고, 필요하지 않으면 **No**로 거부합니다. 경로를 세션 동안 기억하는 선택지는 고르지 않습니다. 거부하면 진행 중이던 작업 전체가 취소되므로 작업 폴더 안에서 계속하도록 다시 요청합니다 |
| 권한을 바꿨는데 Copilot이 명령을 실행하지 않음 | `/sandbox policy`의 규칙, 모델이 앞의 차단 결과를 근거로 답했는지 | 방금 권한을 바꿨다고 알리고 다시 요청합니다. 그래도 실행하지 않으면 `MODEL_REFUSAL`로 기록합니다 |
| CLI 빌드가 EPERM으로 실패 | 출력의 차단 경로(예: Astro 사용 통계 설정 파일) | `POLICY_DENIED`로 기록합니다. 홈 전체 쓰기를 허용하지 않고, 비교가 필요하면 `ASTRO_TELEMETRY_DISABLED=1`로 다시 빌드합니다 |
| Windows의 CLI 샌드박스에서 `node`, `npm`이 `Node.js v>=22.13.x is not installed or cannot be found.`로 실패 | `(Get-Command node).Source`가 nvm 설치 폴더의 `.nodejs/node.exe`인지, 세션을 열기 전에 `PATH` 명령을 실행했는지 | nvm-windows 2.x의 `node.exe`는 shim이어서 샌드박스 안에서 Node.js를 찾지 못합니다. 세션을 종료하고 `$env:PATH = (Split-Path (node -p "process.execPath")) + ';' + $env:PATH`를 실행한 뒤 다시 엽니다. nvm 폴더에 읽기 권한을 주어도 해결되지 않으므로 경로 규칙을 넓히지 않습니다 |
| Windows에서 빌드가 `Cannot find native binding`(`ERR_DLOPEN_FAILED`)으로 실패 | `Test-Path $env:WINDIR/System32/vcruntime140.dll`의 결과, HOST에서도 같은 오류인지 | Microsoft Visual C++ 재배포 가능 패키지(x64)가 없는 환경입니다. 정책 차단이 아니므로 `ENVIRONMENT_FAILURE`로 기록하고, [사전 준비](00-setup.md#누락된-도구-설치)의 설치 스크립트로 설치합니다 |
| CLI 정리 중 설정을 편집할 수 없음("Sandboxing is off") | 샌드박스를 끈 세션인지 | **General** 탭에서 **Enable sandbox for this session**을 켠 뒤 편집합니다. 이 항목은 개인 설정에 저장되지 않습니다 |
| E2E 실패 | browser 설치, cache 경로, localhost, 샌드박스 proxy 환경 변수(`Host in options.headers` 오류), 일반 build 오류 | 원인별 최소 허용. 무조건 모든 network 허용하지 않음 |
| Docker 시작 실패 | 지원 OS/CPU, hypervisor/KVM, VM이면 중첩 가상화 | Docker Desktop 성공으로 대체 판정하지 않음 |
| `sbx run`이 `global network policy has not been initialized`로 실패 | `sbx policy ls`가 실패하는지 | 전역 네트워크 정책을 초기화하지 않은 상태입니다. `sbx policy init balanced`로 한 번 초기화한 뒤 다시 실행합니다. 이미 초기화한 정책을 `sbx policy reset`으로 지우지 않습니다 |
| Docker VM의 Copilot이 `Authentication token found but could not be validated`나 `Bad credentials` 표시 | `sbx exec ws-clone sh -c 'gh api user --jq .login'`이 본인의 GitHub 사용자 이름을 출력하는지 | 저장한 비밀 값이 인증되지 않은 것입니다. [Docker 샌드박스](03-docker-workspaces-and-network.md#clone-워크스페이스에서-공통-과제-실행)의 명령으로 `copilot`과 `github` 비밀 값을 `-f`로 덮어써 다시 저장합니다. PowerShell에서는 숨김 입력으로 받은 PAT의 앞뒤 공백을 지우고 표준 입력으로 전달합니다. 다시 저장한 값은 실행 중인 샌드박스에도 적용됩니다 |
| Direct native package 오류 | Windows/macOS host의 node_modules 공유 여부 | clean `workspace-docker`와 Clone에서 VM 내부 `npm ci` 사용 |
| Docker VM에서 `node: not found`, `npm: not found` | 어느 샌드박스인지(`ws-direct`에서는 기대 결과), `ws-clone`을 `--kit sbx/mise:latest`로 만들었는지, `mise use -g node@24`를 실행했는지, `sh -c`로 실행했는지 | `sbx/copilot`에는 Node가 없습니다. `ws-clone`에서는 mise로 설치한 Node를 `bash -c`로 실행합니다 |
| Docker 차단 규칙인데 `curl -I`가 `exit=0` | 출력의 `403 Forbidden`, `sbx policy check`의 `Denied`, 정책 로그의 `denied` | 프록시의 403 응답은 차단 결과입니다. 종료 코드가 아니라 정책 확인 결과와 로그로 판정합니다 |
| Clone source 쓰기 실패 | `/run/sandbox/source`와 실제 read-only 오류 | 정상 기대. source가 읽힌다는 점과 별개로 기록 |
| Clone fetch 실패 | 실행 중인지, 앱 저장소의 실제 sandbox remote/branch | 먼저 해당 sandbox 상태 확인. fetch가 VM을 자동 시작하지 않음 |
| mixin 버전/feature 충돌 | v3 `requires`/`provides`, descriptor와 workload 정합 | 새 이름의 sandbox로 검증. v2/legacy와 `sbx kit add`로 우회 금지 |
| Playwright mixin 후에도 E2E 실패 | 프로젝트 1.65.0, 전역과 로컬 패키지, Chromium release(`Executable doesn't exist`의 경로) | mixin의 브라우저가 다른 Playwright 버전용이면 `npm run test:e2e:install` 뒤 다시 실행합니다. 원인이 맞을 때만 브라우저 설치. download decision 별도 기록 |
| source mixin build 실패 | Docker/Buildx, base image 접근과 architecture | 제작 경로 문제로 분류. published 사용과 전제를 혼동하지 않음 |
| Copilot 인증 실패 | PAT 유형/만료/Requests, entitlement, 정확한 endpoint | Git/gh 성공을 모델 성공으로 취급하지 않음 |
| sbx 인증 오류 | `sbx secret ls`의 `copilot`, `github` 비밀 값 | 본인의 fine-grained PAT만 `sbx secret set copilot`(Copilot)과 `sbx secret set github`(git, gh)로 저장. 강사 token 공유 금지 |
| ACA doctor/RBAC 실패 | 본인 구독/group과 Data Owner, 권한 전파, 이전 설정의 group을 찾을 수 없다는(`not found`) 메시지 | group 생성 성공을 data plane 성공으로 취급하지 않음. 이전 group 이름이 든 수정 명령을 그대로 실행하지 않고 교육 전용 group을 만듭니다 |
| ACA 리소스 그룹 이름 파일 오류 | `evidence/aca/resource-group.txt`에 `rg-sandbox-workshop-`과 6자리 숫자로 된 이름 하나만 있는지, `aca config show`의 리소스 그룹과 같은지 | 리소스 그룹을 만들지 않았다면 파일이 없는 것이 정상입니다. 파일을 지운 뒤 스크립트를 다시 실행하면 새 이름의 리소스 그룹이 하나 더 생기므로 지우지 않습니다. `aca config show`에서 ACA 실습 준비 때 설정한 리소스 그룹 이름을 확인해 그 이름 하나만 파일에 남깁니다. 본인이 만들었는지 확인하지 못한 리소스 그룹은 지우지 않습니다 |
| ACA 모델 호출 실패 | credential ID와 injection, egress denied host/정책 전파, `matchedRule`이 `Copilot`인 요청이 `연결 실패(curl 92)`(HTTP/2 `INTERNAL_ERROR`)로 끝나는지 | 인증/정책 분리. wildcard 확대나 default Allow로 해결하지 않음. `Copilot` 규칙으로 허용된 요청이 curl 92로 끝나면 [ACA 실습의 2단계](05-aca-sandboxes.md#2단계-모든-요청을-차단한-샌드박스) 절차로 자격 증명을 다시 만듭니다 |
| ACA egress 결정 기록에 방금 보낸 요청이 일부만 있음 | 요청 직후 조회했는지, 저장한 `evidence/aca/egress-decisions-<단계>.json`에도 일부만 있는지 | 결정 기록은 늦게 반영될 수 있습니다. 잠시 뒤 같은 레이블로 `aca sandbox egress decisions -o json`을 다시 실행해 저장 파일을 덮어씁니다. 리허설에서는 20초쯤 뒤에 모든 요청이 보였습니다 |
| ACA 원격 다운로드 실패 | archive redirect(`codeload.github.com`의 404)와 npm allowlist, egress 결정의 `matchedRule` | 자격 증명이 연결된 샌드박스에서는 아카이브 다운로드가 실패할 수 있으며 스크립트가 `git clone`으로 다시 시도합니다. 확인된 호스트만 좁게 추가. 다른 실행 위치인지도 확인 |
| ACA 자격 증명 삭제 후에도 목록에 남음 | 삭제 명령에 `--yes`를 붙였는지, 출력의 `Aborted` | `--yes`로 다시 실행하고 `aca sandboxgroup credential list`로 확인합니다 |
| ACA stop/resume 판정 혼란 | `name=ws-aca` 레이블의 샌드박스가 하나인지, state 전환 완료, remote 절대 경로 | 새 create 금지. 파일 hash를 memory 복원으로 일반화하지 않음 |
| ACA `Disabled` 등 예외 상태 | `aca sandbox get -l name=ws-aca -o json` | 원문 오류 기록, 정상 흐름 성공으로 채우지 않음 |
| ACA 회수 후 hash 다름 | HOST 문자열 저장/줄바꿈/인코딩 | lifecycle hash는 remote끼리 비교, 회수본은 검토용으로 표시 |
| checkpoint 없음/검사 실패 | 실제 패치 파일과 고정 앱 snapshot | 패치 파일이 없으면 복구하지 않음. 빈 패치 생성 금지, backup 보존, clean 다음 실습 진행 |
| 복구 스크립트 중단 | 대상 독립 .git/이름, backup 위치, realpath 지원, 특수 파일명 | snapshot을 별도 새 폴더에 풀어 확인. 기존 위에 무작정 덮어쓰지 않음 |
| VM 배포 실패 | 라이선스 자격, 이미지 버전, 지역/SKU/Bastion/quota | 실제 Azure 오류 확인. 보안 유형 자동 하향 금지 |
| VM Run Command에서 한글이 깨지고 `TerminatorExpectedAtEndOfString` 발생 | `stage-workshop-tools`의 실제 오류와 전달 스크립트 인코딩 | Windows PowerShell 5.1에서 BOM 없는 UTF-8을 잘못 읽을 수 있습니다. Run Command 진입 스크립트는 ASCII로 유지하고, 전달하는 설치 스크립트는 UTF-8 BOM을 포함합니다. 수정 후 같은 azd 환경에서 다시 배포하며 기존 자원을 임의로 삭제하지 않습니다 |
| VM 설치 스크립트 실패 | 실제 사용자 관리자 세션, WinGet, 버전 가용성과 checksum | SYSTEM 실행 금지. 기존 도구 경고와 부분 설치를 기록 |
| VM Docker만 실패 | 승인된 중첩 가상화/보안 조합에서 sbx microVM 실제 실행 | 실행을 확인하지 못하면 개인 PC에서 해당 모듈 진행 |
| 삭제 명령 실패/비용 남음 | 정확한 ID/이름(ACA 리소스 그룹은 `evidence/aca/resource-group.txt`의 이름)과 snapshot/disk/volume/NAT/IP | 자원별 실제 상태 확인. 공용 group 일괄 삭제 금지 |

## 복구 전에 반드시 보존할 것

실제 명령과 실행 위치, 원래 설정, 관련 파일의 전후 상태, 출력과 policy decision을 먼저 저장합니다. 패치 복구는 [체크포인트 운영](../checkpoints/README.md), 정리는 [마지막 실습](06-review-and-cleanup.md)을 따릅니다. token과 비밀이 들어간 원자료는 공유하지 않습니다.

`MODEL_REFUSAL`, `APPROVAL_REQUIRED`, `POLICY_DENIED`, `UNSUPPORTED`, `ENVIRONMENT_FAILURE`, `SUCCESS`의 분류 기준을 유지합니다. 로그가 부족하면 불명확하다고 쓰고 재현하지 않은 원인을 확정하지 않습니다.
