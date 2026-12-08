// Languages, documents, and menu structure of the site. Document bodies are read directly from the
// repository Markdown: the source language from the repository root, and every other language from
// localizations/<code>/ at the same relative paths.
import fs from 'node:fs';
import path from 'node:path';

export const REPOSITORY = 'devkimchi/github-copilot-sandbox-workshop';
export const REPOSITORY_URL = `https://github.com/${REPOSITORY}`;
export const DEFAULT_BRANCH = 'main';
export const TEMPLATE_URL = 'https://github.com/new?template_name=github-copilot-sandbox-workshop&template_owner=devkimchi';

/**
 * @typedef {'ko' | 'en'} LanguageCode
 */

/**
 * Language of the Markdown at the repository root. Its pages use the root URLs, and every other
 * language is published under /<code>/. Change it to 'en' at the source flip, when English moves to
 * the repository root and Korean moves to localizations/ko/.
 * @type {LanguageCode}
 */
export const SOURCE_LANGUAGE = 'ko';

/**
 * @typedef {object} Language
 * @property {LanguageCode} code language code in URLs and in localizations/<code>/
 * @property {string} htmlLang value of <html lang> and hreflang; Pagefind builds one search index per value
 * @property {string} ogLocale Open Graph locale
 * @property {string} dateLocale locale for formatting dates
 * @property {string} label language switcher label, written in the language itself
 * @property {boolean} isSource whether this is SOURCE_LANGUAGE
 * @property {string} prefix URL prefix after the base path: '' for the source language, '<code>/' otherwise
 * @property {string} contentDir folder that holds the Markdown: '' (repository root) for the source language, 'localizations/<code>' otherwise
 */

const LANGUAGE_TABLE = [
  { code: 'ko', htmlLang: 'ko', ogLocale: 'ko_KR', dateLocale: 'ko-KR', label: '한국어' },
  { code: 'en', htmlLang: 'en', ogLocale: 'en_US', dateLocale: 'en-US', label: 'English' },
];

/**
 * Site languages, source language first. The URL prefix and the content folder follow SOURCE_LANGUAGE.
 * @type {Language[]}
 */
export const LANGUAGES = LANGUAGE_TABLE.map((language) => {
  const isSource = language.code === SOURCE_LANGUAGE;
  return {
    ...language,
    code: /** @type {LanguageCode} */ (language.code),
    isSource,
    prefix: isSource ? '' : `${language.code}/`,
    contentDir: isSource ? '' : `localizations/${language.code}`,
  };
}).sort((a, b) => Number(b.isSource) - Number(a.isSource));

/** @param {LanguageCode} code */
export function languageFor(code) {
  const language = LANGUAGES.find((item) => item.code === code);
  if (!language) throw new Error(`Unknown site language: ${code}`);
  return language;
}

/** @type {Record<LanguageCode, string>} */
export const SITE_TITLE = {
  ko: 'GitHub Copilot 샌드박싱 워크숍',
  en: 'GitHub Copilot sandboxing workshop',
};

/**
 * Heading ID of the sources and licenses section in each language's README.md. The footer links to it.
 * @type {Record<LanguageCode, string>}
 */
export const NOTICES_ANCHOR = {
  ko: '출처와-라이선스',
  en: 'sources-and-licenses',
};

/** Menu groups in display order. */
export const GROUPS = [
  { id: 'start', label: { ko: '시작', en: 'Start' } },
  { id: 'labs', label: { ko: '실습 문서', en: 'Lab docs' } },
  { id: 'reference', label: { ko: '참고', en: 'Reference' } },
  { id: 'instructors', label: { ko: '강사용', en: 'For instructors' } },
];

/**
 * @typedef {object} SiteDoc
 * @property {string} source path relative to the content folder of each language
 * @property {string} slug site path without the language prefix (empty for the home page)
 * @property {Record<LanguageCode, string>} label name in the menu and the browser tab
 * @property {string} group menu group ID
 * @property {number} tocDepth deepest heading level in the table of contents
 * @property {Record<LanguageCode, string>} description meta description
 * @property {boolean} [sequence] whether previous and next links connect this lab doc
 */

/** @type {SiteDoc[]} */
export const DOCS = [
  {
    source: 'README.md', slug: '', group: 'start', tocDepth: 2,
    label: { ko: '홈', en: 'Home' },
    description: {
      ko: '같은 Tailspin Toys 과제를 Copilot CLI, Docker Sandboxes, Azure Container Apps Sandboxes에서 수행하며 파일, 네트워크와 자격 증명 접근 범위를 비교하는 워크숍입니다.',
      en: 'A workshop where you run the same Tailspin Toys task in Copilot CLI, Docker Sandboxes, and Azure Container Apps Sandboxes and compare the access scope for files, network, and credentials.',
    },
  },
  {
    source: 'docs/guide.md', slug: 'docs/guide', group: 'start', tocDepth: 4,
    label: { ko: '참가자 가이드', en: 'Participant guide' },
    description: {
      ko: '사전 준비부터 실습 결과 비교와 자원 정리까지 실습 문서를 순서대로 따라 하도록 돕는 참가자 가이드입니다.',
      en: 'The participant guide that helps you work through the lab docs in order, from setup to comparing lab results and cleaning up resources.',
    },
  },
  {
    source: 'docs/00-setup.md', slug: 'docs/00-setup', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '0. 사전 준비', en: '0. Setup' },
    description: {
      ko: '저장소 생성부터 샘플 다운로드까지 워크숍 전에 마칠 준비 과정입니다.',
      en: 'The setup to complete before the workshop, from creating the repository to downloading the sample.',
    },
  },
  {
    source: 'docs/01-workshop-guidelines.md', slug: 'docs/01-workshop-guidelines', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '1. 실습 공통 기준', en: '1. Workshop guidelines' },
    description: {
      ko: '실습 문서 02~05에서 공통으로 적용할 안전 수칙, 실행 위치와 판정 기준을 안내합니다.',
      en: 'Describes the safety rules, execution locations, and verdict criteria that apply to all of lab docs 02 through 05.',
    },
  },
  {
    source: 'docs/02-copilot-cli-sandbox.md', slug: 'docs/02-copilot-cli-sandbox', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '2. Copilot CLI 샌드박스', en: '2. Copilot CLI sandbox' },
    description: {
      ko: '같은 파일 접근 명령을 Copilot CLI 샌드박스를 끈 상태, 켠 상태와 최소 권한을 부여한 상태에서 실행해 결과를 비교합니다.',
      en: 'Run the same file access commands with the Copilot CLI sandbox off, on, and with least privilege granted, and compare the results.',
    },
  },
  {
    source: 'docs/03-docker-workspaces-and-network.md', slug: 'docs/03-docker-workspaces-and-network', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '3. Docker 샌드박스', en: '3. Docker sandbox' },
    description: {
      ko: 'Docker Sandboxes의 Direct와 Clone 워크스페이스에서 변경이 HOST 파일에 반영되는 방식과 결과를 회수하는 방법을 비교합니다.',
      en: 'In the Direct and Clone workspaces of Docker Sandboxes, compare how changes are applied to HOST files and how you retrieve the results.',
    },
  },
  {
    source: 'docs/04-docker-mixins.md', slug: 'docs/04-docker-mixins', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '4. Docker 샌드박스 확장 기능 - Mixins', en: '4. Docker sandbox extensions - Mixins' },
    description: {
      ko: 'mise mixin만 추가한 기본 환경과 Playwright mixin을 추가한 샌드박스에서 도구, 허용 호스트와 E2E 테스트 결과를 비교합니다.',
      en: 'Compare the tools, allowed hosts, and E2E test results between a base environment with only the mise mixin and a sandbox with the Playwright mixin added.',
    },
  },
  {
    source: 'docs/05-aca-sandboxes.md', slug: 'docs/05-aca-sandboxes', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '5. Azure Container Apps 샌드박스', en: '5. Azure Container Apps sandbox' },
    description: {
      ko: 'Azure의 원격 microVM인 Azure Container Apps(ACA) 샌드박스에서 같은 과제를 실행하고 egress 정책과 결과 회수를 확인합니다.',
      en: 'Run the same task in an Azure Container Apps (ACA) sandbox, a remote microVM on Azure, and check the egress policy and result retrieval.',
    },
  },
  {
    source: 'docs/06-review-and-cleanup.md', slug: 'docs/06-review-and-cleanup', group: 'labs', tocDepth: 3, sequence: true,
    label: { ko: '6. 실습 결과 비교와 자원 정리', en: '6. Compare lab results and clean up resources' },
    description: {
      ko: '관찰표와 원자료를 근거로 세 실행 환경의 접근 범위를 비교표로 정리하고, 실습에서 만든 자원과 자격 증명을 정리합니다.',
      en: 'Summarize the access scope of the three execution environments in a comparison table based on the observation log and raw evidence, and clean up the resources and credentials you created in the labs.',
    },
  },
  {
    source: 'docs/troubleshooting.md', slug: 'docs/troubleshooting', group: 'reference', tocDepth: 3,
    label: { ko: '문제 해결', en: 'Troubleshooting' },
    description: {
      ko: '실행 위치, 도구와 버전, 정책 결정을 차례로 확인하는 공통 진단 순서와 증상별 해결 방법입니다.',
      en: 'A common diagnostic sequence that checks the execution location, tools and versions, and policy decisions in turn, and solutions by symptom.',
    },
  },
  {
    source: 'docs/instructor-guide.md', slug: 'docs/instructor-guide', group: 'instructors', tocDepth: 3,
    label: { ko: '강사용 운영 가이드', en: 'Instructor guide' },
    description: {
      ko: '수업 운영, 리허설, 자료 배포 기준을 담은 강사용 운영 가이드입니다.',
      en: 'The instructor guide with the criteria for running the workshop, rehearsals, and distributing materials.',
    },
  },
];

/** Execution location labels to style as badges */
export const LOCATIONS = {
  HOST: 'host',
  'COPILOT CLI': 'copilot-cli',
  'DOCKER VM': 'docker-vm',
  'ACA REMOTE': 'aca-remote',
};

/**
 * Repository root, found from the working folder: site/ when the build runs with npm --prefix site,
 * or the repository root itself.
 */
export const REPO_ROOT = (() => {
  for (let dir = process.cwd(); ; dir = path.dirname(dir)) {
    if (fs.existsSync(path.join(dir, 'site', 'src', 'site-config.mjs'))) return dir;
    if (path.dirname(dir) === dir) throw new Error(`Run the site build from the repository root or site/, not ${process.cwd()}.`);
  }
})();

/**
 * Repository-relative path of a file that a remark or rehype plugin processes.
 * @param {{ path?: string, history?: string[] }} file vfile
 */
export function sourceOfFile(file) {
  const filePath = file.path ?? file.history?.[0];
  return filePath ? path.relative(REPO_ROOT, filePath).split(path.sep).join('/') : '';
}

/** @param {LanguageCode | Language} lang */
const asLanguage = (lang) => (typeof lang === 'string' ? languageFor(lang) : lang);

/**
 * Language whose content folder holds a repository-relative path.
 * @param {string} source for example docs/guide.md or localizations/en/docs/guide.md
 */
export function languageOfSource(source) {
  return LANGUAGES.find((language) => language.contentDir && source.startsWith(`${language.contentDir}/`)) ?? LANGUAGES[0];
}

/**
 * Content collection ID of a repository-relative Markdown path. Other languages get their URL prefix.
 * Examples: docs/guide.md → docs/guide, README.md → readme, localizations/en/docs/guide.md → en/docs/guide
 * @param {string} source
 */
export function idForSource(source) {
  const language = languageOfSource(source);
  const relative = language.contentDir ? source.slice(language.contentDir.length + 1) : source;
  return `${language.prefix}${relative === 'README.md' ? 'readme' : relative.replace(/\.md$/, '')}`;
}

/**
 * Site path of a document in a language, including the base path.
 * @param {string} base import.meta.env.BASE_URL or the base of astro.config
 * @param {SiteDoc} doc
 * @param {LanguageCode | Language} [lang] defaults to SOURCE_LANGUAGE
 */
export function hrefFor(base, doc, lang = SOURCE_LANGUAGE) {
  return `${base.replace(/\/?$/, '/')}${asLanguage(lang).prefix}${doc.slug ? `${doc.slug}/` : ''}`;
}

/**
 * A document published in one language.
 * @typedef {object} SitePage
 * @property {SiteDoc} doc
 * @property {LanguageCode} lang
 * @property {string} source repository-relative path of the Markdown file
 * @property {string} id content collection ID
 * @property {string} path site path without the base path and the trailing slash ('' for the source home page)
 */

/**
 * Documents with a reviewed translation: the entries of localizations/<code>/.localization-state.json.
 * @param {Language} language
 */
function baselined(language) {
  const file = path.join(REPO_ROOT, language.contentDir, '.localization-state.json');
  if (!fs.existsSync(file)) return new Set();
  const state = JSON.parse(fs.readFileSync(file, 'utf8'));
  return new Set(Object.keys(state.files ?? {}));
}

/**
 * Published pages. The source language publishes every document. Another language publishes only
 * the translations that have a baseline, so unreviewed drafts never reach the site.
 * @type {SitePage[]}
 */
export const PAGES = LANGUAGES.flatMap((language) => {
  const reviewed = language.isSource ? undefined : baselined(language);
  return DOCS.flatMap((doc) => {
    const source = language.contentDir ? `${language.contentDir}/${doc.source}` : doc.source;
    if (reviewed && (!reviewed.has(doc.source) || !fs.existsSync(path.join(REPO_ROOT, source)))) return [];
    const id = idForSource(source);
    return [{ doc, lang: language.code, source, id, path: `${language.prefix}${doc.slug}`.replace(/\/$/, '') }];
  });
});

const PAGE_BY_SOURCE = new Map(PAGES.map((page) => [page.source, page]));

/**
 * Published document and its language for a repository-relative Markdown path in any language.
 * @param {string} source for example docs/guide.md or localizations/en/docs/guide.md
 * @returns {SitePage | undefined}
 */
export const docBySource = (source) => PAGE_BY_SOURCE.get(source);

/**
 * Published page of a document in a language.
 * @param {string} docSource document path such as docs/guide.md
 * @param {LanguageCode} lang
 * @returns {SitePage | undefined}
 */
export const pageFor = (docSource, lang) => PAGES.find((page) => page.doc.source === docSource && page.lang === lang);

/**
 * Site path of a document in a language, or in the source language if that translation isn't published.
 * @param {string} base
 * @param {string} docSource
 * @param {LanguageCode} lang
 */
export function localizedHref(base, docSource, lang) {
  const page = pageFor(docSource, lang) ?? pageFor(docSource, SOURCE_LANGUAGE);
  if (!page) throw new Error(`${docSource} isn't a published document.`);
  return hrefFor(base, page.doc, page.lang);
}

/**
 * Published versions of a page in every language, including the page itself. Empty when the page has no translation.
 * @param {SitePage} page
 */
export function alternatesFor(page) {
  const versions = PAGES.filter((item) => item.doc === page.doc);
  return versions.length > 1 ? versions : [];
}

/**
 * Language switcher targets: for each other language with published pages, the counterpart of the
 * current page, or that language's home page (its first published page if README.md isn't published).
 * @param {LanguageCode} lang language of the current page
 * @param {SitePage} [page] current page; omit it on pages without a document, such as 404
 * @returns {SitePage[]}
 */
export function switchTargets(lang, page) {
  return LANGUAGES.filter((language) => language.code !== lang).flatMap((language) => {
    const pages = PAGES.filter((item) => item.lang === language.code);
    const target = (page && pages.find((item) => item.doc === page.doc))
      ?? pages.find((item) => item.doc.source === 'README.md')
      ?? pages[0];
    return target ? [target] : [];
  });
}
