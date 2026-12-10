# Agent instructions

## Project purpose

This repository is a workshop template that compares the file, network, and credential access scope of Copilot CLI, Docker Sandboxes, and Azure Container Apps Sandboxes.

## Project structure

```text
.
├── .github/            # Repository settings, check and site publishing workflows, localization rules
├── checkpoints/        # Recovery materials
├── docs/               # Participant guide, lab docs, and instructor guide
├── evidence-template/  # Observation log templates
├── localizations/      # Korean localization (localizations/ko/)
├── mixins/             # Extended-track lab
├── scripts/            # App extraction scripts
├── site/               # Documentation website (Astro)
├── slide-decks/        # Presentations and demo runbooks
├── tasks/              # Original task text
└── windows-vm/         # Optional VM template
```

## Working principles

- Write documents in English. Keep commands, paths, and product names exact.
- Use `/` as the directory separator in both PowerShell (pwsh) and zsh/bash examples.
- Use the `/technical-writing` skill to write and edit English documents. If the skill isn't available, follow the wording and format of the existing documents.
- Write participant-facing documents (`README.md`, `docs/`, `scripts/README.md`, `checkpoints/README.md`, `evidence-template/`, `mixins/README.md`, the instructions in `tasks/`, and `windows-vm/README.md`) in the second person, with procedures in the imperative. Style edits must not change code, commands, prompt blocks pasted into Copilot, or quoted original text.
- `docs/guide.md` carries the commands of `docs/00-setup.md` through `docs/06-review-and-cleanup.md` verbatim. When you change a command or procedure in a lab doc, update the same step in `docs/guide.md`. The same rule applies to the Korean localization.
- Work within the requested scope, and preserve the existing lab flow and participant records.
- Don't leave markers in lab docs that say content is in progress or unverified. In lab docs, don't state a value that a rehearsal hasn't confirmed as if it were confirmed; record it as a rehearsal item in `docs/instructor-guide.md` instead. Don't guess actual results or whether something succeeds.
- Keep pinned sources and third-party license notices.
- Write code comments and internal metadata, such as package descriptions, in English. Keep user-facing script messages and site text available in both English and Korean.

## Localization

- English documents at the repository root are the source. The Korean localization lives in `localizations/ko/` at the same relative paths.
- When you change an English source document, update its Korean counterpart in the same change. Then record the new baseline with `python3 .github/scripts/check-localization.py --update localizations/ko/<path>`. CI fails if a recorded baseline doesn't match the source or the localized document.
- Write the Korean text directly in `localizations/ko/`, following the `localizations` skill's Korean rules (`rules/ko-kr.md`) and `.github/localization/glossary.md`. The skill writes to `localizations/ko-kr/` by default, so don't let it create that directory. Use the `/korean-technical-writing` skill for Korean wording, and write Korean participant-facing documents in the formal 합니다체 register.
- In Korean text outside code, write a range tilde as `\~` (for example, `1\~3`). GitHub and the site render two unescaped `~` in one paragraph, list item, or table cell as strikethrough, and the localization check fails on them.
- The Korean localization differs from the English source only where Korean participants need it: the command that sets the script language to `ko`, `WORKSHOP_LANG=ko` in ACA remote commands and on the lab Windows VM, and the paths to Korean documents and templates in prompts and commands.
- Mark each code block that differs on purpose with an HTML comment on the last non-blank line before its opening fence. Use `<!-- l10n: added -->` for a block that only the Korean localization has, and `<!-- l10n: adapted -->` for a block whose commands differ from the English block. The localization check leaves added blocks out of the structure comparison and doesn't compare the commands of adapted blocks. Mark the same block in the Korean `docs/guide.md` and in the Korean lab doc it comes from.
- `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, the issue and pull request templates, `site/README.md`, and this file are English only.
- In a guide session, answer in the language that the participant uses.

## Validation

- From the repository root, run the checks that fit the scope of your change. The script syntax checks below cover only files that Git tracks, so check new untracked scripts separately.
- Check Bash script syntax in Bash.

  ```bash
  set -o pipefail
  git ls-files -z -- '*.sh' | while IFS= read -r -d '' file; do
    bash -n "$file" || exit 1
  done
  ```

- Check PowerShell script syntax in PowerShell.

  ```powershell
  git ls-files -- '*.ps1' | ForEach-Object {
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PWD $_), [ref]$tokens, [ref]$errors) | Out-Null
    if ($errors) { throw ($errors | Out-String) }
  }
  ```

- Where the Azure CLI is installed, check Bicep changes with `az bicep build --file windows-vm/infra/main.bicep --stdout`.
- When you change `site/` or a published document (`README.md`, `docs/guide.md`, `docs/00-setup.md` through `docs/06-review-and-cleanup.md`, `docs/troubleshooting.md`, `docs/instructor-guide.md`, or their Korean counterparts in `localizations/ko/`), build the site from the repository root with Node.js 22.23.4 or later. The build runs the Astro build, Pagefind search indexing, and a check of the site's links and anchors, in that order. It fails when a link points to a path that isn't in the repository or to an anchor that doesn't exist.

  ```bash
  npm --prefix site ci
  npm --prefix site run build
  ```

- The site reads the documents in its source language (`SOURCE_LANGUAGE` in `site/src/site-config.mjs`) from the repository root and publishes them at the root URL. It publishes a translation under `/<language>/` only if the translation has a recorded baseline in `localizations/<language>/.localization-state.json`. When you record a baseline or change a translation that has one, build the site too.
- When you change script messages, `scripts/workshop-language.*`, the recording scripts, the `prepare-lab-files` scripts, or the observation log templates, run the smoke tests. They run the scripts in a temporary copy with a temporary HOME, using the English and Korean observation logs, and check the rows, labels, and template selection. The CI `smoke` job runs the same tests.

  ```bash
  bash .github/scripts/smoke-record-scripts.sh
  ```

  ```powershell
  pwsh .github/scripts/smoke-record-scripts.ps1
  ```

- Check Markdown links and anchors and the state of the Korean localization with `python3 .github/scripts/check-localization.py --require-complete`. With this option, the check also fails when an English source document has no Korean counterpart or when a Korean document links to an English source document instead of its Korean counterpart. The CI `localization` job runs the same command. The site build also checks the links and anchors of published documents. Markdown lint isn't configured yet. When you introduce it, add the command here.
- Distinguish static checks from lab rehearsals, and state any validation you couldn't perform.
- Record rehearsal results, versions, and environments in `docs/instructor-guide.md`.

## Safety and approval

- Get the user's approval before downloads, rehearsals, model calls, and Azure resource deployments.
- Don't disclose secrets, personal data, participant records, or handoff archives. Don't treat `.gitignore` as access control.
- Don't delete existing data or user changes on your own initiative, and don't lower security policies.

## Commits and pull requests

- When you develop workshop materials, make an atomic commit for each logically independent change, and follow the Conventional Commits format.
- Push development changes to the remote working branch by default. If the user forbids pushing or sets other limits, follow those instructions.
- Before you create a pull request, update your branch with the latest base branch, and record the changes, the validation results, and anything you couldn't validate.
- During participant labs, don't push to remotes or create pull requests. Get separate approval before public releases and merges into the default branch.

## Release preparation

- `.github/workflows/site.yml` builds the published documents on the default branch and publishes the website to GitHub Pages, with English at the root URL and Korean under `/ko/`. The workflow runs only in the original repository (`devkimchi/github-copilot-sandbox-workshop`) and skips its jobs in repositories created from the template.
- This file is also included in participants' template repositories. In rehearsals, check and record whether these instructions load and how they affect lab results.
