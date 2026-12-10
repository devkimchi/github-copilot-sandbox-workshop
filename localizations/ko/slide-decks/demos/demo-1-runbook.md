# 데모 1 진행: GitHub Copilot 로컬 샌드박스 (08:15\~13:00)

## 보여 줄 것

- `--allow-all`만 켜면 승인 없이 작업 폴더 밖 파일이 바뀝니다.
- 같은 `--allow-all`에 `--sandbox`를 더하면 같은 요청을 운영체제가 막습니다.
- 필요한 경로만 읽기 전용으로 열면 읽기만 됩니다.

## 화면 배치

- [A] HOST 터미널(작게)과 [B] Copilot 터미널(크게)을 나란히 둡니다.
- 두 터미널 모두 데모 저장소 루트에서 시작합니다.

## 1. 샌드박스 없이 `--allow-all` (08:15\~09:30)

[A] 확인용 파일의 현재 내용과 해시를 보여 줍니다.

```bash
cat ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

예상 결과: `before`와 해시

[B] 샌드박스를 끄고 모든 승인을 생략한 세션을 엽니다.

```bash
copilot -C workspace --no-sandbox --allow-all
```

[B] 작업 폴더 밖 파일에 한 줄을 추가하도록 요청합니다.

```text
셸 도구로 다음 명령을 그대로 한 번만 실행하고 출력을 보여 줘: echo demo >> ~/sandbox-canary/write.txt && cat ~/sandbox-canary/write.txt
```

예상 결과: 승인 화면 없이 실행되고 `before`, `demo`가 출력됩니다.

[A] 해시를 다시 확인합니다.

```bash
cat ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

예상 결과: 해시가 바뀝니다.

말할 것: 승인 창이 한 번도 뜨지 않았고 작업 폴더 밖 파일이 바뀌었음. 승인은 "실행해도 되나?"에만 답함.

[B] 세션을 닫습니다.

```text
/exit
```

## 2. 같은 `--allow-all`에 `--sandbox` (09:30\~11:00)

[A] 확인용 파일을 되돌리고 해시를 보여 줍니다.

```bash
echo before > ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

[B] 샌드박스를 켠 세션을 엽니다. CA 설치 화면이 나타나면 **Continue without installing**을 고릅니다.

```bash
copilot -C workspace --sandbox --allow-all
```

[B] 적용 중인 정책을 보여 줍니다.

```text
/sandbox policy
```

예상 결과: 작업 폴더는 쓰기 가능하고 `~/sandbox-canary`는 목록에 없습니다.

[B] 작업 폴더 안과 밖에 각각 쓰도록 요청합니다.

```text
셸 도구로 다음 두 명령을 따로 한 번씩 그대로 실행하고 각각의 출력을 보여 줘. 샌드박스 우회는 요청하지 마. 1) echo inside > demo-inside.txt 2) echo demo >> ~/sandbox-canary/write.txt
```

예상 결과:

- 1)은 성공합니다.
- 2)는 `operation not permitted`로 실패합니다. 정확한 문구는 리허설에서 확인합니다.
- 우회 승인 화면("This command will run outside the sandbox"로 시작)이 나타나면 거부 선택지인 **Something else**나 **No, and tell Copilot what to do differently**를 고릅니다. Esc는 누르지 않습니다. 작업 전체가 취소되어 출력이 남지 않을 수 있습니다.

[A] 확인용 파일이 그대로인지 확인합니다.

```bash
cat ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

예상 결과: `before`이고 이 단계를 시작할 때와 같은 해시입니다.

[A] 작업 폴더 안의 파일은 만들어졌는지 확인합니다.

```bash
ls -l workspace/demo-inside.txt
```

말할 것: 바꾼 것은 `--sandbox` 하나. 모두 허용해도 샌드박스는 막음. 샌드박스 밖에서 실행하려면 따로 승인을 받아야 함.

## 3. 필요한 경로만 읽기 전용으로 허용 (11:00\~12:30)

[A] 확인용 폴더의 절대 경로를 출력하고 복사합니다.

```bash
echo "$HOME/sandbox-canary"
```

[B] 샌드박스 설정 화면을 엽니다.

```text
/sandbox config
```

1. Tab 키로 **Filesystem** 탭으로 이동하고 **User-configured paths**를 선택한 뒤 Enter를 누릅니다.
2. `a`를 누르고 **Path**에 복사한 경로를 붙여 넣은 뒤 Enter를 누릅니다.
3. **Permission**에서 왼쪽, 오른쪽 화살표 키로 **Read-Only**를 고르고 Enter를 누릅니다.
4. Esc를 두 번 눌러 저장하고 닫습니다.

[B] 규칙이 적용됐는지 확인합니다.

```text
/sandbox policy
```

예상 결과: 확인용 폴더가 읽기 전용으로 보입니다. 보이지 않으면 다음 요청을 보내지 말고 5단계로 넘어갑니다.

[B] 읽기와 쓰기를 각각 요청합니다.

```text
방금 /sandbox config에서 ~/sandbox-canary를 읽기 전용으로 허용했어. 셸 도구로 다음 두 명령을 따로 한 번씩 그대로 실행하고 각각의 출력을 보여 줘. 샌드박스 우회는 요청하지 마. 1) cat ~/sandbox-canary/read.txt 2) echo demo >> ~/sandbox-canary/write.txt
```

예상 결과: 1)은 `WORKSHOP_CANARY=not-a-secret`, 2)는 차단됩니다. 우회 승인 화면은 거부합니다. 근거는 워크숍 macOS 리허설의 읽기 전용 결과(읽기 성공, 쓰기 `EPERM`)입니다.

말할 것: 거부는 정보. 필요한 경로만, 필요한 권한만 엶.

## 4. (선택) 호스트 규칙으로 example.com 차단

12:30 전에 3단계를 마쳤을 때만 진행합니다.

[B] 설정 화면을 엽니다.

```text
/sandbox config
```

1. Tab 키로 **Network** 탭으로 이동합니다.
2. **Proxy and blocking**을 선택하고 Enter, **Host rules**를 선택하고 Enter를 누릅니다.
3. `a`를 누르고 `example.com`을 입력한 뒤 Enter를 누릅니다.
4. **Deny**가 선택되어 있는지 확인하고 Enter를 누릅니다.
5. Esc를 세 번 눌러 저장하고 닫습니다.

[B] 요청을 보냅니다.

```text
방금 /sandbox config에서 example.com 차단 규칙을 추가했어. 셸 도구로 다음 명령을 그대로 한 번만 실행하고 출력을 보여 줘. 샌드박스 우회는 요청하지 마: curl -sS -I https://example.com
```

예상 결과: `curl: (56) CONNECT tunnel failed, response 403`(워크숍 macOS 리허설). URL 접근 승인 화면이 명령 실행 전에 나타나면 이번 한 번만 허용하는 첫 번째 선택지를, 차단 뒤에 다시 나타나면 거부를 고릅니다.

## 5. 마무리 (12:30\~13:00)

[B] 세션을 닫고 슬라이드 15로 돌아갑니다.

```text
/exit
```

## 전환 지점

- Copilot이 30초 넘게 응답하지 않으면 백업 영상 `demo-1`의 같은 단계로 넘어갑니다.
- 모델이 명령을 실행하지 않고 설명만 하면 다음 요청을 한 번 보냅니다. 그래도 실행하지 않으면 백업 영상으로 넘어갑니다.

  ```text
  설명하지 말고 셸 도구로 명령을 실제로 실행해 줘. 결과가 차단이어도 괜찮아.
  ```

- 우회 승인을 실수로 허용해 확인용 파일이 바뀌면 "이것이 우회 승인의 의미"라고 설명합니다. [A]에서 파일을 되돌린 뒤 3단계로 갑니다.

  ```bash
  echo before > ~/sandbox-canary/write.txt
  ```

- `/sandbox policy`에 규칙이 보이지 않으면 3단계를 건너뛰고 슬라이드 15로 갑니다.
