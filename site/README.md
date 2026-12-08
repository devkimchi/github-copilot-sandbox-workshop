# 워크숍 웹사이트

이 폴더는 저장소의 워크숍 문서를 웹사이트로 발행하는 Astro 프로젝트입니다. 문서 본문을 복사하지 않고, 빌드할 때 저장소 루트의 원본 Markdown을 그대로 읽습니다. 참가자 실습에는 필요하지 않습니다.

## 발행하는 문서

[`src/site-config.mjs`](src/site-config.mjs)의 `DOCS` 목록에 있는 문서만 발행합니다.

- `README.md`(홈), `docs/guide.md`(참가자 가이드)
- `docs/00-setup.md`~`docs/06-review-and-cleanup.md`(실습 문서), `docs/troubleshooting.md`
- `docs/instructor-guide.md`(강사용 운영 가이드)

발행 문서 사이의 링크는 사이트 주소로, 그 밖의 저장소 파일과 폴더로 가는 링크는 GitHub 원본 주소로 바꿉니다. 링크가 저장소에 없는 대상을 가리키면 빌드가 실패합니다.

## 로컬에서 빌드하기

Node.js 22.23.4 이상이 필요합니다. 저장소 루트에서 실행합니다.

```bash
# zsh/bash, PowerShell
npm --prefix site ci
npm --prefix site run build
npm --prefix site run preview
```

`build`는 Astro 빌드, Pagefind 검색 색인, 사이트 안 링크와 앵커 검사를 차례로 실행합니다. `preview`가 출력하는 주소에서 결과를 확인합니다. 개발 서버(`npm --prefix site run dev`)에서는 검색 색인이 없어 검색이 동작하지 않습니다.

## 구성

| 경로 | 내용 |
| --- | --- |
| `astro.config.mjs` | 사이트 주소와 base 경로, Markdown 처리 설정 |
| `src/content.config.ts` | 저장소 루트의 발행 문서를 읽는 콘텐츠 컬렉션 |
| `src/plugins/` | 링크 변환, 알림과 Copilot에게 묻기 상자, 실행 위치 배지, 헤딩 링크, 코드 블록과 표를 처리하는 remark, rehype 플러그인 |
| `src/components/`, `src/layouts/`, `src/pages/` | 머리글, 문서 메뉴, 목차, 이전과 다음 문서 링크, 원본 정보, 페이지 |
| `src/scripts/site.js` | 테마 전환, 셸 선택, 코드 복사, 검색, 목차 위치 표시 |
| `src/styles/` | 디자인 토큰, 레이아웃, 본문 스타일 |
| `scripts/check-links.mjs` | 빌드 결과의 사이트 안 링크와 앵커 검사 |

Astro 7의 기본 Markdown 처리기(Sätteri) 대신 unified 처리기를 써서 `src/plugins/`의 remark, rehype 플러그인을 적용합니다. 붙여 넣는 프롬프트와 명령이 원문과 같도록 따옴표와 대시를 자동으로 바꾸는 SmartyPants는 끕니다.

## 디자인

[UI Style Guide](https://www.uistyleguide.com/)의 [Minimalism & Swiss Style](https://www.uistyleguide.com/style/minimalism-swiss-style) 구조에 [Dark Mode (OLED)](https://www.uistyleguide.com/style/dark-mode-oled)의 색을 입혔습니다. 참고 사이트의 스타일 정의는 UI UX Pro Max(MIT)에서 가져온 것이며, 이 사이트의 CSS는 직접 작성했습니다.

- 테마는 처음에 기기의 다크, 라이트 설정을 따르고 머리글에서 바꾼 값을 기억합니다. 머리글의 테마 버튼에는 지금 테마가 아니라 누르면 바뀔 테마(밝은 테마, 다크 테마)를 표시합니다.
- 강조색은 쓰임을 정해 둡니다. 그린은 현재 위치, 단계, 기본 버튼에, 파랑은 링크, 참고 알림, HOST에, 골드는 중요 알림에, 보라는 Copilot에게 묻기 상자에 씁니다.
- 글자와 배경의 대비는 WCAG 2.2 AA(4.5:1) 이상을 유지합니다. 토큰을 바꾸면 대비를 다시 확인합니다.
- 글꼴은 Pretendard와 JetBrains Mono(SIL Open Font License 1.1)를 npm 패키지로 자체 호스팅합니다.

## 발행

[`.github/workflows/site.yml`](../.github/workflows/site.yml)이 기본 브랜치에 반영된 문서로 사이트를 빌드해 GitHub Pages에 배포합니다. 이 workflow는 원본 저장소에서만 실행되고, 템플릿으로 만든 저장소에서는 job을 건너뜁니다. 처음 발행하기 전에 저장소의 Pages 빌드 유형을 GitHub Actions로 설정합니다.

## 의존성 업데이트

[`.github/dependabot.yml`](../.github/dependabot.yml)에 따라 Dependabot이 매주 이 폴더의 npm 의존성을 확인합니다. `astro`와 `@astrojs/*` 패키지는 한 풀 리퀘스트로 함께 올립니다. 현재 Astro와 호환되지 않아 TypeScript 7.x로는 올리지 않습니다. Astro가 TypeScript 7을 지원하면 이 규칙을 지웁니다.
