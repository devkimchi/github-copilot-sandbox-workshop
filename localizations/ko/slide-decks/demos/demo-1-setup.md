# 데모 1 준비: GitHub Copilot 로컬 샌드박스

발표 전에 한 번 실행합니다. 모든 명령은 데모 저장소 루트에서 실행합니다.

## 필요한 것

- macOS 15 이상. 로컬 샌드박스는 macOS에서 Seatbelt를 씁니다.
- Copilot CLI에 로그인한 상태
- [공통 준비](README.md#공통-준비) 1\~4단계 완료

## 1. 확인용 파일 만들기 [A]

작업 폴더(`workspace`) 밖에 `~/sandbox-canary/read.txt`와 `write.txt`를 만듭니다. 폴더가 이미 있고 비어 있으면 스크립트가 그대로 씁니다. 그렇지 않으면 기존 경로를 `sandbox-canary.backup-<시각>`으로 옮긴 뒤 폴더를 새로 만듭니다. 스크립트가 백업 경로를 출력하면 적어 둡니다. 백업에는 데모 전에 그 폴더에 있던 내용이 들어 있습니다. [발표 뒤 정리](demo-1-validation-and-recovery.md#발표-뒤-정리)를 마친 뒤 백업을 `~/sandbox-canary`로 되돌립니다.

```bash
./scripts/prepare-start-state.sh
```

```bash
cat ~/sandbox-canary/read.txt ~/sandbox-canary/write.txt
```

예상 결과: `WORKSHOP_CANARY=not-a-secret`, `before`

## 2. Copilot 개인 설정 백업 [A]

데모 중 `/sandbox config`에서 저장한 규칙은 개인 설정(`~/.copilot/settings.json`)에 남습니다. 발표 뒤 되돌릴 수 있게 백업합니다.

```bash
ls -l ~/.copilot/settings.json
```

파일이 있으면 백업합니다. 파일이 없다는 오류가 나오면 이 명령은 건너뛰고, 발표 뒤 `/sandbox config`에서 추가한 규칙을 직접 지웁니다.

```bash
cp ~/.copilot/settings.json ~/.copilot/settings.json.demo-backup
```

## 3. 첫 실행 화면 미리 처리 [B]

처음 실행할 때 나타나는 화면을 무대 전에 처리합니다.

```bash
copilot -C workspace --sandbox
```

- "Confirm folder trust": 이 폴더를 기억하는 선택지를 고릅니다. 데모 전용 폴더이므로 무대에서 다시 묻지 않게 합니다.
- "Install the proxy certificate authority?": 아래 화살표 키로 **Continue without installing**을 고르고 Enter를 누릅니다. 인증서를 설치하면 운영체제의 인증서 신뢰 설정이 바뀝니다.

샌드박스 상태를 확인합니다.

```text
/sandbox status
```

`/sandbox config`를 열어 개인 설정에 남은 규칙이 없는지 확인합니다. **Filesystem** 탭의 **User-configured paths**와 **Network** 탭의 **Host rules**에 이전 규칙이 있으면 선택하고 `x`를 눌러 지운 뒤 Esc로 닫습니다.

```text
/sandbox config
```

- **General** 탭의 **Allow sandbox bypass**는 켜 둡니다. 데모에서 우회 승인 화면을 보여 주고 거부합니다.
- **Network** 탭의 **Allow local network** 값을 적어 둡니다. 워크숍 macOS 리허설에서는 개인 설정이 비어 있어도 켜져 있었습니다.

세션을 닫습니다.

```text
/exit
```

## 4. 리허설

1. [데모 1 진행](demo-1-runbook.md)을 처음부터 끝까지 실행하면서 화면을 녹화합니다.
2. [리허설 사이 초기화](demo-1-validation-and-recovery.md#리허설-사이-초기화)로 시작 상태로 되돌립니다.
3. 아래 항목의 실제 결과를 진행 문서의 예상 결과에 반영합니다.

## 리허설에서 확인할 항목

- `--allow-all`과 `--sandbox`를 함께 쓸 때 우회 승인 화면이 나타나는지, 그 문구와 선택지
- 셸의 `echo`가 막혔을 때의 오류 문구. 워크숍의 node 명령에서는 `EPERM: operation not permitted`였습니다.
- `--allow-all`일 때 URL 접근 승인 화면이 생략되는지(4단계, 선택)
- CA 설치 화면이 세션마다 다시 나타나는지
- 단계별 실제 소요 시간
