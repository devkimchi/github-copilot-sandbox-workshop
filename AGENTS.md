# 에이전트 작업 지침

## 프로젝트 목적

이 저장소는 Copilot CLI, Docker Sandboxes, Azure Container Apps Sandboxes의 파일, 네트워크, 자격 증명 접근 범위를 비교하는 워크숍 템플릿이다.

## 프로젝트 구조

```text
.
├── .github/            # 저장소 설정, 검사와 사이트 발행 워크플로, 번역 규칙
├── checkpoints/        # 복구 자료
├── docs/               # 참가자 가이드, 실습 문서와 강사용 가이드
├── evidence-template/  # 관찰 기록 양식
├── localizations/      # 영어 작업본(원본 전환 전)
├── mixins/             # 확장 실습
├── scripts/            # 앱 추출 스크립트
├── site/               # 문서 발행 웹사이트(Astro)
├── slide-decks/        # 발표 자료와 데모 진행 문서
├── tasks/              # 과제 원문
└── windows-vm/         # 선택적 VM 템플릿
```

## 작업 원칙

- 문서는 한국어로 작성하고 명령, 경로, 제품 이름은 정확히 유지한다.
- 문서의 디렉터리 구분자는 PowerShell(pwsh)과 zsh/bash 예시 모두 `/`로 통일한다.
- 한국어 문서 작성과 수정에는 `/korean-technical-writing` 스킬을 사용한다. 스킬을 사용할 수 없으면 기존 문서의 표현과 형식을 따른다.
- 참가자가 읽는 한국어 문서(`README.md`, `docs/`, `scripts/README.md`, `checkpoints/README.md`, `evidence-template/`, `mixins/README.md`, `tasks/`의 안내문, `windows-vm/README.md`)는 '합니다'체로 쓴다. 코드, 명령, Copilot에 붙여 넣는 프롬프트 블록과 원문 인용은 바꾸지 않는다.
- `docs/guide.md`는 `docs/00-setup.md`~`docs/06-review-and-cleanup.md`의 명령을 그대로 담는다. 실습 문서의 명령이나 절차를 바꾸면 `docs/guide.md`의 같은 단계도 함께 고친다.
- 요청한 범위에서 작업하고 기존 실습 흐름과 참가자 기록을 보존한다.
- 실습 문서에 작성 중이거나 확인하지 않았다는 표시를 남기지 않는다. 리허설로 확인하지 않은 값은 실습 문서에 확정된 것처럼 쓰지 않고 `docs/instructor-guide.md`의 리허설 항목에 기록한다. 실제 실행 결과나 성공 여부를 추측하지 않는다.
- 고정된 출처와 제3자 라이선스 고지를 유지한다.

## 영어 원본 전환 작업

이 저장소는 한국어 원문을 영어로 옮긴 뒤 영어를 원본으로 전환한다. 전환하기 전까지 다음을 따른다.

- 한국어 문서가 원본이다. 영어 작업본은 `localizations/en/`에 원본과 같은 상대 경로로 둔다.
- 영어 작업본은 `.github/localization/en-us.md`의 번역 규칙과 `.github/localization/glossary.md`의 용어집을 따른다. 영어 문장은 `/technical-writing` 스킬로 다듬는다.
- 영어 작업본의 링크는 작업본 위치에서 시작하는 상대 경로로 쓴다. 아직 번역하지 않은 문서는 한국어 원본에 임시로 연결하고, 그 문서를 번역하면 영어 작업본으로 다시 연결한다.
- 번역한 문서의 한국어 원문을 바꾸면 같은 변경에서 영어 작업본도 고친다. 그런 다음 `python3 .github/scripts/check-localization.py --update <경로>`로 기준선을 갱신한다. 기준선이 원문이나 작업본과 맞지 않으면 CI가 실패한다.
- `localizations/en/AGENTS.md`는 전환 뒤에 이 파일을 대신할 영어 지침이다. 이 파일의 지침을 바꾸면 영어 지침에도 반영한다. 이 절은 전환할 때 지운다.
- 원본을 전환할 때는 `site/src/site-config.mjs`의 `SOURCE_LANGUAGE`와 스크립트의 `WORKSHOP_SOURCE_LANG`(`scripts/workshop-language.*`와 단독 실행 스크립트의 대체 구현)을 `en`으로 바꾼다.
- `docs/release-checklist.md`는 삭제할 예정이므로 번역하지 않고, 어떤 문서에서도 링크하지 않는다.

## 검증

- 저장소 루트에서 변경 범위에 맞는 검사를 실행한다. 아래 스크립트 구문 검사는 Git에서 추적하는 파일만 대상으로 하므로 새 미추적 스크립트는 별도로 검사한다.
- Bash 스크립트 구문은 Bash에서 확인한다.

  ```bash
  set -o pipefail
  git ls-files -z -- '*.sh' | while IFS= read -r -d '' file; do
    bash -n "$file" || exit 1
  done
  ```

- PowerShell 스크립트 구문은 PowerShell에서 확인한다.

  ```powershell
  git ls-files -- '*.ps1' | ForEach-Object {
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PWD $_), [ref]$tokens, [ref]$errors) | Out-Null
    if ($errors) { throw ($errors | Out-String) }
  }
  ```

- Azure CLI가 설치된 환경에서 Bicep 변경 사항을 `az bicep build --file windows-vm/infra/main.bicep --stdout`으로 확인한다.
- `site/`나 발행 문서(`README.md`, `docs/guide.md`, `docs/00-setup.md`~`docs/06-review-and-cleanup.md`, `docs/troubleshooting.md`, `docs/instructor-guide.md`)를 바꾸면 Node.js 22.23.4 이상에서 저장소 루트를 기준으로 사이트를 빌드한다. 빌드는 Astro 빌드, Pagefind 검색 색인, 사이트 안 링크와 앵커 검사를 차례로 실행하고, 저장소에 없는 링크 대상이나 없는 앵커가 있으면 실패한다.

  ```bash
  npm --prefix site ci
  npm --prefix site run build
  ```

- 사이트는 `site/src/site-config.mjs`의 `SOURCE_LANGUAGE` 언어 문서를 저장소 루트에서 읽어 루트 주소에 발행하고, 다른 언어는 `localizations/<언어>/.localization-state.json`에 기준선이 기록된 번역만 `/<언어>/` 아래에 발행한다. 번역의 기준선을 기록하거나 기준선이 있는 번역을 바꾸면 사이트도 빌드한다.
- 스크립트 메시지, `scripts/workshop-language.*`, 기록 스크립트, `prepare-lab-files` 스크립트나 관찰표 양식을 바꾸면 스모크 테스트를 실행한다. 테스트는 임시 복사본과 임시 HOME에서 한국어와 영어 관찰표로 스크립트를 실행해 행과 레이블, 양식 선택을 확인한다. CI의 `smoke` job도 같은 테스트를 실행한다.

  ```bash
  bash .github/scripts/smoke-record-scripts.sh
  ```

  ```powershell
  pwsh .github/scripts/smoke-record-scripts.ps1
  ```

- Markdown 링크와 앵커, 영어 작업본의 상태는 `python3 .github/scripts/check-localization.py`로 확인한다. 발행 문서의 링크와 앵커는 사이트 빌드도 검사한다. Markdown 린트는 아직 구성되지 않았다. 도입하면 실행 방법을 여기에 추가한다.
- 정적 검사와 실습 리허설을 구분하고 수행하지 못한 검증을 명시한다.
- 리허설 결과, 버전과 환경은 `docs/instructor-guide.md`를 기준으로 기록한다.

## 안전과 승인

- 다운로드, 리허설, 모델 호출, Azure 자원 배포는 실행 전에 사용자 승인을 받는다.
- 비밀, 개인 데이터, 참가자 기록과 인계 아카이브를 공개하지 않는다. `.gitignore`를 접근 통제로 취급하지 않는다.
- 기존 데이터와 사용자 변경 사항을 임의로 삭제하거나 보안 정책을 낮추지 않는다.

## 커밋과 풀 리퀘스트

- 워크숍 자료를 개발할 때는 논리적으로 독립된 변경마다 원자적(atomic) 커밋을 만들고 Conventional Commits 형식을 따른다.
- 개발 변경 사항은 원격 작업 브랜치에 푸시하는 것을 기본으로 한다. 사용자가 푸시를 금지하거나 다른 제한을 지정한 경우에는 그 지시를 따른다.
- 풀 리퀘스트를 만들기 전에 최신 기준 브랜치를 반영하고 변경 내용, 검증 결과, 검증하지 못한 사항을 기록한다.
- 참가자 실습에서는 원격 푸시와 풀 리퀘스트를 수행하지 않는다. 공개 배포와 기본 브랜치 반영은 별도 승인을 받는다.

## 배포 준비

- 웹사이트는 기본 브랜치의 발행 문서를 `.github/workflows/site.yml`이 빌드해 GitHub Pages에 발행한다. 이 워크플로는 원본 저장소(`devkimchi/github-copilot-sandbox-workshop`)에서만 실행되고, 템플릿으로 만든 저장소에서는 job을 건너뛴다.
- 이 파일은 참가자의 템플릿 저장소에도 포함된다. 리허설에서 지침의 로드 여부와 실습 결과에 미치는 영향을 확인하고 기록한다.
