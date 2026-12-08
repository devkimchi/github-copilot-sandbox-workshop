// 렌더링된 HTML을 사이트 레이아웃에 맞게 감싼다. 문서 텍스트는 바꾸지 않는다.
// - h2~h4: 장과 단계 번호 표시, 절 링크(헤딩 밖에 두어 헤딩 이름을 바꾸지 않음)
// - 코드 블록: figure로 감싸고 셸 종류(data-shell)와 라벨 표시
// - 표: 가로 스크롤 영역
// - 외부 링크와 GitHub 원본 링크: ↗ 표시와 화면 낭독기용 설명
// - 홈(README.md): 첫 문단 뒤 시작 버튼, 첫 번호 목록을 실행 환경 목록으로 표시
import path from 'node:path';
import { TEMPLATE_URL, docBySource, hrefFor } from '../site-config.mjs';

const SHELLS = { '# zsh/bash': 'posix', '# PowerShell': 'pwsh', '# zsh/bash, PowerShell': 'both' };
const SHELL_LABELS = { posix: 'zsh/bash', pwsh: 'PowerShell', both: 'zsh/bash, PowerShell' };
const LANG_LABELS = { bash: '셸', sh: '셸', shell: '셸', powershell: 'PowerShell', pwsh: 'PowerShell', text: '텍스트', plaintext: '텍스트' };

const el = (tagName, properties = {}, children = []) => ({ type: 'element', tagName, properties, children });
const text = (value) => ({ type: 'text', value });
const toText = (node) => (node.type === 'text' ? node.value : (node.children ?? []).map(toText).join(''));
const isElement = (node, tagName) => node?.type === 'element' && (!tagName || node.tagName === tagName);

function markNumber(heading) {
  const pattern = heading.tagName === 'h2' ? /^(\d+\.)\s+/ : heading.tagName === 'h4' ? /^(\d+단계(?:\([^)]*\))?\.)\s*/ : null;
  const first = heading.children[0];
  if (!pattern || first?.type !== 'text') return;
  const match = first.value.match(pattern);
  if (!match) return;
  first.value = first.value.slice(match[0].length);
  const className = heading.tagName === 'h2' ? 'chapter-num' : 'step-num';
  heading.children.unshift(el('span', { className: [className] }, [text(match[1])]), text(' '));
}

function wrapHeading(heading) {
  const label = toText(heading).trim();
  markNumber(heading);
  return el('div', { className: ['heading-wrapper', `level-${heading.tagName}`] }, [
    heading,
    el('a', { className: ['heading-link'], href: `#${heading.properties.id}`, dataPagefindIgnore: 'all' }, [
      el('span', { ariaHidden: 'true' }, [text('#')]),
      el('span', { className: ['sr-only'] }, [text(`'${label}' 절로 가는 링크`)]),
    ]),
  ]);
}

function wrapCode(pre) {
  const code = pre.children.find((child) => isElement(child, 'code'));
  const languageClass = (code?.properties?.className ?? []).map(String).find((name) => name.startsWith('language-'));
  const lang = String(pre.properties?.dataLanguage ?? languageClass?.slice('language-'.length) ?? '');
  const firstLine = toText(code ?? pre).split('\n', 1)[0].trim();
  const shell = SHELLS[firstLine];
  const label = shell ? SHELL_LABELS[shell] : LANG_LABELS[lang] ?? (lang || '코드');
  const properties = { className: ['code'] };
  if (shell) properties.dataShell = shell;
  return el('figure', properties, [el('figcaption', { dataPagefindIgnore: 'all' }, [el('span', { className: ['code-label'] }, [text(label)])]), pre]);
}

function wrapTable(table) {
  const head = table.children.find((child) => isElement(child, 'thead'));
  const row = head?.children.find((child) => isElement(child, 'tr'));
  const names = (row?.children ?? []).filter((cell) => isElement(cell)).map((cell) => toText(cell).trim()).filter(Boolean);
  const label = names.length ? `표: ${names.join(', ')}` : '표';
  return el('div', { className: ['table-wrap'], tabIndex: 0, role: 'region', ariaLabel: label }, [table]);
}

function decorateLink(link, internalPrefix) {
  const properties = link.properties ?? {};
  const href = String(properties.href ?? '');
  const isRepo = 'dataRepoLink' in properties;
  const isExternal = /^https?:\/\//.test(href) && !href.startsWith(internalPrefix);
  if (!isRepo && !isExternal) return;
  delete properties.dataRepoLink;
  properties.className = [...(properties.className ?? []), isRepo ? 'repo-link' : 'external-link'];
  link.children.push(
    el('span', { className: ['ext'], ariaHidden: 'true', dataPagefindIgnore: 'all' }, [text('↗')]),
    el('span', { className: ['sr-only'], dataPagefindIgnore: 'all' }, [text(isRepo ? '(GitHub 원본)' : '(외부 사이트)')]),
  );
}

function transform(parent, internalPrefix) {
  const children = parent.children ?? [];
  for (let index = 0; index < children.length; index += 1) {
    const node = children[index];
    if (!isElement(node)) continue;
    if (/^h[2-4]$/.test(node.tagName) && node.properties?.id) {
      transform(node, internalPrefix);
      children[index] = wrapHeading(node);
    } else if (node.tagName === 'pre') {
      children[index] = wrapCode(node);
    } else if (node.tagName === 'table') {
      transform(node, internalPrefix);
      children[index] = wrapTable(node);
    } else {
      if (node.tagName === 'a') decorateLink(node, internalPrefix);
      transform(node, internalPrefix);
    }
  }
}

function decorateHome(tree, base) {
  const firstParagraph = tree.children.findIndex((node) => isElement(node, 'p'));
  if (firstParagraph >= 0) {
    tree.children[firstParagraph].properties.className = ['lead'];
    tree.children.splice(firstParagraph + 1, 0, el('div', { className: ['cta'], dataPagefindIgnore: 'all' }, [
      el('a', { className: ['btn', 'btn-primary'], href: hrefFor(base, docBySource('docs/guide.md')) }, [text('참가자 가이드 시작')]),
      el('a', { className: ['btn', 'btn-secondary'], href: TEMPLATE_URL }, [text('템플릿으로 저장소 만들기')]),
    ]));
  }
  const firstList = tree.children.find((node) => isElement(node, 'ol'));
  if (firstList) firstList.properties.className = ['env-list'];
}

/**
 * @param {{ repoRoot: string, base: string, site: string }} options
 */
export default function rehypeDocElements({ repoRoot, base, site }) {
  const internalPrefix = `${site.replace(/\/$/, '')}${base}`;
  return (tree, file) => {
    const filePath = file.path ?? file.history?.[0];
    const source = filePath ? path.relative(repoRoot, filePath).split(path.sep).join('/') : '';
    if (source === 'README.md') decorateHome(tree, base);
    transform(tree, internalPrefix);
  };
}
