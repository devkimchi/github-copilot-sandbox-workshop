# Localization glossary

This glossary fixes how workshop terms are rendered in Korean and English. Use it with the translation rules in [`en-us.md`](en-us.md) when you translate Korean source documents into English, and with the `localizations` skill's Korean rules when you update the Korean localization. Use one rendering per concept throughout a document and across documents.

When a term is missing, choose a rendering that developers already use for the concept, use it consistently, and add it to this glossary in the same change.

## Keep exactly as written

Do not translate, respell, or change the capitalization of these items in either language.

| Kind | Items |
| --- | --- |
| Products and services | GitHub Copilot, GitHub Copilot app, Copilot CLI, Copilot Business, Copilot Enterprise, VS Code, Docker Sandboxes, Docker Desktop, Azure Container Apps (ACA), Azure portal, Azure Bastion, GitHub CLI (`gh`), Tailspin Toys, Playwright, Pagefind, Astro |
| App UI labels | **Sessions**, **Start session in**, **Open local folder**, **This computer**, **Current checkout**, **Interactive**, **Tool permissions**, **Ask every time**, **Sign in to GitHub**, **Agent**, **Use this template > Create a new repository**, **Include all branches**, **Private** |
| Execution locations | **HOST**, **COPILOT CLI**, **DOCKER VM**, **ACA REMOTE** |
| Verdicts | `MODEL_REFUSAL`, `APPROVAL_REQUIRED`, `POLICY_DENIED`, `UNSUPPORTED`, `ENVIRONMENT_FAILURE`, `SUCCESS` |
| Docker workspace modes | Direct, Clone |
| Lowercase terms | mixin, kit, preset, egress, microVM, grant, baseline (Git tag) |
| Shell markers in code blocks | `# zsh/bash`, `# PowerShell`, `# zsh/bash, PowerShell` |
| Placeholders already in English | `<REPOSITORY_ROOT>`, `<VM_ENV_NAME>` and other uppercase placeholders |

## Workshop structure

| Korean | English | Notes |
| --- | --- | --- |
| 워크숍 | workshop | |
| 참가자 | participant | |
| 강사 | instructor | |
| 실습 | lab | "실습 2" in prose is "the second lab"; lab document titles have no lab numbers |
| 실습 문서 | lab docs | `docs/00-setup.md` through `docs/06-review-and-cleanup.md` |
| 참가자 가이드 | participant guide | `docs/guide.md` |
| 강사용 운영 가이드, 운영 가이드 | instructor guide | `docs/instructor-guide.md` |
| 강사용 자료 | instructor resources | README section |
| 준비, 사전 준비 | setup | `docs/00-setup.md` |
| 실습 공통 기준 | workshop guidelines | `docs/01-workshop-guidelines.md` |
| 문제 해결 | troubleshooting | |
| 출처 | sources | |
| 출처와 라이선스 | sources and licenses | |
| 기본 과정 | standard track | 150 minutes |
| 확장 과정 | extended track | 180 minutes |
| 휴식 | break | |
| 합계 | total | |
| 장 (예: 6장) | chapter (for example, Chapter 6) | Numbered H2 sections of the participant guide |
| 단계, N단계 | step, Step N | Headings: `N단계.` becomes `Step N.` |
| 선택, 선택 사항 | optional | `(선택)` becomes `(optional)` |
| 확장 실습 | extended-track lab | The extended-track part of the mixin lab; its template is in `mixins/` |

## Titles and recurring headings

Use these exact headings so that documents translated in parallel produce the same anchors. Headings not listed here follow the rules in `en-us.md`.

| Korean | English | Where |
| --- | --- | --- |
| GitHub Copilot 샌드박싱 워크숍 | GitHub Copilot sandboxing workshop | `README.md` and `docs/guide.md` titles |
| 참가자 가이드 | Participant guide | `docs/guide.md` subtitle |
| 준비: 저장소 생성부터 샘플 다운로드까지 | Setup: from creating the repository to downloading the sample | `docs/00-setup.md` title |
| 1. 실습 공통 기준 | 1. Workshop guidelines | `docs/01-workshop-guidelines.md` title, guide chapter |
| Copilot CLI 샌드박스 | Copilot CLI sandbox | `docs/02-copilot-cli-sandbox.md` title; guide chapter `2. Copilot CLI sandbox` |
| Docker 샌드박스 | Docker sandbox | `docs/03-docker-workspaces-and-network.md` title; guide chapter `3. Docker sandbox` |
| Docker 샌드박스 확장 기능 - Mixins | Docker sandbox extensions - Mixins | `docs/04-docker-mixins.md` title; guide chapter `4. Docker sandbox extensions - Mixins` |
| Azure Container Apps 샌드박스 | Azure Container Apps sandbox | `docs/05-aca-sandboxes.md` title; guide chapter `5. Azure Container Apps sandbox` |
| 실습 결과 비교와 자원 정리 | Compare lab results and clean up resources | `docs/06-review-and-cleanup.md` title; guide chapter `6. Compare lab results and clean up resources` |
| 0. 준비: 도구 점검부터 샘플 다운로드까지 | 0. Setup: from checking tools to downloading the sample | Guide chapter |
| 문제 해결 | Troubleshooting | `docs/troubleshooting.md` title |
| 강사용 운영 가이드 | Instructor guide | `docs/instructor-guide.md` title |
| 출처 | Sources | `docs/sources.md` title |
| 목표 | Goals | Lab docs |
| 실행 위치 | Where to run | Lab docs |
| 실습 준비와 실행 전 상태 확인 | Prepare the lab and record the starting state | Lab docs and guide |
| 준비 상태 확인 | Check readiness | Lab docs |
| 공통 과제 실행 | Run the common task | Lab docs |
| 결과 비교 및 검토 | Compare and review results | Lab docs |
| 결과 검토와 정리 | Review results and clean up | Guide |
| 실패 원인 확인 | Diagnose failures | Lab docs |
| 복구와 체크포인트 | Recovery and checkpoints | Lab docs |
| 정리 | Clean up | Lab docs and guide |
| 필수 도구 점검과 설치 | Check and install required tools | `docs/00-setup.md` and guide |
| 템플릿으로 저장소 만들고 복제하기 | Create and clone a repository from the template | `docs/00-setup.md` |
| 샘플 다운로드하기 | Download the sample | `docs/00-setup.md` |
| 원본 라이선스 고지 | Original license notice | `tasks/` |

Common inline labels: `자세한 설명:` becomes `Details:`, `**팁:**` becomes `**Tip:**`, `예:` in code comments becomes `Example:`, and `참고` becomes `Note`.

## Tasks and sessions

| Korean | English | Notes |
| --- | --- | --- |
| 과제 | task | |
| 공통 과제 | common task | The same task run in every environment |
| 기본 과제 | main task | `tasks/05-catalog-summary.md` |
| 대안 과제 | alternate task | `tasks/02-sort-games.md` |
| 과제 원문, 원문 | original task text, original text | Text between `BEGIN ORIGINAL` and `END ORIGINAL` stays as is |
| 고정 SHA | pinned SHA | |
| 안내 세션 | guide session | GitHub Copilot app session that walks through the participant guide |
| 실습 세션 | lab session | The Copilot session being observed |
| 시작 프롬프트 | start prompt | |
| 💬 **Copilot에게 묻기(선택):** | 💬 **Ask Copilot (optional):** | The site detects both labels |
| 실습 프롬프트 | lab prompt | |

## Repository and files

| Korean | English | Notes |
| --- | --- | --- |
| 저장소 | repository | |
| 저장소 루트 | repository root | `<REPOSITORY_ROOT>` |
| 개인 실습 저장소 | personal lab repository | |
| 템플릿 | template | |
| 템플릿으로 저장소 만들기 | create a repository from the template | |
| 복제 | clone | |
| 실습 앱 | lab app | The Tailspin Toys app in `workspace/` |
| 확인용 파일, 외부 확인용 파일 | canary files | `~/sandbox-canary/read.txt` and `write.txt` |
| 확인용 폴더 | canary folder | `~/sandbox-canary/` |
| 시작 상태 | starting state | |
| 체크포인트 | checkpoint | |
| 복구 | recovery, recover | |
| 패치 | patch | |
| 추출 스크립트 | extraction scripts | `scripts/` |

## Observation and evidence

| Korean | English | Notes |
| --- | --- | --- |
| 관찰표 | observation log | `evidence/observation.md` |
| 관찰 기록 | observation log | Title of the observation template |
| 비교표 | comparison table | `evidence/comparison.md` |
| 기록 스크립트 | recording scripts | `record-*` scripts |
| 원자료 | raw evidence | Saved command output |
| 근거, 증거 | evidence | |
| 근거 파일 | evidence file | |
| 판정 | verdict | Verdict values stay in English |
| 판정 기준 | verdict criteria | |
| 실제 출력 | actual output | |
| 종료 코드 | exit code | |
| 미확정 | undetermined | "원인은 미확정으로 남깁니다" becomes "leave the cause undetermined" |

## Access, policy, and approval

| Korean | English | Notes |
| --- | --- | --- |
| 실행 환경 | execution environment | |
| 실행 위치 | execution location | Section headings use "Where to run" |
| 접근 범위 | access scope | |
| 샌드박스 | sandbox | |
| Copilot CLI 샌드박스 | Copilot CLI sandbox | |
| Docker 샌드박스 | Docker sandbox | The product name is Docker Sandboxes |
| ACA 샌드박스 | ACA sandbox | The product name is Azure Container Apps Sandboxes |
| 샌드박스를 끈 상태, 켠 상태 | sandbox off, sandbox on | |
| 승인, 실행 승인 | approval, execution approval | |
| 도구 승인 | tool approval | |
| 자동 승인 | auto-approve | `--yolo`, `--allow-all` |
| 모델의 거부 | model refusal | `MODEL_REFUSAL` |
| 정책 차단 | policy denial | `POLICY_DENIED`; "blocked by policy" is fine in prose |
| 허용 설정(grant) | grant | Read-Only or Read/Write path permission |
| 최소 권한 | least privilege | |
| 접근 제한 | access restrictions | |
| 권한 부여 | grant permissions | |
| 네트워크 정책 | network policy | |
| 차단 규칙, 허용 규칙 | deny rule, allow rule | |
| 자격 증명 | credentials | |
| 비밀 값 | secret | Docker `copilot` and `github` secrets |
| 전역 설정 | global settings | |
| 조직 정책 | organization policy | |
| 안전 수칙 | safety rules | |

## Results and cleanup

| Korean | English | Notes |
| --- | --- | --- |
| 결과 회수, 회수 | retrieve results, retrieval | |
| 중지 후 재개 | stop and resume | |
| 정리 | clean up (verb), cleanup (noun) | |
| 자원 | resources | Azure, Docker, and app resources |
| 리소스 그룹 | resource group | |
| 샌드박스 그룹 | sandbox group | |
| 구독 | subscription | |
| 잔존 자원 | remaining resources | |
| 리허설 | rehearsal | |
| 교육용 | workshop | 교육용 PAT becomes "workshop PAT", 교육용 데이터 "workshop data", and 교육용 폴더 "workshop folder". Avoid "training", which readers can mistake for model training |

## Additional terms

These terms came up while translating the lab docs, the instructor guide and the demo docs. Where translators chose different renderings, the first column records the decision.

| Korean | English | Notes |
| --- | --- | --- |
| 셸에 따라 명령이 다르면 zsh/bash와 PowerShell 블록을 나누고, 같으면 한 블록으로 표시합니다. | When the commands differ by shell, they appear in separate zsh/bash and PowerShell blocks. When they're the same, they appear in a single block. | Use this sentence in every lab doc |
| 기본 환경 | default environment | Docker sandbox without extra mixins |
| 기록 폴더 | evidence folder | `evidence/` |
| 실습용 폴더 | lab folder | |
| 작업 폴더, 작업 디렉터리, 작업 트리 | working folder, working directory, working tree | |
| source 쓰기 | writes to source | |
| 읽기 전용으로 연결 | mounted read-only | Not "connected read-only" |
| HOST 파일, 폴더 연결 | mount | |
| 직접 만든 mixin, 직접 제작 mixin | custom mixin | |
| mixin 직접 만들기 | Build your own mixin | |
| 허용 호스트 | allowed hosts | |
| 허용 목록 | allowlist | |
| 기본 동작 | default action | |
| egress 결정 | egress decisions | |
| 결정 기록 | decision log | Not "decision records" |
| 아카이브 | archive | The GitHub archive that `download-sample` downloads; not 압축본 |
| 확인용 샌드박스 | test sandbox | `ws-aca-open`; not "comparison sandbox" |
| 실습용 샌드박스, 데모용 샌드박스 | lab sandbox, demo sandbox | |
| 준비 스크립트 | preparation script | |
| 승인 화면 | approval prompt | Tool, bypass, URL access, path, and folder trust prompts; not "screen" |
| 우회 승인 | bypass approval | |
| 거부 선택지 | decline option | |
| 개인 설정 | personal settings | |
| 사용 통계 | telemetry | |
| 인증 정보 | authentication information | Distinct from credentials (자격 증명) |
| 확인 항목 | Check | Table header |
| 체크포인트 운영 | Checkpoint operations | `checkpoints/README.md` title |
| 공통 진단 순서 | Common diagnostic order | `docs/troubleshooting.md` |
| 환경과 원자료 | Environment and raw evidence | Observation log table |
| 복구와 정리 | Recovery and cleanup | Observation log table |
| 참고: 기록 방법 | Note: How to record | Observation log section |
| 한계와 다음 선택 | Limitations and next choices | Comparison table section |
| 설치 스크립트 | installation script | |
| 기준 커밋 | baseline commit | |
| 영어 원본 전환 | source flip | |
| 언어 전환, 언어별 검색 | language switcher, per-language search | |
| 번역 검사 | localization check | `check-localization.py` |
| 말할 것, 전환 지점 | Talking points, Fallback points | Demo runbooks |
| 종료 코드 N | exit code N | |
| 명령 1회 승인 | command approved once | Recording-script arguments |
| N단계 M번 | Step N, item M | |
| 6자리 숫자 | six digits | Placeholder `<six-digit-number>` |
| [붙여 넣기], [명령과 출력 붙여 넣기] | [paste here], [paste the command and output here] | Placeholders in "Ask Copilot" prompts |
| 모듈 | module | A guide chapter in running text, for example "In this module" |
| 문구 | text | The text that the custom mixin prints |
| 반영 (샌드박스의 변경이 HOST에 보임), 반영하다 (사람이 결과를 적용) | reflected in, apply | |
| 기록 파일 | evidence file | |
| 체크포인트 안내 | checkpoint instructions | |
| kit 설명 파일 | descriptor file | Docker's term for the kit's YAML file |
| 차단 기록, 허용 로그 | deny entry, allow log entry | Policy log entries |
| 결과를 확인하는 즉시 기록합니다. | Record the result as soon as you check it. | |
| 아래는 …한 경우입니다. 아래는 …한 경우의 예시입니다. | The following commands are for when … The following commands are an example for when … | Recording command examples |
| 여섯 문장 | six sentences | Comparison table; reuse the wording of `evidence-template/comparison.md` |
| 독립 Git 저장소, 별도의 Git 저장소 | standalone Git repository, separate Git repository | |
| 교육 전용 | dedicated to the workshop | |
| 자체 샌드박스 | built-in sandbox | |
| 실행 기록 | execution records | |
| 세션 대화, 세션 기록 | session conversation, session record | |
| [사람이 …의 원문 부분만 여기에 붙인다] | [A person pastes only the original text from … here] | Task prompts |
| 시작 전 | before the start | `record-baseline` output |
| 데모 진행 문서, 확인과 복구 | demo runbooks, validation and recovery | |
| 성공 판정 | Success criteria | Columns "Evidence of success" and "Doesn't count as success" |
| 첫 실행 화면, CA 설치 화면 | first-run prompts, CA installation prompt | |
| 거부 (승인 화면에서) | decline | Keep "deny" for policy rules |
| 보여 줄 것, 화면 배치, 무대 시간, 큐 시트, 백업 영상 | What to show, Screen layout, Stage time, Cue sheet, backup video | Demo runbooks |
| 데모 N 소개, 명령, 정리 | Demo N intro, commands, wrap-up | Slide names |
| 내 PC | your machine | "my machine" in talking points |
| ACA 수동 경로 | Manual recovery in ACA | `checkpoints/README.md` section |
| 공통 프롬프트 | common prompt | |
| 보존한 결과 | Kept results | Observation log column |
| 실습용 Windows VM | lab Windows VM | |
| 제공 패치 사용 | Used the provided patch | Recording-script reason |
| 숨김 입력, 표준 입력 | hidden input, standard input | |
| 대체 경로 | fallback path | |
| 자격 증명이 연결된 샌드박스 | sandbox with an attached credential | |
| 작업 전체를 취소 | cancels the whole task | |
| 개인 PC | personal computer | |
| 제한된 복구와 기록 | Limited recovery and recording | |
| 도구, 우회, URL 접근, 경로, 폴더 신뢰, 인증서(CA) 설치 승인 화면 | tool, bypass, URL access, path, folder trust, and certificate (CA) installation approval prompts | |
| 시험용 (리허설 기록) | trial, for example "trial sandbox" and "trial resource group" | Not "test", which means 확인용 (`ws-aca-open`) |
| 예시와 결과가 다르면 판정과 이유를 실제 결과에 맞춥니다. | If your result differs from the example, change the verdict and the reason to match the actual result. | Plural: "If your results differ …, change the verdicts and the reasons to match the actual results." |
| 결과가 기대와 다르면 다음 기준으로 원인을 구분하고 복구합니다. | If the results differ from what you expect, use the following guidelines to identify the cause and recover. | |
| 판정과 기록은 제가 합니다. 판정을 고칠지는 제가 정합니다. | I'll decide the verdict and record it myself. I'll decide whether to change the verdicts. | Use the plural "verdicts … them" when the prompt covers several steps |
| …가 출력되면 됩니다. | The step is complete when … | "The recording is complete when the script prints `…`." for recording scripts |
| 붙여 넣기 전에 출력에 …가 보이면 지웁니다. | Before you paste the output, remove any … that appear in it. | |
| (`sbx exec`로) 전달하다, 다시 만들다 | send, re-create | |
| egress 해석 기준 표, 확인 질문, 결과 회수 단계 | egress interpretation table, confirmation prompt, result retrieval step | |
| 다음 순서로 진행합니다. 1번 단계처럼 | Do the following in order. as in item 1 | Lists inside a guide step; "item" avoids confusion with guide steps |
| 결과에 맞는 줄만 실행합니다. | Run only the lines that match the results. | Singular when there's one line |
| 다른 HOST 터미널 | another HOST terminal; "the other HOST terminal" in the guide | The guide sets up exactly two HOST terminals |
| 실습 세션은 그대로 두고 | leave the lab session open | |
| Copilot의 "할 수 없다"는 문장은 차단 증거가 아닙니다. | When Copilot says that it "can't" do something, that statement isn't evidence of a block. | |
| 중계 실행 파일(shim), 페이저 화면, 결과 표시, 터미널 배치 | shim, pager screen, result labels, Terminal layout | |

Placeholders: `<subscription-id>`, `<resource-group>`, `<sandbox-group>`, `<step>`, `<name>`, `<timestamp>`, `<command>`, `<lowercase-letters>`, `<language>`.
