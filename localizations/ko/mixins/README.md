# 확장 과정용 mixin 제작 템플릿

[Docker 샌드박스 확장 기능 - Mixins](../docs/04-docker-mixins.md)의 "mixin 직접 만들기" 절에서 사용합니다. 참가자는 이 파일을 실습용 폴더에 복사해 생성할 파일의 문구를 직접 고칩니다. 기본 과정은 공개된 mixin(`sbx/mise`, `sbx/playwright`)만 사용합니다.

`workshop-greeting.yaml`은 `schemaVersion: "3"`, `kind: mixin`, `provides`, `buildArg`로 넘기는 인자와 인라인 `build`를 보여 줍니다. `greeting` 인자는 영문 소문자만 받습니다. 내용은 `/etc/workshop-greeting`에 만들며 시작 명령을 교체하지 않습니다. 자격 증명이나 실행 중 네트워크 권한은 추가하지 않습니다. 빌드에는 기본 이미지 다운로드가 필요합니다.

Docker의 [MOTD 공식 예제](https://github.com/docker/sandbox-kit-spec/blob/f852d816048374eb0fae706836e236ff3416c23f/examples/motd/motd.yaml)를 참고해 이름과 파일 경로, 생성 내용을 바꾼 파생 예시입니다. 원본은 Copyright 2026 Docker, Inc., Apache-2.0이며 [원본 라이선스](../../../mixins/LICENSE-APACHE-2.0)와 [NOTICE](../../../mixins/NOTICE)를 유지합니다. 워크숍 자료의 MIT 라이선스로 원본 라이선스를 대체하지 않습니다.

Docker Sandboxes CLI(`sbx`)는 HOST의 Docker와 Buildx로 원본을 빌드하고, HOST에 `docker` 명령이 없으면 `sbx-kit-builder` 샌드박스에서 빌드합니다. 인자는 `sbx run`의 `--kit-arg greeting=<영문 소문자>`로 넘깁니다. OCI 레지스트리에 게시하지 않아도 됩니다.
