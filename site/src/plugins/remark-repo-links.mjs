// 저장소 상대 링크를 사이트 경로나 GitHub 원본 주소로 바꾼다.
// - 발행 문서로 가는 링크: base를 포함한 사이트 경로(앵커 유지)
// - 그 밖의 저장소 파일과 폴더: GitHub blob/tree 주소(앵커 유지)
// - 저장소에 없는 대상: 빌드 실패
import fs from 'node:fs';
import path from 'node:path';
import { DEFAULT_BRANCH, DOCS, REPOSITORY_URL, hrefFor } from '../site-config.mjs';

const EXTERNAL = /^(?:[a-z][a-z0-9+.-]*:|\/\/)/i;

/** @param {any} node @param {(node: any) => void} visit */
function walk(node, visit) {
  visit(node);
  for (const child of node.children ?? []) walk(child, visit);
}

/**
 * @param {{ repoRoot: string, base: string }} options
 */
export default function remarkRepoLinks({ repoRoot, base }) {
  const published = new Map(DOCS.map((doc) => [doc.source, doc]));

  return (tree, file) => {
    const filePath = file.path ?? file.history?.[0];
    if (!filePath) return;
    const source = path.relative(repoRoot, filePath).split(path.sep).join('/');
    if (!published.has(source)) return;

    const missing = [];
    walk(tree, (node) => {
      if ((node.type !== 'link' && node.type !== 'definition') || !node.url) return;
      if (node.url.startsWith('#') || EXTERNAL.test(node.url)) return;

      const [rawPath, ...fragments] = node.url.split('#');
      const hash = fragments.length ? `#${fragments.join('#')}` : '';
      const target = path.posix.normalize(path.posix.join(path.posix.dirname(source), decodeURI(rawPath)));
      const absolute = path.join(repoRoot, target);
      if (target.startsWith('..') || !fs.existsSync(absolute)) {
        missing.push(node.url);
        return;
      }

      const doc = published.get(target);
      if (doc) {
        node.url = `${hrefFor(base, doc)}${hash}`;
        return;
      }

      const kind = fs.statSync(absolute).isDirectory() ? 'tree' : 'blob';
      node.url = `${REPOSITORY_URL}/${kind}/${DEFAULT_BRANCH}/${target.replace(/\/$/, '')}${hash}`;
      node.data = { ...node.data, hProperties: { ...node.data?.hProperties, dataRepoLink: '' } };
    });

    if (missing.length) {
      file.fail(`${source}: 저장소에 없는 링크 대상 ${missing.join(', ')}`);
    }
  };
}
