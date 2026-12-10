# 데모 3 확인과 복구: Azure Container Apps 샌드박스

## 성공 판정

| 단계 | 성공으로 보는 근거 | 성공으로 보지 않는 것 |
| --- | --- | --- |
| 2. 정책 없음 | 네 URL이 모두 연결되고 `example.com`이 `HTTP 200` | 연결 실패를 정책 효과로 설명하는 것 |
| 3. 허용 목록 | `example.com` 차단과 일치하는 결정 기록, GitHub 호스트 `HTTP 200` | 결정 기록 없이 응답 코드만으로 원인을 단정하는 것 |
| 4. HOST 파일 | `exit=1` | "정책이 읽기를 막았다"는 설명(원격에 파일이 없는 것) |
| 5. 중지와 재개 | `Stopped`와 `Running` 전환, 같은 해시 | 새 샌드박스를 만들어 확인한 결과 |

해시가 같다는 것은 파일이 보존되었다는 뜻이며 메모리 상태 복원까지 보여 주지는 않습니다.

## 자주 생기는 문제

- `aca doctor`가 리소스 그룹이나 샌드박스 그룹을 `not found`로 표시합니다. 이전 설정이 남은 경우입니다. [데모 3 준비](demo-3-setup.md)의 2단계 명령을 다시 실행합니다. `aca doctor`가 제안하는 수정 명령에는 이전 그룹 이름이 들어 있을 수 있으므로 그대로 실행하지 않습니다.
- 샌드박스 명령이 권한 오류로 실패합니다. 역할 반영을 기다린 뒤 다시 실행합니다.
- `api.github.com/user`와 Copilot API가 `연결 실패(curl 92)`와 HTTP/2 `INTERNAL_ERROR`로 끝나고 결정 기록의 `matchedRule`이 `Copilot`입니다. 정책은 허용했지만 자격 증명에 저장한 PAT에 문제가 있을 수 있습니다. 샌드박스와 자격 증명을 지우고 다시 만듭니다.

  ```bash
  aca sandbox delete -l name=ws-aca --yes
  ```

  ```bash
  aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
  ```

  ```bash
  ./scripts/prepare-aca-lab.sh
  ```

  이어서 [데모 3 준비](demo-3-setup.md)의 4\~6단계에서 `ws-aca`와 관련된 명령을 다시 실행합니다.

- 결정 기록이 일부만 보입니다. 결정 기록은 늦게 반영될 수 있으므로 20초쯤 뒤 다시 조회합니다.

  ```bash
  aca sandbox egress decisions -l name=ws-aca
  ```

- 원격 Copilot이 모델에 연결하지 못합니다. 결정 기록에서 차단된 Copilot 관련 호스트를 찾습니다. 기본 동작을 Allow로 바꾸거나 와일드카드 규칙으로 넓히지 않고, 필요한 호스트를 정확한 이름으로 추가합니다.

## 리허설 사이 초기화

중지한 샌드박스를 재개합니다.

```bash
aca sandbox resume -l name=ws-aca
```

```bash
aca sandbox resume -l name=ws-aca-open
```

`ws-aca-open`을 지웠다면 다시 만듭니다.

```bash
aca sandbox create --disk ubuntu --label name=ws-aca-open
```

## 발표 뒤 정리

1. 확인용 샌드박스와 데모용 샌드박스를 지웁니다.

   ```bash
   aca sandbox delete -l name=ws-aca-open --yes
   ```

   ```bash
   aca sandbox delete -l name=ws-aca --yes
   ```

2. 데모용 자격 증명을 지웁니다.

   ```bash
   aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
   ```

3. 지울 리소스 그룹 이름을 확인합니다. `rg-sandbox-workshop-`과 6자리 숫자로 된 이름 하나가 출력될 때만 다음 단계로 갑니다.

   ```bash
   cat evidence/aca/resource-group.txt
   ```

4. 샌드박스 그룹과 리소스 그룹을 지웁니다. 샌드박스 그룹을 지우면 그 안의 샌드박스, 디스크 이미지, 스냅샷, 볼륨과 비밀 값이 모두 지워집니다. 두 명령 모두 확인 질문 없이 지웁니다.

   ```bash
   aca sandboxgroup delete --name sbxg-sandbox-demo --yes
   ```

   ```bash
   az group delete --name "$(cat evidence/aca/resource-group.txt)" --yes
   ```

5. 리소스 그룹이 지워졌는지 확인합니다.

   ```bash
   az group exists --name "$(cat evidence/aca/resource-group.txt)"
   ```

   예상 결과: `false`

6. 다른 작업에 쓰던 `aca` 설정을 적어 두었다면 그 값으로 되돌립니다.

   ```bash
   aca config set --subscription <구독 ID> --resource-group <리소스 그룹>
   ```

   ```bash
   aca config sandbox set --group <샌드박스 그룹>
   ```

7. GitHub의 [Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens) 화면에서 데모용 PAT를 삭제합니다.

8. Azure portal에서 남은 자원이 없는지 확인합니다. 삭제 명령의 종료 코드만으로 비용이 없다고 판단하지 않습니다.
