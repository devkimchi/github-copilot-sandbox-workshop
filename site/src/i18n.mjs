// Interface strings by language. Document text comes from the Markdown files, and document names and
// descriptions come from site-config.mjs. In strings with [brackets], each bracketed text becomes a
// link, and the component supplies the link targets in order. {name} is a placeholder.

export const UI = {
  ko: {
    skipLink: '본문으로 건너뛰기',
    header: {
      search: '검색',
      shellLegend: '명령 셸',
      shellAll: '모두',
      theme: '다크 테마',
      github: 'GitHub 저장소',
      searchTitle: '사이트 검색',
      searchLabel: '검색어',
      searchPlaceholder: '검색어 입력',
      searchClose: '닫기',
    },
    nav: '문서 메뉴',
    toc: '이 페이지의 내용',
    pageNav: { label: '실습 문서 이동', previous: '이전 문서', next: '다음 문서' },
    sourceInfo: { source: '원본', updated: '마지막 수정' },
    footer: {
      license: '워크숍 자료는 [MIT 라이선스]를 따릅니다.',
      notices: '제3자 자료의 고지는 [출처와 라이선스]에서 확인합니다.',
      design: '디자인 참고: UI Style Guide의 [Minimalism & Swiss Style], [Dark Mode (OLED)](스타일 정의 출처: UI UX Pro Max, MIT).',
      fonts: '글꼴: Pretendard, JetBrains Mono(SIL Open Font License 1.1).',
    },
    notFound: {
      title: '페이지를 찾을 수 없습니다',
      description: '요청한 페이지를 찾을 수 없습니다.',
      body: '주소가 바뀌었거나 없는 페이지입니다. [홈]이나 [참가자 가이드]에서 다시 찾습니다.',
    },
    content: {
      repoLink: '(GitHub 원본)',
      externalLink: '(외부 사이트)',
      headingLink: "'{label}' 절로 가는 링크",
      table: '표',
      tableColumns: '표: {columns}',
      code: '코드',
      codeLanguages: { bash: '셸', sh: '셸', shell: '셸', powershell: 'PowerShell', pwsh: 'PowerShell', text: '텍스트', plaintext: '텍스트' },
      alerts: { NOTE: '참고', TIP: '팁', IMPORTANT: '중요', WARNING: '경고', CAUTION: '주의' },
      startGuide: '참가자 가이드 시작',
      createRepository: '템플릿으로 저장소 만들기',
    },
    // Strings for src/scripts/site.js. BaseLayout passes them to the browser as inline JSON.
    client: {
      themeNames: { light: '밝은 테마', dark: '다크 테마' },
      themeSwitch: { light: '밝은 테마로 바꾸기', dark: '다크 테마로 바꾸기' },
      themeSwitched: { light: '밝은 테마로 바꿨습니다.', dark: '다크 테마로 바꿨습니다.' },
      shellAll: '모든 셸의 명령을 표시합니다.',
      shellOnly: '{shell} 명령만 표시합니다.',
      code: '코드',
      copy: '복사',
      copyLabel: '{label} 코드 복사',
      copied: '복사됨',
      copiedAnnouncement: '코드를 복사했습니다.',
      copyFailed: '복사 실패',
      copyFailedAnnouncement: '코드를 복사하지 못했습니다.',
      // Keys are Intl.PluralRules categories. 'other' is required.
      searchResults: { other: '검색 결과 {count}건' },
      searchEmpty: '검색 결과가 없습니다.',
      searchError: '검색 색인을 불러오지 못했습니다. 사이트를 빌드한 뒤에 검색할 수 있습니다.',
    },
  },
  en: {
    skipLink: 'Skip to main content',
    header: {
      search: 'Search',
      shellLegend: 'Command shell',
      shellAll: 'All',
      theme: 'Dark theme',
      github: 'GitHub repository',
      searchTitle: 'Search the site',
      searchLabel: 'Search terms',
      searchPlaceholder: 'Enter search terms',
      searchClose: 'Close',
    },
    nav: 'Docs menu',
    toc: 'On this page',
    pageNav: { label: 'Lab doc navigation', previous: 'Previous', next: 'Next' },
    sourceInfo: { source: 'Source', updated: 'Last updated' },
    footer: {
      license: 'The workshop materials are licensed under the [MIT License].',
      notices: 'For third-party notices, see [Sources and licenses].',
      design: 'Design reference: [Minimalism & Swiss Style] and [Dark Mode (OLED)] from UI Style Guide (style definitions from UI UX Pro Max, MIT).',
      fonts: 'Fonts: Pretendard and JetBrains Mono (SIL Open Font License 1.1).',
    },
    notFound: {
      title: 'Page not found',
      description: "The requested page doesn't exist.",
      body: "The address has changed, or the page doesn't exist. Find what you need from the [home page] or the [participant guide].",
    },
    content: {
      repoLink: '(GitHub source)',
      externalLink: '(external site)',
      headingLink: "Link to the '{label}' section",
      table: 'Table',
      tableColumns: 'Table: {columns}',
      code: 'Code',
      codeLanguages: { bash: 'Shell', sh: 'Shell', shell: 'Shell', powershell: 'PowerShell', pwsh: 'PowerShell', text: 'Text', plaintext: 'Text' },
      alerts: { NOTE: 'Note', TIP: 'Tip', IMPORTANT: 'Important', WARNING: 'Warning', CAUTION: 'Caution' },
      startGuide: 'Start the participant guide',
      createRepository: 'Create a repository from the template',
    },
    client: {
      themeNames: { light: 'Light theme', dark: 'Dark theme' },
      themeSwitch: { light: 'Switch to the light theme', dark: 'Switch to the dark theme' },
      themeSwitched: { light: 'Switched to the light theme.', dark: 'Switched to the dark theme.' },
      shellAll: 'Showing commands for all shells.',
      shellOnly: 'Showing only {shell} commands.',
      code: 'Code',
      copy: 'Copy',
      copyLabel: 'Copy {label} code',
      copied: 'Copied',
      copiedAnnouncement: 'Copied the code.',
      copyFailed: 'Copy failed',
      copyFailedAnnouncement: "Couldn't copy the code.",
      searchResults: { one: '{count} result', other: '{count} results' },
      searchEmpty: 'No results found.',
      searchError: "Couldn't load the search index. Search works after you build the site.",
    },
  },
};

/**
 * Replaces {name} placeholders.
 * @param {string} template
 * @param {Record<string, string | number>} values
 */
export const format = (template, values) => template.replace(/\{(\w+)\}/g, (match, key) => (key in values ? String(values[key]) : match));

/**
 * Splits a string into text and link parts. The nth [bracketed] text links to hrefs[n].
 * @param {string} template
 * @param {string[]} hrefs
 * @returns {{ text: string, href?: string }[]}
 */
export const linkParts = (template, hrefs) => template
  .split(/\[([^\]]+)\]/)
  .map((text, index) => (index % 2 ? { text, href: hrefs[(index - 1) / 2] } : { text }))
  .filter((part) => part.text);
