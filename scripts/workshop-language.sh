#!/usr/bin/env bash
# Selects the language of workshop script messages and evidence templates.
# Source this file from the Bash scripts in this repository. Keep it compatible
# with Bash 3.2, the default Bash on macOS: no associative arrays, ${x,,} or mapfile.
#
# The language comes from the first available source:
#   1. the WORKSHOP_LANG environment variable (ko or en)
#   2. the .workshop-lang file in the repository root
#   3. WORKSHOP_SOURCE_LANG, the language of the source documents
# An invalid value prints a warning in both languages and uses WORKSHOP_SOURCE_LANG.

# The language of the documents at the repository root. Change it together with
# scripts/workshop-language.ps1 and the inline fallbacks in standalone scripts.
WORKSHOP_SOURCE_LANG='en'

WORKSHOP_REPOSITORY_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"

# Header cells of the "Observations by lab step" table in each observation log template.
WORKSHOP_OBSERVATION_HEADER_KO='| 실습 단계 |'
WORKSHOP_OBSERVATION_HEADER_EN='| Lab step |'

# Prints a value without a UTF-8 byte order mark and surrounding whitespace, CR and LF.
workshop_language_trim() {
  local value="$1"
  value="${value#$'\xef\xbb\xbf'}"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

# Prints ko or en for a supported value, case-insensitively. Returns 1 otherwise.
workshop_language_normalize() {
  case "$1" in
    [Kk][Oo]) printf '%s' ko ;;
    [Ee][Nn]) printf '%s' en ;;
    *) return 1 ;;
  esac
}

# Prints both language versions of a message to stderr, the given language first.
workshop_language_both() {
  if [[ "$1" == en ]]; then
    printf '%s\n%s\n' "$3" "$2" >&2
  else
    printf '%s\n%s\n' "$2" "$3" >&2
  fi
}

# Prints ko or en: WORKSHOP_LANG, then .workshop-lang, then WORKSHOP_SOURCE_LANG.
workshop_language_resolve() {
  local file="$WORKSHOP_REPOSITORY_ROOT/.workshop-lang" value language origin_ko origin_en
  value="$(workshop_language_trim "${WORKSHOP_LANG:-}")"
  origin_ko='WORKSHOP_LANG 환경 변수'
  origin_en='the WORKSHOP_LANG environment variable'
  if [[ -z "$value" && -f "$file" ]]; then
    value="$(workshop_language_trim "$(cat -- "$file" 2> /dev/null)")"
    origin_ko='.workshop-lang 파일'
    origin_en='the .workshop-lang file'
  fi
  if [[ -z "$value" ]]; then
    printf '%s' "$WORKSHOP_SOURCE_LANG"
  elif language="$(workshop_language_normalize "$value")"; then
    printf '%s' "$language"
  else
    workshop_language_both "$WORKSHOP_SOURCE_LANG" \
      "$(printf '%s의 값이 올바르지 않습니다: %s. ko 또는 en을 지정하세요. 기본 언어(%s)를 사용합니다.' "$origin_ko" "$value" "$WORKSHOP_SOURCE_LANG")" \
      "$(printf 'Invalid value in %s: %s. Use ko or en. Using the default language (%s).' "$origin_en" "$value" "$WORKSHOP_SOURCE_LANG")"
    printf '%s' "$WORKSHOP_SOURCE_LANG"
  fi
}

WORKSHOP_LANGUAGE="$(workshop_language_resolve)"

# Prints the text for a language: workshop_text_for <ko|en> '<Korean>' '<English>'.
workshop_text_for() {
  if [[ "$1" == en ]]; then
    printf '%s' "$3"
  else
    printf '%s' "$2"
  fi
}

# Prints the text for the workshop language: workshop_text '<Korean>' '<English>'.
workshop_text() {
  workshop_text_for "$WORKSHOP_LANGUAGE" "$1" "$2"
}

# Prints the path of an evidence template, relative to the repository root.
# The source language uses evidence-template/; other languages use localizations/<lang>/.
workshop_template_path() {
  if [[ "$WORKSHOP_LANGUAGE" == "$WORKSHOP_SOURCE_LANG" ]]; then
    printf 'evidence-template/%s' "$1"
  else
    printf 'localizations/%s/evidence-template/%s' "$WORKSHOP_LANGUAGE" "$1"
  fi
}

# Prints ko or en, the language of an observation log, from the header of its
# "Observations by lab step" table. Returns 1 when neither header is present.
workshop_observation_language() {
  local line
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    case "$line" in
      "$WORKSHOP_OBSERVATION_HEADER_KO"*) printf '%s' ko; return 0 ;;
      "$WORKSHOP_OBSERVATION_HEADER_EN"*) printf '%s' en; return 0 ;;
    esac
  done < "$1"
  return 1
}

# Prints, in both languages, that the language of an observation log is unknown.
workshop_observation_language_error() {
  workshop_language_both "$WORKSHOP_LANGUAGE" \
    "$(printf '관찰표에서 "실습 단계별 관찰" 표의 머리글(%s 또는 %s)을 찾지 못해 관찰표의 언어를 알 수 없습니다: %s' "$WORKSHOP_OBSERVATION_HEADER_KO" "$WORKSHOP_OBSERVATION_HEADER_EN" "$1")" \
    "$(printf 'Could not detect the language of the observation log because the header of its "Observations by lab step" table (%s or %s) is missing: %s' "$WORKSHOP_OBSERVATION_HEADER_EN" "$WORKSHOP_OBSERVATION_HEADER_KO" "$1")"
}
