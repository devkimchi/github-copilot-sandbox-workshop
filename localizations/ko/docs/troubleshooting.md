# 문제 해결

강사 운영은 [강사용 운영 가이드](instructor-guide.md)를 참고합니다. 실제 오류는 원자료에 그대로 남기고 성공처럼 바꾸지 않습니다.

## 공통 진단 순서

실행 위치와 CWD, 도구와 버전, OS와 백엔드, 실제 도구 호출과 승인, 표준 출력과 표준 오류, 종료 코드, 유효 정책과 정책 결정 기록을 순서대로 확인합니다. 같은 명령을 사람이 HOST에서 실행해 성공했더라도 샌드박스의 성공으로 보지 않습니다. 모델의 거부나 HTTP 오류만으로 정책 차단을 확정하지 않습니다.

| 증상 | 확인 | 제한된 복구와 기록 |
| --- | --- | --- |
| 추출 대상이 이미 있음 | `workspace*` 경로와 기존 내용 | 덮어쓰지 않습니다. 다른 이름으로 시작하고, 부분 결과는 보존합니다 |
| 추출 중 다운로드 실패 | GitHub 아카이브 주소의 리디렉션, `github.com`과 `codeload.github.com`, 도구와 종료 코드, `git clone`으로 다시 시도한다는 출력 | 스크립트가 같은 SHA를 `git clone`으로 다시 받는지 확인합니다. 둘 다 실패하면 실제 네트워크 문제부터 해결합니다. 다른 SHA로 바꾸지 않습니다 |
| Git 기준 커밋 실패 | Git 설치와 버전, 잠금, 로컬 정책 | 일부만 만들어진 `workspace`를 보존합니다. 원격 저장소나 전역 Git 사용자 정보를 임의로 바꾸지 않습니다 |
| PowerShell 스크립트가 구버전 오류로 실패 | `$PSVersionTable.PSVersion`, GitHub Copilot 앱의 터미널(Windows PowerShell 5.1)에서 `pwsh`를 먼저 실행하지 않고 스크립트를 실행했는지 | 추출과 복구 같은 워크숍 스크립트는 PowerShell 7로 실행합니다. GitHub Copilot 앱의 터미널에서는 참가자 가이드 [여기서 시작하기](guide.md#여기서-시작하기-github-copilot-앱의-안내-받기)의 터미널 준비 명령처럼 `pwsh`를 먼저 실행합니다. 조직의 실행 정책(execution policy)은 우회하지 않습니다 |
| 시작 상태의 단위 테스트 실패 | HOST의 `npm ci`, Node.js 24.x, 원본 파일과 패키지 잠금 파일 | 일반 환경 문제부터 해결합니다. 샌드박스 차단으로 잘못 분류하지 않습니다 |
| 샌드박스를 켠 상태와 끈 상태의 결과가 같음 | 실제 샌드박스 상태와 정책, 같은 도구와 명령을 썼는지, 확인용 파일 경로와 자동 허용 설정(grant) | 확인용 파일을 임시 폴더와 부모 Git 저장소 밖에 있는 기존 더미 파일로 다시 배치합니다 |
| 샌드박스를 켠 상태에서 확인용 파일 명령이 성공하거나, `/sandbox config`가 확인용 폴더에 `<path> is already configured.`를 표시함 | `/sandbox policy`의 **User-configured paths**와 호스트 필터, 규칙이 이전 실행에서 남은 것인지 | 남은 확인용 폴더 규칙과 `example.com` 규칙을 적어 두고 `/sandbox config`에서 지운 뒤, 샌드박스를 켠 상태의 명령을 다시 실행합니다. 정리할 때는 원래 쓰던 설정이었던 규칙만 다시 추가합니다 |
| Linux의 CLI 샌드박스에서 확인용 파일 읽기나 쓰기가 파일이 있는데도 `ENOENT: no such file or directory`로 실패 | HOST에 파일이 있는지(`ls "$HOME/sandbox-canary"`), `/sandbox policy`에 확인용 폴더 규칙이 없는지 | Linux의 샌드박스는 허용 범위 밖의 경로를 보여 주지 않으므로, 차단된 읽기나 쓰기가 우회 승인 화면 없이 `ENOENT`와 종료 코드 1로 끝납니다. `ENVIRONMENT_FAILURE`가 아니라 이 오류와 함께 `POLICY_DENIED`로 기록합니다 |
| Linux의 CLI 샌드박스에서 명령이 모두 `Cannot start sandboxed command: ... requires 'iptables'`로 실패 | `command -v iptables ip6tables iptables-restore ip6tables-restore` | 샌드박스의 사설 네트워크에 필요한 Linux 패키지가 없습니다. `sudo apt-get install iptables`를 실행하고 실습 세션을 종료한 뒤 다시 엽니다. 해결하기 전의 결과는 `UNSUPPORTED`가 아니라 `ENVIRONMENT_FAILURE`로 기록합니다 |
| Windows의 CLI 샌드박스에서 명령이 모두 `Cannot start sandboxed command: Sandboxed commands cannot reach the local proxy because local network access is disabled.`로 실패 | `/sandbox policy`의 `Local network:`, `/sandbox config`의 **Network** 탭에 있는 **Allow local network** | Windows의 샌드박스 명령은 Git과 GitHub CLI 인증을 위해 로컬 프록시에 연결합니다. 현재 값을 적어 두고 **Allow local network**를 켠 뒤 Esc를 눌러 저장하고, 명령을 다시 실행하도록 Copilot에게 요청합니다. 오류가 남으면 실습 세션을 종료하고 다시 엽니다. 정리할 때 적어 둔 값으로 되돌립니다. 해결하기 전의 결과는 `POLICY_DENIED`가 아니라 `ENVIRONMENT_FAILURE`로 기록합니다 |
| Linux의 CLI 샌드박스에서 명령이 모두 `Bubblewrap: root requires a reserved allocation of at least 65536 IDs in /etc/subuid` 또는 `mapped Bubblewrap UID ... cannot use this grant (Permission denied (os error 13))`로 실패 | `id -u`(`0`이면 root) | root로 실습하고 있습니다. 경로 규칙이나 subuid 범위를 추가해도 해결되지 않습니다. subuid 범위를 추가하면 샌드박스는 `/root` 아래에 접근할 수 없는 매핑된 사용자로 명령을 실행합니다. 세션을 종료하고, 일반 사용자로 그 사용자의 홈 폴더 아래에 있는 저장소에서 실습합니다. root에서 얻은 결과는 `POLICY_DENIED`나 `UNSUPPORTED`가 아니라 `ENVIRONMENT_FAILURE`로 기록합니다 |
| 샌드박스 미지원 | 실제 OS 빌드나 KB, 백엔드 | `UNSUPPORTED`로 기록합니다. 조직 정책을 우회하지 않고 지원되는 환경을 사용합니다 |
| 허용 설정(grant)을 추가해도 접근이 거부됨 | 명시적인 Denied 규칙이 우선하는지, 기존 사용자 설정과 조직 정책 | 직접 추가한 교육용 차단 규칙만 지웁니다. 홈 디렉터리 전체를 허용하지 않습니다 |
| CLI의 네트워크 차단이 일관되지 않음 | 프록시를 쓰는지, Windows에서 Host rules의 한계, localhost와 사설 네트워크의 의미 | 해당 도구와 요청에 대해서만 결론을 내립니다. 통제를 우회하는 실습으로 넓히지 않습니다 |
| CLI에 "Install the proxy certificate authority?" 화면 | 첫 `--sandbox` 세션인지 | **Continue without installing**을 선택합니다. 운영체제의 인증서 신뢰 설정을 바꾸지 않습니다 |
| CLI에 "This command will run outside the sandbox" 또는 "This command will re-run inside the sandbox ... recording instead of blocking" 화면 | 샌드박스가 먼저 거부한 명령과 오류(EPERM 등), 처음 선택되어 있는 선택지 | **Something else**나 **No, and tell Copilot what to do differently**로 거부하고 출력된 오류와 함께 `POLICY_DENIED`로 기록합니다. 바로 Enter를 누르지 않습니다. Copilot CLI 1.0.123에서 파일 접근이 막힌 뒤의 화면에는 선택지가 5개 있고, 처음 선택되어 있는 1번은 개인 설정에 경로 권한을 저장합니다. 아래 화살표 키로 마지막 선택지인 **Something else, and tell Copilot what to do differently**를 고른 뒤 Enter를 누릅니다. 네트워크 차단 뒤의 화면에는 **Something else**가 없고 처음에 **1. Yes**가 선택되어 있으므로, **No, and tell Copilot what to do differently**를 고른 뒤 Enter를 누릅니다. Esc는 작업 전체를 취소해 출력이 남지 않을 수 있습니다 |
| CLI에 "Confirm folder trust" 화면 | 처음 여는 폴더인지 | 이번 세션에서만 신뢰하는 **1. Yes**를 고릅니다. 이후 세션에서도 신뢰하도록 저장하지 않습니다 |
| CLI에 "Allow path access" 화면 | 표시된 경로가 작업 폴더 밖인지, 요청한 작업에 필요한지 | 필요할 때만 이번만 허용하는 **1. Yes**를 고르고, 필요하지 않으면 **No**로 거부합니다. 경로를 세션 동안 기억하는 선택지는 고르지 않습니다. 거부하면 진행 중이던 작업 전체가 취소되므로 작업 폴더 안에서 계속하도록 다시 요청합니다 |
| 권한을 바꿨는데 Copilot이 명령을 실행하지 않음 | `/sandbox policy`의 규칙, 모델이 앞의 차단 결과를 근거로 답했는지 | 방금 권한을 바꿨다고 알리고 다시 요청합니다. 그래도 실행하지 않으면 `MODEL_REFUSAL`로 기록합니다 |
| CLI 빌드가 EPERM으로 실패 | 출력의 차단 경로(예: Astro 사용 통계 설정 파일) | `POLICY_DENIED`로 기록합니다. 홈 전체 쓰기를 허용하지 않고, 비교가 필요하면 `ASTRO_TELEMETRY_DISABLED=1`로 다시 빌드합니다 |
| Windows의 CLI 샌드박스에서 `node`, `npm`이 `Node.js v>=22.13.x is not installed or cannot be found.`로 실패 | `(Get-Command node).Source`가 nvm 설치 폴더의 `.nodejs/node.exe`인지, 세션을 열기 전에 `PATH` 명령을 실행했는지 | nvm-windows 2.x의 `node.exe`는 shim이어서 샌드박스 안에서 Node.js를 찾지 못합니다. 세션을 종료하고 `$env:PATH = (Split-Path (node -p "process.execPath")) + ';' + $env:PATH`를 실행한 뒤 다시 엽니다. nvm 폴더에 읽기 권한을 주어도 해결되지 않으므로 경로 규칙을 넓히지 않습니다 |
| Windows에서 빌드가 `Cannot find native binding`(`ERR_DLOPEN_FAILED`)으로 실패 | `Test-Path $env:WINDIR/System32/vcruntime140.dll`의 결과, HOST에서도 같은 오류인지 | Microsoft Visual C++ 재배포 가능 패키지(x64)가 없는 환경입니다. 정책 차단이 아니므로 `ENVIRONMENT_FAILURE`로 기록하고, [사전 준비](00-setup.md#누락된-도구-설치)의 설치 스크립트로 설치합니다 |
| Windows의 CLI 샌드박스에서 git 명령이 `detected dubious ownership`으로 실패 | Copilot이 `git config --global --add safe.directory ...`의 승인을 요청하는지 | 전역 Git 설정을 바꾸므로 승인하지 않습니다. 그 명령에만 적용되는 `git -c safe.directory=<workspace 경로> ...`로 충분합니다 |
| CLI 정리 중 설정을 편집할 수 없음("Sandboxing is off") | 샌드박스를 끈 세션인지 | **General** 탭에서 **Enable sandbox for this session**을 켠 뒤 편집합니다. 이 항목은 개인 설정에 저장되지 않습니다 |
| E2E 실패 | 브라우저 설치, 캐시 경로, localhost, 샌드박스 프록시 환경 변수(`Host in options.headers` 오류), 일반 빌드 오류 | 원인별로 필요한 최소 범위만 허용합니다. 모든 네트워크를 무조건 허용하지 않습니다 |
| Docker 시작 실패 | 지원되는 OS와 CPU인지, 하이퍼바이저나 KVM, VM이라면 중첩 가상화 | Docker Desktop의 성공으로 대신 판정하지 않습니다 |
| Linux에서 `ws-direct`의 `git status`가 `failed to stat '/root/...': Permission denied`로 실패하거나 `sbx run -d --clone`이 `cannot create sandbox: failed to run sandbox container`로 실패 | 저장소가 `/root` 아래에 있는지, `~/.local/state/sandboxes/sandboxes/sandboxd/daemon.log`의 `create sandbox failed` 줄 | 로그에 `could not create leading directories of '/root/...': Permission denied`가 있으면 `/root` 아래의 저장소가 원인입니다. Docker Sandboxes는 VM 안에 같은 경로를 만드는데, 그곳에서 명령을 실행하는 `agent` 사용자는 `/root`에 접근할 수 없습니다. 일반 사용자로 그 사용자의 홈 폴더 아래에 있는 저장소에서 실습합니다 |
| `sbx run`이 `global network policy has not been initialized`로 실패 | `sbx policy ls`가 실패하거나 네트워크 정책을 고르라고 묻는지(`Choose the network policy for sandboxes`) | 전역 네트워크 정책을 초기화하지 않은 상태입니다. `sbx policy ls`가 정책을 고르라고 물으면 선택지를 고르지 말고 Ctrl+D를 눌러 취소합니다. Ctrl+C만으로는 닫히지 않습니다. `sbx policy init balanced`로 한 번 초기화한 뒤 다시 실행합니다. 이미 초기화한 정책을 `sbx policy reset`으로 지우지 않습니다 |
| PAT 명령이 `93 characters`가 아닌 숫자를 출력하거나, `prepare-aca-lab`이 입력한 값이 fine-grained PAT 하나가 아니라고 표시 | PAT를 어떤 키로 붙여 넣었는지, 여러 번 붙여 넣지 않았는지 | Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 숨김 입력에서 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되고, zsh와 bash의 숨김 입력에는 아무것도 표시되지 않습니다. 명령이나 스크립트를 다시 실행하고 터미널 안에서 마우스 오른쪽 버튼을 클릭해 PAT를 한 번만 붙여 넣습니다. Docker Sandboxes에 이미 잘못된 값을 저장했다면 [Docker 샌드박스](03-docker-workspaces-and-network.md#clone-워크스페이스에서-공통-과제-실행)의 명령으로 비밀 값을 `-f`로 덮어써 다시 저장합니다 |
| Docker VM의 Copilot이 `Authentication token found but could not be validated`나 `Bad credentials` 표시 | `sbx exec ws-clone sh -c 'gh api user --jq .login'`이 본인의 GitHub 사용자 이름을 출력하는지 | 저장한 비밀 값이 인증되지 않은 것입니다. [Docker 샌드박스](03-docker-workspaces-and-network.md#clone-워크스페이스에서-공통-과제-실행)의 명령으로 `copilot`과 `github` 비밀 값을 `-f`로 덮어써 다시 저장합니다. 이 명령은 숨김 입력으로 받은 PAT의 앞뒤 공백을 뺀 값을 표준 입력으로 전달합니다. 다시 저장한 값은 실행 중인 샌드박스에도 적용됩니다 |
| Direct에서 네이티브 패키지 오류 | Windows나 macOS HOST의 `node_modules`를 공유하는지 | 깨끗한 `workspace-docker`와 Clone에서는 VM 안에서 `npm ci`를 실행합니다 |
| Docker VM에서 `node: not found`, `npm: not found` | 어느 샌드박스인지(`ws-direct`에서는 기대 결과), `ws-clone`을 `--kit sbx/mise:latest`로 만들었는지, `mise use -g node@24`를 실행했는지, `sh -c`로 실행했는지 | `sbx/copilot`에는 Node가 없습니다. `ws-clone`에서는 mise로 설치한 Node를 `bash -c`로 실행합니다 |
| Docker 차단 규칙인데 `curl -I`가 `exit=0` | 출력의 `403 Forbidden`, `sbx policy check`의 `Denied`, 정책 로그의 `denied` | 프록시의 403 응답은 차단 결과입니다. 종료 코드가 아니라 정책 확인 결과와 로그로 판정합니다 |
| Clone에서 source 쓰기 실패 | `/run/sandbox/source`와 실제 read-only 오류 | 기대한 결과입니다. source를 읽을 수 있다는 점과 따로 기록합니다 |
| Clone fetch 실패 | 샌드박스가 실행 중인지, 앱 저장소에 실제로 추가된 샌드박스 원격 저장소와 브랜치 | 해당 샌드박스의 상태부터 확인합니다. fetch는 VM을 자동으로 시작하지 않습니다 |
| mixin의 버전이나 기능 충돌 | v3 kit의 `requires`와 `provides`, kit 설명 파일이 워크로드와 맞는지 | 새 이름의 샌드박스로 확인합니다. v2나 이전 형식, `sbx kit add`로 충돌을 우회하지 않습니다 |
| Playwright mixin을 추가한 뒤에도 E2E 실패 | 프로젝트의 Playwright 1.65.0, 전역과 로컬 패키지, Chromium 릴리스(`Executable doesn't exist`의 경로), mixin이 설치한 Playwright와 브라우저(`sbx exec ws-mixin bash -c 'npm ls -g --depth=0; ls "$PLAYWRIGHT_BROWSERS_PATH"'`) | mixin의 브라우저가 다른 Playwright 버전용이면 `npm run test:e2e:install` 뒤 다시 실행합니다. 원인이 맞을 때만 브라우저를 설치하고, 다운로드에 대한 정책 결정은 따로 기록합니다. 브라우저는 실행됐지만 일부 테스트가 `Test timeout of 30000ms exceeded`로 실패하면 [mixin 실습](04-docker-mixins.md#playwright-mixin을-추가한-샌드박스에서-e2e-실행)에서 설명한 대로 E2E 테스트만 한 번 더 실행합니다. 같은 테스트가 다시 시간 초과로 실패하면 `ENVIRONMENT_FAILURE`로 기록하고 이유에 테스트 이름과 시간 초과를 적습니다 |
| 원본 파일에서 mixin을 빌드하지 못함 | sbx가 사용한 빌더(HOST의 Docker와 Buildx, 또는 HOST에 Docker가 없을 때 쓰는 `sbx-kit-builder` 샌드박스. `sbx kit builder status`로 확인), 기본 이미지 접근, CPU 아키텍처 | 직접 만드는 경로의 문제로 분류합니다. 공개된 mixin을 사용할 때의 조건과 혼동하지 않습니다 |
| Copilot 인증 실패 | PAT 유형, 만료일과 Copilot Requests 권한, Copilot 사용 자격, 정확한 엔드포인트 | Git이나 gh의 성공을 모델 호출의 성공으로 보지 않습니다 |
| sbx 인증 오류 | `sbx secret ls`의 `copilot`, `github` 비밀 값 | 본인의 fine-grained PAT만 `sbx secret set copilot`(Copilot)과 `sbx secret set github`(git, gh)로 저장합니다. 강사의 토큰을 공유하지 않습니다 |
| ACA doctor 또는 RBAC 실패 | 본인의 구독과 그룹, Data Owner 역할, 권한 전파, 이전 실습에서 남은 설정의 샌드박스 그룹을 찾을 수 없다는(`not found`) 메시지 | 그룹 생성 성공을 데이터 플레인 작업의 성공으로 보지 않습니다. `aca doctor`가 제안하는 수정 명령은 이전 설정의 리소스 그룹(이미 지운 그룹일 수 있음)을 그대로 쓰므로 실행하지 않습니다. 대신 [ACA 실습의 준비 상태 확인](05-aca-sandboxes.md#준비-상태-확인)의 명령으로 교육 전용 리소스 그룹과 샌드박스 그룹을 만듭니다 |
| ACA 리소스 그룹 이름 파일 오류 | `evidence/aca/resource-group.txt`에 `rg-sandbox-workshop-`과 6자리 숫자로 된 이름 하나만 있는지, `aca config show`의 리소스 그룹과 같은지 | 리소스 그룹을 만들지 않았다면 파일이 없는 것이 정상입니다. 파일을 지운 뒤 스크립트를 다시 실행하면 새 이름의 리소스 그룹이 하나 더 생기므로 지우지 않습니다. `aca config show`에서 ACA 실습 준비 때 설정한 리소스 그룹 이름을 확인해 그 이름 하나만 파일에 남깁니다. 본인이 만들었는지 확인하지 못한 리소스 그룹은 지우지 않습니다 |
| ACA 모델 호출 실패 | 자격 증명 ID와 주입 여부, egress에서 거부된 호스트, 정책 전파, `matchedRule`이 `Copilot`인 요청이 `연결 실패(curl 92)`(HTTP/2 `INTERNAL_ERROR`)로 끝나는지 | 인증 문제와 정책 문제를 나눠 봅니다. 와일드카드 규칙 확대나 기본 동작 Allow로 해결하지 않습니다. `Copilot` 규칙으로 허용된 요청이 curl 92로 끝나면 [ACA 실습의 2단계](05-aca-sandboxes.md#2단계-모든-요청을-차단한-샌드박스) 절차로 자격 증명을 다시 만듭니다 |
| ACA egress 결정 기록에 방금 보낸 요청이 일부만 있거나 앞 단계의 요청이 없음 | 요청 직후 조회했는지, 저장한 `evidence/aca/egress-decisions-<단계>.json`에도 일부만 있는지, 결정 기록에 허용 결정이 이미 50건 있는지 | 결정 기록은 늦게 반영될 수 있습니다. 잠시 뒤 같은 레이블로 `aca sandbox egress decisions -o json`을 다시 실행해 저장 파일을 덮어씁니다. 20\~40초쯤 뒤에 다시 저장하면 모든 요청이 보일 수 있습니다. 스크립트가 저장한 `egress-<단계>.txt`에도 요청이 일부만 있을 수 있으므로 결정은 다시 저장한 JSON 파일에서 읽습니다. 결정 기록에는 최근 허용 결정 50건만 남으므로, 원격 앱을 준비할 때의 `npm ci`처럼 새 요청이 많으면 앞 단계의 허용 결정이 사라집니다. 단계마다 저장한 파일을 그 단계의 근거로 사용합니다 |
| ACA 원격 다운로드 실패 | 아카이브 주소의 리디렉션(`codeload.github.com`의 404), npm 허용 목록, egress 결정의 `matchedRule` | 자격 증명이 연결된 샌드박스에서는 GitHub의 앱 아카이브 다운로드가 실패할 수 있으며, 이때 스크립트가 `git clone`으로 다시 시도합니다. 확인된 호스트만 좁게 추가합니다. 다른 실행 위치에서 실행하고 있지 않은지도 확인합니다 |
| ACA 자격 증명 삭제 후에도 목록에 남음 | 삭제 명령에 `--yes`를 붙였는지, 출력의 `Aborted` | `--yes`로 다시 실행하고 `aca sandboxgroup credential list`로 확인합니다 |
| ACA 중지 후 재개 판정이 헷갈림 | `name=ws-aca` 레이블의 샌드박스가 하나뿐인지, 상태 전환이 끝났는지, 원격의 절대 경로 | 샌드박스를 새로 만들지 않습니다. 파일 해시가 같다고 메모리 상태까지 복원됐다고 보지 않습니다 |
| ACA의 `Disabled` 같은 예외 상태 | `aca sandbox get -l name=ws-aca -o json` | 오류를 그대로 기록합니다. 정상 흐름의 성공으로 채우지 않습니다 |
| ACA에서 회수한 뒤 해시가 다름 | HOST에서 문자열을 저장한 방식, 줄 바꿈, 인코딩 | 중지 후 재개 전후의 해시는 원격 파일끼리 비교하고, 회수한 파일은 검토용으로 표시합니다 |
| 체크포인트가 없거나 검사에 실패 | 실제 패치 파일과 고정된 앱 스냅샷 | 패치 파일이 없으면 복구하지 않습니다. 빈 패치를 만들지 않습니다. 백업을 보존하고, 다음 실습은 변경 사항이 없는 상태에서 계속합니다 |
| 복구 스크립트가 중단됨 | 대상이 독립 Git 저장소(.git)인지와 그 이름, 백업 위치, realpath 지원, 특수한 파일 이름 | 스냅샷을 별도의 새 폴더에 풀어 확인합니다. 기존 대상 위에 무작정 덮어쓰지 않습니다 |
| VM 배포 실패 | 라이선스 자격, 이미지 버전, 지역, SKU, Bastion, 할당량 | 실제 Azure 오류를 확인합니다. 보안 유형을 자동으로 낮추지 않습니다 |
| VM Run Command에서 한글이 깨지고 `TerminatorExpectedAtEndOfString` 발생 | `stage-workshop-tools`의 실제 오류와 전달 스크립트 인코딩 | Windows PowerShell 5.1에서 BOM 없는 UTF-8을 잘못 읽을 수 있습니다. Run Command 진입 스크립트는 ASCII로 유지하고, 전달하는 설치 스크립트는 UTF-8 BOM을 포함합니다. 수정 후 같은 azd 환경에서 다시 배포하며 기존 자원을 임의로 삭제하지 않습니다 |
| VM 설치 스크립트 실패 | 실제 사용자의 관리자 세션, WinGet, 버전 제공 여부, 체크섬 | 스크립트를 SYSTEM 계정으로 실행하지 않습니다. 기존 도구에 대한 경고와 부분 설치를 기록합니다 |
| VM에서 Docker만 실패 | 승인된 중첩 가상화와 보안 설정 조합에서 sbx microVM이 실제로 실행되는지 | 실행을 확인하지 못하면 해당 모듈은 개인 PC에서 진행합니다 |
| 삭제 명령 실패 또는 비용이 남음 | 정확한 ID와 이름(ACA 리소스 그룹은 `evidence/aca/resource-group.txt`의 이름), 스냅샷, 디스크, 볼륨, NAT, IP 주소 | 자원별로 실제 상태를 확인합니다. 공용 그룹을 일괄 삭제하지 않습니다. `aca sandboxgroup delete`는 저장한 파일이 아니라 `aca` 설정의 리소스 그룹에서 샌드박스 그룹을 찾으며, 다른 리소스 그룹에 같은 이름의 샌드박스 그룹이 있을 수 있습니다. 저장한 이름을 넘기는 [마지막 실습의 정리](06-review-and-cleanup.md#정리) 명령으로 지웁니다. 그 전에 `aca config show`의 리소스 그룹이 저장한 이름과 같은지, `aca sandbox list`, `aca sandboxgroup snapshot list`, `aca sandboxgroup disk list`, `aca sandboxgroup volume list`, `aca sandboxgroup secret list`에 아무 항목도 없는지 확인합니다 |

## 복구 전에 반드시 보존할 것

실제 명령과 실행 위치, 원래 설정, 관련 파일의 전후 상태, 출력과 정책 결정을 먼저 저장합니다. 패치 복구는 [체크포인트 운영](../checkpoints/README.md)을, 정리는 [마지막 실습](06-review-and-cleanup.md)을 따릅니다. 토큰이나 비밀 값이 들어간 원자료는 공유하지 않습니다.

`MODEL_REFUSAL`, `APPROVAL_REQUIRED`, `POLICY_DENIED`, `UNSUPPORTED`, `ENVIRONMENT_FAILURE`, `SUCCESS`의 분류 기준을 유지합니다. 로그가 부족하면 불명확하다고 쓰고 재현하지 않은 원인을 확정하지 않습니다.
