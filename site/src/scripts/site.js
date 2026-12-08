// 사이트 동작: 테마 전환, 셸 선택, 코드 복사, 검색, 목차 위치 표시, 모바일 메뉴
// 모든 기능은 JavaScript가 없어도 문서를 읽을 수 있도록 점진적으로 붙인다.
const root = document.documentElement;
const base = root.dataset.base ?? '/';
const live = document.getElementById('live-region');

const read = (key) => { try { return localStorage.getItem(key); } catch { return null; } };
const store = (key, value) => { try { localStorage.setItem(key, value); } catch { /* 저장할 수 없으면 이번 방문에만 적용 */ } };
const announce = (message) => {
  if (!live) return;
  live.textContent = '';
  window.setTimeout(() => { live.textContent = message; }, 50);
};

// 테마: 처음에는 기기 설정을 따르고, 고른 값은 기억한다.
// 버튼에는 지금 테마가 아니라 누르면 바뀔 테마를 표시한다.
const themeButton = document.querySelector('[data-theme-toggle]');
const themeLabel = themeButton?.querySelector('.label');
const themeNames = { light: '밝은 테마', dark: '다크 테마' };
const darkQuery = window.matchMedia('(prefers-color-scheme: dark)');
const effectiveTheme = () => root.dataset.theme ?? (darkQuery.matches ? 'dark' : 'light');
const otherTheme = () => (effectiveTheme() === 'dark' ? 'light' : 'dark');
const syncTheme = () => {
  const target = themeNames[otherTheme()];
  if (themeLabel) themeLabel.textContent = target;
  themeButton?.setAttribute('aria-label', `${target}로 바꾸기`);
};
if (themeButton) {
  syncTheme();
  themeButton.hidden = false;
  themeButton.addEventListener('click', () => {
    const next = otherTheme();
    root.dataset.theme = next;
    store('theme', next);
    syncTheme();
    announce(`${themeNames[next]}로 바꿨습니다.`);
  });
  darkQuery.addEventListener('change', syncTheme);
}

// 셸 선택: 선택하지 않은 셸의 코드 블록을 숨긴다. 공통 블록은 항상 보인다.
const shellToggle = document.querySelector('[data-shell-toggle]');
if (shellToggle) {
  shellToggle.hidden = false;
  const current = root.dataset.shell ?? 'all';
  for (const input of shellToggle.querySelectorAll('input[name="shell"]')) {
    input.checked = input.value === current;
    input.addEventListener('change', () => {
      if (input.value === 'all') delete root.dataset.shell;
      else root.dataset.shell = input.value;
      store('shell', input.value);
      const name = input.nextElementSibling?.textContent?.trim() ?? '';
      announce(input.value === 'all' ? '모든 셸의 명령을 표시합니다.' : `${name} 명령만 표시합니다.`);
    });
  }
}

// 코드 복사 버튼
for (const figure of document.querySelectorAll('figure.code')) {
  const caption = figure.querySelector('figcaption');
  const pre = figure.querySelector('pre');
  if (!caption || !pre) continue;
  const label = figure.querySelector('.code-label')?.textContent?.trim() ?? '코드';
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'copy';
  button.textContent = '복사';
  button.setAttribute('aria-label', `${label} 코드 복사`);
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(pre.innerText.replace(/\n$/, ''));
      button.textContent = '복사됨';
      announce('코드를 복사했습니다.');
    } catch {
      button.textContent = '복사 실패';
      announce('코드를 복사하지 못했습니다.');
    }
    window.setTimeout(() => { button.textContent = '복사'; }, 2000);
  });
  caption.append(button);
}

// 검색: 빌드할 때 만든 Pagefind 색인을 쓴다.
const searchButton = document.querySelector('[data-search-open]');
const dialog = document.querySelector('[data-search-dialog]');
const searchInput = document.querySelector('[data-search-input]');
const searchStatus = document.querySelector('[data-search-status]');
const searchResults = document.querySelector('[data-search-results]');
let pagefindPromise;

const loadPagefind = () => {
  pagefindPromise ??= import(/* @vite-ignore */ `${base}pagefind/pagefind.js`).then(async (pagefind) => {
    await pagefind.options({ baseUrl: base, excerptLength: 24 });
    pagefind.init();
    return pagefind;
  });
  return pagefindPromise;
};

const renderResult = (data) => {
  const item = document.createElement('li');
  const link = document.createElement('a');
  link.href = data.url;
  const title = document.createElement('span');
  title.className = 'search-result-title';
  title.textContent = data.meta?.title ?? data.url;
  link.append(title);
  item.append(link);
  const subResults = (data.sub_results ?? []).filter((sub) => sub.url !== data.url).slice(0, 3);
  if (subResults.length) {
    const list = document.createElement('ul');
    for (const sub of subResults) {
      const subItem = document.createElement('li');
      const subLink = document.createElement('a');
      subLink.href = sub.url;
      const subTitle = document.createElement('span');
      subTitle.className = 'search-sub-title';
      subTitle.textContent = sub.title;
      const excerpt = document.createElement('span');
      excerpt.className = 'search-excerpt';
      excerpt.innerHTML = sub.excerpt;
      subLink.append(subTitle, excerpt);
      subItem.append(subLink);
      list.append(subItem);
    }
    item.append(list);
  }
  return item;
};

const runSearch = async (query) => {
  const term = query.trim();
  if (!term) {
    searchResults.replaceChildren();
    searchStatus.textContent = '';
    return;
  }
  try {
    const pagefind = await loadPagefind();
    const search = await pagefind.debouncedSearch(term, {}, 200);
    if (!search) return;
    const items = await Promise.all(search.results.slice(0, 10).map((result) => result.data()));
    searchResults.replaceChildren(...items.map(renderResult));
    searchStatus.textContent = items.length ? `검색 결과 ${search.results.length}건` : '검색 결과가 없습니다.';
  } catch {
    searchStatus.textContent = '검색 색인을 불러오지 못했습니다. 사이트를 빌드한 뒤에 검색할 수 있습니다.';
  }
};

const openSearch = () => {
  if (!dialog || dialog.open) return;
  dialog.showModal();
  searchInput?.focus();
  loadPagefind().catch(() => {});
};

if (searchButton && dialog && searchInput && searchStatus && searchResults) {
  searchButton.hidden = false;
  searchButton.addEventListener('click', openSearch);
  searchInput.addEventListener('input', () => runSearch(searchInput.value));
  dialog.querySelector('[data-search-close]')?.addEventListener('click', () => dialog.close());
  dialog.addEventListener('click', (event) => {
    if (event.target === dialog) dialog.close();
    if (event.target instanceof Element && event.target.closest('a')) dialog.close();
  });
  document.addEventListener('keydown', (event) => {
    const target = event.target;
    const typing = target instanceof HTMLElement && (target.isContentEditable || ['INPUT', 'TEXTAREA', 'SELECT'].includes(target.tagName));
    if (event.key === '/' && !typing && !event.metaKey && !event.ctrlKey && !event.altKey) {
      event.preventDefault();
      openSearch();
    }
  });
}

// 좁은 화면에서는 문서 메뉴를 접어 둔다.
const navDetails = document.querySelector('[data-nav-details]');
const narrow = window.matchMedia('(max-width: 860px)');
const syncNav = () => { if (navDetails) navDetails.open = !narrow.matches; };
syncNav();
narrow.addEventListener('change', syncNav);

// 목차에서 지금 읽는 절을 표시한다.
const tocLinks = [...document.querySelectorAll('[data-toc-list] a')];
const linkById = new Map(tocLinks.map((link) => [decodeURIComponent(link.hash.slice(1)), link]));
const headings = [...linkById.keys()].map((id) => document.getElementById(id)).filter(Boolean);
if ('IntersectionObserver' in window && headings.length) {
  const observer = new IntersectionObserver((entries) => {
    const visible = entries.filter((entry) => entry.isIntersecting);
    if (!visible.length) return;
    const active = linkById.get(visible[0].target.id);
    for (const link of tocLinks) {
      if (link === active) link.setAttribute('aria-current', 'true');
      else link.removeAttribute('aria-current');
    }
  }, { rootMargin: '-80px 0px -70% 0px' });
  for (const heading of headings) observer.observe(heading);
}
