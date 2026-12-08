// Turns repository-relative links into site paths or GitHub URLs.
// - Links to a published page in any language: site path including base and the language prefix (keeps the anchor).
//   A temporary link from a translation to a source-language document (for example ../../docs/00-setup.md)
//   therefore opens the source-language page.
// - Other repository files and folders, including unpublished translations: GitHub blob/tree URL (keeps the anchor)
// - Targets that don't exist in the repository: the build fails
import fs from 'node:fs';
import path from 'node:path';
import { DEFAULT_BRANCH, REPOSITORY_URL, REPO_ROOT, docBySource, hrefFor, sourceOfFile } from '../site-config.mjs';

const EXTERNAL = /^(?:[a-z][a-z0-9+.-]*:|\/\/)/i;

/** @param {any} node @param {(node: any) => void} visit */
function walk(node, visit) {
  visit(node);
  for (const child of node.children ?? []) walk(child, visit);
}

/**
 * @param {{ base: string }} options
 */
export default function remarkRepoLinks({ base }) {
  return (tree, file) => {
    const source = sourceOfFile(file);
    if (!docBySource(source)) return;

    const missing = [];
    walk(tree, (node) => {
      if ((node.type !== 'link' && node.type !== 'definition') || !node.url) return;
      if (node.url.startsWith('#') || EXTERNAL.test(node.url)) return;

      const [rawPath, ...fragments] = node.url.split('#');
      const hash = fragments.length ? `#${fragments.join('#')}` : '';
      const target = path.posix.normalize(path.posix.join(path.posix.dirname(source), decodeURI(rawPath)));
      const absolute = path.join(REPO_ROOT, target);
      if (target.startsWith('..') || !fs.existsSync(absolute)) {
        missing.push(node.url);
        return;
      }

      const page = docBySource(target);
      if (page) {
        node.url = `${hrefFor(base, page.doc, page.lang)}${hash}`;
        return;
      }

      const kind = fs.statSync(absolute).isDirectory() ? 'tree' : 'blob';
      node.url = `${REPOSITORY_URL}/${kind}/${DEFAULT_BRANCH}/${target.replace(/\/$/, '')}${hash}`;
      node.data = { ...node.data, hProperties: { ...node.data?.hProperties, dataRepoLink: '' } };
    });

    if (missing.length) {
      file.fail(`${source}: link targets not found in the repository: ${missing.join(', ')}`);
    }
  };
}
