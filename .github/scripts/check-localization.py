#!/usr/bin/env python3
"""Check Markdown links and the localization of workshop documents.

Run from anywhere inside the repository:

    python3 .github/scripts/check-localization.py
    python3 .github/scripts/check-localization.py --require-complete
    python3 .github/scripts/check-localization.py --update README.md docs/01-workshop-guidelines.md

The default run checks:

* relative links and anchors in every Markdown file that Git tracks or would add
* unescaped ~ pairs in a paragraph, list item, or table cell, which GitHub and the
  site render as strikethrough (write range tildes as \\~)
* that no document links to docs/release-checklist.md
* for each localizations/<lang>/ tree: structural parity with the source,
  code block fidelity, Hangul left in English text, links that still point to
  a source document that has a localized counterpart, and the fingerprints
  recorded in localizations/<lang>/.localization-state.json

--require-complete also fails when an in-scope source document has no
localized counterpart or a localized document still links to a source document.

--update records the current fingerprints of the given documents after their
parity checks pass. A path can be the source (README.md) or the localized file
(localizations/ko/README.md).
"""

import argparse
import hashlib
import json
import os
import posixpath
import re
import subprocess
import sys
import textwrap
import unicodedata
from urllib.parse import unquote

HANGUL = re.compile(r"[\u1100-\u11ff\u3130-\u318f\uac00-\ud7a3]")
FENCE = re.compile(r"^(\s*)(`{3,}|~{3,})(.*)$")
ATX_HEADING = re.compile(r"^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$")
INLINE_LINK = re.compile(r"\]\(\s*<?([^)\s>]*)>?(?:\s+(?:\"[^\"]*\"|'[^']*'))?\s*\)")
REFERENCE_DEFINITION = re.compile(r"^\s{0,3}\[[^\]]+\]:\s*<?(\S+?)>?(?:\s+.*)?$")
HTML_LINK = re.compile(r"""<(?:a|img)\b[^>]*?\s(?:href|src)=["']([^"']+)["']""", re.IGNORECASE)
HTML_ID = re.compile(r"""<[a-z][^>]*?\s(?:id|name)=["']([^"']+)["']""", re.IGNORECASE)
HTML_COMMENT = re.compile(r"<!--.*?-->")
CODE_SPAN = re.compile(r"(`+)(.+?)\1")
EXTERNAL = re.compile(r"^(?:[a-z][a-z0-9+.-]*:|//)", re.IGNORECASE)
ADMONITION = re.compile(r"^\s*>\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]")
TABLE_ROW = re.compile(r"^\s*\|")
LIST_ITEM = re.compile(r"^\s*(?:[-*+]|\d+[.)])\s")
BLOCKQUOTE_PREFIX = re.compile(r"^\s*(?:>\s?)+")
UNESCAPED_TILDE = re.compile(r"(?<!\\)~")
# A localized document marks a code block that differs from the source on purpose.
# "added": the block exists only in the localized document. "adapted": its commands differ.
L10N_MARKER = re.compile(r"^\s*<!--\s*l10n:\s*(added|adapted)\s*-->\s*$")
SHELL_TOKEN = re.compile(r"\"(?:[^\"\\]|\\.)*\"|'[^']*'|\[[^\]]*\]|<[^>]*>\S*|\S+")
COMMENT_START = re.compile(r"(?:^|\s)#")
# Lines of these blocks are prose, such as prompts pasted into Copilot.
FREE_TEXT_BLOCKS = {"", "text", "plaintext", "markdown", "md"}

LOCALIZATIONS = "localizations"
STATE_FILE = ".localization-state.json"
RELEASE_CHECKLIST = "docs/release-checklist.md"
GUIDE = "docs/guide.md"
LAB_DOC = re.compile(r"^docs/0\d-[^/]+\.md$")
# The language switcher is the only Hangul allowed in English text.
ALLOWED_HANGUL = ("[한국어]",)
SCOPED_READMES = {"scripts/README.md", "checkpoints/README.md", "mixins/README.md", "windows-vm/README.md"}


def repository_root():
    result = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True)
    if result.returncode != 0:
        sys.exit("Run this script inside the workshop repository.")
    return result.stdout.strip()


ROOT = repository_root()


def git(*args):
    result = subprocess.run(["git", *args], cwd=ROOT, capture_output=True)
    return result.returncode, result.stdout


def normalize(text):
    return text.replace("\r\n", "\n").replace("\r", "\n")


def read_text(path):
    with open(os.path.join(ROOT, path), encoding="utf-8", newline="") as handle:
        return normalize(handle.read())


def fingerprint(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def exists(path):
    return os.path.exists(os.path.join(ROOT, path))


def in_scope(path):
    """Return True for source documents that must have a localized counterpart."""
    if path == "README.md" or path in SCOPED_READMES:
        return True
    parts = path.split("/")
    if not path.endswith(".md"):
        return False
    if len(parts) == 2 and parts[0] in ("docs", "tasks", "evidence-template"):
        return path != RELEASE_CHECKLIST
    return len(parts) == 3 and parts[0] == "slide-decks" and parts[1] == "demos"


def markdown_files():
    code, output = git("ls-files", "-z", "-c", "-o", "--exclude-standard", "--", "*.md")
    if code != 0:
        sys.exit("git ls-files failed.")
    paths = {path for path in output.decode("utf-8").split("\0") if path}
    return sorted(path for path in paths if exists(path))


def slugify(text):
    """Match github-slugger, which GitHub and the Astro site use for heading IDs."""
    kept = []
    for character in text.lower():
        category = unicodedata.category(character)
        if character in " -_" or category[0] in "LNM":
            kept.append(character)
    return "".join(kept).replace(" ", "-")


def heading_text(markdown):
    text = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", markdown)
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = CODE_SPAN.sub(lambda match: match.group(2), text)
    text = re.sub(r"<[^>]+>", "", text)
    text = re.sub(r"\\(.)", r"\1", text)
    return re.sub(r"(\*\*|__|\*|~~)", "", text).strip()


class Document:
    """A Markdown file split into prose lines, headings, and fenced code blocks."""

    def __init__(self, path):
        self.path = path
        self.lines = read_text(path).split("\n")
        self.prose = []
        self.blocks = []
        self.headings = []
        self.anchors = set()
        self._parse()

    def _parse(self):
        fence = None
        pending = None
        for number, line in enumerate(self.lines, start=1):
            if fence:
                marker, start, info, body, l10n = fence
                stripped = line.strip()
                if stripped and set(stripped) == {marker[0]} and len(stripped) >= len(marker):
                    self.blocks.append((start, info, body, l10n))
                    fence = None
                else:
                    body.append((number, line))
                continue
            match = FENCE.match(line)
            if match and not (match.group(2)[0] == "`" and "`" in match.group(3)):
                fence = (match.group(2), number, match.group(3).strip(), [], pending)
                pending = None
                continue
            self.prose.append((number, line))
            if line.strip():
                marker_match = L10N_MARKER.match(line)
                pending = marker_match.group(1) if marker_match else None
        if fence:
            marker, start, info, body, l10n = fence
            self.blocks.append((start, info, body, l10n))

        occurrences = {}
        for number, line in self.prose:
            match = ATX_HEADING.match(line)
            if match:
                text = heading_text(match.group(2))
                base = slugify(text)
                slug = base
                while slug in occurrences:
                    occurrences[base] += 1
                    slug = "{}-{}".format(base, occurrences[base])
                occurrences[slug] = 0
                self.headings.append((number, len(match.group(1)), text, slug))
                self.anchors.add(slug)
            for anchor in HTML_ID.findall(line):
                self.anchors.add(anchor)

    def links(self):
        """Yield (line number, URL) for every link outside code."""
        for number, line in self.prose:
            visible = CODE_SPAN.sub("", HTML_COMMENT.sub("", line))
            for url in INLINE_LINK.findall(visible):
                yield number, url
            definition = REFERENCE_DEFINITION.match(visible)
            if definition:
                yield number, definition.group(1)
            for url in HTML_LINK.findall(visible):
                yield number, url

    def table_rows(self):
        return sum(1 for _, line in self.prose if TABLE_ROW.match(line))

    def admonitions(self):
        return [match.group(1) for _, line in self.prose for match in [ADMONITION.match(line)] if match]


class Report:
    def __init__(self):
        self.items = []

    def error(self, path, line, message):
        self.items.append(("ERROR", path, line, message))

    def warn(self, path, line, message):
        self.items.append(("WARN", path, line, message))

    @property
    def errors(self):
        return [item for item in self.items if item[0] == "ERROR"]

    def print(self):
        for level, path, line, message in sorted(self.items, key=lambda item: (item[1], item[2], item[0])):
            location = "{}:{}".format(path, line) if line else path
            print("{} {}: {}".format(level, location, message))


class Repository:
    def __init__(self):
        self.files = markdown_files()
        self.cache = {}

    def document(self, path):
        if path not in self.cache:
            self.cache[path] = Document(path)
        return self.cache[path]

    def resolve(self, source, url):
        """Return (target path, fragment) for a relative link, or None for external links."""
        if EXTERNAL.match(url):
            return None
        path_part, _, fragment = url.partition("#")
        if path_part:
            target = posixpath.normpath(posixpath.join(posixpath.dirname(source), unquote(path_part)))
        else:
            target = source
        return target, unquote(fragment)


def check_links(repo, report):
    count = 0
    for path in repo.files:
        document = repo.document(path)
        for line, url in document.links():
            resolved = repo.resolve(path, url)
            if resolved is None:
                continue
            count += 1
            target, fragment = resolved
            if target == ".." or target.startswith("../"):
                report.error(path, line, "link leaves the repository: {}".format(url))
                continue
            if target == RELEASE_CHECKLIST:
                report.error(path, line, "do not link to {}: {}".format(RELEASE_CHECKLIST, url))
            if not exists(target):
                report.error(path, line, "missing link target: {}".format(url))
                continue
            if fragment and target.endswith(".md") and os.path.isfile(os.path.join(ROOT, target)):
                anchors = repo.document(target).anchors
                if fragment not in anchors and fragment.lower() not in anchors:
                    report.error(path, line, "missing anchor: {}".format(url))
    return count


def inline_containers(document):
    """Return (line number, text) for each paragraph, list item, heading, and table cell outside code blocks."""
    containers = []
    start, parts, previous = None, [], None
    for number, raw in document.prose:
        line = BLOCKQUOTE_PREFIX.sub("", raw)
        boundary = (not line.strip() or TABLE_ROW.match(line) or LIST_ITEM.match(line)
                    or ATX_HEADING.match(line) or (previous is not None and number != previous + 1))
        if boundary and parts:
            containers.append((start, " ".join(parts)))
            start, parts = None, []
        previous = number
        if not line.strip():
            continue
        if TABLE_ROW.match(line):
            for cell in CODE_SPAN.sub("", line).split("|"):
                containers.append((number, cell))
            continue
        if start is None:
            start = number
        parts.append(line)
    if parts:
        containers.append((start, " ".join(parts)))
    return containers


def check_tildes(repo, report):
    """Report unescaped tildes that GitHub and the site pair as strikethrough, such as the two in "1~3 and 4~5"."""
    for path in repo.files:
        for line, text in inline_containers(repo.document(path)):
            visible = CODE_SPAN.sub("", HTML_COMMENT.sub("", text))
            if len(UNESCAPED_TILDE.findall(visible)) >= 2:
                report.error(path, line, "two or more unescaped ~ render as strikethrough; write range tildes as \\~")


def load_state(directory, report):
    path = posixpath.join(directory, STATE_FILE)
    if not exists(path):
        return {"version": 1, "files": {}}
    try:
        state = json.loads(read_text(path))
    except ValueError as error:
        report.error(path, 0, "invalid JSON: {}".format(error))
        return None
    if state.get("version") != 1 or not isinstance(state.get("files"), dict):
        report.error(path, 0, "unsupported state format; expected version 1 with a files object")
        return None
    return state


def compared_blocks(document):
    """Return the code blocks that must correspond to the other language, skipping added blocks."""
    return [block for block in document.blocks if block[3] != "added"]


def korean_side(language, source, localized):
    """Return (Korean document, English document) for a localized pair."""
    return (source, localized) if language == "en" else (localized, source)


def command_part(line):
    """Return the part of a code line before a shell comment."""
    match = COMMENT_START.search(line)
    return line[:match.start()] if match else line


def code_line_matches(info, korean, source, localized):
    """Allow translation only where the Korean line has Hangul; keep every other token."""
    if not HANGUL.search(korean):
        return source == localized
    korean_command, source_command, localized_command = (command_part(line) for line in (korean, source, localized))
    if not HANGUL.search(korean_command):
        return source_command.rstrip() == localized_command.rstrip()
    if (info.split() or [""])[0].lower() in FREE_TEXT_BLOCKS:
        return True
    korean_tokens, source_tokens, localized_tokens = (SHELL_TOKEN.findall(line) for line in (
        korean_command, source_command, localized_command))
    if len(source_tokens) != len(localized_tokens) or len(source_tokens) != len(korean_tokens):
        return False
    if len(source_command) - len(source_command.lstrip()) != len(localized_command) - len(localized_command.lstrip()):
        return False
    return all(HANGUL.search(korean_token) or source_token == localized_token
               for korean_token, source_token, localized_token in zip(korean_tokens, source_tokens, localized_tokens))


def check_parity(repo, language, source_path, localized_path, report):
    source = repo.document(source_path)
    localized = repo.document(localized_path)
    korean, english = korean_side(language, source, localized)

    source_levels = [heading[1] for heading in source.headings]
    localized_levels = [heading[1] for heading in localized.headings]
    if source_levels != localized_levels:
        for left, right in zip(source.headings, localized.headings):
            if left[1] != right[1]:
                report.error(localized_path, right[0], "heading level differs from {}:{} ({} vs {})".format(
                    source_path, left[0], right[2], left[2]))
                break
        else:
            report.error(localized_path, 0, "heading count differs: {} in source, {} here".format(
                len(source.headings), len(localized.headings)))

    source_blocks = compared_blocks(source)
    localized_blocks = compared_blocks(localized)
    if len(source_blocks) != len(localized_blocks):
        report.error(localized_path, 0, "code block count differs: {} in source, {} here".format(
            len(source_blocks), len(localized_blocks)))
    else:
        korean_blocks, english_blocks = korean_side(language, source_blocks, localized_blocks)
        for index, (source_block, localized_block) in enumerate(zip(source_blocks, localized_blocks)):
            if source_block[1] != localized_block[1]:
                report.error(localized_path, localized_block[0], "code block info string differs from {}:{}".format(
                    source_path, source_block[0]))
            if "adapted" in (source_block[3], localized_block[3]):
                for english_line in english_blocks[index][2]:
                    if HANGUL.search(english_line[1]):
                        report.error(english.path, english_line[0], "Hangul left in code block")
                continue
            if len(source_block[2]) != len(localized_block[2]):
                report.error(localized_path, localized_block[0], "code block line count differs from {}:{}".format(
                    source_path, source_block[0]))
                continue
            korean_lines = korean_blocks[index][2]
            english_lines = english_blocks[index][2]
            for (source_line, localized_line, korean_line, english_line) in zip(
                    source_block[2], localized_block[2], korean_lines, english_lines):
                if HANGUL.search(english_line[1]):
                    report.error(english.path, english_line[0], "Hangul left in code block")
                if not code_line_matches(source_block[1], korean_line[1], source_line[1], localized_line[1]):
                    report.error(localized_path, localized_line[0], "code line must keep the commands of {}:{}".format(
                        source_path, source_line[0]))

    if source.table_rows() != localized.table_rows():
        report.error(localized_path, 0, "table row count differs: {} in source, {} here".format(
            source.table_rows(), localized.table_rows()))
    if source.admonitions() != localized.admonitions():
        report.error(localized_path, 0, "admonitions differ: {} in source, {} here".format(
            source.admonitions(), localized.admonitions()))
    source_links = sum(1 for _ in source.links())
    localized_links = sum(1 for _ in localized.links())
    if source_links != localized_links:
        report.warn(localized_path, 0, "link count differs: {} in source, {} here".format(source_links, localized_links))

    for number, line in english.prose:
        visible = HTML_COMMENT.sub("", INLINE_LINK.sub("]()", line))
        for allowed in ALLOWED_HANGUL:
            visible = visible.replace(allowed, "")
        if HANGUL.search(visible):
            report.error(english.path, number, "Hangul left in English text")


def check_source_links(repo, directory, source_path, localized_path, require_complete, report):
    """Report links from a localized document to a source document instead of its counterpart."""
    for line, url in repo.document(localized_path).links():
        resolved = repo.resolve(localized_path, url)
        if resolved is None:
            continue
        target = resolved[0]
        if target == source_path or target.startswith(LOCALIZATIONS + "/") or not in_scope(target):
            continue
        counterpart = posixpath.join(directory, target)
        if require_complete:
            report.error(localized_path, line, "link points to the source document {}; link to {}".format(target, counterpart))
        elif exists(counterpart):
            report.warn(localized_path, line, "repoint {} to the localized {}".format(url, counterpart))


def localization_directories():
    base = os.path.join(ROOT, LOCALIZATIONS)
    if not os.path.isdir(base):
        return []
    return sorted(name for name in os.listdir(base) if os.path.isdir(os.path.join(base, name)))


def block_key(block):
    """Return a code block's info string and dedented lines for comparison."""
    return block[1], tuple(textwrap.dedent("\n".join(line for _, line in block[2])).split("\n"))


def check_guide_parity(repo, directory, report):
    """The guide copies lab doc commands verbatim; the localized guide must copy the localized lab docs too."""
    localized_guide = posixpath.join(directory, GUIDE)
    if not exists(GUIDE) or not exists(localized_guide):
        return
    copies = {}
    for lab in repo.files:
        localized_lab = posixpath.join(directory, lab)
        if not LAB_DOC.match(lab) or not exists(localized_lab):
            continue
        source_blocks = compared_blocks(repo.document(lab))
        localized_blocks = compared_blocks(repo.document(localized_lab))
        if len(source_blocks) != len(localized_blocks):
            continue
        for source_block, localized_block in zip(source_blocks, localized_blocks):
            copies.setdefault(block_key(source_block), []).append((lab, source_block[0], block_key(localized_block)))
    source_blocks = compared_blocks(repo.document(GUIDE))
    localized_blocks = compared_blocks(repo.document(localized_guide))
    if len(source_blocks) != len(localized_blocks):
        return
    for source_block, localized_block in zip(source_blocks, localized_blocks):
        matches = copies.get(block_key(source_block))
        if matches and all(match[2] != block_key(localized_block) for match in matches):
            lab, line = matches[0][0], matches[0][1]
            report.error(localized_guide, localized_block[0], "code block must match the localized copy of {}:{}".format(lab, line))


def check_localizations(repo, require_complete, report):
    pairs = 0
    for language in localization_directories():
        directory = posixpath.join(LOCALIZATIONS, language)
        state = load_state(directory, report)
        recorded = state["files"] if state else {}
        prefix = directory + "/"
        localized_files = [path for path in repo.files if path.startswith(prefix)]
        for localized_path in localized_files:
            source_path = localized_path[len(prefix):]
            if not exists(source_path):
                report.error(localized_path, 0, "orphan: the source {} does not exist".format(source_path))
                continue
            pairs += 1
            check_parity(repo, language, source_path, localized_path, report)
            check_source_links(repo, directory, source_path, localized_path, require_complete, report)
            entry = recorded.get(source_path)
            if state is None:
                continue
            if entry is None:
                report.error(localized_path, 0, "no baseline; run --update {}".format(localized_path))
                continue
            if fingerprint(read_text(source_path)) != entry.get("source_sha256"):
                report.error(localized_path, 0, "source {} changed since the baseline; update this file and run --update".format(source_path))
            if fingerprint(read_text(localized_path)) != entry.get("localized_sha256"):
                report.error(localized_path, 0, "changed since the baseline; review it against the source and run --update")
        for source_path in recorded:
            localized_path = posixpath.join(directory, source_path)
            if not exists(source_path) or not exists(localized_path):
                report.error(posixpath.join(directory, STATE_FILE), 0, "stale entry for {}".format(source_path))
        if require_complete:
            for source_path in repo.files:
                if in_scope(source_path) and not exists(posixpath.join(directory, source_path)):
                    report.error(source_path, 0, "no {} localization".format(language))
        check_guide_parity(repo, directory, report)
    return pairs


def origin_ref():
    for ref in ("origin/HEAD", "origin/main"):
        code, _ = git("rev-parse", "--verify", "--quiet", ref)
        if code == 0:
            return ref
    return None


def source_commit(path, text):
    """Return the newest default-branch commit that contains this exact source text, if any."""
    ref = origin_ref()
    if not ref:
        return None
    code, output = git("log", "--format=%H", ref, "--", path)
    if code != 0:
        return None
    for commit in output.decode("utf-8").split():
        code, blob = git("show", "{}:{}".format(commit, path))
        if code == 0 and normalize(blob.decode("utf-8")) == text:
            return commit
    return None


def update(repo, paths, report):
    directories = localization_directories()
    targets = []
    for path in paths:
        path = posixpath.normpath(path)
        if path.startswith(LOCALIZATIONS + "/"):
            parts = path.split("/", 2)
            if len(parts) < 3:
                sys.exit("Not a localized document: {}".format(path))
            targets.append((posixpath.join(LOCALIZATIONS, parts[1]), parts[2]))
        elif len(directories) == 1:
            targets.append((posixpath.join(LOCALIZATIONS, directories[0]), path))
        else:
            sys.exit("Pass the localized path (localizations/<lang>/...) for {}".format(path))

    for directory, source_path in targets:
        localized_path = posixpath.join(directory, source_path)
        if not exists(source_path) or not exists(localized_path):
            sys.exit("Both {} and {} must exist.".format(source_path, localized_path))
        language = directory.split("/")[1]
        check_parity(repo, language, source_path, localized_path, report)
    if report.errors:
        report.print()
        sys.exit("Fix the errors above before recording baselines.")

    for directory, source_path in targets:
        state_path = posixpath.join(directory, STATE_FILE)
        state = load_state(directory, report)
        if state is None:
            report.print()
            sys.exit("Fix {} before recording baselines.".format(state_path))
        source_text = read_text(source_path)
        state["files"][source_path] = {
            "source_commit": source_commit(source_path, source_text),
            "source_sha256": fingerprint(source_text),
            "localized_sha256": fingerprint(read_text(posixpath.join(directory, source_path))),
        }
        state["files"] = dict(sorted(state["files"].items()))
        with open(os.path.join(ROOT, state_path), "w", encoding="utf-8", newline="\n") as handle:
            handle.write(json.dumps(state, ensure_ascii=False, indent=2) + "\n")
        print("Recorded {} in {}".format(source_path, state_path))


def main():
    parser = argparse.ArgumentParser(description="Check Markdown links and document localization.")
    parser.add_argument("--require-complete", action="store_true",
                        help="fail when an in-scope document has no localization or a localized document links to a source document")
    parser.add_argument("--update", nargs="+", metavar="PATH", help="record baselines for these documents")
    args = parser.parse_args()

    repo = Repository()
    report = Report()
    if args.update:
        update(repo, args.update, report)
        return 0

    links = check_links(repo, report)
    check_tildes(repo, report)
    pairs = check_localizations(repo, args.require_complete, report)
    report.print()
    errors = len(report.errors)
    warnings = len(report.items) - errors
    print("Checked {} Markdown files, {} relative links, and {} localized documents: {} errors, {} warnings.".format(
        len(repo.files), links, pairs, errors, warnings))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
