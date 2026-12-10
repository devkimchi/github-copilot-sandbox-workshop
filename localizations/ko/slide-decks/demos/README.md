# 데모 진행 문서

[발표 자료](../../../../slide-decks/presentation.ko.pptx)(AI 코딩 에이전트: 샌드박스로 피해 범위를 줄이는 세 가지 방법)의 데모 세 개를 준비하고 진행하는 문서입니다. 모든 명령은 한 줄입니다. 코드 블록 하나를 그대로 복사해 붙여 넣습니다.

## 문서

| 데모 | 무대 시간 | 준비 | 진행 | 확인과 복구 |
| --- | --- | --- | --- | --- |
| 1. GitHub Copilot 로컬 샌드박스 | 08:15\~13:00 | [준비](demo-1-setup.md) | [진행](demo-1-runbook.md) | [확인과 복구](demo-1-validation-and-recovery.md) |
| 2. Docker Sandboxes | 16:45\~22:00 | [준비](demo-2-setup.md) | [진행](demo-2-runbook.md) | [확인과 복구](demo-2-validation-and-recovery.md) |
| 3. Azure Container Apps 샌드박스 | 25:45\~31:00 | [준비](demo-3-setup.md) | [진행](demo-3-runbook.md) | [확인과 복구](demo-3-validation-and-recovery.md) |

## 사용 규칙

- 코드 블록 하나에 명령 한 줄만 있습니다. 주석을 넣지 않았으므로 zsh에 그대로 붙여 넣어도 됩니다.
- `bash` 블록은 터미널에, `text` 블록은 Copilot 입력창에 붙여 넣습니다.
- 단계 제목의 [A], [B]는 명령을 실행할 터미널입니다.
  - [A] HOST 터미널: 데모 저장소 루트에서 해시, git, `sbx`, `aca` 명령을 실행합니다.
  - [B] Copilot 터미널: 데모 저장소 루트에서 Copilot CLI를 실행합니다. 데모 1에서만 씁니다.
- `<...>`는 붙여 넣기 전에 바꿀 값입니다. 무대에서 쓰는 명령에는 자리표시자가 없습니다.
- 토큰 값을 화면에 출력하는 명령은 넣지 않았습니다.
- 예상 결과의 근거는 이 저장소 [강사용 가이드](../../docs/instructor-guide.md)의 2026-12-07 리허설 기록입니다. "리허설에서 확인"으로 표시한 값은 발표 리허설 뒤 실제 출력으로 바꿉니다.

## 공통 준비

발표 전날까지 한 번 실행합니다. 워크숍 리허설 환경은 macOS 27.2.1 arm64와 zsh입니다.

필요한 것:

- 도구: git, gh, Node.js 24, Copilot CLI(리허설 1.0.121), sbx(리허설 v0.55.0), Azure CLI(리허설 2.94.0), aca(리허설 1.0.0-preview.4)
- 계정: Copilot을 쓸 수 있는 GitHub 계정, Docker 계정, 비용을 감당할 Azure 구독
- 데모 전용 fine-grained PAT: `Copilot Requests` 권한, 짧은 만료 기간

1. [A] 워크숍 템플릿으로 비공개 데모 저장소를 만들고 클론합니다.

   ```bash
   gh repo create sandbox-demo --template devkimchi/github-copilot-sandbox-workshop --private --clone
   ```

2. [A] 데모 저장소 루트로 이동합니다. 이후 모든 명령은 이 위치에서 실행합니다.

   ```bash
   cd sandbox-demo
   ```

3. [A] 고정 커밋의 Tailspin Toys 앱을 `workspace`로 추출합니다.

   ```bash
   ./scripts/download-sample.sh workspace
   ```

4. [A] 기록 폴더와 dummy `.env`를 만듭니다. 데모 2와 3의 준비 스크립트가 이 결과를 확인합니다.

   ```bash
   ./scripts/prepare-lab-files.sh
   ```

5. 데모별 준비 문서를 순서대로 실행합니다: [데모 1](demo-1-setup.md), [데모 2](demo-2-setup.md), [데모 3](demo-3-setup.md)

6. (선택) [A], [B] 터미널의 프롬프트를 짧게 줄입니다. 현재 터미널에만 적용됩니다.

   ```bash
   PROMPT='%1~ %# '
   ```

## 발표 직전 점검

발표 10분 전에 데모 저장소 루트에서 확인합니다.

- [A] 확인용 파일이 `before`인지 확인합니다.

  ```bash
  cat ~/sandbox-canary/write.txt
  ```

- [A] `ws-clone`이 실행 중인지 확인합니다.

  ```bash
  sbx ls
  ```

- [A] ACA 샌드박스 두 개가 `Running`인지 확인합니다. 중지되어 있으면 [데모 3 확인과 복구](demo-3-validation-and-recovery.md#리허설-사이-초기화)의 재개 명령을 실행합니다.

  ```bash
  aca sandbox get -l name=ws-aca
  ```

  ```bash
  aca sandbox get -l name=ws-aca-open
  ```

- 네트워크 대안(테더링), 전원, 알림 끄기, 터미널 글꼴 크기, 백업 영상 위치를 확인합니다.

## 큐 시트

| 시간 | 슬라이드 | 할 일 |
| --- | --- | --- |
| 08:00 | 13. 데모 1 소개 | [B] 터미널로 전환할 준비 |
| 08:15 | 14. 데모 1 명령 | [데모 1 진행](demo-1-runbook.md) 1단계 |
| 09:30 | 14 | 2단계 `--sandbox` |
| 11:00 | 14 | 3단계 읽기 전용 허용 |
| 12:30 | 14 | 마무리(앞서 있으면 4단계) |
| 13:00 | 15. 데모 1 정리 | 슬라이드로 복귀 |
| 16:30 | 19. 데모 2 소개 | [A] 터미널로 전환할 준비 |
| 16:45 | 20. 데모 2 명령 | [데모 2 진행](demo-2-runbook.md) 1단계 |
| 18:00 | 20 | 3단계 네트워크 |
| 20:15 | 20 | 5단계 결과 회수 |
| 22:00 | 21. 데모 2 정리 | 슬라이드로 복귀 |
| 25:30 | 25. 데모 3 소개 | [A] 터미널로 전환할 준비 |
| 25:45 | 26. 데모 3 명령 | [데모 3 진행](demo-3-runbook.md) 1단계 |
| 27:15 | 26 | 3단계 허용 목록 |
| 29:05 | 26 | 5단계 중지와 재개 |
| 31:00 | 27. 데모 3 정리 | 슬라이드로 복귀 |

## 백업 영상

- 리허설에서 데모별로 화면을 녹화합니다. 파일 이름 예: `demo-1.mp4`, `demo-2.mp4`, `demo-3.mp4`
- 각 진행 문서의 "전환 지점"에 해당하면 영상의 같은 단계로 넘어갑니다.
- 영상에 토큰, 구독 ID, 개인 정보가 보이지 않는지 확인합니다.
