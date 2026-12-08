# Selects the language of workshop script messages and evidence templates.
# Dot-source this file from the PowerShell scripts in this repository. Keep it
# ASCII and compatible with Windows PowerShell 5.1, which reads files without a
# byte order mark in the system code page. Korean text uses \u escapes.
#
# The language comes from the first available source:
#   1. the WORKSHOP_LANG environment variable (ko or en)
#   2. the .workshop-lang file in the repository root
#   3. $WORKSHOP_SOURCE_LANG, the language of the source documents
# An invalid value writes a warning in both languages to stderr and uses
# $WORKSHOP_SOURCE_LANG.

# The language of the documents at the repository root. Change it together with
# scripts/workshop-language.sh and the inline fallbacks in standalone scripts.
$script:WORKSHOP_SOURCE_LANG = 'en'

$script:WorkshopRepositoryRoot = Split-Path -Parent $PSScriptRoot

# Header cells of the "Observations by lab step" table in each observation log template.
$script:WorkshopObservationHeaderKo = [regex]::Unescape('| \uc2e4\uc2b5 \ub2e8\uacc4 |')
$script:WorkshopObservationHeaderEn = '| Lab step |'

function Get-WorkshopTrimmedText {
    # Returns a value without a UTF-8 byte order mark and surrounding whitespace, CR and LF.
    param([string]$Value)
    if ($null -eq $Value) { return '' }
    return $Value.Trim().TrimStart([char]0xFEFF).Trim()
}

function ConvertTo-WorkshopLanguage {
    # Returns ko or en for a supported value, case-insensitively, or $null.
    param([string]$Value)
    switch ($Value) {
        'ko' { return 'ko' }
        'en' { return 'en' }
    }
    return $null
}

function Write-WorkshopBilingualError {
    # Writes both language versions of a message to stderr, the given language first.
    param([string]$First, [string]$Ko, [string]$En)
    if ($First -eq 'en') {
        [Console]::Error.WriteLine($En)
        [Console]::Error.WriteLine($Ko)
    }
    else {
        [Console]::Error.WriteLine($Ko)
        [Console]::Error.WriteLine($En)
    }
}

function Resolve-WorkshopLanguage {
    # Returns ko or en: WORKSHOP_LANG, then .workshop-lang, then $WORKSHOP_SOURCE_LANG.
    $value = Get-WorkshopTrimmedText $env:WORKSHOP_LANG
    $originKo = [regex]::Unescape('WORKSHOP_LANG \ud658\uacbd \ubcc0\uc218')
    $originEn = 'the WORKSHOP_LANG environment variable'
    $file = Join-Path $script:WorkshopRepositoryRoot '.workshop-lang'
    if (-not $value -and (Test-Path -LiteralPath $file -PathType Leaf)) {
        try { $value = Get-WorkshopTrimmedText ([IO.File]::ReadAllText($file)) } catch { $value = '' }
        $originKo = [regex]::Unescape('.workshop-lang \ud30c\uc77c')
        $originEn = 'the .workshop-lang file'
    }
    if (-not $value) { return $script:WORKSHOP_SOURCE_LANG }
    $language = ConvertTo-WorkshopLanguage $value
    if ($language) { return $language }
    $ko = [regex]::Unescape('{0}\uc758 \uac12\uc774 \uc62c\ubc14\ub974\uc9c0 \uc54a\uc2b5\ub2c8\ub2e4: {1}. ko \ub610\ub294 en\uc744 \uc9c0\uc815\ud558\uc138\uc694. \uae30\ubcf8 \uc5b8\uc5b4({2})\ub97c \uc0ac\uc6a9\ud569\ub2c8\ub2e4.') -f $originKo, $value, $script:WORKSHOP_SOURCE_LANG
    $en = 'Invalid value in {0}: {1}. Use ko or en. Using the default language ({2}).' -f $originEn, $value, $script:WORKSHOP_SOURCE_LANG
    Write-WorkshopBilingualError $script:WORKSHOP_SOURCE_LANG $ko $en
    return $script:WORKSHOP_SOURCE_LANG
}

$script:WorkshopLanguage = Resolve-WorkshopLanguage

function Get-WorkshopLanguage {
    # Returns ko or en, the language of the workshop scripts.
    return $script:WorkshopLanguage
}

function Get-WorkshopText {
    # Returns the text for the workshop language, or for -Language when it is given.
    param(
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Ko,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$En,
        [string]$Language = $script:WorkshopLanguage
    )
    if ($Language -eq 'en') { return $En }
    return $Ko
}

function Get-WorkshopTemplatePath {
    # Returns the path of an evidence template, relative to the repository root.
    # The source language uses evidence-template/; other languages use localizations/<lang>/.
    param([Parameter(Mandatory = $true)][string]$Name)
    if ($script:WorkshopLanguage -eq $script:WORKSHOP_SOURCE_LANG) { return "evidence-template/$Name" }
    return "localizations/$($script:WorkshopLanguage)/evidence-template/$Name"
}

function Get-WorkshopObservationLanguage {
    # Returns ko or en, the language of an observation log, from the header of its
    # "Observations by lab step" table, or $null when neither header is present.
    param([Parameter(Mandatory = $true)][string]$Path)
    foreach ($line in [IO.File]::ReadAllLines($Path)) {
        if ($line.StartsWith($script:WorkshopObservationHeaderKo, [StringComparison]::Ordinal)) { return 'ko' }
        if ($line.StartsWith($script:WorkshopObservationHeaderEn, [StringComparison]::Ordinal)) { return 'en' }
    }
    return $null
}

function Get-WorkshopObservationLanguageError {
    # Returns, in both languages, that the language of an observation log is unknown.
    param([Parameter(Mandatory = $true)][string]$Path)
    $ko = [regex]::Unescape('\uad00\ucc30\ud45c\uc5d0\uc11c "\uc2e4\uc2b5 \ub2e8\uacc4\ubcc4 \uad00\ucc30" \ud45c\uc758 \uba38\ub9ac\uae00({0} \ub610\ub294 {1})\uc744 \ucc3e\uc9c0 \ubabb\ud574 \uad00\ucc30\ud45c\uc758 \uc5b8\uc5b4\ub97c \uc54c \uc218 \uc5c6\uc2b5\ub2c8\ub2e4: {2}') -f $script:WorkshopObservationHeaderKo, $script:WorkshopObservationHeaderEn, $Path
    $en = 'Could not detect the language of the observation log because the header of its "Observations by lab step" table ({0} or {1}) is missing: {2}' -f $script:WorkshopObservationHeaderEn, $script:WorkshopObservationHeaderKo, $Path
    if ($script:WorkshopLanguage -eq 'en') { return "$en`n$ko" }
    return "$ko`n$en"
}
