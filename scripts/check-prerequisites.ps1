[CmdletBinding()]
param([switch]$Help)

. (Join-Path $PSScriptRoot 'powershell-bootstrap.ps1')
$bootstrap = Initialize-WorkshopScript -ScriptPath $PSCommandPath -BoundParameters $PSBoundParameters -RemainingArguments $args -DotSourced ($MyInvocation.InvocationName -eq '.')
if ($bootstrap.Handled) { exit $bootstrap.Code }

$script:WorkshopNodeMinimum = [version]'24.0.0'
$script:WorkshopNodeMajor = 24
$script:WorkshopNvmMajor = 2
$script:CheckFailures = 0
$script:CheckContext = 'Windows, PowerShell 7'

function Invoke-ToolProbe {
    param([string]$Name, [string[]]$Arguments = @())
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        return [pscustomobject]@{ Code = 127; Text = "$Name not found" }
    }
    try {
        $global:LASTEXITCODE = 0
        $output = & $Name @Arguments 2>&1 | Out-String
        return [pscustomobject]@{ Code = $LASTEXITCODE; Text = $output.Trim() }
    }
    catch {
        return [pscustomobject]@{ Code = 1; Text = $_.Exception.Message }
    }
}

function Add-Check {
    param([string]$Status, [string]$Id, [string]$Message)
    Write-WorkshopMessage "[$Status] [$script:CheckContext] ${Id}: $Message"
    if ($Status -eq 'FAIL') { $script:CheckFailures++ }
}

function Write-CheckGroup {
    param([string]$Name)
    Write-WorkshopMessage "[INFO] == $Name =="
}

function Get-ToolVersion {
    param([string]$Text)
    if ($Text -match '(\d+\.\d+(\.\d+)?)') { return [version]$Matches[1] }
}

# Keeps a prerelease suffix, such as 1.0.0-preview.5, from the first line of the output.
function Get-FullToolVersion {
    param([string]$Text)
    $line = ($Text -split '\r?\n')[0].Trim()
    if ($line -match '(\d+\.\d+(\.\d+)?(-[0-9A-Za-z.-]+)?)') { return $Matches[1] }
    return $line
}

function Test-MinimumVersion {
    param([string]$Id, [version]$Minimum, [string]$Name, [string[]]$Arguments)
    $probe = Invoke-ToolProbe $Name $Arguments
    if ($probe.Code -ne 0) { Add-Check FAIL $Id $probe.Text; return }
    $version = Get-ToolVersion $probe.Text
    if (-not $version) { Add-Check FAIL $Id "Could not read the version: $(($probe.Text -split "`n")[0])"; return }
    if ($version -ge $Minimum) { Add-Check PASS $Id "$version (>= $Minimum)"; return $version }
    Add-Check FAIL $Id "$version (requires >= $Minimum)"
}

function Update-ProcessPath {
    $paths = foreach ($scope in @('Machine', 'User')) { [Environment]::GetEnvironmentVariable('Path', $scope) }
    $env:Path = (($paths + ($env:Path -split ';')) | Where-Object { $_ } | Select-Object -Unique) -join ';'
}

function Test-WorkshopHost {
    Write-CheckGroup 'Host'
    $build = [Environment]::OSVersion.Version.Build
    if ($build -ge 22000) { Add-Check PASS windows "Windows 11 (build $build)" }
    else { Add-Check FAIL windows "Build $build (requires Windows 11)" }
    $arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture
    if ($arch -eq [Runtime.InteropServices.Architecture]::X64) { Add-Check PASS architecture 'x64' }
    else { Add-Check FAIL architecture "$arch (requires 64-bit Intel or AMD)" }
    if ($PSVersionTable.PSVersion.Major -ge 7) { Add-Check PASS powershell7 "$($PSVersionTable.PSVersion)" }
    else { Add-Check FAIL powershell7 "$($PSVersionTable.PSVersion) (requires PowerShell 7)" }
    $vcRuntime = Join-Path ([Environment]::SystemDirectory) 'vcruntime140.dll'
    if (Test-Path -LiteralPath $vcRuntime -PathType Leaf) { Add-Check PASS vc-runtime 'Microsoft Visual C++ Redistributable (vcruntime140.dll)' }
    else { Add-Check WARN vc-runtime 'vcruntime140.dll not found. npm run build fails with ERR_DLOPEN_FAILED. Run ./scripts/install-prerequisites.ps1 or install the Microsoft Visual C++ Redistributable (x64): https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist' }
    Test-WorkshopHypervisor
}

function Test-WorkshopHypervisor {
    # Win32_OptionalFeature answers in seconds without elevation. In PowerShell 7,
    # Get-WindowsOptionalFeature can wait about two minutes and then fail with "Class not registered".
    $features = [ordered]@{ 'HypervisorPlatform' = 'Windows Hypervisor Platform'; 'Microsoft-Hyper-V-Hypervisor' = 'Hyper-V' }
    $filter = @($features.Keys | ForEach-Object { "Name='$_'" }) -join ' OR '
    Write-Progress -Activity 'Checking prerequisites' -Status 'hypervisor-platform: Querying Windows features'
    try {
        $installed = @(Get-CimInstance -ClassName Win32_OptionalFeature -Filter $filter -OperationTimeoutSec 30 -ErrorAction Stop)
    }
    catch {
        $reason = ($_.Exception.Message -replace '\s+', ' ').Trim().TrimEnd('.')
        Add-Check MANUAL hypervisor-platform "Could not query Windows features ($reason). In 'Turn Windows features on or off', check that Windows Hypervisor Platform or Hyper-V is selected."
        return
    }
    finally { Write-Progress -Activity 'Checking prerequisites' -Completed }
    $enabled = @(foreach ($name in $features.Keys) {
        if ($installed | Where-Object { $_.Name -eq $name -and $_.InstallState -eq 1 }) { $features[$name] }
    })
    if ($enabled) { Add-Check PASS hypervisor-platform "$($enabled -join ' and ') enabled" }
    else { Add-Check WARN hypervisor-platform 'Neither Windows Hypervisor Platform nor Hyper-V is enabled. If sbx can''t start a sandbox, enable Windows Hypervisor Platform in an elevated PowerShell: Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All' }
}

function Test-WorkshopCoreTools {
    Write-CheckGroup 'Core tools'
    $null = Test-MinimumVersion git ([version]'2.0.0') git @('--version')
    $null = Test-MinimumVersion gh ([version]'2.0.0') gh @('--version')
    Add-Check MANUAL gh-auth 'Run gh auth status and confirm you are signed in to your personal GitHub account.'
    $nvm = Invoke-ToolProbe nvm @('version')
    $nvmVersion = if ($nvm.Code -eq 0) { Get-ToolVersion $nvm.Text }
    if ($nvmVersion -and $nvmVersion.Major -eq $script:WorkshopNvmMajor) { Add-Check PASS nvm-windows "$nvmVersion" }
    elseif ($nvmVersion) { Add-Check FAIL nvm-windows "$nvmVersion (requires nvm-windows $script:WorkshopNvmMajor.x)" }
    else { Add-Check FAIL nvm-windows "Not found. The workshop installs Node.js through nvm-windows $script:WorkshopNvmMajor.x." }
    $node = Test-MinimumVersion node $script:WorkshopNodeMinimum node @('--version')
    if (-not $node) {
        Add-Check INFO node-install "Run ./scripts/install-prerequisites.ps1 to install the latest Node.js $script:WorkshopNodeMajor.x with nvm-windows."
    }
    $npm = Invoke-ToolProbe npm @('--version')
    if ($npm.Code -eq 0) { Add-Check PASS npm $npm.Text } else { Add-Check FAIL npm $npm.Text }
}

function Test-WorkshopCopilot {
    Write-CheckGroup 'GitHub Copilot CLI'
    $probe = Invoke-ToolProbe copilot @('--version')
    if ($probe.Code -eq 0) { Add-Check PASS copilot "$(Get-ToolVersion $probe.Text)" } else { Add-Check FAIL copilot $probe.Text }
    Add-Check MANUAL copilot-auth 'Confirm the Copilot license, then sign in with copilot login and check it with /user show in copilot. The Docker and ACA labs also need a fine-grained PAT with Copilot Requests.'
}

function Test-WorkshopDockerSandboxes {
    Write-CheckGroup 'Docker Sandboxes'
    $null = Test-MinimumVersion sbx ([version]'0.45.0') sbx @('--version')
    Add-Check MANUAL sbx-auth 'Run sbx login and check it with sbx ls. Store your fine-grained PAT with sbx secret set copilot (Copilot) and sbx secret set github (git and gh) later, in Step 20 of the participant guide.'
}

function Test-WorkshopAzure {
    Write-CheckGroup 'Azure Container Apps Sandboxes'
    $saved = $env:AZURE_EXTENSION_USE_DYNAMIC_INSTALL
    $env:AZURE_EXTENSION_USE_DYNAMIC_INSTALL = 'no'
    try {
        if (Test-MinimumVersion az ([version]'2.0.0') az @('--version')) {
            $state = Invoke-ToolProbe az @('account', 'show', '--query', 'state', '--output', 'tsv')
            if ($state.Code -eq 0 -and $state.Text -eq 'Enabled') { Add-Check PASS az-login 'Signed in with an enabled subscription' }
            else { Add-Check FAIL az-login "Run az login and select the workshop subscription (exit code $($state.Code))." }
        }
    }
    finally { $env:AZURE_EXTENSION_USE_DYNAMIC_INSTALL = $saved }
    $aca = Invoke-ToolProbe aca @('--version')
    if ($aca.Code -eq 0) { Add-Check PASS aca (Get-FullToolVersion $aca.Text) } else { Add-Check FAIL aca $aca.Text }
    Add-Check MANUAL aca-config 'Step 37 of the participant guide creates the sandbox group and checks it with aca doctor. Until then, don''t run the fix command that aca doctor suggests.'
}

function Test-WorkshopOptional {
    Write-CheckGroup 'Optional (extended track)'
    $docker = Invoke-ToolProbe docker @('--version')
    if ($docker.Code -eq 0) { Add-Check PASS docker "$(Get-ToolVersion $docker.Text)" }
    else { Add-Check WARN docker 'Not found. Optional: without it, sbx builds the custom mixin in its sbx-kit-builder sandbox.' }
    $buildx = Invoke-ToolProbe docker @('buildx', 'version')
    if ($buildx.Code -eq 0) { Add-Check PASS buildx "$(Get-ToolVersion $buildx.Text)" }
    else { Add-Check WARN buildx 'Not found. Optional: sbx builds the custom mixin with Docker and Buildx on HOST, or in its sbx-kit-builder sandbox when HOST has no docker command.' }
    Add-Check INFO docker-note 'Docker Desktop and az containerapp do not replace sbx or aca.'
}

function Invoke-PrerequisiteMain {
    param([switch]$Help)
    if ($Help) { Write-Host './scripts/check-prerequisites.ps1'; return 0 }
    $script:CheckFailures = 0
    # install-prerequisites.ps1 changes the label for its own messages before it runs this check.
    $script:CheckContext = 'Windows, PowerShell 7'
    Update-ProcessPath
    Test-WorkshopHost
    Test-WorkshopCoreTools
    Test-WorkshopCopilot
    Test-WorkshopAzure
    Test-WorkshopDockerSandboxes
    Test-WorkshopOptional
    Write-Host ''
    Write-Host "Required failures: $script:CheckFailures. MANUAL items were not checked automatically."
    if ($script:CheckFailures -eq 0) { return 0 }
    return 1
}

if ($MyInvocation.InvocationName -ne '.') {
    exit (Invoke-PrerequisiteMain -Help:$Help)
}
