# Workshop website

This folder is the Astro project that publishes the workshop docs as a bilingual website in Korean and English. The site doesn't copy document text: at build time, it reads the Markdown files in the repository directly. Participants don't need this folder for the labs.

## Languages

One setting, `SOURCE_LANGUAGE` in [`src/site-config.mjs`](src/site-config.mjs), decides which language is the source.

- The source language is read from the repository root and published at the root URLs, for example `/docs/guide/`.
- The other language is read from `localizations/<code>/` at the same relative paths and published under `/<code>/`, for example `/ko/docs/guide/`. Its home page is `/<code>/`.
- A translation is published only when `localizations/<code>/.localization-state.json` has an entry for it. `python3 .github/scripts/check-localization.py --update <path>` records the entry after a translation is reviewed, so unreviewed drafts never reach the site and the build stays stable while translations are in progress.

| `SOURCE_LANGUAGE` | Root URLs | `/<code>/` URLs |
| --- | --- | --- |
| `'ko'` (before the source flip) | Korean from the repository root | English from `localizations/en/`, entries in `localizations/en/.localization-state.json` only |
| `'en'` (after the source flip) | English from the repository root | Korean from `localizations/ko/`, entries in `localizations/ko/.localization-state.json` only |

The source flip changed `SOURCE_LANGUAGE` to `'en'`. The URL prefixes, the content folders, the order of the languages on the 404 page, the `x-default` alternate, and the sitemap's default locale all follow this setting.

Every page is built in one language:

- `<html lang>` is the page language. Pagefind builds a separate search index for each language and loads the index that matches the page, so search results are in the language of the page.
- The language switcher in the header links to the same page in the other language. If that page isn't published, it links to the other language's home page.
- A page that is published in both languages lists both versions in `<link rel="alternate" hreflang>` tags and in the sitemap.
- The docs menu and the previous and next links list only the pages published in the page language.
- GitHub Pages serves a single `404.html`, so the 404 page shows every language, the source language first.

## Published documents

The site publishes only the documents in the `DOCS` list of [`src/site-config.mjs`](src/site-config.mjs):

- `README.md` (home page) and `docs/guide.md` (participant guide)
- `docs/00-setup.md` through `docs/06-review-and-cleanup.md` (lab docs) and `docs/troubleshooting.md`
- `docs/instructor-guide.md` (instructor guide)

Each entry sets the site path, the menu group, and the table of contents depth, and gives the menu label and the description in each language. Interface strings, such as button labels, alert titles, and screen reader text, are in [`src/i18n.mjs`](src/i18n.mjs).

The site turns repository-relative links into these addresses:

- A link to a published page becomes the site address of that page. A link from a translation to a source document, such as `../../docs/00-setup.md` in `localizations/ko/README.md`, opens the source-language page.
- A link to any other repository file or folder, including a translation that isn't published, becomes its GitHub address on the default branch.
- A link to a target that doesn't exist in the repository fails the build.
- A top-level paragraph that holds only a link to the same page in the other language, such as the language switcher line at the top of `README.md` and `docs/guide.md`, is removed, because the site header has its own language switcher.

The site styles these document elements in both languages:

- Numbered H2 headings (`## 2. ...`) get a chapter number. H4 step headings get a step badge: `#### N단계.` and `#### N단계(선택).` in Korean, and `#### Step N.` and `#### Step N (optional).` in English.
- GitHub alerts (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, and `> [!CAUTION]`) get a title in the page language.
- A blockquote that starts with 💬 becomes the Ask Copilot box. A bold label that starts with `Copilot에게 묻기` or `Ask Copilot` is highlighted.
- The bold execution locations **HOST**, **COPILOT CLI**, **DOCKER VM**, and **ACA REMOTE** become badges.
- Code blocks whose first line is `# zsh/bash`, `# PowerShell`, or `# zsh/bash, PowerShell` follow the shell selector in the header.
- On each language's home page, the first paragraph is the lead with the start buttons below it, and the first numbered list shows the execution environments. The footer links to the README section whose heading ID is set in `NOTICES_ANCHOR`.

## Build locally

You need Node.js 22.23.4 or later. Run the commands from the repository root.

```bash
# zsh/bash, PowerShell
npm --prefix site ci
npm --prefix site run build
npm --prefix site run preview
```

`build` runs the Astro build, the Pagefind search index, and the check of site links and anchors, in that order. The link check also covers the `hreflang` alternates. Open the address that `preview` prints to review the result. The development server (`npm --prefix site run dev`) has no search index, so search doesn't work there.

## Structure

| Path | Contents |
| --- | --- |
| `astro.config.mjs` | Site address, base path, Markdown processing, and sitemap settings |
| `src/site-config.mjs` | `SOURCE_LANGUAGE`, the language table, site titles, menu groups, published documents, and the list of published pages in each language |
| `src/i18n.mjs` | Interface strings in each language, including the strings that `src/scripts/site.js` uses |
| `src/content.config.ts` | Content collection that reads the published Markdown from the repository root and `localizations/<code>/` |
| `src/plugins/` | remark and rehype plugins for links, alerts and the Ask Copilot box, execution location badges, heading links, code blocks, and tables |
| `src/components/`, `src/layouts/`, `src/pages/` | Header with the language switcher, docs menu, table of contents, previous and next links, source information, and pages |
| `src/scripts/site.js` | Theme switching, shell selection, code copying, search, and table of contents tracking |
| `src/styles/` | Design tokens, layout, and document styles |
| `scripts/check-links.mjs` | Check of site links, anchors, and `hreflang` alternates in the build output |

The site uses the unified processor instead of Sätteri, the default Markdown processor of Astro 7, to apply the remark and rehype plugins in `src/plugins/`. SmartyPants is turned off so that it doesn't convert quotation marks and dashes, which keeps pasted prompts and commands identical to the source.

## Design

The site applies the colors of [Dark Mode (OLED)](https://www.uistyleguide.com/style/dark-mode-oled) to the structure of [Minimalism & Swiss Style](https://www.uistyleguide.com/style/minimalism-swiss-style) from [UI Style Guide](https://www.uistyleguide.com/). The style definitions of the reference site come from UI UX Pro Max (MIT), and the CSS of this site is written from scratch.

- The theme follows the device's dark or light setting at first and remembers the theme chosen in the header. The theme button shows the theme it switches to (light theme or dark theme), not the current theme.
- Each accent color has a fixed use: green for the current location, steps, and primary buttons; blue for links, note alerts, and HOST; gold for important alerts; and purple for the Ask Copilot box.
- The contrast between text and background stays at WCAG 2.2 AA (4.5:1) or higher. If you change the tokens, check the contrast again.
- The site self-hosts the Pretendard and JetBrains Mono fonts (SIL Open Font License 1.1) from npm packages.

## Publishing

[`.github/workflows/site.yml`](../.github/workflows/site.yml) builds the site from the documents and translations on the default branch and deploys it to GitHub Pages. It runs when a push to the default branch changes `README.md`, `docs/`, `localizations/`, `site/`, or the workflow itself. Pull requests with these changes only build the site. The workflow runs only in the original repository and skips its jobs in repositories created from the template. Before the first deployment, set the repository's Pages build and deployment source to GitHub Actions.

## Dependency updates

Following [`.github/dependabot.yml`](../.github/dependabot.yml), Dependabot checks the npm dependencies of this folder every week. It updates `astro` and the `@astrojs/*` packages together in one pull request. It doesn't update TypeScript to 7.x, which the current Astro doesn't support. Remove this rule when Astro supports TypeScript 7.
