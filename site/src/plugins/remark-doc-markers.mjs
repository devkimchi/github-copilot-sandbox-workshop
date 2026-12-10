// Marks document elements so the site can style them. The document text doesn't change.
// - GitHub alerts (> [!NOTE] and others): alert box with a title in the page language
// - Blockquotes that start with 💬: Ask Copilot box
// - Bold execution locations (HOST and others): execution location badges
import { UI } from '../i18n.mjs';
import { LOCATIONS, SOURCE_LANGUAGE, docBySource, sourceOfFile } from '../site-config.mjs';

const ALERT_MARKER = /^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\][ \t]*(?:\r?\n|$)/;
// Bold labels of the Ask Copilot box in each language, such as **Copilot에게 묻기(선택):** and **Ask Copilot (optional):**
const ASK_LABELS = ['Copilot에게 묻기', 'Ask Copilot'];

/** @param {any} node @param {(node: any) => void} visit */
function walk(node, visit) {
  visit(node);
  for (const child of node.children ?? []) walk(child, visit);
}

function markBlockquote(node, titles) {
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
      children: [{ type: 'text', value: titles[kind] }],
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
  } else if (ASK_LABELS.some((label) => value.startsWith(label))) {
    node.data = { ...node.data, hProperties: { className: ['ask-label'] } };
  }
}

export default function remarkDocMarkers() {
  return (tree, file) => {
    const titles = UI[docBySource(sourceOfFile(file))?.lang ?? SOURCE_LANGUAGE].content.alerts;
    walk(tree, (node) => {
      if (node.type === 'blockquote') markBlockquote(node, titles);
      else if (node.type === 'strong') markStrong(node);
    });
  };
}
