// Turns repository-relative links into site paths or GitHub URLs.
// - Links to a published page in any language: site path including base and the language prefix (keeps the anchor).
//   A temporary link from a translation to a source-language document (for example ../../docs/00-setup.md)
//   therefore opens the source-language page.
// - Other repository files and folders, including unpublished translations: GitHub blob/tree URL (keeps the anchor)
// - Targets that don't exist in the repository: the build fails
// - A top-level paragraph that holds only a link to the same page in another language (the switcher line in
//   README.md and docs/guide.md for GitHub readers) is removed, because the site header has a language switcher.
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
 * Repository path of a relative link target, or undefined for external and in-page links.
 * @param {string} source @param {string} url
 */
function targetOf(source, url) {
  if (!url || url.startsWith('#') || EXTERNAL.test(url)) return undefined;
  return path.posix.normalize(path.posix.join(path.posix.dirname(source), decodeURI(url.split('#')[0])));
}

/**
 * @param {{ base: string }} options
 */
export default function remarkRepoLinks({ base }) {
  return (tree, file) => {
    const source = sourceOfFile(file);
    const page = docBySource(source);
    if (!page) return;

    tree.children = tree.children.filter((node) => {
      if (node.type !== 'paragraph' || node.children.length !== 1 || node.children[0].type !== 'link') return true;
      const target = docBySource(targetOf(source, node.children[0].url) ?? '');
      return !(target && target.doc === page.doc && target.lang !== page.lang);
    });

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
