// Wraps the rendered HTML for the site layout. The document text doesn't change.
// - h2 to h4: chapter and step numbers, and section links (outside the heading so the heading name stays the same)
// - Code blocks: wrapped in a figure with the shell type (data-shell) and a label
// - Tables: horizontal scroll area
// - External links and GitHub source links: ↗ mark and a description for screen readers
// - Home page (README.md in each language): start buttons after the first paragraph, and the first
//   numbered list shown as the list of execution environments
// Labels and screen reader text follow the language of the page.
import { UI, format } from '../i18n.mjs';
import { SOURCE_LANGUAGE, TEMPLATE_URL, docBySource, localizedHref, sourceOfFile } from '../site-config.mjs';

const SHELLS = { '# zsh/bash': 'posix', '# PowerShell': 'pwsh', '# zsh/bash, PowerShell': 'both' };
const SHELL_LABELS = { posix: 'zsh/bash', pwsh: 'PowerShell', both: 'zsh/bash, PowerShell' };
// Chapter numbers such as "2. " and step numbers such as "3단계.", "34단계(선택, 확장 과정).", "Step 3.", and "Step 34 (optional)."
const CHAPTER_NUMBER = /^(\d+\.)\s+/;
const STEP_NUMBER = /^((?:\d+단계(?:\([^)]*\))?|Step \d+(?: \([^)]*\))?)\.)\s*/;

const el = (tagName, properties = {}, children = []) => ({ type: 'element', tagName, properties, children });
const text = (value) => ({ type: 'text', value });
const toText = (node) => (node.type === 'text' ? node.value : (node.children ?? []).map(toText).join(''));
const isElement = (node, tagName) => node?.type === 'element' && (!tagName || node.tagName === tagName);

function markNumber(heading) {
  const pattern = heading.tagName === 'h2' ? CHAPTER_NUMBER : heading.tagName === 'h4' ? STEP_NUMBER : null;
  const first = heading.children[0];
  if (!pattern || first?.type !== 'text') return;
  const match = first.value.match(pattern);
  if (!match) return;
  first.value = first.value.slice(match[0].length);
  const className = heading.tagName === 'h2' ? 'chapter-num' : 'step-num';
  heading.children.unshift(el('span', { className: [className] }, [text(match[1])]), text(' '));
}

function wrapHeading(heading, strings) {
  const label = toText(heading).trim();
  markNumber(heading);
  return el('div', { className: ['heading-wrapper', `level-${heading.tagName}`] }, [
    heading,
    el('a', { className: ['heading-link'], href: `#${heading.properties.id}`, dataPagefindIgnore: 'all' }, [
      el('span', { ariaHidden: 'true' }, [text('#')]),
      el('span', { className: ['sr-only'] }, [text(format(strings.headingLink, { label }))]),
    ]),
  ]);
}

function wrapCode(pre, strings) {
  const code = pre.children.find((child) => isElement(child, 'code'));
  const languageClass = (code?.properties?.className ?? []).map(String).find((name) => name.startsWith('language-'));
  const lang = String(pre.properties?.dataLanguage ?? languageClass?.slice('language-'.length) ?? '');
  const firstLine = toText(code ?? pre).split('\n', 1)[0].trim();
  const shell = SHELLS[firstLine];
  const label = shell ? SHELL_LABELS[shell] : strings.codeLanguages[lang] ?? (lang || strings.code);
  const properties = { className: ['code'] };
  if (shell) properties.dataShell = shell;
  return el('figure', properties, [el('figcaption', { dataPagefindIgnore: 'all' }, [el('span', { className: ['code-label'] }, [text(label)])]), pre]);
}

function wrapTable(table, strings) {
  const head = table.children.find((child) => isElement(child, 'thead'));
  const row = head?.children.find((child) => isElement(child, 'tr'));
  const names = (row?.children ?? []).filter((cell) => isElement(cell)).map((cell) => toText(cell).trim()).filter(Boolean);
  const label = names.length ? format(strings.tableColumns, { columns: names.join(', ') }) : strings.table;
  return el('div', { className: ['table-wrap'], tabIndex: 0, role: 'region', ariaLabel: label }, [table]);
}

function decorateLink(link, internalPrefix, strings) {
  const properties = link.properties ?? {};
  const href = String(properties.href ?? '');
  const isRepo = 'dataRepoLink' in properties;
  const isExternal = /^https?:\/\//.test(href) && !href.startsWith(internalPrefix);
  if (!isRepo && !isExternal) return;
  delete properties.dataRepoLink;
  properties.className = [...(properties.className ?? []), isRepo ? 'repo-link' : 'external-link'];
  link.children.push(
    el('span', { className: ['ext'], ariaHidden: 'true', dataPagefindIgnore: 'all' }, [text('↗')]),
    el('span', { className: ['sr-only'], dataPagefindIgnore: 'all' }, [text(isRepo ? strings.repoLink : strings.externalLink)]),
  );
}

function transform(parent, internalPrefix, strings) {
  const children = parent.children ?? [];
  for (let index = 0; index < children.length; index += 1) {
    const node = children[index];
    if (!isElement(node)) continue;
    if (/^h[2-4]$/.test(node.tagName) && node.properties?.id) {
      transform(node, internalPrefix, strings);
      children[index] = wrapHeading(node, strings);
    } else if (node.tagName === 'pre') {
      children[index] = wrapCode(node, strings);
    } else if (node.tagName === 'table') {
      transform(node, internalPrefix, strings);
      children[index] = wrapTable(node, strings);
    } else {
      if (node.tagName === 'a') decorateLink(node, internalPrefix, strings);
      transform(node, internalPrefix, strings);
    }
  }
}

function decorateHome(tree, base, lang, strings) {
  const firstParagraph = tree.children.findIndex((node) => isElement(node, 'p'));
  if (firstParagraph >= 0) {
    tree.children[firstParagraph].properties.className = ['lead'];
    tree.children.splice(firstParagraph + 1, 0, el('div', { className: ['cta'], dataPagefindIgnore: 'all' }, [
      el('a', { className: ['btn', 'btn-primary'], href: localizedHref(base, 'docs/guide.md', lang) }, [text(strings.startGuide)]),
      el('a', { className: ['btn', 'btn-secondary'], href: TEMPLATE_URL }, [text(strings.createRepository)]),
    ]));
  }
  const firstList = tree.children.find((node) => isElement(node, 'ol'));
  if (firstList) firstList.properties.className = ['env-list'];
}

/**
 * @param {{ base: string, site: string }} options
 */
export default function rehypeDocElements({ base, site }) {
  const internalPrefix = `${site.replace(/\/$/, '')}${base}`;
  return (tree, file) => {
    const page = docBySource(sourceOfFile(file));
    const lang = page?.lang ?? SOURCE_LANGUAGE;
    const strings = UI[lang].content;
    if (page?.doc.source === 'README.md') decorateHome(tree, base, lang, strings);
    transform(tree, internalPrefix, strings);
  };
}
