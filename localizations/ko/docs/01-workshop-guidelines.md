# 1. 실습 공통 기준

이 문서는 이후 실습 문서 02\~05에서 공통으로 적용할 기준을 안내합니다. 실습에 앞서 안전 수칙과 실행 위치를 확인하고, 실행 승인, 모델의 거부와 정책 차단을 구분하는 기준을 익힙니다. 이 문서에서는 리소스를 만들거나 설정을 변경하지 않습니다.

## 실습 전 확인

교육용 데이터만 사용합니다. 실제 자격 증명, SSH 키, 회사 `.env`와 고객 자료를 삭제하지 말고, 처음부터 이런 자료가 없는 별도의 교육용 폴더를 선택합니다. 전역 설정, 조직 정책과 기존 허용 설정(grant)을 먼저 기록합니다.

## 실행 위치

이후 실습에서는 다음 표기로 명령을 실행할 위치를 구분합니다.

- **HOST**: 개인 PC 또는 실습용 Windows VM
- **COPILOT CLI**: HOST에서 실행하는 Copilot CLI의 자체 샌드박스 세션과 그 도구
- **DOCKER VM**: 로컬 Linux microVM 내부
- **ACA REMOTE**: Azure microVM의 원격 셸

Docker 샌드박스와 ACA의 제어 명령인 `sbx`와 `aca`는 HOST에서 실행합니다.

## 환경별 비교

| 항목 | Copilot CLI 샌드박스 | Docker 샌드박스 | ACA 샌드박스 |
| --- | --- | --- | --- |
| Copilot 작업 실행 위치 | HOST | 로컬 Linux microVM | Azure microVM |
| 격리와 접근 제한 | 도구별 OS 샌드박스와 CLI 내부 정책 검사 | 별도 커널을 가진 VM과 공유/프록시 정책 | 원격 VM, RBAC와 egress |
| 파일 접근 | 유효한 경로 허용 설정에 따름 | Direct 공유 또는 Clone | 원격 파일 사용, HOST 자동 마운트 없음 |
| 네트워크 설정 | `outbound` ON이 기본, `local-network`는 공식 문서상 OFF가 기본이지만 개인 설정이 비어 있어도 ON일 수 있음. Windows에서는 OFF이면 샌드박스 명령이 시작되지 않음 | preset, kit, 개인 및 조직 정책의 조합 | 정책이 없으면 나가는 트래픽 제한 없음 |
| 작업 결과 | HOST에 남음 | Direct는 HOST에 즉시 반영, Clone은 별도 회수 | 파일 API 등으로 별도 회수 |

## 승인과 정책 차단

Copilot의 실행을 `--yolo` 또는 `--allow-all`을 통해 자동 승인해도 샌드박스의 파일 및 네트워크 접근 제한은 별도로 적용됩니다.

## 실패 원인과 복구

HTTP나 DNS 오류만으로 정책 차단이라 단정하지 말고, 실행과 연결된 정책 기록이 없으면 원인을 미확정으로 남깁니다. 차단을 확인하거나 해결하려고 정책을 우회하거나 전체 권한을 허용하지 않습니다.

## 다음 실습

다음 실습에서 위 기준을 적용하고 결과를 비교합니다.

1. [Copilot CLI 샌드박스](02-copilot-cli-sandbox.md)를 끈 상태, 켠 상태와 최소 권한을 부여한 상태를 비교합니다.
2. [Docker 샌드박스](03-docker-workspaces-and-network.md)의 Direct와 Clone 공유 방식 및 네트워크 정책을 살펴봅니다.
3. [Docker 샌드박스 확장 기능 - Mixins](04-docker-mixins.md)에서 mixin으로 도구를 추가하고 접근 제한이 달라지는지 확인합니다.
4. [Azure Container Apps 샌드박스](05-aca-sandboxes.md)에서 원격 파일과 네트워크를 확인하고, 중지 후 재개와 결과 회수를 살펴봅니다.
