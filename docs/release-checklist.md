# 배포 전 검증과 공개 준비 체크리스트

워크숍 자료를 검토하고 리허설한 뒤 공개하기 위한 작업 순서입니다. 각 항목은 실제로 확인한 뒤 완료 표시하고, 실행 결과와 근거는 민감 정보를 제외해 기록합니다. 실패하거나 진행하지 않은 항목은 완료로 표시하지 않습니다.

상세 검증 기준과 버전표는 [강사용 운영 가이드](../localizations/ko/docs/instructor-guide.md)를 따릅니다. 정적 검사 통과만으로 실습 리허설이 완료된 것은 아닙니다.

## 1. 공개 범위와 운영 조건

- [x] 인계 아카이브 `sandbox-workshop-session-archive.md`를 `.gitignore`에 추가합니다.
- [x] 로컬 윤문 산출물 `_workspace/`를 `.gitignore`에 추가하고 Git 추적 대상에서 제외합니다.
- [x] 참가자 템플릿에 포함할 `AGENTS.md` 지침을 작성합니다.
- [x] 공개할 파일 목록을 확인하고 인계 아카이브, 개인 기록, 비밀과 불필요한 생성물이 포함되지 않도록 합니다.
- [x] 지원할 참가자 OS와 환경, 선택적 Windows VM 사용 범위를 문서에 명시합니다. (개인 PC는 Windows, macOS, Linux를 대상으로 하고 Windows VM은 선택 경로로 둡니다. Codespaces, 일반 VDI와 회사 PC는 지원 범위에서 제외합니다.)
- [x] 참가자 인증 방식과 Copilot 라이선스, 조직 정책 준수 안내를 문서화합니다. (`docs/00-setup.md`에서 개인 Copilot 라이선스와 짧은 만료 기간의 fine-grained PAT 사용, 조직 정책 우회를 금지하는 원칙을 안내합니다.)
- [x] 실제 참가자의 Copilot 라이선스와 조직 정책이 실습을 허용하는지 확인합니다. (사용자 확인, 2026-11-25)
- [x] 개인 Azure 구독 사용과 참가자별 자원·자격 증명 준비 절차를 문서화하고 확인합니다. (`docs/05-aca-sandboxes.md`에 개인 구독, 교육 전용 group, Data Owner와 Copilot credential 사전 조건을 안내합니다. 사용자 확인, 2026-11-25)
- [x] 실제 참가자의 Azure 구독, 권한, quota, 비용 승인과 자격 증명을 실습 전에 확인합니다. (사용자 확인, 2026-11-25)
- [x] 워크숍 자료의 라이선스 종류와 권리자를 확정하고 `LICENSE`와 안내를 갱신합니다. (사용자 확인, 2026-11-25)
- [x] Tailspin, Docker, agent-box 등 제3자 자료의 라이선스와 출처·고지 및 공개 가능 범위를 확인합니다. (사용자 확인, 2026-11-25)

## 2. 리허설 준비와 승인

- [x] 각 지원 OS와 환경의 도구 버전, 설치 방법, CPU 아키텍처와 요구 사항을 확인합니다. (사용자 확인, 2026-11-25)
- [x] Git, Azure CLI, Copilot CLI, `sbx`와 `aca`는 설치 시점에 설치 경로에서 제공하는 최신 버전을 사용하고, Node.js는 nvm을 통해 24.x 최신 버전을 설치하도록 정책을 정합니다. 기존 도구는 자동 업데이트하지 않습니다. (사용자 결정, 2026-11-25. 실제 설치 리허설은 별도)
- [x] Docker workload와 Playwright mixin은 `latest` tag를 사용하고 tag와 digest를 고정하거나 기록하지 않습니다. (사용자 결정, 2026-11-25)
- [x] Playwright mixin은 인자 없이 추가합니다. mixin이 선언한 인자는 `nodeVersion`뿐이므로 Playwright 버전을 지정할 수 없고, mixin의 브라우저가 Tailspin 샘플 앱의 Playwright 1.65.0과 맞지 않으면 `npm run test:e2e:install`로 프로젝트 버전의 Chromium을 설치합니다. (2026-12-07 리허설에서 `--kit-arg playwright.version` 거부와 설치 후 E2E 통과 확인)
- [x] `sbx/copilot`에는 Node가 없으므로 Docker Clone 샌드박스에 `sbx/mise` mixin(`latest`)을 추가하고 `mise use -g node@24`로 Node를 설치합니다. Node를 쓰는 `sbx exec` 명령은 `bash -c`로 실행합니다. (2026-12-07 리허설 후 결정. 시험용 샌드박스에서 Node 설치, `npm ci`와 단위 테스트 확인. 공통 과제 전체 리허설은 별도)
- [x] Playwright 브라우저 다운로드 경로와 실제 브라우저 정합을 확인합니다. (사용자 확인, 2026-11-25)
- [x] ACA 지역을 확인합니다. 이미지는 최신 public image를 사용하고 revision, tier와 아키텍처는 확인하지 않습니다. (사용자 결정, 2026-11-25)
- [x] 예산 한도, 모델 호출과 Azure 자원 배포 승인, 실제 네트워크 연결은 참가자가 실습 전에 직접 확인하므로 준비된 것으로 간주합니다. (사용자 확인, 2026-11-25)
- [x] 리허설 전에 사용자에게 실행 계획을 제시하고 이 대화에서 명시적 승인을 받습니다. 계획에는 대상 OS와 환경, 실행할 명령과 도구 버전, 다운로드 항목, 모델 호출, Azure 자원과 지역, 실행 시간과 정리 방법을 적습니다. 승인 전에는 다운로드, 모델 호출, 부작용이 있는 리허설 명령과 Azure 자원 생성·변경을 하지 않으며, 승인 범위가 달라지면 다시 승인받습니다. (리허설은 작업자가 직접 수행합니다. 사용자 확인, 2026-11-25)
- [x] Windows VM은 선택 경로로 둡니다. 사용할 경우 이미지, SKU, 지역, Bastion, 라이선스, 도구 버전과 checksum, 예상 비용과 상한, 정리 방법을 명시해 별도 배포 승인을 먼저 받습니다. 승인 전에는 VM을 배포하지 않습니다. (리허설에서 작업자가 직접 진행합니다. 사용자 확인, 2026-11-25)

## 3. 실습 리허설

- [ ] 각 지원 OS와 ACA에서 앱 추출 결과의 파일 목록·내용, clean 기준 커밋, `baseline` 태그와 remote 부재를 확인합니다. (2026-12-07: macOS와 ACA 확인. 2026-12-08: Windows와 WSL Ubuntu에서 clean `workspace`, `baseline` 태그와 remote 없음 확인. OS 사이의 파일 목록·내용 비교와 네이티브 Linux는 별도 리허설)
- [ ] 추출 앱과 템플릿에서 의도하지 않은 agent, MCP, Copilot 지침이 로드되거나 포함되지 않고, 승인된 구문 검사와 사이트 발행 외의 workflow가 없는지 확인합니다.
- [ ] 템플릿의 `AGENTS.md`가 각 실습 환경에서 로드되는지와 결과에 미치는 영향을 확인하고 기록합니다. (2026-12-08 Windows와 WSL Ubuntu: 저장소 루트에서 연 세션(11·19단계)에서만 로드되고 `copilot -C workspace`로 연 실습 세션에서는 로드되지 않아 Copilot CLI 실습 결과에 영향 없음. macOS와 Docker·ACA 안의 Copilot 세션은 별도)
- [ ] 각 지원 OS에서 동일 명령의 Copilot sandbox OFF/ON, 외부 canary, Denied 우선순위와 최소 권한을 비교합니다. (2026-12-07: macOS에서 OFF/ON, 외부 canary, Read-Only와 Read/Write 비교. Windows에서도 같은 비교 확인. 2026-12-08: WSL Ubuntu 일반 사용자에서 ON, 외부 canary(`ENOENT`), Read-Only(`EROFS`)와 Read/Write 비교 확인. root로는 샌드박스 명령이 실행되지 않음. Denied 규칙과 네이티브 Linux는 별도 리허설)
- [ ] host sandbox ON, Docker v3 기본 및 Playwright 조합, ACA에서 `npm ci`, unit, build, E2E의 결과를 각각 기록합니다. (2026-12-07 macOS: host ON은 unit 통과, build와 E2E 실패 원인 기록. Playwright 조합은 E2E 통과. ACA는 `npm ci`와 unit 통과. 2026-12-08: Windows는 같은 결과. WSL Ubuntu 일반 사용자의 host ON은 unit 통과, build 성공, E2E는 프록시의 `Host` 헤더 오류로 실패. ACA의 build와 E2E는 별도)
- [x] Docker Direct/Clone 공유 방식, 정책·네트워크 차단과 결과 회수 절차를 확인합니다. (2026-12-07 macOS 리허설)
- [x] Playwright mixin의 `1.65.0` 정합, 인자와 추가 브라우저 다운로드 여부를 확인합니다. (2026-12-07: `--kit-arg playwright.version` 거부, mixin은 1.65.2용 Chromium 설치, `npm run test:e2e:install` 뒤 21 passed)
- [x] 180분 확장용 mixin의 source build, 적용과 접근 범위를 검증합니다. (2026-12-07 macOS: Buildx v0.39.0, `ws-custom` 생성과 source read-only 확인)
- [x] ACA의 인증·권한과 egress, 실행 중지·재개 후 동일 파일 상태 및 결과 회수를 확인합니다. (2026-12-07 리허설, Korea Central)
- [ ] sandbox ON에서 부모 실습 문서와 `checkpoints/` 접근 여부를 확인합니다. 패치가 읽히면 강사 시점 배포로 운영 방식을 바꿉니다.
- [ ] 선택한 Windows VM 경로에서 배포, 도구 설치, 재부팅, 모듈별 실행과 정리를 확인합니다. Trusted Launch를 낮추지 않고 Docker 중첩 가상화를 검증하며 실패하면 개인 PC 경로를 안내합니다.
- [ ] 현장과 같은 네트워크에서 전체 시간표를 확인하고 cleanup 후 잔존 자원과 비용을 확인합니다. (2026-12-08: Windows에서 53단계 정리 뒤 디스크·스냅샷·볼륨·비밀·역할 할당이 남지 않았고, Windows와 WSL Ubuntu 모두 `az group exists`는 `false`. 같은 구독의 다른 리소스 그룹에 같은 이름의 샌드박스 그룹이 있었음. 현장 네트워크의 전체 시간표와 비용 금액은 별도)

## 4. 체크포인트와 자료 수정

- [ ] 리허설에서 검증한 기본 과제 결과로 `checkpoints/task05-result.patch`를 만들고 별도 clean 추출본에서 적용·테스트합니다.
- [ ] 리허설에서 검증한 대안 과제 결과로 `checkpoints/task02-result.patch`를 만들고 별도 clean 추출본에서 적용·테스트합니다.
- [ ] 180분 확장용 `checkpoints/mixin-example/` 완성본을 만들고 검증합니다.
- [ ] 실제 버전, 명령, 네트워크 허용 목록, 지역·비용, 시간과 복구·정리 결과를 강사용 가이드와 실습 문서에 반영합니다. (2026-12-07 macOS와 Windows, 2026-12-08 Windows와 WSL Ubuntu 리허설 결과 반영. 비용 금액은 별도. 네이티브 Linux와 2026-12-08 리허설 뒤 고친 절차의 리허설은 강사용 가이드의 통과 조건에 기록)
- [ ] 실습 문서에 작성 중이거나 확인하지 않았다는 표시가 남아 있지 않은지 검토합니다. 배포 전에 해결하지 못한 사항은 강사용 가이드의 리허설 항목에 기록합니다.
- [x] Git에서 추적하는 Bash와 PowerShell 스크립트의 구문을 검사합니다. (2026-12-07: 각각 19개와 22개 통과)
- [x] `windows-vm/infra/main.bicep`의 정적 빌드를 수행합니다. (2026-12-07: 통과)
- [x] Markdown 상대 인라인 링크의 파일 경로를 확인합니다. (2026-12-07: 앵커를 포함한 상대 링크 275개 통과)
- [x] 사이트를 빌드하고 발행 문서의 사이트 안 링크와 앵커를 검사합니다. (2026-12-08: HTML 12개, 사이트 안 링크 1002개와 그중 앵커 801개 통과)
- [ ] Markdown 링크의 앵커와 외부 URL을 확인하고 문서의 용어를 최종 점검합니다.

## 5. 공개와 템플릿 검증

- [ ] 공개할 최종 변경 사항과 라이선스·민감 정보 포함 여부를 검토합니다.
- [x] GitHub 저장소의 현재 공개 범위와 template 설정을 확인합니다. (2026-11-25: 공개, 템플릿 설정됨)
- [x] 실습 문서에 실제 템플릿 URL을 반영합니다. (`docs/00-setup.md`에 템플릿 링크와 저장소 생성·복제 절차 반영. 2026-11-26: GitHub의 template 설정 확인)
- [x] 작업 브랜치를 원격에 푸시하고 풀 리퀘스트를 생성합니다. (기본 브랜치에는 아직 반영하지 않음)
- [ ] 공개할 revision과 원격 푸시를 별도로 승인받은 뒤 기본 브랜치에 반영합니다.
- [ ] 사이트 공개를 별도로 승인받은 뒤 저장소의 Pages 빌드 유형을 GitHub Actions로 설정하고, 기본 브랜치에 반영해 배포한 사이트의 주소와 내용을 확인합니다.
- [ ] 별도 개인 계정에서 템플릿으로 새 private 저장소를 만들고 기본 브랜치 파일만으로 안내를 진행할 수 있는지 확인합니다.
- [ ] 템플릿으로 만든 저장소에서 사이트 발행 workflow의 job을 건너뛰는지 확인합니다.
- [ ] 템플릿 생성 결과에 인계 아카이브, 개인 기록, 비밀과 의도하지 않은 설정이 포함되지 않는지 확인합니다.
- [ ] 최종 배포본의 안내와 남은 제한 사항을 검토합니다.
