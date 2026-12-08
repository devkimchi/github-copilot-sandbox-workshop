// 빌드 결과(dist)의 모든 HTML에서 사이트 안 링크와 #앵커가 실제로 있는지 검사한다.
// 하나라도 없으면 실패한다. 외부 링크는 검사하지 않는다.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse } from 'node-html-parser';

const ORIGIN = 'https://devkimchi.com';
const BASE = '/github-copilot-sandbox-workshop/';
const dist = fileURLToPath(new URL('../dist/', import.meta.url));

if (!fs.existsSync(dist)) {
  console.error('dist 폴더가 없습니다. 먼저 astro build를 실행합니다.');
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
    hrefs: document.querySelectorAll('a[href]').map((element) => element.getAttribute('href')),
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
      problems.push(`${from.pathname}: base 경로 밖의 링크 ${href}`);
      continue;
    }
    let target = decodeURIComponent(url.pathname.slice(BASE.length));
    if (target === '' || target.endsWith('/')) target += 'index.html';
    const targetFile = path.join(dist, target);
    const page = pages.get(targetFile);
    if (!page && !fs.existsSync(targetFile)) {
      problems.push(`${from.pathname}: 없는 페이지 ${href}`);
      continue;
    }
    if (url.hash) {
      anchors += 1;
      const id = decodeURIComponent(url.hash.slice(1));
      if (!page?.ids.has(id)) problems.push(`${from.pathname}: 없는 앵커 ${href}`);
    }
  }
}

if (problems.length) {
  console.error(`링크 문제 ${problems.length}개:`);
  for (const problem of problems) console.error(`- ${problem}`);
  process.exit(1);
}
console.log(`HTML ${pages.size}개에서 사이트 안 링크 ${links}개(앵커 ${anchors}개)를 확인했습니다.`);
