# Setup: from creating the repository to downloading the sample

[Workshop overview](../README.md) | [Next: Workshop guidelines](01-workshop-guidelines.md) | [Troubleshooting](troubleshooting.md)

## Execution environment

Use **PowerShell 7** on Windows and **Bash** or **Zsh** on macOS and Linux. On Windows, a terminal of the GitHub Copilot app opens Windows PowerShell 5.1. Each time you open one, run `pwsh` first, and check that `$PSVersionTable.PSVersion` shows 7.x. If `pwsh` isn't found, install PowerShell 7 with `winget install --id Microsoft.PowerShell --exact --source winget`, and then open a new terminal. In every PowerShell 7 terminal that you use for the labs, also run `[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)`. This makes PowerShell read the UTF-8 output of npm, sbx, aca, and mise correctly when you save it to files. For the full terminal preparation, see "Terminal preparation" in [Start here](guide.md#start-here-get-guidance-from-the-github-copilot-app) of the participant guide.

On Linux, including WSL, sign in and run the workshop as a regular user, not as root, and clone the repository under that user's home folder. On Windows, you can also follow the Linux path in WSL (Ubuntu 24.04 or later): run every command in the WSL shell as a regular Linux user, use the `# zsh/bash` blocks, and clone the repository in the Linux file system (for example, under `~`). In a terminal of the GitHub Copilot app, run `wsl` first.

### Prerequisites

| Tool | Purpose and setup |
| --- | --- |
| [Git](https://git-scm.com/downloads) | Cloning the repository and creating the sample's baseline commit |
| [GitHub CLI](https://cli.github.com/) (`gh`) | Authenticating with GitHub and cloning your personal repository |
| [nvm](https://github.com/nvm-sh/nvm) | Managing Node.js versions. On Windows, use [nvm-windows 2.x](https://github.com/nvm-windows/nvm) |
| [Node.js 24.x](https://nodejs.org/) | Running the sample app. Install it with nvm |
| [Copilot CLI](https://github.com/github/copilot-cli) | The lab on Copilot's built-in sandbox |
| [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) | Authenticating with your personal Azure account and selecting a subscription |
| [ACA CLI](https://sandboxes.azure.com/docs/sandboxes/quickstart/setup-cli) (`aca`) | The Azure Container Apps Sandboxes lab |
| [Docker Sandboxes CLI](https://docs.docker.com/ai/sandboxes/install/) (`sbx`) | The Docker sandbox lab |
| Windows: [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows) | Running the scripts for Windows |

## Create and clone a repository from the template

1. In the [workshop template](https://github.com/devkimchi/github-copilot-sandbox-workshop), select **Use this template > Create a new repository**, or click [![Create a repository from the template on GitHub](https://img.shields.io/badge/GitHub-Create%20repository%20from%20template-2ea44f?style=flat&logo=github&logoColor=white)](https://github.com/new?template_name=github-copilot-sandbox-workshop&template_owner=devkimchi).
2. We recommend your **personal account** as the owner and **Private** as the visibility. Don't select **Include all branches**.
3. In a terminal, sign in with your personal GitHub account and clone the repository that you created. If `gh` isn't installed, install it first: `sudo apt-get update && sudo apt-get install -y gh` on Ubuntu, `brew install gh` on macOS, or `winget install --id GitHub.cli --exact --source winget` on Windows. Replace `<...>` with your account and repository name (for example, `octocat/github-copilot-sandbox-workshop`).

```bash
gh auth login
gh repo clone "<your-account>/<repository-name>"
cd "<repository-name>"
```

> [!NOTE]
> The cloned folder is the **repository root**, and `<REPOSITORY_ROOT>` in the lab docs refers to this folder. The `workspace/` folder inside it is a separate Git repository that holds the lab app. From now on, run commands from the repository root unless the instructions say otherwise. Don't clone or fork the original template directly. A repository created from the template doesn't automatically receive changes from the original.

## Check and install required tools

### Check installation status

From the repository root, run the command for your operating system.

```bash
# zsh/bash
./scripts/check-prerequisites.sh
```

```powershell
# PowerShell
./scripts/check-prerequisites.ps1
```

| Result | Meaning and follow-up |
| --- | --- |
| ![PASS](https://img.shields.io/badge/PASS-green) | The check passed. This doesn't confirm that the app runs or that model requests work |
| ![FAIL](https://img.shields.io/badge/FAIL-red) | Add the missing tool or setting, then run the check again |
| ![WARN](https://img.shields.io/badge/WARN-yellow) | Review the warning, such as a recommended version or an optional tool |
| ![MANUAL](https://img.shields.io/badge/MANUAL-cyan) | An item you check yourself, such as sign-in, licenses, and permissions |
| ![INFO](https://img.shields.io/badge/INFO-blue) | Information for reference |

The check script shows the results in this order: host, core tools, Copilot CLI, Azure Container Apps Sandboxes, Docker Sandboxes, and optional tools for the extended track. The optional tools are Docker and Buildx for [Build your own mixin](04-docker-mixins.md#build-your-own-mixin), and `WARN` there doesn't block the other labs. On Linux, the script also checks the local sandbox packages before the optional tools. Node.js must be 24.x or later. If it's older, the script shows `FAIL` and tells you to install the latest 24.x version with the installation script. On Windows, if the Microsoft Visual C++ Redistributable (x64) is missing, the script shows the `vc-runtime` item as `WARN`. Without this package, `npm run build` in the Copilot CLI lab fails with an `ERR_DLOPEN_FAILED` error, so install the package with the installation script in the next section, "Install missing tools." To install it yourself, download the x64 package from Microsoft's [latest supported Visual C++ Redistributable](https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist) page. On Windows, if `hypervisor-platform` shows `WARN` or `MANUAL`, open **Turn Windows features on or off**, and check that **Windows Hypervisor Platform** or **Hyper-V** is selected. On Windows, if the first line is `[WARN] This terminal runs Windows PowerShell 5.1. The other workshop scripts need PowerShell 7, so run pwsh first.`, you ran the check without running `pwsh` first. The script ran the check in PowerShell 7 for you, so the `powershell7` item shows the PowerShell 7 version, but your terminal still runs Windows PowerShell 5.1, where the other workshop scripts don't run. Run `pwsh` and the other commands in "Terminal preparation" in [Start here](guide.md#start-here-get-guidance-from-the-github-copilot-app) of the participant guide, and then run the check again.

In WSL, tools on the Windows PATH, such as the Windows Azure CLI and Docker Desktop's `docker`, can show as installed. You can run the ACA lab with the Windows Azure CLI. Even with Docker Desktop's WSL integration off, Docker Desktop's `docker` can run the custom mixin build of the extended track in Docker Desktop on Windows.

If needed, check the version of each tool yourself with the following commands. Run the commands one at a time, and type the next command only after the previous one finishes. In WSL, the Windows Azure CLI reads what you type while `az --version` runs, so a command that you type during that time doesn't run.

```bash
git --version
gh --version
nvm --version
node --version
npm --version
copilot --version
az --version
aca --version
sbx --version
pwsh --version    # Windows
```

### Install missing tools

In an interactive terminal, the following script asks for your approval for each item and then installs the tool. Review the downloads and system changes first, and approve only the items you need.

```bash
# zsh/bash
./scripts/install-prerequisites.sh
```

```powershell
# PowerShell
./scripts/install-prerequisites.ps1
```

The script installs the following tools.

| Category | Tools | Installation method |
| --- | --- | --- |
| Windows host | PowerShell 7.x | Installed first with WinGet if PowerShell 7 is missing on Windows |
| Windows host | Microsoft Visual C++ Redistributable (x64) | Installed with WinGet if `vcruntime140.dll` is missing |
| Core tools | Git, GitHub CLI (`gh`) | Windows: WinGet, macOS: Homebrew, Linux: apt (`gh` is the Ubuntu archive version, which can be older. The labs also work with gh 2.46.0) |
| Core tools | nvm, latest Node.js 24.x | Windows: nvm-windows 2.x with WinGet, macOS and Linux: official nvm installation script |
| Copilot CLI | GitHub Copilot CLI | Windows: WinGet, macOS and Linux: official installation script |
| Azure Container Apps Sandboxes | Azure CLI, ACA CLI (`aca`) | Azure CLI: WinGet on Windows, Homebrew on macOS, and the official installation script on Linux. ACA CLI: official installation script |
| Docker Sandboxes | Docker Sandboxes CLI (`sbx`) | Windows: WinGet, macOS: Homebrew, Linux: Docker apt repository |
| Linux local sandbox | bubblewrap, slirp4netns, iptables | apt |

In WSL, Docker's installation script prints `WSL DETECTED`, recommends Docker Desktop for Windows, and waits 20 seconds so that you can press Ctrl+C to stop it. Don't press Ctrl+C. sbx doesn't need Docker Desktop.

In zsh/bash, if `node --version` doesn't print v24.x in your terminal after the installation, nvm isn't loaded in that terminal yet. Close your open terminals and open a new one at the repository root, or run `source ~/.nvm/nvm.sh` in each open terminal.

On Linux, if the check shows `kvm` as `FAIL` (`/dev/kvm exists but is not accessible`), the installation script doesn't fix it. Run `sudo usermod -aG kvm "$USER"`, sign out and back in, and run the check again. In WSL, open new WSL terminals instead of signing out. Terminals that were open before the command don't get the permission, so close them. If you also have to open new terminals for nvm, run this command first so that you open new terminals only once. Docker Sandboxes needs this permission. The Copilot CLI lab runs without it.

### Check authentication and permissions

#### Check GitHub sign-in status

```bash
gh auth status
```

#### Sign in to Azure and check status

If you've already signed in, skip `az login`.

```bash
az login
az account show
```

#### Sign in to GitHub Copilot CLI

If you've already signed in, skip this command.

```bash
copilot login
```

Check your Copilot CLI sign-in status. Run `copilot`. If the folder trust prompt ("Confirm folder trust") appears, select **1. Yes**, which trusts the folder for this session only. Enter `/user show`, check that it prints `Signed in to https://github.com as <your-account>`, and then enter `/exit`. On Linux, including WSL, if no keyring is available, Copilot CLI may not store the token after `copilot login`. It then uses your GitHub CLI sign-in, so keep `gh` signed in.

#### Sign in to Docker Sandboxes

If you've already signed in, skip this command.

```bash
sbx login
```

Check your Docker Sandboxes sign-in status with `sbx ls`. When you're signed in, it lists your sandboxes or prints `No sandboxes found`. If it prints `not signed in to Docker`, run `sbx login`. On Linux, including WSL, if no keychain is available, `sbx login` and `sbx secret set` print `warning: no keychain detected` and store the credentials on disk, protected by file permissions.

#### Sign in to Azure Container Apps Sandboxes

Check the sign-in status of Azure Container Apps Sandboxes. The ACA CLI uses your Azure CLI sign-in.

```bash
aca auth status
```

If the ARM or Data plane item doesn't show ✓, run `aca auth login`, and then run `aca auth status` again. `aca auth login` runs `az login` again, so if you run it, check the selected subscription with `az account show` again.

## Download the sample

Download the sample app to the `workspace` directory.

```bash
# zsh/bash
./scripts/download-sample.sh
```

```powershell
# PowerShell
./scripts/download-sample.ps1
```

In `workspace`, the script creates a standalone Git repository, a baseline commit, and a `baseline` tag. It doesn't connect a remote repository. The script prints a message that starts with `App ready:` only after it checks that all the required files, including `package.json` and `LICENSE`, were extracted. Check the status with the following commands.

```bash
git -C workspace status --short
git -C workspace remote -v
git -C workspace rev-parse --verify baseline
```

## Completion and next steps

### Repository and tools

- [ ] You created a repository from the template under your personal account and cloned it.
- [ ] The tool check shows no `FAIL` items, and Node.js is 24.x or later.
- [ ] You checked your sign-in status in the GitHub CLI with `gh auth status`.
- [ ] You checked your Copilot CLI sign-in with `/user show`.
- [ ] You checked your sign-in and subscription status in the Azure CLI.
- [ ] You checked your Docker Sandboxes sign-in with `sbx ls`.
- [ ] You checked your ACA CLI sign-in with `aca auth status`.

### Sample preparation

- [ ] `workspace/package.json` and `workspace/LICENSE` exist.
- [ ] The `workspace` working tree is clean, the `baseline` tag exists, and there's no remote repository.

When you finish the setup, go to [1. Workshop guidelines](01-workshop-guidelines.md).
