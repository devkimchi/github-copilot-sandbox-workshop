// Checks that every site link and #anchor in the built HTML (dist) exists, including the hreflang
// alternates in <head>. Fails if any target is missing. External links aren't checked.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse } from 'node-html-parser';

const ORIGIN = 'https://devkimchi.com';
const BASE = '/github-copilot-sandbox-workshop/';
const dist = fileURLToPath(new URL('../dist/', import.meta.url));

if (!fs.existsSync(dist)) {
  console.error('The dist folder does not exist. Run astro build first.');
  process.exit(1);
}

const htmlFiles = (dir) => fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
  const full = path.join(dir, entry.name);
  if (entry.isDirectory()) return entry.name === 'pagefind' ? [] : htmlFiles(full);
  return entry.name.endsWith('.html') ? [full] : [];
});

const pages = new Map();
for (const file of htmlFiles(dist)) {
  const document = parse(fs.readFileSync(file, 'utf8'));
  pages.set(file, {
    ids: new Set(document.querySelectorAll('[id]').map((element) => element.getAttribute('id'))),
    hrefs: document.querySelectorAll('a[href], link[rel="alternate"][hreflang][href]').map((element) => element.getAttribute('href')),
  });
}

const pageUrl = (file) => {
  const relative = path.relative(dist, file).split(path.sep).join('/');
  const route = relative.endsWith('index.html') ? relative.slice(0, -'index.html'.length) : relative;
  return new URL(`${BASE}${route}`, ORIGIN);
};

const problems = [];
let links = 0;
let anchors = 0;
for (const [file, { hrefs }] of pages) {
  const from = pageUrl(file);
  for (const href of hrefs) {
    const url = new URL(href, from);
    if (url.origin !== ORIGIN) continue;
    links += 1;
    if (!url.pathname.startsWith(BASE)) {
      problems.push(`${from.pathname}: link outside the base path ${href}`);
      continue;
    }
    let target = decodeURIComponent(url.pathname.slice(BASE.length));
    if (target === '' || target.endsWith('/')) target += 'index.html';
    const targetFile = path.join(dist, target);
    const page = pages.get(targetFile);
    if (!page && !fs.existsSync(targetFile)) {
      problems.push(`${from.pathname}: missing page ${href}`);
      continue;
    }
    if (url.hash) {
      anchors += 1;
      const id = decodeURIComponent(url.hash.slice(1));
      if (!page?.ids.has(id)) problems.push(`${from.pathname}: missing anchor ${href}`);
    }
  }
}

if (problems.length) {
  console.error(`${problems.length} link problem(s):`);
  for (const problem of problems) console.error(`- ${problem}`);
  process.exit(1);
}
console.log(`Checked ${links} site links (${anchors} anchors) in ${pages.size} HTML files.`);
