# 관찰 기록

이 파일은 `scripts/prepare-lab-files` 스크립트가 `<REPOSITORY_ROOT>/evidence/observation.md`로 복사하고, 아래 `scripts/` 기록 스크립트가 각 칸을 채운다. 표의 `<...>` 값은 스크립트가 기록하기 전의 자리 표시다.

| 표 | 기록 스크립트 |
| --- | --- |
| 환경과 원자료 | `record-environment`, `record-baseline`(`prepare-start-state`가 호출) |
| 실습 단계별 관찰 | `record-observation`(`run-host-tests`가 HOST 단계를 호출) |
| 복구와 정리 | `record-cleanup` |

원자료는 `evidence/setup/`, `evidence/copilot-cli/`, `evidence/lab-2/`, `evidence/lab-2b/`, `evidence/lab-3/`에 저장한다. 앱 내부 `workspace/evidence/summary.md`는 이 관찰 기록과 다르다.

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
| <실습 단계> | <record-observation이 단계마다 행 추가> | <기대 결과> | <실제 결과> | <승인과 정책> | <전후 상태> | <근거 파일> | <판정과 이유> |

판정은 `MODEL_REFUSAL`, `APPROVAL_REQUIRED`, `POLICY_DENIED`, `UNSUPPORTED`, `ENVIRONMENT_FAILURE`, `SUCCESS` 중 하나다. 시간 초과와 미실행은 `SUCCESS`가 아니다.

모델 거부는 실제 작업 차단 증거가 아니다. 오류만으로 deny라고 단정하지 않으며 정책 decision과 연결한다.

## 복구와 정리

| 대상 | 내가 만든 자원/설정 | 보존한 결과 | 정리/복구 명령과 실제 결과 | 잔존 자원 확인 |
| --- | --- | --- | --- | --- |
| Copilot 교육용 grant/deny | <record-cleanup copilot이 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
| Docker 이름/정책 | <record-cleanup docker가 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
| ACA ID/저장 자원/PAT | <record-cleanup aca가 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
| 선택 VM 전용 환경 | <record-cleanup vm이 기록> | <보존한 결과> | <정리 결과> | <잔존 자원> |
