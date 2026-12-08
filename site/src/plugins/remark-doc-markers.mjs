// 문서 요소를 꾸밀 수 있도록 표시를 붙인다. 텍스트는 바꾸지 않는다.
// - GitHub 알림(> [!NOTE] 등): 알림 상자와 한국어 제목
// - 💬로 시작하는 인용문: Copilot에게 묻기 상자
// - 굵게 쓴 실행 위치(HOST 등): 실행 위치 배지
import { LOCATIONS } from '../site-config.mjs';

const ALERT_TITLES = { NOTE: '참고', TIP: '팁', IMPORTANT: '중요', WARNING: '경고', CAUTION: '주의' };
const ALERT_MARKER = /^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\][ \t]*(?:\r?\n|$)/;

/** @param {any} node @param {(node: any) => void} visit */
function walk(node, visit) {
  visit(node);
  for (const child of node.children ?? []) walk(child, visit);
}

function markBlockquote(node) {
  const paragraph = node.children[0];
  const text = paragraph?.type === 'paragraph' ? paragraph.children[0] : undefined;
  if (text?.type !== 'text') return;

  const match = text.value.match(ALERT_MARKER);
  if (match) {
    const kind = match[1];
    text.value = text.value.slice(match[0].length);
    if (!text.value) paragraph.children.shift();
    if (!paragraph.children.length) node.children.shift();
    node.data = { hName: 'div', hProperties: { className: ['alert', `alert-${kind.toLowerCase()}`] } };
    node.children.unshift({
      type: 'paragraph',
      data: { hProperties: { className: ['alert-title'] } },
      children: [{ type: 'text', value: ALERT_TITLES[kind] }],
    });
    return;
  }

  if (text.value.trimStart().startsWith('💬')) {
    node.data = { hName: 'div', hProperties: { className: ['ask'] } };
  }
}

function markStrong(node) {
  if (node.children.length !== 1 || node.children[0].type !== 'text') return;
  const value = node.children[0].value;
  if (LOCATIONS[value]) {
    node.data = { ...node.data, hProperties: { className: ['loc'], dataLoc: LOCATIONS[value] } };
  } else if (value.startsWith('Copilot에게 묻기')) {
    node.data = { ...node.data, hProperties: { className: ['ask-label'] } };
  }
}

export default function remarkDocMarkers() {
  return (tree) => {
    walk(tree, (node) => {
      if (node.type === 'blockquote') markBlockquote(node);
      else if (node.type === 'strong') markStrong(node);
    });
  };
}
