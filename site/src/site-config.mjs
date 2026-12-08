// 사이트에 발행할 문서와 메뉴 구성. 문서 본문은 저장소 루트의 원본 Markdown을 그대로 읽는다.

export const REPOSITORY = 'devkimchi/github-copilot-sandbox-workshop';
export const REPOSITORY_URL = `https://github.com/${REPOSITORY}`;
export const DEFAULT_BRANCH = 'main';
export const SITE_TITLE = 'GitHub Copilot 샌드박싱 워크숍';
export const TEMPLATE_URL = 'https://github.com/new?template_name=github-copilot-sandbox-workshop&template_owner=devkimchi';

export const GROUPS = ['시작', '실습 문서', '참고', '강사용'];

/**
 * @typedef {object} SiteDoc
 * @property {string} source 저장소 루트 기준 원본 경로
 * @property {string} slug 사이트 경로(홈은 빈 문자열)
 * @property {string} label 메뉴와 브라우저 탭에 쓰는 이름
 * @property {string} group 메뉴 그룹
 * @property {number} tocDepth 목차에 넣을 가장 깊은 헤딩 수준
 * @property {string} description 메타 설명
 * @property {boolean} [sequence] 이전, 다음 링크로 잇는 실습 문서 여부
 */

/** @type {SiteDoc[]} */
export const DOCS = [
  {
    source: 'README.md', slug: '', label: '홈', group: '시작', tocDepth: 2,
    description: '같은 Tailspin Toys 과제를 Copilot CLI, Docker Sandboxes, Azure Container Apps Sandboxes에서 수행하며 파일, 네트워크와 자격 증명 접근 범위를 비교하는 워크숍입니다.',
  },
  {
    source: 'docs/guide.md', slug: 'docs/guide', label: '참가자 가이드', group: '시작', tocDepth: 4,
    description: '사전 준비부터 실습 결과 비교와 자원 정리까지 실습 문서를 순서대로 따라 하도록 돕는 참가자 가이드입니다.',
  },
  {
    source: 'docs/00-setup.md', slug: 'docs/00-setup', label: '0. 사전 준비', group: '실습 문서', tocDepth: 3, sequence: true,
    description: '저장소 생성부터 샘플 다운로드까지 워크숍 전에 마칠 준비 과정입니다.',
  },
  {
    source: 'docs/01-workshop-guidelines.md', slug: 'docs/01-workshop-guidelines', label: '1. 실습 공통 기준', group: '실습 문서', tocDepth: 3, sequence: true,
    description: '실습 문서 02~05에서 공통으로 적용할 안전 수칙, 실행 위치와 판정 기준을 안내합니다.',
  },
  {
    source: 'docs/02-copilot-cli-sandbox.md', slug: 'docs/02-copilot-cli-sandbox', label: '2. Copilot CLI 샌드박스', group: '실습 문서', tocDepth: 3, sequence: true,
    description: '같은 파일 접근 명령을 Copilot CLI 샌드박스를 끈 상태, 켠 상태와 최소 권한을 부여한 상태에서 실행해 결과를 비교합니다.',
  },
  {
    source: 'docs/03-docker-workspaces-and-network.md', slug: 'docs/03-docker-workspaces-and-network', label: '3. Docker 샌드박스', group: '실습 문서', tocDepth: 3, sequence: true,
    description: 'Docker Sandboxes의 Direct와 Clone 워크스페이스에서 변경이 HOST 파일에 반영되는 방식과 결과를 회수하는 방법을 비교합니다.',
  },
  {
    source: 'docs/04-docker-mixins.md', slug: 'docs/04-docker-mixins', label: '4. Docker 샌드박스 확장 기능 - Mixins', group: '실습 문서', tocDepth: 3, sequence: true,
    description: 'mise mixin만 추가한 기본 환경과 Playwright mixin을 추가한 샌드박스에서 도구, 허용 호스트와 E2E 테스트 결과를 비교합니다.',
  },
  {
    source: 'docs/05-aca-sandboxes.md', slug: 'docs/05-aca-sandboxes', label: '5. Azure Container Apps 샌드박스', group: '실습 문서', tocDepth: 3, sequence: true,
    description: 'Azure의 원격 microVM인 Azure Container Apps(ACA) 샌드박스에서 같은 과제를 실행하고 egress 정책과 결과 회수를 확인합니다.',
  },
  {
    source: 'docs/06-review-and-cleanup.md', slug: 'docs/06-review-and-cleanup', label: '6. 실습 결과 비교와 자원 정리', group: '실습 문서', tocDepth: 3, sequence: true,
    description: '관찰표와 원자료를 근거로 세 실행 환경의 접근 범위를 비교표로 정리하고, 실습에서 만든 자원과 자격 증명을 정리합니다.',
  },
  {
    source: 'docs/troubleshooting.md', slug: 'docs/troubleshooting', label: '문제 해결', group: '참고', tocDepth: 3,
    description: '실행 위치, 도구와 버전, 정책 결정을 차례로 확인하는 공통 진단 순서와 증상별 해결 방법입니다.',
  },
  {
    source: 'docs/instructor-guide.md', slug: 'docs/instructor-guide', label: '강사용 운영 가이드', group: '강사용', tocDepth: 3,
    description: '수업 운영, 리허설, 자료 배포 기준을 담은 강사용 운영 가이드입니다.',
  },
];

/** 강조 배지로 꾸밀 실행 위치 표기 */
export const LOCATIONS = {
  HOST: 'host',
  'COPILOT CLI': 'copilot-cli',
  'DOCKER VM': 'docker-vm',
  'ACA REMOTE': 'aca-remote',
};

/** @param {string} source */
export const docBySource = (source) => DOCS.find((doc) => doc.source === source);

/** 원본 경로에서 콘텐츠 컬렉션 ID를 만든다. 예: docs/guide.md → docs/guide, README.md → readme */
export const idForSource = (source) => (source === 'README.md' ? 'readme' : source.replace(/\.md$/, ''));

/**
 * base를 포함한 사이트 경로를 만든다.
 * @param {string} base import.meta.env.BASE_URL 또는 astro.config의 base
 * @param {SiteDoc} doc
 */
export const hrefFor = (base, doc) => `${base.replace(/\/?$/, '/')}${doc.slug ? `${doc.slug}/` : ''}`;
