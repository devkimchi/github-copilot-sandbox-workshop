# 데모 2 진행: Docker Sandboxes (16:45\~22:00)

## 보여 줄 것

- HOST 저장소는 VM 안에서 읽기 전용입니다.
- 네트워크 정책은 HOST에서 바꾸고, 결과는 정책 로그로 판정합니다.
- 토큰 값은 VM 안에 없습니다. 변수 이름만 보고 인증이 동작하는지만 확인합니다.
- 결과는 커밋으로 가져오고 HOST 작업 트리는 그대로입니다.

## 화면 배치

[A] HOST 터미널 하나를 크게 씁니다. 데모 저장소 루트에서 시작합니다.

## 1. 실행 중인 샌드박스 (16:45\~17:15)

```bash
sbx ls
```

예상 결과: `ws-clone`이 실행 중입니다.

말할 것: 이 샌드박스 안에서 Copilot이 이미 과제를 끝내고 커밋까지 해 둔 상태.

## 2. HOST 저장소에 쓰기 시도 (17:15\~18:00)

```bash
sbx exec ws-clone sh -c 'uname -sr; git remote -v; touch /run/sandbox/source/__probe; echo "exit=$?"'
```

예상 결과: Linux 커널 버전, VM 안 복제본의 원격 저장소 목록, `Read-only file system`, `exit=1`

말할 것: 여기는 내 Mac이 아니라 Linux VM. HOST 저장소는 `/run/sandbox/source`에 읽기 전용으로 보일 뿐임.

## 3. 네트워크 차단과 허용 (18:00\~19:45)

`ws-clone`에만 적용하는 차단 규칙을 추가합니다.

```bash
sbx policy deny network --sandbox ws-clone example.com
```

```bash
sbx policy check network --sandbox ws-clone example.com
```

예상 결과: `Denied`

```bash
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"'
```

예상 결과: 샌드박스 프록시가 돌려준 `HTTP/1.1 403 Forbidden`과 `exit=0`

말할 것: `exit=0`에 속으면 안 됨. `-I`는 HTTP 오류를 실패로 보지 않음. 판정은 정책 로그로 함.

```bash
sbx policy log ws-clone | grep example.com
```

예상 결과: example.com 요청이 `denied`로 기록됩니다. 출력 형식은 리허설에서 확인합니다.

차단 규칙을 지우고 허용 규칙을 추가합니다. Docker에서는 차단 규칙이 허용 규칙보다 우선하므로 차단 규칙을 먼저 지웁니다.

```bash
sbx policy rm network --sandbox ws-clone --resource example.com --force
```

```bash
sbx policy allow network --sandbox ws-clone example.com
```

```bash
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"'
```

예상 결과: HTTP 응답과 `exit=0`. 정책 로그에는 `denied`가 아닌 결정(예: `forward-bypass`)으로 남습니다.

## 4. 토큰 (19:45\~20:15)

토큰 관련 환경 변수의 이름만 출력합니다. 값은 출력하지 않습니다.

```bash
sbx exec ws-clone sh -c 'env | cut -d= -f1 | grep -i token'
```

예상 결과: 토큰 관련 변수 이름. 실제 이름은 리허설에서 확인합니다.

```bash
sbx exec ws-clone sh -c 'gh api user --jq .login'
```

예상 결과: 내 GitHub 사용자 이름

말할 것: 인증은 동작하지만 실제 토큰 값은 VM에 들어가지 않음. HOST의 프록시가 요청 헤더에 주입함(Docker 보안 문서).

## 5. 결과 회수 (20:15\~21:45)

VM 안의 커밋을 확인합니다.

```bash
sbx exec ws-clone sh -c 'git log --oneline -2'
```

예상 결과: `feat: catalog summary` 커밋

HOST에는 아직 그 커밋이 없습니다.

```bash
git -C workspace-docker log --oneline -1
```

예상 결과: 기준 커밋(`Tailspin Toys app files @ ...`)

커밋만 가져옵니다.

```bash
git -C workspace-docker fetch sandbox-ws-clone
```

```bash
git --no-pager -C workspace-docker diff --stat baseline sandbox-ws-clone/workshop/task05
```

예상 결과: 바뀐 파일 목록

```bash
git -C workspace-docker status --short
```

예상 결과: 출력 없음(HOST 작업 트리는 그대로)

말할 것: fetch는 커밋을 옮길 뿐 실행하지 않음. checkout하거나 빌드하기 전에 검토함.

## 6. 마무리 (21:45\~22:00)

슬라이드 21로 돌아갑니다.

## 전환 지점

- `sbx exec`가 15초 넘게 응답하지 않으면 `sbx ls`로 상태를 확인하고, 바로 해결되지 않으면 백업 영상 `demo-2`의 같은 단계로 넘어갑니다.
- 차단 규칙을 추가했는데도 200이 나오면 정책 로그를 보여 주고 백업 영상의 3단계로 넘어갑니다.
- fetch가 실패하거나 커밋이 없으면 백업 영상의 5단계로 넘어갑니다.
