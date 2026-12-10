// @ts-check
import sitemap from '@astrojs/sitemap';
import { rehypeHeadingIds, unified } from '@astrojs/markdown-remark';
import { defineConfig } from 'astro/config';
import rehypeDocElements from './src/plugins/rehype-doc-elements.mjs';
import remarkDocMarkers from './src/plugins/remark-doc-markers.mjs';
import remarkRepoLinks from './src/plugins/remark-repo-links.mjs';
import { LANGUAGES, SOURCE_LANGUAGE } from './src/site-config.mjs';

// GitHub Pages of the devkimchi organization uses the custom domain devkimchi.com.
const site = 'https://devkimchi.com';
const base = '/github-copilot-sandbox-workshop/';

export default defineConfig({
  site,
  base,
  trailingSlash: 'always',
  compressHTML: true,
  devToolbar: { enabled: false },
  integrations: [
    // Adds hreflang alternates to pages that exist in more than one language.
    sitemap({
      i18n: {
        defaultLocale: SOURCE_LANGUAGE,
        locales: Object.fromEntries(LANGUAGES.map((language) => [language.code, language.htmlLang])),
      },
    }),
  ],
  markdown: {
    shikiConfig: { theme: 'css-variables' },
    // Use the unified processor to apply the custom remark and rehype plugins.
    // Turn off automatic quote and dash conversion (SmartyPants) so pasted prompts and commands match the source.
    processor: unified({
      smartypants: false,
      remarkPlugins: [[remarkRepoLinks, { base }], remarkDocMarkers],
      rehypePlugins: [rehypeHeadingIds, [rehypeDocElements, { base, site }]],
    }),
  },
});
