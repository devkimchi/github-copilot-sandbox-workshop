# 데모 2 확인과 복구: Docker Sandboxes

## 성공 판정

| 단계 | 성공으로 보는 근거 | 성공으로 보지 않는 것 |
| --- | --- | --- |
| 2. HOST 저장소 쓰기 | `Read-only file system`, `exit=1` | 다른 경로에 쓴 결과 |
| 3. 네트워크 차단 | `sbx policy check`의 `Denied`와 정책 로그의 `denied` | `curl`의 종료 코드만 본 판단 |
| 3. 네트워크 허용 | HTTP 응답과 `denied`가 아닌 정책 로그 결정 | 앞 단계의 차단 기록 |
| 4. 토큰 | `gh api user`가 사용자 이름을 출력 | 토큰 값을 화면에 출력하는 확인 |
| 5. 결과 회수 | `diff --stat`에 변경이 보이고 `git status --short`가 비어 있음 | HOST에서 checkout하거나 merge한 결과 |

## 자주 생기는 문제

- Copilot이나 gh가 `Bad credentials` 또는 `Authentication token found but could not be validated`를 표시합니다. 비밀 값을 덮어써 다시 저장합니다. `PAT:`가 표시되면 PAT를 붙여 넣습니다. Windows의 GitHub Copilot 앱 터미널에서는 WSL을 포함해 Ctrl+V를 누르면 PAT 대신 제어 문자가 입력되므로, 터미널 안에서 마우스 오른쪽 버튼을 클릭해 붙여 넣습니다. 다시 저장한 값은 실행 중인 샌드박스에도 적용됩니다.

  ```bash
  printf 'PAT: '; read -rs pat; echo
  ```

  ```bash
  printf '%s' "$pat" | sbx secret set copilot -f
  ```

  ```bash
  printf '%s' "$pat" | sbx secret set github -f
  ```

  ```bash
  unset pat
  ```

- `sbx run`이 `global network policy has not been initialized`로 실패합니다. 전역 정책을 한 번 초기화합니다. 이미 초기화한 정책을 `sbx policy reset`으로 지우지 않습니다.

  ```bash
  sbx policy init balanced
  ```

- `node: not found`가 나옵니다. mise로 설치한 Node는 `bash -c`로 실행한 명령에서만 보입니다.
- 차단 규칙을 추가했는데도 요청이 허용됩니다. 규칙이 `ws-clone`에 걸렸는지 확인합니다.

  ```bash
  sbx policy check network --sandbox ws-clone example.com
  ```

- fetch에서 원격 저장소를 찾지 못합니다. HOST 앱 저장소의 원격 저장소 목록을 확인합니다. fetch는 샌드박스가 실행 중일 때 동작합니다.

  ```bash
  git -C workspace-docker remote -v
  ```

## 리허설 사이 초기화

example.com 규칙을 지웁니다.

```bash
sbx policy rm network --sandbox ws-clone --resource example.com --force
```

다음 리허설에서 fetch가 브랜치를 다시 받아 오도록, HOST에 받아 둔 원격 브랜치 참조를 지웁니다. VM 안의 커밋은 그대로 남습니다.

```bash
git -C workspace-docker update-ref -d refs/remotes/sandbox-ws-clone/workshop/task05
```

## 발표 뒤 정리

1. 샌드박스를 지웁니다. 회수할 결과가 남아 있지 않은지 먼저 확인합니다.

   ```bash
   sbx rm --force ws-clone
   ```

2. 샌드박스와 교육용 규칙이 남지 않았는지 확인합니다. `SOURCE`가 `local`이고 `APPLIES TO`가 `sandbox:ws-clone`인 줄이 없어야 합니다. 워크숍 리허설에서는 샌드박스를 지우자 그 샌드박스의 규칙도 함께 지워졌습니다.

   ```bash
   sbx ls
   ```

   ```bash
   sbx policy ls
   ```

3. 데모용으로 저장한 비밀 값을 지웁니다. 확인을 물으면 `y`를 입력합니다. 데모 전부터 다른 용도로 쓰던 값이면 지우지 않습니다.

   ```bash
   sbx secret rm copilot
   ```

   ```bash
   sbx secret rm github
   ```
