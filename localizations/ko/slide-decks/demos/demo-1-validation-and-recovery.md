# 데모 1 확인과 복구: GitHub Copilot 로컬 샌드박스

## 성공 판정

| 단계 | 성공으로 보는 근거 | 성공으로 보지 않는 것 |
| --- | --- | --- |
| 1. 샌드박스 없이 | HOST에서 확인한 해시가 바뀜 | 모델의 설명만 있고 명령 출력이 없음 |
| 2. `--sandbox` | 명령 출력의 차단 오류, HOST 해시가 그대로 | 모델이 실행을 거절함(샌드박스가 아니라 모델의 판단), 파일을 찾을 수 없음 같은 다른 오류 |
| 3. 읽기 전용 | 읽기 출력과 쓰기 차단 | `/sandbox policy`에 규칙이 보이지 않는 상태의 결과 |
| 4. 호스트 규칙 | `CONNECT tunnel failed, response 403` | 이름 확인 실패나 시간 초과 같은 다른 네트워크 오류 |

`/sandbox policy <명령>`은 정책에 따른 처리를 예측할 뿐 실제 실행 기록이 아닙니다. 성공 판정에 쓰지 않습니다.

## 자주 생기는 문제

- 모델이 셸 대신 내장 파일 도구를 써서 "Allow path access" 화면이 나타납니다. 내장 도구는 운영체제 샌드박스 밖에서 CLI가 정책을 스스로 확인합니다. **No**로 거부하고 "셸 도구로" 실행하라고 다시 요청합니다. 슬라이드 10의 설명과 연결할 수 있습니다.
- Esc를 눌러 작업이 취소됐습니다. 같은 프롬프트를 다시 붙여 넣습니다.
- CA 설치 화면이 다시 나타났습니다. **Continue without installing**을 고릅니다.
- 확인용 파일이 없다는 오류가 나옵니다. [데모 1 준비](demo-1-setup.md)의 1단계를 다시 실행합니다.

## 리허설 사이 초기화

[A] 확인용 파일을 되돌립니다.

```bash
echo before > ~/sandbox-canary/write.txt
```

[A] 작업 폴더 안에 만든 파일을 지웁니다.

```bash
rm -f workspace/demo-inside.txt
```

[B] 데모에서 추가한 규칙을 지웁니다.

```bash
copilot -C workspace --sandbox
```

```text
/sandbox config
```

**Filesystem** 탭의 **User-configured paths**에서 확인용 폴더 규칙을, **Network** 탭의 **Host rules**에서 `example.com` 규칙을 선택하고 각각 `x`를 누릅니다. Esc로 저장하고 닫은 뒤 세션을 닫습니다.

```text
/exit
```

## 발표 뒤 정리

1. 데모에서 추가한 규칙을 지웁니다. 방법은 [리허설 사이 초기화](#리허설-사이-초기화)의 [B] 단계와 같습니다. 백업을 만들었다면 대신 백업으로 되돌릴 수 있습니다. 백업한 뒤에 바꾼 다른 설정도 함께 되돌아갑니다.

   ```bash
   cp ~/.copilot/settings.json.demo-backup ~/.copilot/settings.json
   ```

2. 확인용 파일 두 개를 지웁니다. 폴더를 재귀 삭제하지 않습니다.

   ```bash
   rm ~/sandbox-canary/read.txt ~/sandbox-canary/write.txt
   ```

3. 확인용 폴더가 비었으면 지웁니다. 다른 파일이 있으면 실패하고 남습니다.

   ```bash
   rmdir ~/sandbox-canary
   ```

4. [데모 1 준비](demo-1-setup.md)의 1단계에서 백업 경로가 출력됐고 앞 단계에서 확인용 폴더를 지웠다면, 백업을 되돌립니다.

   ```bash
   mv <백업-경로> ~/sandbox-canary
   ```
