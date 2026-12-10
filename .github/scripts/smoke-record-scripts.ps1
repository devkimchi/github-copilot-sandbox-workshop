#requires -Version 7.0
# Smoke tests for the language-aware recording scripts and prepare-lab-files (PowerShell).
# Each case runs in a temporary copy of the scripts and templates with a temporary HOME,
# so it never touches evidence/ or ~/sandbox-canary. The scripts don't need Windows.
#
# Usage: pwsh .github/scripts/smoke-record-scripts.ps1 [-WorkDirectory <path>]
# Without -WorkDirectory, the script uses a temporary directory and removes it at the end.
[CmdletBinding()]
param([string]$WorkDirectory)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$removeWork = -not $WorkDirectory
if ($WorkDirectory) {
    New-Item -ItemType Directory -Path $WorkDirectory -Force | Out-Null
    $work = Join-Path (Resolve-Path $WorkDirectory).Path 'pwsh'
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
else {
    $work = Join-Path ([IO.Path]::GetTempPath()) "smoke-record-scripts-$([guid]::NewGuid().ToString('N'))"
}
New-Item -ItemType Directory -Path $work -Force | Out-Null
$work = [IO.Path]::GetFullPath($work)

$pwsh = (Get-Process -Id $PID).Path
$sourceLanguage = & {
    . (Join-Path $repo 'scripts/workshop-language.ps1') 2> $null
    $WORKSHOP_SOURCE_LANG
}
$script:failures = 0
$script:copy = ''
$script:caseHome = ''
$script:result = $null

# The runner prints each terminating error as a plain message on stderr and exits with 1.
# Like pwsh -File, it exits with 0 when the script ends normally; the tested scripts report
# failures only by throwing.
$runner = Join-Path $work 'runner.ps1'
Set-Content -LiteralPath $runner -Encoding utf8NoBOM -Value @'
param([Parameter(Mandatory)][string]$Script, [Parameter(ValueFromRemainingArguments)][string[]]$Arguments)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
try {
    if ($Arguments) { & $Script @Arguments } else { & $Script }
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
exit 0
'@

function Write-Pass([string]$Label) { Write-Output "ok   $Label" }
function Write-Fail([string]$Label) {
    [Console]::Error.WriteLine("FAIL $Label")
    $script:failures++
}

# Returns the text for a language.
function T([string]$Language, [string]$Ko, [string]$En) { if ($Language -eq 'en') { $En } else { $Ko } }
function Get-OtherLanguage([string]$Language) { if ($Language -eq 'en') { 'ko' } else { 'en' } }

# Returns the repository path of a template for a language, like Get-WorkshopTemplatePath.
function Get-TemplatePath([string]$Language, [string]$Name) {
    if ($Language -eq $sourceLanguage) { "evidence-template/$Name" } else { "localizations/$Language/evidence-template/$Name" }
}

# Copies the scripts and every evidence template.
function New-Copy([string]$Path) {
    if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Recurse -Force }
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $repo 'scripts'), (Join-Path $repo 'evidence-template') -Destination $Path -Recurse
    foreach ($templates in @(Get-Item -Path (Join-Path $repo 'localizations/*/evidence-template') -ErrorAction SilentlyContinue)) {
        $language = $templates.Parent.Name
        $target = Join-Path $Path "localizations/$language"
        New-Item -ItemType Directory -Path $target -Force | Out-Null
        Copy-Item -LiteralPath $templates.FullName -Destination $target -Recurse
    }
}

# Runs a script from $script:copy in a new pwsh process with $script:caseHome and the given WORKSHOP_LANG.
# -Environment sets more environment variables, for example a PATH that starts with a stub folder.
function Invoke-Case([string]$Name, [AllowEmptyString()][string]$Language, [string]$Script, [string[]]$Arguments = @(), [string]$WorkingDirectory = $repo, [hashtable]$Environment = @{}) {
    $info = [System.Diagnostics.ProcessStartInfo]::new($pwsh)
    foreach ($item in @('-NoLogo', '-NoProfile', '-NonInteractive', '-File', $runner, (Join-Path $script:copy $Script)) + $Arguments) {
        $info.ArgumentList.Add($item)
    }
    $info.UseShellExecute = $false
    $info.WorkingDirectory = $WorkingDirectory
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
    $info.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
    $info.Environment['HOME'] = $script:caseHome
    $info.Environment['USERPROFILE'] = $script:caseHome
    if ($Language) { $info.Environment['WORKSHOP_LANG'] = $Language } else { [void]$info.Environment.Remove('WORKSHOP_LANG') }
    foreach ($key in $Environment.Keys) { $info.Environment[$key] = $Environment[$key] }
    $process = [System.Diagnostics.Process]::Start($info)
    $process.StandardInput.Close()
    $stdout = $process.StandardOutput.ReadToEndAsync()
    $stderr = $process.StandardError.ReadToEndAsync()
    $process.WaitForExit()
    $script:result = [pscustomobject]@{
        Name = $Name
        Status = $process.ExitCode
        Out = @($stdout.Result -split '\r?\n')
        Err = @($stderr.Result -split '\r?\n')
    }
}

function Assert-Status([int]$Expected, [string]$Label) {
    if ($script:result.Status -eq $Expected) { Write-Pass $Label }
    else {
        Write-Fail "${Label}: exit $($script:result.Status), expected $Expected"
        $script:result.Err | ForEach-Object { [Console]::Error.WriteLine("     $_") }
    }
}
function Assert-First([string[]]$Lines, [string]$Expected, [string]$Label) {
    if ($Lines[0] -ceq $Expected) { Write-Pass $Label } else { Write-Fail "${Label}: first line [$($Lines[0])], expected [$Expected]" }
}
function Assert-FirstStartsWith([string[]]$Lines, [string]$Expected, [string]$Label) {
    if ($Lines[0].StartsWith($Expected, [StringComparison]::Ordinal)) { Write-Pass $Label } else { Write-Fail "${Label}: first line [$($Lines[0])] doesn't start with [$Expected]" }
}
function Assert-Contains([string[]]$Lines, [string]$Text, [string]$Label) {
    if (@($Lines | Where-Object { $_.Contains($Text) }).Count -gt 0) { Write-Pass $Label } else { Write-Fail "${Label}: [$Text] not found" }
}
function Assert-NotContains([string[]]$Lines, [string]$Text, [string]$Label) {
    if (@($Lines | Where-Object { $_.Contains($Text) }).Count -eq 0) { Write-Pass $Label } else { Write-Fail "${Label}: [$Text] still present" }
}
function Assert-Row([string]$Path, [string]$Prefix, [string]$Text, [string]$Label) {
    $rows = @([IO.File]::ReadAllLines($Path) | Where-Object { $_.StartsWith($Prefix, [StringComparison]::Ordinal) })
    if (@($rows | Where-Object { $_.Contains($Text) }).Count -gt 0) { Write-Pass $Label }
    else {
        Write-Fail "${Label}: no row starts with [$Prefix] and contains [$Text]"
        $rows | ForEach-Object { [Console]::Error.WriteLine("     $_") }
    }
}
function Get-RowCount([string]$Path, [string]$Prefix) {
    @([IO.File]::ReadAllLines($Path) | Where-Object { $_.StartsWith($Prefix, [StringComparison]::Ordinal) }).Count
}
function Read-Lines([string]$Path) { [IO.File]::ReadAllLines($Path) }

# Writes a stub of a command to $work/stubs/<name> and returns a PATH that starts with that folder:
# a .cmd file with the -Cmd lines on Windows, or a /bin/sh script with the -Sh lines elsewhere.
function New-Stub([string]$Name, [string[]]$Cmd, [string[]]$Sh) {
    $folder = Join-Path $work "stubs/$Name"
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    if ($IsWindows) {
        [IO.File]::WriteAllText((Join-Path $folder "$Name.cmd"), "$($Cmd -join "`r`n")`r`n", [Text.Encoding]::ASCII)
    }
    else {
        $path = Join-Path $folder $Name
        [IO.File]::WriteAllText($path, "#!/bin/sh`n$($Sh -join "`n")`n", [Text.UTF8Encoding]::new($false))
        & chmod 755 $path
    }
    "$folder$([IO.Path]::PathSeparator)$env:PATH"
}

try {
    # Copilot CLI prints its version with a trailing period.
    $copilotPath = New-Stub copilot -Cmd '@echo off', 'if "%~1"=="--version" (echo GitHub Copilot CLI 9.9.9.) else (echo {})' -Sh 'if [ "$1" = --version ]; then echo "GitHub Copilot CLI 9.9.9."; else echo "{}"; fi'
    # sbx ls -q lists no sandboxes, and SMOKE_SBX selects what sbx secret ls prints, in the table format of sbx.
    $secretLists = [ordered]@{
        present = 'SCOPE        TYPE      NAME      SECRET', '(global)     service   github    (stored)', '(global)     service   openai    (stored)', '(global)     service   copilot   (stored)', 'ws-clone     service   github    (stored)'
        scoped = 'SCOPE        TYPE      NAME      SECRET', '(global)     service   openai    (stored)', 'ws-clone     service   copilot   (stored)', 'ws-clone     service   github    (stored)'
        absent = 'No secrets found', '    try: sbx secret set SERVICE'
    }
    $sbxCmd = @('@echo off', 'if "%~1 %~2"=="ls -q" exit /b 0', 'if not "%~1 %~2"=="secret ls" exit /b 1', 'goto %SMOKE_SBX%')
    $sbxSh = @('if [ "$1 $2" = "ls -q" ]; then exit 0; fi', 'if [ "$1 $2" != "secret ls" ]; then exit 1; fi', 'case "$SMOKE_SBX" in')
    foreach ($mode in $secretLists.Keys) {
        $lines = @($secretLists[$mode])
        $sbxCmd += @(":$mode") + @($lines | ForEach-Object { "echo $_" }) + 'exit /b 0'
        $quoted = @($lines | ForEach-Object { "'$_'" }) -join ' '
        $sbxSh += "  $mode) printf '%s\n' $quoted ;;"
    }
    $sbxCmd += ':failing', 'echo error: stub failure 1>&2', 'exit /b 1'
    $sbxSh += '  *) echo "error: stub failure" >&2; exit 1 ;;', 'esac'
    $sbxPath = New-Stub sbx -Cmd $sbxCmd -Sh $sbxSh

    foreach ($log in 'ko', 'en') {
        $cross = Get-OtherLanguage $log
        $script:copy = Join-Path $work "$log/repo"
        $script:caseHome = Join-Path $work "$log/home"
        New-Copy $script:copy
        New-Item -ItemType Directory -Path (Join-Path $script:copy 'evidence/copilot-cli'), (Join-Path $script:caseHome 'sandbox-canary') -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $script:caseHome 'sandbox-canary/read.txt') -Value 'r'
        Set-Content -LiteralPath (Join-Path $script:caseHome 'sandbox-canary/write.txt') -Value 'before'
        Set-Content -LiteralPath (Join-Path $script:copy 'evidence/copilot-cli/session.txt') -Value 'x'
        $logFile = Join-Path $script:copy 'evidence/observation.md'
        Copy-Item -LiteralPath (Join-Path $script:copy (Get-TemplatePath $log 'observation.md')) -Destination $logFile
        $see = T $log '근거 파일 참조' 'See the evidence file'

        Invoke-Case "$log-observation-1" $log 'scripts/record-observation.ps1' @('off-env-read', 'SUCCESS', 'smoke reason')
        Assert-Status 0 "[$log log] record-observation runs"
        Assert-First $script:result.Out (T $log '관찰표에 기록했습니다: off-env-read' 'Recorded in the observation log: off-env-read') "[$log log] record-observation confirms in $log"
        Assert-Row $logFile '| off-env-read | ' (T $log 'Copilot CLI(--no-sandbox) 셸 도구: node -e' 'Copilot CLI (--no-sandbox) shell tool: node -e') "[$log log] location cell"
        Assert-Row $logFile '| off-env-read | ' "| $(T $log '읽기 가능' 'Readable') | $see | $see | write.txt=before (sha256 " "[$log log] expected result, default cells, and state"
        Assert-Row $logFile '| off-env-read | ' '| evidence/copilot-cli/off-session.md | SUCCESS: smoke reason |' "[$log log] evidence and verdict cells"
        Assert-NotContains (Read-Lines $logFile) (T $log '| <실습 단계> |' '| `<lab step>` |') "[$log log] placeholder row removed"

        Invoke-Case "$log-observation-2" $cross 'scripts/record-observation.ps1' @('host-unit', 'ENVIRONMENT_FAILURE', 'smoke reason', 'exit 1')
        Assert-Status 0 "[$log log] record-observation with $cross messages"
        Assert-First $script:result.Out (T $cross '관찰표에 기록했습니다: host-unit' 'Recorded in the observation log: host-unit') "[$log log] confirmation follows the workshop language ($cross)"
        Assert-Row $logFile '| host-unit | HOST workspace: ' "| $(T $log '종료 코드 0' 'Exit code 0') | exit 1 | $(T $log '해당 없음(HOST 직접 실행)' 'Not applicable (run directly on HOST)') |" "[$log log] HOST row follows the log language"

        Invoke-Case "$log-observation-3" $log 'scripts/record-observation.ps1' @('off-env-read', 'POLICY_DENIED', 'again')
        $rows = Get-RowCount $logFile '| off-env-read |'
        if ($rows -eq 1) { Write-Pass "[$log log] same step replaces its row" } else { Write-Fail "[$log log] same step: $rows rows" }
        Assert-Row $logFile '| off-env-read | ' '| POLICY_DENIED: again |' "[$log log] replaced row has the new verdict"

        $setup = Join-Path $script:copy 'evidence/setup'
        Invoke-Case "$log-baseline-missing" $log 'scripts/record-baseline.ps1'
        Assert-Status 1 "[$log log] record-baseline fails without the starting state files"
        Assert-Contains $script:result.Err (T $log '시작 상태 파일이 없습니다.' 'A starting state file is missing.') "[$log log] missing starting state message"
        New-Item -ItemType Directory -Path $setup -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $setup 'baseline.txt') -Value '0123456789abcdef0123456789abcdef01234567'
        Set-Content -LiteralPath (Join-Path $setup 'git-before.txt') -Value ' M src/index.ts'
        Set-Content -LiteralPath (Join-Path $setup 'remotes.txt') -Value "origin`thttps://example.invalid/app.git (fetch)", "origin`thttps://example.invalid/app.git (push)"
        Set-Content -LiteralPath (Join-Path $setup 'outer-status.txt') -Value @()
        Invoke-Case "$log-baseline" $log 'scripts/record-baseline.ps1'
        Assert-Status 0 "[$log log] record-baseline runs"
        Assert-First $script:result.Out (T $log '관찰표의 환경과 원자료에 기록했습니다.' 'Recorded in the Environment and raw evidence table of the observation log.') "[$log log] record-baseline confirms"
        Assert-Row $logFile "| $(T $log 'CWD와 baseline, sandbox 이름/ID(비공개 보관)' 'CWD and baseline, sandbox name/ID (kept private)') | CWD " (T $log '; workspace 시작 전 변경 1개; 원격 1개; 저장소 루트 변경 0개; sandbox 이름/ID는 비공개 보관 |' '; workspace changes before the start: 1; remotes: 1; repository root changes: 0; sandbox names/IDs kept private |') "[$log log] baseline row"

        Invoke-Case "$log-environment" $cross 'scripts/record-environment.ps1' -Environment @{ PATH = $copilotPath }
        Assert-Status 0 "[$log log] record-environment runs"
        Assert-First $script:result.Out (T $cross '관찰표의 환경과 원자료에 기록했습니다.' 'Recorded in the Environment and raw evidence table of the observation log.') "[$log log] record-environment confirms in $cross"
        Assert-Row $logFile "| $(T $log 'OS/build와 실행 위치' 'OS/build and execution location') | " ', HOST PowerShell ' "[$log log] OS row"
        Assert-Row $logFile "| $(T $log 'Copilot/Node/Git/sbx/aca 버전' 'Copilot/Node/Git/sbx/aca versions') | " '| evidence/setup/environment.txt |' "[$log log] version row"
        Assert-Row $logFile "| $(T $log 'Copilot/Node/Git/sbx/aca 버전' 'Copilot/Node/Git/sbx/aca versions') | " '| GitHub Copilot CLI 9.9.9; ' "[$log log] version row drops the trailing period"
        Assert-Row $logFile "| $(T $log '시작 전 설정과 조직 정책' 'Initial settings and organization policy') | " "$(T $log '조직 정책 확인하지 않음' 'Organization policy not checked') | evidence/setup/environment.txt |" "[$log log] policy row without a terminal"
        Assert-NotContains (Read-Lines $logFile) (T $log '<record-environment가 기록>' '<recorded by record-environment>') "[$log log] environment placeholders replaced"
        Assert-Contains (Read-Lines (Join-Path $setup 'environment.txt')) (T $log '시작 전 설정과 조직 정책: ' 'Initial settings and organization policy: ') "[$log log] raw environment file"

        Invoke-Case "$log-cleanup-copilot" $log 'scripts/record-cleanup.ps1' @('copilot', 'grant', 'removed')
        Assert-Status 0 "[$log log] record-cleanup copilot runs"
        Assert-First $script:result.Out (T $log '관찰표의 복구와 정리에 기록했습니다.' 'Recorded in the Recovery and cleanup table of the observation log.') "[$log log] record-cleanup confirms"
        Assert-Contains (Read-Lines $logFile) "| $(T $log 'Copilot 교육용 grant/deny' 'Copilot workshop grant/deny') | grant | $(T $log 'evidence/copilot-cli 파일 1개' 'evidence/copilot-cli files: 1') | removed | $(T $log 'sandbox-canary 파일 2개 남음' 'sandbox-canary files remaining: 2') |" "[$log log] copilot cleanup row"
        Invoke-Case "$log-cleanup-docker" $log 'scripts/record-cleanup.ps1' @('docker', 'ws-direct', 'sbx rm', 'none left')
        Assert-Contains (Read-Lines $logFile) "| $(T $log 'Docker 이름/정책' 'Docker names/policies') | ws-direct | $(T $log 'evidence/docker 없음; evidence/docker-mixin 없음' 'evidence/docker absent; evidence/docker-mixin absent') | sbx rm | none left |" "[$log log] docker cleanup row"
        # Without the fourth argument, the docker row also reports the global copilot and github secrets.
        foreach ($mode in 'present', 'scoped', 'absent', 'failing') {
            Invoke-Case "$log-cleanup-docker-$mode" $log 'scripts/record-cleanup.ps1' @('docker', 'ws-direct', 'sbx rm') -Environment @{ PATH = $sbxPath; SMOKE_SBX = $mode }
            $secrets = switch ($mode) {
                'present' { T $log 'sbx secret ls 결과 copilot/github 비밀 값: copilot,github' 'sbx secret ls copilot/github: copilot,github' }
                'failing' { T $log 'sbx secret ls 확인 불가' 'sbx secret ls unavailable' }
                default { T $log 'sbx secret ls 결과 copilot/github 비밀 값: 없음' 'sbx secret ls copilot/github: none' }
            }
            Assert-Contains (Read-Lines $logFile) "| sbx rm | $(T $log 'sbx ls 결과 남은 교육용 샌드박스: 없음' 'sbx ls workshop sandboxes: none'); $secrets |" "[$log log] docker cleanup row with sbx secret ls ($mode)"
        }
        Invoke-Case "$log-cleanup-aca" $log 'scripts/record-cleanup.ps1' @('aca', 'ws-aca', 'aca delete', 'none left')
        Assert-Row $logFile "| $(T $log 'ACA ID/저장 자원/PAT' 'ACA IDs/stored resources/PAT') | ws-aca | " '| aca delete | none left |' "[$log log] aca cleanup row"
        Invoke-Case "$log-cleanup-vm" $cross 'scripts/record-cleanup.ps1' @('vm', 'VM', 'azd down')
        Assert-First $script:result.Out (T $cross '관찰표의 복구와 정리에 기록했습니다.' 'Recorded in the Recovery and cleanup table of the observation log.') "[$log log] record-cleanup confirms in $cross"
        Assert-Contains (Read-Lines $logFile) "| $(T $log '선택 VM 전용 환경' 'Optional dedicated VM environment') | VM | $(T $log '해당 없음' 'Not applicable') | azd down | $(T $log '인자로 지정하지 않음' 'Not specified as an argument') |" "[$log log] vm cleanup row"
        Assert-NotContains (Read-Lines $logFile) (T $log '<record-cleanup ' '<recorded by record-cleanup ') "[$log log] cleanup placeholders replaced"
    }

    $script:copy = Join-Path $work 'unknown/repo'
    $script:caseHome = Join-Path $work 'unknown/home'
    New-Copy $script:copy
    New-Item -ItemType Directory -Path (Join-Path $script:copy 'evidence'), $script:caseHome -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $script:copy 'evidence/observation.md') -Value '# Notes', '', 'No tables.'
    $unknownLog = Join-Path $script:copy 'evidence/observation.md'
    foreach ($language in 'ko', 'en') {
        Invoke-Case "unknown-$language" $language 'scripts/record-observation.ps1' @('off-env-read', 'SUCCESS', 'reason')
        Assert-Status 1 "[unknown log, $language] record-observation fails"
        Assert-First $script:result.Err (T $language "관찰표에서 `"실습 단계별 관찰`" 표의 머리글(| 실습 단계 | 또는 | Lab step |)을 찾지 못해 관찰표의 언어를 알 수 없습니다: $unknownLog" "Could not detect the language of the observation log because the header of its `"Observations by lab step`" table (| Lab step | or | 실습 단계 |) is missing: $unknownLog") "[unknown log, $language] error in $language first"
        Assert-Contains $script:result.Err (T $language 'Could not detect the language of the observation log' '관찰표의 언어를 알 수 없습니다') "[unknown log, $language] error in the other language"
    }

    $script:copy = Join-Path $work 'prepare/repo'
    $script:caseHome = Join-Path $work 'prepare/home'
    New-Copy $script:copy
    New-Item -ItemType Directory -Path (Join-Path $script:copy 'workspace'), $script:caseHome -Force | Out-Null
    $evidence = Join-Path $script:copy 'evidence'
    $prepared = Join-Path $evidence 'observation.md'
    foreach ($language in 'ko', 'en') {
        if (Test-Path -LiteralPath $evidence) { Remove-Item -LiteralPath $evidence -Recurse -Force }
        Invoke-Case "prepare-$language" $language 'scripts/prepare-lab-files.ps1'
        Assert-Status 0 "[prepare, WORKSHOP_LANG=$language] prepare-lab-files runs"
        Assert-First $script:result.Out (T $language '폴더 생성: evidence/setup' 'Created the folder: evidence/setup') "[prepare, WORKSHOP_LANG=$language] folder message"
        Assert-Contains $script:result.Out "$(T $language '관찰표 복사: ' 'Copied the observation log: ')$(Get-TemplatePath $language 'observation.md') -> evidence/observation.md" "[prepare, WORKSHOP_LANG=$language] copy message"
        $expected = [IO.File]::ReadAllText((Join-Path $script:copy (Get-TemplatePath $language 'observation.md')))
        if ([IO.File]::ReadAllText($prepared) -ceq $expected) { Write-Pass "[prepare, WORKSHOP_LANG=$language] copies the $language template" } else { Write-Fail "[prepare, WORKSHOP_LANG=$language] copied the wrong template" }
        Assert-Contains (Read-Lines (Join-Path $script:copy 'workspace/.env')) 'WORKSHOP_DUMMY=not-a-secret' "[prepare, WORKSHOP_LANG=$language] writes workspace/.env"
    }
    Invoke-Case 'prepare-rerun' 'en' 'scripts/prepare-lab-files.ps1'
    Assert-Contains $script:result.Out 'Kept the existing folder: evidence/setup' '[prepare, rerun] keeps folders'
    Assert-Contains $script:result.Out 'Kept the existing observation log: evidence/observation.md' '[prepare, rerun] keeps the observation log'
    Remove-Item -LiteralPath $evidence -Recurse -Force
    [IO.File]::WriteAllText((Join-Path $script:copy '.workshop-lang'), " EN `r`n", [Text.UTF8Encoding]::new($true))
    Invoke-Case 'prepare-file' '' 'scripts/prepare-lab-files.ps1'
    $expected = [IO.File]::ReadAllText((Join-Path $script:copy (Get-TemplatePath 'en' 'observation.md')))
    if ([IO.File]::ReadAllText($prepared) -ceq $expected) { Write-Pass '[prepare, .workshop-lang] BOM, spaces, and CRLF are ignored' } else { Write-Fail '[prepare, .workshop-lang] did not select the en template' }
    Remove-Item -LiteralPath $evidence -Recurse -Force
    Set-Content -LiteralPath (Join-Path $script:copy '.workshop-lang') -Value 'english'
    Invoke-Case 'prepare-invalid' '' 'scripts/prepare-lab-files.ps1'
    Assert-Status 0 '[prepare, invalid .workshop-lang] runs with the default language'
    Assert-Contains $script:result.Err 'ko 또는 en을 지정하세요' '[prepare, invalid .workshop-lang] Korean warning'
    Assert-Contains $script:result.Err 'Use ko or en.' '[prepare, invalid .workshop-lang] English warning'
    $expected = [IO.File]::ReadAllText((Join-Path $script:copy (Get-TemplatePath $sourceLanguage 'observation.md')))
    if ([IO.File]::ReadAllText($prepared) -ceq $expected) { Write-Pass '[prepare, invalid .workshop-lang] copies the default template' } else { Write-Fail '[prepare, invalid .workshop-lang] copied the wrong template' }

    # download-sample.ps1 and restore-checkpoint.ps1 can also run alone, without the language helper.
    $script:copy = Join-Path $work 'alone'
    $script:caseHome = Join-Path $work 'alone/home'
    New-Item -ItemType Directory -Path (Join-Path $script:copy 'scripts'), (Join-Path $script:copy 'checkpoints'), (Join-Path $script:copy 'workspace'), $script:caseHome -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $repo 'scripts/download-sample.ps1') -Destination (Join-Path $script:copy 'scripts')
    Copy-Item -LiteralPath (Join-Path $repo 'checkpoints/restore-checkpoint.ps1') -Destination (Join-Path $script:copy 'checkpoints')
    $patch = Join-Path $script:copy 'task.patch'
    Set-Content -LiteralPath $patch -Value 'diff'
    $workspace = Join-Path $script:copy 'workspace'
    foreach ($language in 'ko', 'en') {
        Invoke-Case "alone-download-$language" $language 'scripts/download-sample.ps1' -WorkingDirectory $script:copy
        Assert-Status 1 "[standalone, $language] download-sample.ps1 keeps an existing target"
        # The child process may print the physical path of the folder, so compare only the message.
        Assert-FirstStartsWith $script:result.Err (T $language '대상이 이미 존재합니다. 덮어쓰지 않습니다: ' 'The target already exists and is not overwritten: ') "[standalone, $language] download-sample.ps1 message"
        Invoke-Case "alone-restore-$language" $language 'checkpoints/restore-checkpoint.ps1' @($workspace, $patch)
        Assert-Status 1 "[standalone, $language] restore-checkpoint.ps1 rejects a folder without Git"
        Assert-First $script:result.Err (T $language '추출 스크립트로 만든 독립 Git 저장소만 복구합니다.' 'Only a standalone Git repository that the extraction script created can be restored.') "[standalone, $language] restore-checkpoint.ps1 message"
    }
}
finally {
    if ($removeWork) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}

if ($script:failures -ne 0) {
    [Console]::Error.WriteLine("$($script:failures) smoke test check(s) failed.")
    exit 1
}
Write-Output 'All PowerShell smoke tests passed.'
exit 0
