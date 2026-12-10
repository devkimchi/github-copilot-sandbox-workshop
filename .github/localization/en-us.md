# en-us

These rules apply to **both roles**: the `translator` uses them as generation directives, and the `evaluator` uses them as review criteria. Wherever a rule says "flag" or "look for", the translator reads it as "produce text that satisfies this".

The source documents are Korean, and the English text replaces them as the source after the source flip. Write English that reads as original documentation for an international developer audience, not as a gloss of the Korean.

Every translation must pass four core tests:

- **Accuracy:** The meaning matches the source exactly, with nothing added, distorted, or omitted.
- **Fluency:** Grammar, punctuation, and spelling follow standard US English, and the text reads naturally on the first pass.
- **Terminology and consistency:** Terms, names, and key phrases follow [the glossary](glossary.md) and stay the same across documents.
- **Global appropriateness:** The text avoids idioms, slang, and culture-bound references that a reader whose first language is not English could misread.

## Korean to English localization scenario

Korean technical writing omits subjects, places long modifiers before nouns, ends sentences with the main verb, and uses the formal 합니다체 register for both descriptions and instructions. A literal rendering produces subjectless sentences, passive constructions, and long noun stacks. Rebuild each sentence in English order: actor, action, object, then the condition or purpose, unless the reader needs the condition first.

### Key evaluation pillars for English

- **Subjects and voice:** Give every sentence a clear actor. Use the imperative for instructions ("Run the script."), "you" for the reader, and the specific actor otherwise (the script, Copilot, the guide session). Use "we" only for recommendations from the workshop authors ("We recommend..."). Prefer active voice; keep passive voice when the actor is unknown or irrelevant.
- **Instructions versus descriptions:** Korean documents often state instructions as declaratives (`저장소 루트에서 실행합니다`). Render an instruction as an imperative ("Run it from the repository root.") and a description as a declarative ("The script prints the result."). `~하지 않습니다` in a procedure is usually a prohibition ("Don't fork the repository.").
- **Strength of obligation:** Preserve modality. `~해야 합니다` is "must", a recommendation is "we recommend" or "should", `~할 수 있습니다` is "can" (capability) or "may" (permission) depending on meaning. Do not turn an optional action into a required one, or the reverse.
- **Register:** 합니다체 maps to neutral, professional English. Do not add "please" or other politeness markers to instructions. In paste-in prompts addressed to Copilot, write direct requests; use "please" sparingly.
- **Conditions:** Keep a condition before its action when the reader needs it first ("If the build fails, ..."). Preserve exceptions, negation, and boundary values (inclusive or exclusive ranges).

### Common translation mistakes to flag

- **Vague process verbs:** `진행합니다` becomes the specific action ("run", "complete", "work through"), not "proceed with".
- **One verb for 확인합니다:** Choose by meaning: "check" (inspect), "verify" or "confirm" (make sure something is correct), "see" (refer to), or "review".
- **해당 and 등:** Use "the", "that", or nothing for `해당`, not "the corresponding" by default. Use "such as" with representative items or list every item for `등`; avoid "etc." in running text.
- **Noun stacks:** Rewrite chains of `의` as possessives or clauses ("the participant's repository folder", not "the folder of the repository of the participant").
- **Articles and plurals:** Korean has neither articles nor obligatory plurals. Check every noun for "a", "an", "the", or a plural form.
- **Tense:** Use the present tense for results that appear immediately ("The table appears."), not "will".
- **Redundancy:** Collapse doubled verbs and nouns ("check and confirm", "save and store") into one.
- **Run-on sentences:** Split long sentences joined with commas, or turn parallel items into a list.
- **Korean punctuation habits:**
  - Write ranges with an en dash or "through" (`37~48단계` becomes "Steps 37–48"; `docs/00-setup.md`~`docs/06-review-and-cleanup.md` becomes "`docs/00-setup.md` through `docs/06-review-and-cleanup.md`").
  - Replace the middle dot `·` with a comma or "and".
  - Put a space before an opening parenthesis in prose ("grant (Read-Only)").
  - Write units with a space ("10 minutes" in prose, "10 min" in tables).

### Practical evaluation framework

| Evaluation metric | What to look for (Korean to English) |
| :--- | :--- |
| **Accuracy** | Are numbers, names, versions, dates, conditions, negation, and modality preserved without distortion? |
| **Fluency** | Does a fluent English reader understand each sentence without rereading it? |
| **Style** | Does the text follow US English spelling, punctuation, and the style rules below? |

## Repository conventions

### Source and layout

- The source flip is complete. The English documents at the repository root are the source, and the Korean localization is in `localizations/ko/` at the same relative paths. These rules record how the English text was translated from the Korean documents. They stay here until they move into the `localizations` skill. Use them to review English text, and use the `localizations` skill's Korean rules and `AGENTS.md` to update the Korean localization.
- Before the flip, English drafts lived in `localizations/en/` and their baselines in `localizations/en/.localization-state.json`. The Korean baselines are now in `localizations/ko/.localization-state.json`.
- Do not translate `docs/release-checklist.md`, and do not link to it from any document.
- `AGENTS.md` is English only after the source flip, so it has no Korean counterpart.

### Markdown and structure

- Keep heading levels and order, lists, tables (rows and columns), admonition markers (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`), horizontal rules, and emphasis.
- Write headings in sentence case. Keep chapter numbers (`## 0. ...`). Render step headings as `Step N.` or `Step N (optional).`; for example, `#### 34단계(선택). ...` becomes `#### Step 34 (optional). ...`. The site styles step numbers by these patterns.
- Keep bold execution location labels exactly: **HOST**, **COPILOT CLI**, **DOCKER VM**, **ACA REMOTE**. The site turns them into badges.
- Render the optional Copilot prompt box as `> 💬 **Ask Copilot (optional):** *"..."*`. Keep 💬 at the start and the bold label; the site styles the box by them.
- Write app UI labels in bold exactly as the app shows them.
- Keep numbers, versions, dates (ISO format such as 2026-12-07), times, and counts unchanged.

### Links and anchors

- Write each link as a real relative path from the document's location. In a localized document, links to files outside `localizations/<language>/` go up to the repository root; for example, `LICENSE` is `../../LICENSE` in `localizations/ko/README.md`.
- Link to the counterpart in the same language. Before the flip, a draft could link to a source document temporarily until its target was translated. The checker lists such links, and `--require-complete` fails on them.
- Translate heading anchors with their headings, and update every in-page and cross-document anchor to the English slug. Slugs follow GitHub: lowercase, punctuation other than hyphens and underscores removed, spaces replaced with hyphens, and `-1`, `-2` appended to repeated headings. A link to a document in another language keeps that document's anchor.
- Keep external URLs unchanged. Translate link text and image alt text.
- Never link to `docs/release-checklist.md`.

### Code blocks, commands, and prompts

- Translate only these parts of a code block:
  - Korean paste-in prompts for Copilot
  - explanatory comments, including directory tree comments
  - placeholders in angle brackets
  - free-text arguments to the recording scripts (reasons, output summaries, approval notes)
- Keep everything else byte for byte: commands, options, arguments, paths, file names, identifiers, environment variables, step IDs (such as `off-env-read`), verdicts, URLs, English comments, and the shell markers on the first line (`# zsh/bash`, `# PowerShell`, `# zsh/bash, PowerShell`), which the site uses to group commands by shell.
- Keep line-for-line correspondence. A translated block has the same number of lines as its source, and a line without Hangul in the source stays identical.
- Write placeholders as lowercase words joined by hyphens inside angle brackets, and use the same placeholder for the same concept everywhere: `<your-account>` for `<개인계정>` and `<본인-계정>`, `<repository-name>` for `<저장소-이름>` and `<실습저장소>`.
- Runtime paths inside commands and prompts use the layout after the source flip, where the English documents are at the repository root. For example, the guide session prompt refers to `docs/guide.md`.
- In prompts, keep the structure, numbering, and quoted labels (such as "Step 1"), and write direct, unambiguous requests.

### Allowed differences

English drafts differ from their sources only by translation. After the source flip, the Korean localization adds its own differences, which `AGENTS.md` lists and the `<!-- l10n: added -->` and `<!-- l10n: adapted -->` markers identify: the language setup command, `WORKSHOP_LANG=ko` in ACA remote commands and on the lab Windows VM, and Korean document and template paths in prompts and commands.

### Repository constraints

- Do not add draft markers such as TBD, TODO, "unverified", or "draft". The source records unconfirmed values as rehearsal items in the instructor guide; translate them in place.
- Do not add facts, results, version claims, steps, or recommendations that the source does not contain. Translate rehearsal records (dates, operating systems, counts) faithfully.
- Keep third-party license notices, pinned sources, and quoted original text verbatim, such as the text between `BEGIN ORIGINAL` and `END ORIGINAL` and the MIT notice in `tasks/`.

## Technical documentation style

- Use the `/technical-writing` skill for drafting and reviewing English text.
- Use US English spelling and the serial (Oxford) comma. Write headings and table headers in sentence case.
- Use the second person and the imperative for procedures, the present tense, and the active voice unless the actor is unknown or irrelevant.
- Use "select" for choosing an option or control, and "click" only where the source says `클릭`. Use "sign in" for the verb and "sign-in" for the noun, "set up" for the verb and "setup" for the noun.
- Spell out an acronym on first use in a document when the source does, for example "Azure Container Apps (ACA)".
- Write for a global audience: short sentences, no idioms or slang, and no "simply", "just", or "easy".
- Keep list items grammatically parallel. End list items that are full sentences with a period.

## Evaluator scoring rubric

This is the pass or fail gate for the `evaluator` role. Criteria fall into two tiers:

- **Tier A, hard-fail criteria:** any material defect makes the document unusable, so these must score 5 to pass. A single broken command, altered number, broken link, or distorted fact fails the document.
- **Tier B, graded criteria:** scored from 1 to 5; these pass at 4 or 5.

A document **passes only when every applicable Tier A criterion scores 5 and every applicable Tier B criterion scores 4 or 5.** Otherwise it fails and goes back to the translator with specific notes that cite the source text, the English text, and the failed criterion. If a document fails the same subjective criterion after **3 iterations**, escalate to a human instead of looping further.

Tier B scale:

- **5, excellent:** fully meets the criterion.
- **4, good (pass):** meets the criterion with at most one or two trivial, non-blocking issues per 1,000 words.
- **3, borderline (fail):** several noticeable issues, or any issue that changes how a sentence reads.
- **2, poor (fail):** frequent or significant violations.
- **1, unacceptable (fail):** the criterion is largely unmet.

### Determining content type

- **Technical documentation** is content for developers, operators, or instructors, or any document that contains code, commands, or identifiers. All criteria apply.
- **Non-technical content**, such as UI strings or short descriptions without code, skips Criterion 9. Criteria 2 and 3 still apply to any code or links it contains.

### Tier A: hard-fail criteria (must score 5)

| # | Criterion | Passes (5) when... | Fails (<5) when... |
| :-- | :--- | :--- | :--- |
| 1 | **Accuracy** | Meaning matches the source; every number, name, condition, negation, and modality is preserved; nothing is added or omitted. | Any mistranslation, flipped negation, changed obligation, fabricated or dropped fact, or altered number or name. |
| 2 | **Markdown and structural integrity** | Heading levels and order, tables, lists, and admonitions match the source; every link and anchor resolves; no link points to `docs/release-checklist.md`. | Any broken link or anchor, missing or extra heading, corrupted table, or changed admonition. |
| 3 | **Code, command, and prompt integrity** | Only the translatable parts of code blocks changed; line counts match; shell markers, IDs, verdicts, and paths are untouched. | Any changed command, option, path, identifier, verdict, or shell marker, or a line count mismatch. |
| 4 | **Language completeness** | No Hangul remains in visible English text, other than the language switcher label "한국어" after the source flip. | Any untranslated Korean prose, comment, placeholder, prompt, or alt text. |
| 5 | **Repository fidelity** | No draft markers or invented facts; UI labels, execution location labels, step headings, and the Copilot prompt box follow the conventions above. | Any draft marker, invented result or claim, or changed label that the site or the reader depends on. |

### Tier B: graded criteria (must score 4 or higher)

| # | Criterion | Scores 5 when... | Pass floor (4) | Fail ceiling (3) | Scores 1 when... |
| :-- | :--- | :--- | :--- | :--- | :--- |
| 6 | **Fluency and naturalness** | Reads as original English; no calques, noun stacks, or run-on sentences. | One or two slips that don't impede reading. | Any sentence that needs rereading, or three or more grammar or article errors. | Pervasive translationese. |
| 7 | **Style and tone** | US English, sentence case, imperatives for steps, present tense, neutral register. | One isolated style slip. | Two or more slips, or a register that doesn't fit the audience. | Style rules ignored throughout. |
| 8 | **Terminology and consistency** | Glossary terms used everywhere; one rendering per concept. | One minor inconsistency a reader can follow. | Two or more renderings of the same term, or a glossary violation. | Terminology is inconsistent throughout. |
| 9 | **Developer terminology** *(technical only)* | Terms match what developers use in English documentation for these tools. | One borderline term developers still recognize. | A term developers would not recognize or would misread. | Established terms consistently replaced. |
| 10 | **Global readability** | Plain English, short sentences, no idioms. | One or two long or idiomatic sentences. | Several sentences a non-native reader could misread. | Idiomatic or convoluted throughout. |

Score each criterion independently. If one defect fits two criteria, record it under the most specific one.
