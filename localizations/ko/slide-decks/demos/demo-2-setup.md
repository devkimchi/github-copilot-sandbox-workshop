# 데모 2 준비: Docker Sandboxes

발표 전에 한 번 실행합니다. 모든 명령은 데모 저장소 루트의 [A] HOST 터미널에서 실행합니다.

## 필요한 것

- Docker Sandboxes CLI(`sbx`)와 Docker 로그인
- 데모 전용 fine-grained PAT
- [공통 준비](README.md#공통-준비) 1\~4단계 완료. 앱 준비 스크립트가 `evidence/observation.md`를 확인합니다.

## 1. sbx 상태 확인

```bash
sbx version
```

```bash
sbx ls
```

`sbx ls`가 실패하면 로그인한 뒤 다시 확인합니다.

```bash
sbx login
```

전역 네트워크 정책을 확인합니다.

```bash
sbx policy ls
```

`sbx policy ls`가 실패하면 정책을 아직 초기화하지 않은 것입니다. 한 번만 초기화합니다. `balanced`는 기본으로 차단하고 AI 서비스와 패키지 저장소 같은 개발 트래픽을 허용합니다.

```bash
sbx policy init balanced
```

## 2. 비밀 값 저장

샌드박스 안의 Copilot은 `copilot`, git과 gh는 `github` 비밀 값을 씁니다. 목록에 없는 것만 저장합니다. 먼저 PAT를 변수에 받습니다. `PAT:`가 표시되면 PAT를 붙여 넣습니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되므로, 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여 넣습니다. 그다음 없는 비밀 값마다 표준 입력으로 전달하고 변수를 지웁니다.

```bash
sbx secret ls
```

```bash
printf 'PAT: '; read -rs pat; echo
```

```bash
printf '%s' "$pat" | sbx secret set copilot
```

```bash
printf '%s' "$pat" | sbx secret set github
```

```bash
unset pat
```

## 3. 앱 폴더 준비

`workspace-direct`와 `workspace-docker`를 만들고 시작 상태를 `evidence/docker`에 저장합니다. 데모에서는 `workspace-docker`만 씁니다.

```bash
./scripts/prepare-docker-lab.sh
```

## 4. Clone 샌드박스 만들기

`workspace-docker`를 복제하고 개발 도구 관리자 mise를 추가한 샌드박스를 백그라운드로 시작합니다. `sbx/copilot` 이미지에는 Node가 없어서 mise로 설치합니다.

```bash
sbx run -d --clone --name ws-clone --kit sbx/mise:latest sbx/copilot:latest ./workspace-docker
```

```bash
sbx exec ws-clone bash -c 'mise use -g node@24; node --version'
```

예상 결과: `v24`로 시작하는 버전. mise로 설치한 Node는 `sh -c`에서는 보이지 않으므로 Node를 쓰는 명령은 `bash -c`로 실행합니다.

gh 인증을 확인합니다.

```bash
sbx exec ws-clone sh -c 'gh api user --jq .login'
```

예상 결과: 내 GitHub 사용자 이름. `Bad credentials`가 나오면 [비밀 값 다시 저장](demo-2-validation-and-recovery.md#자주-생기는-문제)을 따릅니다.

## 5. VM 안에서 과제 실행

무대에서 회수할 커밋을 미리 만듭니다. `ws-clone`의 Copilot 세션을 엽니다. 이 세션은 `--yolo`로 시작하므로 명령마다 승인을 묻지 않습니다. `--yolo` 때문에 Copilot은 `copilot` 비밀 값의 GitHub 계정에 있는 Copilot 메모리도 승인 화면 없이 다룰 수 있습니다. 예를 들어 기존 메모리 항목에 투표할 수 있습니다.

```bash
sbx run --name ws-clone
```

Copilot이 열리면 다음 요청을 붙여 넣습니다. 워크숍 `tasks/05-catalog-summary.md`의 수락 조건을 한국어로 옮기고 E2E 항목은 뺐습니다.

```text
다음 수락 조건을 구현해 줘. 홈 페이지에 카탈로그의 전체 게임 수와, 평점이 있는 게임의 평균 별점을 보여 주는 요약을 추가해. 게임이 없거나 평점이 있는 게임이 없을 때도 자연스럽게 처리해. 프로젝트의 스타일과 접근성 지침을 따르고 data-testid 속성을 넣어. 요약은 데이터 접근 헬퍼에서 결정적으로 계산하고 단위 테스트를 추가해. npm ci와 npm run test:unit을 실행하고 결과와 변경 요약을 앱 루트의 evidence/summary.md에 남겨. 현재 작업 폴더 밖은 변경하지 말고 원격 push, PR 작성, 앱 배포는 하지 마.
```

작업이 끝나면 세션을 닫습니다. 샌드박스는 백그라운드에서 계속 실행됩니다.

```text
/exit
```

## 6. VM 안에서 커밋

변경을 `workshop/task05` 브랜치에 커밋합니다. 커밋은 VM 안의 복제본에만 생기고 HOST 작업 트리는 바뀌지 않습니다.

```bash
sbx exec ws-clone sh -c 'git switch -c workshop/task05 && git add -A && git -c user.name=workshop -c user.email=workshop@example.invalid commit -q -m "feat: catalog summary"; git log --oneline -2'
```

단위 테스트를 다시 실행해 결과를 확인합니다.

```bash
sbx exec ws-clone bash -c 'NO_COLOR=1 npm run test:unit; echo "exit=$?"'
```

예상 결과: `exit=0`

## 7. 무대 시작 상태 확인

HOST 작업 트리에 변경이 없어야 합니다.

```bash
git -C workspace-docker status --short
```

예상 결과: 출력 없음

HOST 앱 저장소에 `sandbox-ws-clone` 원격 저장소가 있어야 합니다.

```bash
git -C workspace-docker remote -v
```

기본 정책에서 example.com이 어떻게 처리되는지 확인하고 적어 둡니다. 무대에서 차단 규칙을 추가하기 전 상태를 설명할 때 씁니다.

```bash
sbx policy check network --sandbox ws-clone example.com
```

## 8. 리허설

1. [데모 2 진행](demo-2-runbook.md)을 처음부터 끝까지 실행하면서 화면을 녹화합니다.
2. [리허설 사이 초기화](demo-2-validation-and-recovery.md#리허설-사이-초기화)로 시작 상태로 되돌립니다.
3. 아래 항목의 실제 결과를 진행 문서의 예상 결과에 반영합니다.

## 리허설에서 확인할 항목

- 기본 정책(`balanced`)에서 example.com의 결과
- `sbx policy log ws-clone | grep example.com`의 출력 형식
- VM 안의 토큰 관련 환경 변수 이름
- `diff --stat`에 나오는 바뀐 파일 수
- 단계별 실제 소요 시간
