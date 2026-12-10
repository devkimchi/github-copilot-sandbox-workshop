// Site behavior: theme switching, shell selection, code copying, search, table of contents tracking, and the mobile menu.
// Every feature is added progressively, so the documents stay readable without JavaScript.
// Interface strings come from the page language's inline JSON (#ui-strings) that BaseLayout writes.
const root = document.documentElement;
const base = root.dataset.base ?? '/';
const live = document.getElementById('live-region');
const strings = JSON.parse(document.getElementById('ui-strings')?.textContent ?? '{}');
const format = (template, values) => template.replace(/\{(\w+)\}/g, (match, key) => (key in values ? String(values[key]) : match));

const read = (key) => { try { return localStorage.getItem(key); } catch { return null; } };
const store = (key, value) => { try { localStorage.setItem(key, value); } catch { /* If storage is unavailable, the choice lasts for this visit only. */ } };
const announce = (message) => {
  if (!live) return;
  live.textContent = '';
  window.setTimeout(() => { live.textContent = message; }, 50);
};

// Theme: follows the device setting at first and remembers the choice.
// The button shows the theme it switches to, not the current theme.
const themeButton = document.querySelector('[data-theme-toggle]');
const themeLabel = themeButton?.querySelector('.label');
const themeNames = strings.themeNames;
const darkQuery = window.matchMedia('(prefers-color-scheme: dark)');
const effectiveTheme = () => root.dataset.theme ?? (darkQuery.matches ? 'dark' : 'light');
const otherTheme = () => (effectiveTheme() === 'dark' ? 'light' : 'dark');
const syncTheme = () => {
  const target = otherTheme();
  if (themeLabel) themeLabel.textContent = themeNames[target];
  themeButton?.setAttribute('aria-label', strings.themeSwitch[target]);
};
if (themeButton) {
  syncTheme();
  themeButton.hidden = false;
  themeButton.addEventListener('click', () => {
    const next = otherTheme();
    root.dataset.theme = next;
    store('theme', next);
    syncTheme();
    announce(strings.themeSwitched[next]);
  });
  darkQuery.addEventListener('change', syncTheme);
}

// Shell selection: hides the code blocks of the shells that aren't selected. Shared blocks stay visible.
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
      announce(input.value === 'all' ? strings.shellAll : format(strings.shellOnly, { shell: name }));
    });
  }
}

// Code copy buttons
for (const figure of document.querySelectorAll('figure.code')) {
  const caption = figure.querySelector('figcaption');
  const pre = figure.querySelector('pre');
  if (!caption || !pre) continue;
  const label = figure.querySelector('.code-label')?.textContent?.trim() ?? strings.code;
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'copy';
  button.textContent = strings.copy;
  button.setAttribute('aria-label', format(strings.copyLabel, { label }));
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(pre.innerText.replace(/\n$/, ''));
      button.textContent = strings.copied;
      announce(strings.copiedAnnouncement);
    } catch {
      button.textContent = strings.copyFailed;
      announce(strings.copyFailedAnnouncement);
    }
    window.setTimeout(() => { button.textContent = strings.copy; }, 2000);
  });
  caption.append(button);
}

// Search: uses the Pagefind index built with the site. Pagefind loads the index for the <html lang> of the page,
// so results come from pages in the same language.
const searchButton = document.querySelector('[data-search-open]');
const dialog = document.querySelector('[data-search-dialog]');
const searchInput = document.querySelector('[data-search-input]');
const searchStatus = document.querySelector('[data-search-status]');
const searchResults = document.querySelector('[data-search-results]');
let pagefindPromise;
const pluralRules = new Intl.PluralRules(root.lang || undefined);
const resultCount = (count) => format(strings.searchResults[pluralRules.select(count)] ?? strings.searchResults.other, { count });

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
    searchStatus.textContent = items.length ? resultCount(search.results.length) : strings.searchEmpty;
  } catch {
    searchStatus.textContent = strings.searchError;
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

// Collapse the docs menu on narrow screens.
const navDetails = document.querySelector('[data-nav-details]');
const narrow = window.matchMedia('(max-width: 860px)');
const syncNav = () => { if (navDetails) navDetails.open = !narrow.matches; };
syncNav();
narrow.addEventListener('change', syncNav);

// Highlight the section being read in the table of contents.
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
