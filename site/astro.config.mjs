// @ts-check
import { fileURLToPath } from 'node:url';
import sitemap from '@astrojs/sitemap';
import { rehypeHeadingIds, unified } from '@astrojs/markdown-remark';
import { defineConfig } from 'astro/config';
import rehypeDocElements from './src/plugins/rehype-doc-elements.mjs';
import remarkDocMarkers from './src/plugins/remark-doc-markers.mjs';
import remarkRepoLinks from './src/plugins/remark-repo-links.mjs';

// devkimchi 조직의 GitHub Pages는 사용자 지정 도메인 devkimchi.com을 쓴다.
const site = 'https://devkimchi.com';
const base = '/github-copilot-sandbox-workshop/';
const repoRoot = fileURLToPath(new URL('..', import.meta.url));

export default defineConfig({
  site,
  base,
  trailingSlash: 'always',
  compressHTML: true,
  devToolbar: { enabled: false },
  integrations: [sitemap()],
  markdown: {
    shikiConfig: { theme: 'css-variables' },
    // 직접 만든 remark/rehype 플러그인을 쓰려고 unified 처리기를 사용한다.
    // 붙여 넣는 프롬프트와 명령이 원문과 같도록 따옴표와 대시 자동 변환(SmartyPants)은 끈다.
    processor: unified({
      smartypants: false,
      remarkPlugins: [[remarkRepoLinks, { repoRoot, base }], remarkDocMarkers],
      rehypePlugins: [rehypeHeadingIds, [rehypeDocElements, { repoRoot, base, site }]],
    }),
  },
});
