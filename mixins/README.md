# 확장 과정용 mixin 제작 템플릿

[Docker 샌드박스 확장 기능 - Mixins](../docs/04-docker-mixins.md)의 "mixin 직접 만들기" 절에서 사용한다. 참가자는 이 파일을 실습용 폴더에 복사해 생성할 파일의 문구를 직접 고친다. 기본 과정은 공개된 Playwright mixin만 사용한다.

`workshop-greeting.yaml`은 `schemaVersion: "3"`, `kind: mixin`, `provides`, argument/buildArg와 inline build를 보여 준다. greeting은 영문 소문자만 받는다. 내용은 `/etc/workshop-greeting`에 만들며 시작 명령을 교체하지 않는다. credential과 runtime network capability는 추가하지 않는다. build에는 base image 다운로드가 필요하다.

Docker의 [MOTD 공식 예제](https://github.com/docker/sandbox-kit-spec/blob/f852d816048374eb0fae706836e236ff3416c23f/examples/motd/motd.yaml)를 참고해 이름과 파일 경로, 생성 내용을 바꾼 파생 예시다. 원본은 Copyright 2026 Docker, Inc., Apache-2.0이며 [원본 라이선스](LICENSE-APACHE-2.0)와 [NOTICE](NOTICE)를 유지한다. 워크숍 자료의 MIT 라이선스로 원본 라이선스를 대체하지 않는다.

원본에서 빌드하려면 HOST에 Docker와 Buildx가 필요하다. 인자는 `sbx run`의 `--kit-arg greeting=<영문 소문자>`로 넘긴다. OCI publish는 필수가 아니다.
