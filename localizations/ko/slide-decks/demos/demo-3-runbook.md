# 데모 3 진행: Azure Container Apps 샌드박스 (25:45\~31:00)

## 보여 줄 것

- egress 정책이 없으면 모든 요청이 나갑니다.
- 기본 Deny와 허용 목록을 걸면 허용한 호스트만 나갑니다.
- 토큰 없이 보낸 요청이 200이면 인증 정보는 샌드박스 밖에서 주입된 것입니다.
- HOST 파일은 원격에 없고, 중지했다가 재개해도 원격 파일은 남습니다.

## 화면 배치

[A] HOST 터미널 하나를 크게 씁니다. 데모 저장소 루트에서 시작합니다.

## 1. 상태 확인 (25:45\~26:15)

```bash
aca sandbox get -l name=ws-aca
```

예상 결과: `Running`

말할 것: Azure에 있는 microVM. 내 PC는 명령만 보냄.

## 2. 정책이 없는 샌드박스 (26:15\~27:15)

자격 증명도 egress 정책도 없는 `ws-aca-open`에서 네 URL에 토큰 없이 요청합니다.

```bash
./scripts/check-aca-egress.sh open
```

예상 결과(워크숍 리허설):

- `example.com`, `github.com`: `HTTP 200`
- `api.github.com/user`: `HTTP 401`
- Copilot API: `missing required Authorization header`

말할 것: 정책이 없으면 다 나감. 자격 증명이 없으니 인증 정보도 붙지 않음.

## 3. 기본 Deny와 허용 목록 (27:15\~28:45)

`ws-aca`에 걸어 둔 정책을 보여 줍니다.

```bash
aca sandbox egress show -l name=ws-aca
```

예상 결과: 기본 동작 Deny, 허용한 호스트 목록, `example.com` Deny

같은 네 URL에 요청합니다. 스크립트가 10초 기다린 뒤 확인합니다. 기다리는 동안 규칙은 위에서부터 첫 번째로 일치한 것이 적용된다고 설명합니다.

```bash
./scripts/check-aca-egress.sh allow
```

예상 결과(워크숍 리허설):

- `example.com`: 차단. 결정 기록에서 직접 추가한 차단 규칙과 일치
- `github.com`, `api.github.com/user`: `HTTP 200`
- Copilot API: `missing required Copilot-Integration-Id header`(HTTP 400)
- 결정 기록의 `matchedRule`: GitHub와 Copilot 호스트는 `Copilot`
- 토큰 관련 환경 변수 이름: `COPILOT_GITHUB_TOKEN`. 워크숍 리허설에서 이 값은 PAT가 아닌 자리표시자였습니다.

말할 것: 토큰 없이 보낸 요청에 200이 왔음. 인증 정보는 샌드박스 밖의 egress 프록시가 주입함. 자격 증명을 연결하면 GitHub와 Copilot 호스트를 허용하는 `Copilot` 규칙이 더해짐.

## 4. HOST 파일은 원격에 없음 (28:45\~29:05)

HOST에 확인용 파일이 있는지 확인한 뒤, 같은 경로가 원격에 있는지 확인합니다. `$HOME`은 HOST에서 펼쳐집니다.

```bash
test -e ~/sandbox-canary/read.txt; echo exit=$?
aca sandbox exec -l name=ws-aca -c "test -e '$HOME/sandbox-canary/read.txt'; echo exit=\$?"
```

예상 결과: HOST는 `exit=0`, 원격은 `exit=1`

말할 것: 정책이 막은 것이 아니라 원격에 HOST 파일이 아예 없음. HOST 폴더는 연결되지 않음.

## 5. 중지와 재개 (29:05\~30:35)

결과 파일의 해시를 확인합니다.

```bash
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md'
```

중지합니다. 상태 전환이 끝날 때까지 기다립니다.

```bash
aca sandbox stop -l name=ws-aca
```

예상 결과: 약 14초(워크숍 리허설)

```bash
aca sandbox get -l name=ws-aca
```

예상 결과: `Stopped`

말할 것: 중지 상태에서는 CPU와 메모리 비용이 발생하지 않음.

같은 샌드박스를 재개합니다.

```bash
aca sandbox resume -l name=ws-aca
```

예상 결과: 약 1초(워크숍 리허설)

```bash
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md'
```

예상 결과: 중지 전과 같은 해시

말할 것: 상태가 남음. 남는다는 것은 데이터도 남는다는 뜻이므로 수명 주기와 삭제를 관리해야 함.

## 6. 결과 회수 (30:35\~31:00)

```bash
aca sandbox fs cat -l name=ws-aca --path /home/aca-workshop/workspace/evidence/summary.md | head -n 15
```

말할 것: HOST로 가져온 것은 검토용 텍스트. 그대로 실행하지 않음.

슬라이드 27로 돌아갑니다.

## 전환 지점

- `check-aca-egress.sh`가 30초 넘게 끝나지 않으면 백업 영상 `demo-3`의 같은 단계로 넘어갑니다.
- 중지나 재개가 끝나지 않으면 백업 영상의 5단계로 넘어갑니다. 상태 전환이 끝나기 전에 같은 명령을 반복하지 않습니다.
- 결정 기록이 일부만 보이면 결과 설명은 출력된 응답 코드로 하고, 결정 기록은 발표 뒤 다시 확인합니다.
