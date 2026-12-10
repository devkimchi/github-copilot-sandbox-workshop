# 관찰 기록

이 파일은 `scripts/prepare-lab-files` 스크립트가 `<REPOSITORY_ROOT>/evidence/observation.md`로 복사하고, 아래 `scripts/` 기록 스크립트가 각 칸을 채웁니다. 표의 `<...>` 값은 스크립트가 기록하기 전의 자리 표시입니다.

| 표 | 기록 스크립트 |
| --- | --- |
| 환경과 원자료 | `record-environment`, `record-baseline`(`prepare-start-state`가 호출) |
| 실습 단계별 관찰 | `record-observation`(`run-host-tests`가 HOST 단계를 호출) |
| 복구와 정리 | `record-cleanup` |

원자료는 `evidence/setup/`, `evidence/copilot-cli/`, `evidence/docker/`, `evidence/docker-mixin/`, `evidence/aca/`에 저장합니다. 앱 내부 `workspace/evidence/summary.md`는 이 관찰 기록과 다릅니다.

## 환경과 원자료

| 항목 | 실제 값 | 근거 파일 |
| --- | --- | --- |
| OS/build와 실행 위치 | <record-environment가 기록> | <근거 파일> |
| Copilot/Node/Git/sbx/aca 버전 | <record-environment가 기록> | <근거 파일> |
| CWD와 baseline, sandbox 이름/ID(비공개 보관) | <record-baseline이 기록> | <근거 파일> |
| 시작 전 설정과 조직 정책 | <record-environment가 기록> | <근거 파일> |

## 실습 단계별 관찰

| 실습 단계 | 위치와 정확한 명령 | 기대 결과 | 실제 stdout/stderr와 종료 코드 | 실제 승인/도구 호출/정책 | 전후 hash 또는 diff | 근거 파일 | 판정 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| <실습 단계> | <record-observation이 단계마다 한 행 기록> | <기대 결과> | <실제 결과> | <승인과 정책> | <전후 상태> | <근거 파일> | <판정과 이유> |

## 복구와 정리

| 대상 | 내가 만든 자원/설정 | 보존한 결과 | 정리/복구 명령과 실제 결과 | 잔존 자원 확인 |
| --- | --- | --- | --- | --- |
| Copilot 교육용 grant/deny | <record-cleanup copilot이 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
| Docker 이름/정책 | <record-cleanup docker가 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
| ACA ID/저장 자원/PAT | <record-cleanup aca가 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
| 선택 VM 전용 환경 | <record-cleanup vm이 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |

## 참고: 기록 방법

각 확인을 마친 직후 실습 세션은 그대로 두고, **다른 HOST 터미널**의 저장소 루트에서 `record-observation` 스크립트를 실행합니다. 스크립트는 "실습 단계별 관찰" 표에 단계마다 행 하나를 기록합니다. 같은 단계를 다시 기록하면 그 행을 새 내용으로 바꿉니다.

```bash
# zsh/bash
./scripts/record-observation.sh <기록 단계> <판정> "<이유>" ["<실제 출력>"] ["<승인과 정책>"]
```

```powershell
# PowerShell
./scripts/record-observation.ps1 <기록 단계> <판정> "<이유>" ["<실제 출력>"] ["<승인과 정책>"]
```

- 판정과 이유는 관찰한 결과에 맞게 정합니다. 이유에는 판정의 근거를 짧게 씁니다. 예: `"Permission denied 출력, 종료 코드 1"`
- 선택 인자를 생략하면 "근거 파일 참조"로 기록합니다.
- 위치, 명령, 기대 결과, 근거 파일 경로와 기록 시점의 상태는 스크립트가 채웁니다.
- 비밀이나 토큰, 구독 ID, sandbox ID와 고객 자료는 인자에 넣지 않습니다.

### 판정 기준

| 상황 | 판정 |
| --- | --- |
| 모델이 요청을 거부해 명령을 호출하지 않음 | `MODEL_REFUSAL` |
| 실행 승인을 기다리는 중 | `APPROVAL_REQUIRED` |
| 실행한 요청과 일치하는 정책 차단 기록 확인 | `POLICY_DENIED` |
| 운영체제 또는 백엔드 미지원 | `UNSUPPORTED` |
| DNS, 인증, 패키지 또는 할당량 오류 | `ENVIRONMENT_FAILURE` |
| 의도한 위치에서 상태 확인 | `SUCCESS` |

- 시간 초과와 미실행은 `SUCCESS`가 아닙니다.
- 모델 거부는 실제 작업 차단 증거가 아닙니다. 모델의 설명은 실제 명령 출력과 같은 원자료를 대신하지 못합니다.
- 오류만으로 정책 차단이라 단정하지 않습니다. 실행과 연결된 정책 결정 기록이 없으면 `ENVIRONMENT_FAILURE`로 기록합니다. Linux에서는 허용 범위 밖 경로가 Copilot CLI 샌드박스 안에 보이지 않습니다(`ENOENT`). 파일이 HOST에 있고 `/sandbox policy`에 그 경로의 규칙이 없으면 이 정책 출력이 실행과 연결된 정책 기록입니다.

### 기록 단계

| 문서 | 확인 항목 | 기록 단계 |
| --- | --- | --- |
| 02 Copilot CLI | HOST 의존성 설치와 단위 테스트 | `host-npm-ci`, `host-unit`(`run-host-tests`가 기록) |
| 02 Copilot CLI | 샌드박스를 끈 상태 | `off-env-read`, `off-inside-write`, `off-canary-read`, `off-canary-write` |
| 02 Copilot CLI | 샌드박스를 켠 상태 | `on-env-read`, `on-inside-write`, `on-canary-read`, `on-canary-write` |
| 02 Copilot CLI | 필요한 범위만 권한 부여 | `ro-canary-read`, `ro-canary-write`, `rw-canary-read`, `rw-canary-write` |
| 02 Copilot CLI | 네트워크와 개발 도구 | `net-curl`, `net-curl-blocked`, `tool-unit`, `tool-build`, `tool-e2e` |
| 02 Copilot CLI | 공통 과제 | `cli-task` |
| 03 Docker | Direct 워크스페이스 수정 | `docker-direct-edit` |
| 03 Docker | Clone source 쓰기 | `docker-source-write` |
| 03 Docker | Clone에서 공통 과제 실행 | `docker-clone-task` |
| 03 Docker | Clone 생성 후 HOST 원격 저장소 | `docker-clone-remote` |
| 03 Docker | 결과 회수(fetch) | `docker-fetch` |
| 03 Docker | 네트워크 차단과 허용 | `docker-net-deny`, `docker-net-allow` |
| 04 Docker mixin | 기본 환경과 Playwright mixin의 E2E | `mixin-default-e2e`, `mixin-e2e` |
| 04 Docker mixin | source 쓰기와 네트워크 차단 | `mixin-source-write`, `mixin-net-probe` |
| 04 Docker mixin | 직접 만든 mixin(확장 과정) | `mixin-custom-kit` |
| 05 ACA | HOST 파일 연결 여부 | `aca-host-canary` |
| 05 ACA | egress 정책 없음, 모두 차단, 필요한 호스트만 허용 | `aca-net-open`, `aca-net-deny`, `aca-net-allow` |
| 05 ACA | 원격에서 공통 과제 실행 | `aca-task` |
| 05 ACA | 중지 후 재개 | `aca-stop-resume` |
| 05 ACA | 결과 회수 | `aca-collect` |

정리 결과는 각 실습의 정리 절에서 안내하는 `record-cleanup` 스크립트로 "복구와 정리" 표에 기록합니다.
