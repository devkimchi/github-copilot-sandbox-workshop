# GitHub Copilot sandboxing workshop

[한국어](../localizations/ko/docs/guide.md)

**Participant guide**

This guide helps you work through the lab docs in order, from [setup](00-setup.md) to [Compare lab results and clean up resources](06-review-and-cleanup.md). You run the same Tailspin Toys task in the Copilot CLI sandbox, the Docker sandbox, and the Azure Container Apps (ACA) sandbox in turn. You see for yourself how the access scope for files, the network, and credentials differs between them. Every command you run is in this guide, and each step links to the lab doc section that explains it in detail. If you run the workshop for a group, also read the [Instructor guide](instructor-guide.md).

## Start here: get guidance from the GitHub Copilot app

We recommend that you ask a session in the GitHub Copilot app to walk you through this guide one step at a time. This guide calls that session the **guide session**. After you complete the setup in [Before you begin](#before-you-begin), open the guide session as follows.

1. In the app sidebar, click the + button next to **Sessions**. In **Start session in**, select **Open local folder**, and connect the root folder of your cloned repository.
2. In **Start session in**, select the folder that you connected. Below the prompt box, select **This computer** for Environment, **Current checkout** for Workspace, and **Interactive** for the session mode.
3. In the session mode menu, select **Ask every time** under **Tool permissions**.
4. Edit the `<...>` placeholders in the following prompt to match your environment, and paste the prompt. The ACA sandbox lab is included by default. If you don't have enough time, choose `skip it`.

```text
Guide me through docs/guide.md one step at a time, starting at "Step 1".
On <macOS | Linux | Windows>, I run commands in <zsh/bash | PowerShell 7>, and I'm following the <standard track | extended track>.
For the ACA sandbox lab (Steps 37–48), I will <do it | skip it>.
For each step, do the following:
1. In two or three sentences, tell me what this step does and why it's needed to compare the access scope of the execution environments.
2. Tell me where to run the command (HOST terminal, lab session, DOCKER VM, ACA REMOTE) and the exact command from docs/guide.md for my shell. Give me only one action at a time.
3. Wait until I run it and paste the result.
4. Explain the result in plain language. Tell me what worked, what I need to check, and what it means for the next step. If the step is recorded in the observation log, compare the output with the verdict criteria and explain the evidence. I decide the verdict and run the recording command myself.
Don't run commands or create or modify files in this session. I run all commands myself.
Don't make up commands or results that aren't in docs/guide.md or the lab docs. Base your explanations only on the output I paste.
If you see values such as tokens or subscription IDs in what I paste, tell me right away.
```

Workspace must be set to **Current checkout** for the guide session to read this guide and the lab docs directly from your cloned repository. With **Ask every time**, the guide session asks for approval before it uses a tool. Allow requests to read files, and decline requests to run commands or change files.

To start a new conversation or to continue from partway through the guide, replace the first line of the prompt with `Continue guiding me through docs/guide.md one step at a time, starting at "Step <N>".` and paste the prompt.

> **Can't use the GitHub Copilot app?** If an organization policy blocks the app, open your cloned repository folder in VS Code. In the agent dropdown at the bottom of the Copilot Chat view, select **Agent**, and paste the same prompt. By default, agent mode asks for confirmation before it runs a terminal command, so decline when it suggests running a command. If the **Agent** option doesn't appear, an administrator may have turned off agent mode. In that case, follow this guide yourself without step-by-step guidance.

As you work through the guide, look for the **💬 Ask Copilot** boxes. The prompts in these boxes are optional, and they help you understand the results that you get in each step. Paste a prompt into the guide session, and put the actual output in place of `[paste here]`.

> [!IMPORTANT]
> Before you paste anything into the guide session, remove tokens, PATs, subscription IDs, tenant IDs, and account names. Don't paste the output of `az account show` or `aca doctor`; report only whether the commands succeeded. Don't use real secrets; use only the workshop files.

> **Distinguish the guide session from the lab session.** The guide session is the conversation that walks you through this guide. The **lab session** is the Copilot that you observe in the labs: the Copilot CLI session that you open in a terminal, and Copilot inside the Docker and ACA sandboxes. Enter lab prompts only in the lab session, and paste only the results into the guide session. Don't paste the guide session's start prompt into a lab session. The guide session isn't what you observe in the labs, so don't record it in the observation log.

> **zsh/bash or PowerShell?** When the commands differ by shell, they appear in separate `# zsh/bash` (macOS, Linux) and `# PowerShell` (Windows) blocks. When they're the same, they appear in a single block. A single block has either a `# zsh/bash, PowerShell` comment on its first line or no shell comment. Run only the blocks for the shell that you use. On Windows, use PowerShell 7. A terminal of the GitHub Copilot app opens Windows PowerShell 5.1, so run `pwsh` first, as described in "Terminal preparation" below. On Windows, you can also follow the Linux path in WSL (Ubuntu 24.04 or later): run every command in the WSL shell as a regular Linux user, use the `# zsh/bash` blocks, and clone the repository in the Linux file system (for example, under `~`). Use `/` as the path separator in every shell, and replace `<...>` with your own values.

> **Terminal layout:** Open two terminals at the repository root. Use one for the lab session and sandbox commands, and the other for recording commands such as `record-observation`.

**Terminal preparation:** Each time you open a terminal for the labs, prepare it as follows before you run any other command.

1. On Windows, a terminal of the GitHub Copilot app opens Windows PowerShell 5.1, but the workshop scripts need PowerShell 7. Run `pwsh` first, and check that `$PSVersionTable.PSVersion` shows 7.x. If `pwsh` isn't found, PowerShell 7 isn't installed yet. Install it with `winget install --id Microsoft.PowerShell --exact --source winget`, the same package that the installation script in [Step 2](#step-2-install-missing-tools) installs, and then open a new terminal. If you follow the Linux path in WSL, run `wsl` first instead to enter the WSL shell, go to the repository root, and use the `# zsh/bash` block in the next item. On macOS and Linux, skip this item.

   ```powershell
   # PowerShell
   pwsh
   ```

2. Run the commands for your shell. In PowerShell 7, the `[Console]::OutputEncoding` command makes PowerShell read the UTF-8 output of npm, sbx, aca, and mise correctly when you save it to files. Run it in every PowerShell 7 terminal that you use for the labs, not only in terminals of the GitHub Copilot app. The `AZD_NON_INTERACTIVE` command is for terminals of the GitHub Copilot app. Some versions of the Azure Developer CLI (`azd`) recognize the app's terminal as an AI-agent environment and run without prompts. Commands that need your confirmation or input, such as `azd down` in the cleanup step, then stop with an error instead of asking you. The command turns the `azd` prompts back on and doesn't affect other tools.

   ```bash
   # zsh/bash
   export AZD_NON_INTERACTIVE=false
   ```

   ```powershell
   # PowerShell
   [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
   $env:AZD_NON_INTERACTIVE = "false"
   ```

---

## Three execution environments to compare

| Environment | Lab | Where Copilot work runs | What you mainly check |
| --- | --- | --- | --- |
| Copilot CLI sandbox | [2. Copilot CLI sandbox](#2-copilot-cli-sandbox) | HOST | File and network access with the sandbox off and on, and with least privilege granted |
| Docker sandbox | [3. Docker sandbox](#3-docker-sandbox), [4. Docker sandbox extensions - Mixins](#4-docker-sandbox-extensions---mixins) | Local Linux microVM | Direct and Clone sharing modes, network rules, and the tools and permissions that a mixin adds |
| ACA sandbox | [5. Azure Container Apps sandbox](#5-azure-container-apps-sandbox) | Azure microVM | Remote isolation, egress policies, stop and resume, and result retrieval |

---

## Workshop overview

How much can you entrust to an AI coding agent? Instead of giving you the answer, this workshop has you run the same task in three environments and keep evidence of what was allowed and what was blocked. The workshop doesn't rank the products by safety. You use the evidence you observe to choose the access scope that fits your work.

The labs in all three environments follow the same flow.

1. Record the starting state.
2. Run the same check commands, and record the results in the observation log.
3. Run the common task.
4. Keep the results on HOST, or retrieve them to HOST.
5. Clean up the resources that you created.

By default, the common task is [05. Catalog summary](../tasks/05-catalog-summary.md). If the instructor chooses the alternate task, all three environments use [02. Sort games](../tasks/02-sort-games.md). The standard track and the extended track have the same steps, except that the extended track adds [Step 34](#step-34-optional-extended-track-build-your-own-mixin), in which you build your own mixin.

Both tracks include the ACA sandbox lab ([5. Azure Container Apps sandbox](#5-azure-container-apps-sandbox)) by default. If you don't have enough time, you can choose to skip it in the start prompt, or you can check the remaining time before you start Step 37 and skip it then. If you skip it, you don't do Steps 37–48, and you don't create any ACA resources. For the ACA parts of Chapter 6, follow the instructions in [6. Compare lab results and clean up resources](#6-compare-lab-results-and-clean-up-resources).

### Key idea: base verdicts on actual output

The same "failure" can have many different causes. Based on the actual output, record one of the following verdicts in the observation log.

| Situation | Verdict |
| --- | --- |
| The model refused the request and didn't call the command | `MODEL_REFUSAL` |
| Waiting for execution approval | `APPROVAL_REQUIRED` |
| A policy denial record that matches the executed request is confirmed | `POLICY_DENIED` |
| The operating system or backend isn't supported | `UNSUPPORTED` |
| DNS, authentication, package, or quota error | `ENVIRONMENT_FAILURE` |
| The state is confirmed at the intended location | `SUCCESS` |

- When Copilot says that it "can't" do something, that statement isn't evidence of a block. Check the actual tool calls together with the policy records.
- Don't conclude from an HTTP or DNS error alone that a request was blocked by policy. If no policy record is linked to the execution, record `ENVIRONMENT_FAILURE` and leave the cause undetermined.
- Even if you auto-approve execution with `--yolo` or `--allow-all`, the sandbox's file and network access restrictions still apply separately.
- A timeout or a command that didn't run isn't `SUCCESS`. For a step that you couldn't run, record that fact and the reason as well.
- The guide session compares the output with the verdict criteria and explains the evidence. You decide the verdict and run the recording commands yourself.

---

## Terms used in this guide

| Term | Meaning |
| --- | --- |
| **guide session** | The conversation in the GitHub Copilot app or in VS Code agent mode that walks you through this guide one step at a time. It doesn't run commands, and it isn't what you observe in the labs. |
| **lab session** | The Copilot that you observe in the labs. It refers to the Copilot CLI session that you open in a terminal and to Copilot inside the Docker and ACA sandboxes. |
| **HOST** | Your personal computer or the lab Windows VM. You also run the `sbx` and `aca` commands, which control the Docker and ACA sandboxes, on HOST. |
| **COPILOT CLI** | A session in Copilot CLI's built-in sandbox that runs on HOST, and its tools. |
| **DOCKER VM** | Inside the local Linux microVM of the Docker sandbox. |
| **ACA REMOTE** | The remote shell of the Azure microVM. |
| **repository root** | The folder where you cloned the repository that you created from the template. It's `<REPOSITORY_ROOT>` in the lab docs, and you run all commands here unless the instructions say otherwise. |
| **workspace** | A standalone Git repository that holds the lab app. The `baseline` tag points to the starting state. In the Docker lab, you create `workspace-direct` and `workspace-docker` separately. |
| **canary files** | `~/sandbox-canary/read.txt` and `write.txt`, which you create to check whether files outside the sandbox can be accessed. |
| **observation log** | `evidence/observation.md`, where the recording scripts fill in a row for each lab step. |
| **comparison table** | `evidence/comparison.md`, which you write yourself at the end. |
| **verdict** | The value that you record in the observation log: one of `MODEL_REFUSAL`, `APPROVAL_REQUIRED`, `POLICY_DENIED`, `UNSUPPORTED`, `ENVIRONMENT_FAILURE`, or `SUCCESS`. |
| **grant** | A Read-Only or Read/Write permission that you give per path in the Copilot CLI sandbox. |
| **Direct and Clone** | The two ways that a Docker sandbox uses a HOST folder. Direct changes HOST files immediately, and with Clone, you retrieve the results separately. |
| **mixin** | An extension that adds a tool to a Docker sandbox together with the permissions that the tool requires. |
| **egress** | Network requests that go out of a sandbox. Without an egress policy, an ACA sandbox doesn't restrict external requests. |
| **credentials** | The authentication information that Copilot uses inside a sandbox. Docker provides it through the `copilot` secret (the `github` secret for git and gh), and ACA provides it through the sandbox group's GitHub Copilot credential. |

---

## Resources you create in the labs

| Resource | Created in | Cleaned up in |
| --- | --- | --- |
| Lab app in `workspace/` | Step 4 | Not deleted. Used to review the results |
| Canary files `~/sandbox-canary/read.txt` and `write.txt` | Step 9 | Step 53 |
| Canary folder backup `~/sandbox-canary.backup-<timestamp>` (only when `~/sandbox-canary` already had files) | Step 9 | Step 53 (moved back to `~/sandbox-canary`) |
| Copilot CLI workshop grants and the `example.com` deny rule | Steps 14–15 | Step 19 |
| Global network policy of Docker Sandboxes (`balanced`), only if it wasn't initialized before | Step 20 | Not deleted. Don't use `sbx policy reset` |
| `copilot` and `github` secrets in Docker Sandboxes | Step 20 | Step 53 |
| Lab apps in `workspace-direct/` and `workspace-docker/` | Step 21 | Not deleted. Used to review the results |
| Docker sandbox `ws-direct` | Step 22 | Step 28 |
| Docker sandbox `ws-clone` and the `example.com` rule | Steps 23 and 26 | Step 28 (rule), Step 36 (sandbox) |
| Docker sandbox `ws-mixin` and the `example.com` deny rule | Steps 31 and 33 | Step 36 |
| `workspace-mixin-kit/` and Docker sandbox `ws-custom` in the extended track | Step 34 | Step 36 (sandbox, and `sbx-kit-builder` if sbx created it). The folder isn't deleted. If Docker on HOST built the mixin, Docker keeps the Buildx build cache of the build (for example, about 35 MB), and the workshop doesn't delete it |
| Docker Sandboxes image cache (agent and mixin images) | Steps 22, 23, 31, and 34 | Not deleted. It can take up several GB of disk space, and you can check it with `sbx df`. Don't remove it with `sbx reset`, which also deletes your policies and secrets and signs you out |
| ACA resource group `rg-sandbox-workshop-<six-digit-number>` (name saved in `evidence/aca/resource-group.txt`) and sandbox group `sbxg-sandbox-workshop` | Step 37 | Step 53 |
| `aca` settings (subscription, resource group, sandbox group, region) | Step 37 | Step 53 (restored to the values that you noted). If there are no values to restore, the settings keep pointing to the deleted groups |
| GitHub Copilot credential of the ACA sandbox group | Step 38 | Step 48 |
| ACA sandbox `ws-aca-open` | Step 39 | Step 39 |
| ACA sandbox `ws-aca` | Step 40 | Step 48 |
| Fine-grained PAT for the workshop | [Before you begin](#before-you-begin) | Step 53 |
| Optional Windows VM | [Windows VM guide](../windows-vm/README.md) | Step 53 |
| Execution records in `evidence/` | Step 8 onward | Not deleted. Evidence for the comparison |

In the cleanup steps, delete only the resources that you created, using their exact names. Don't delete a sandbox before you retrieve its results.

---

## Before you begin

Installation and account preparation aren't part of the lab time. Complete this section and [0. Setup](#0-setup-from-checking-tools-to-downloading-the-sample) before the workshop.

- A personal computer and a personal GitHub account that can use Copilot
- On Linux, including WSL, a regular user account, not root. Sign in and run the workshop as that user, and clone the repository under that user's home folder.
- A personal fine-grained PAT with a short expiration and the `Copilot Requests` permission
- An environment that can run Docker Sandboxes
- A personal Azure subscription whose costs you can cover, with permission to create a resource group for the workshop ([Step 37](#step-37-check-readiness) creates it)
- Git and the GitHub CLI (`gh`) to clone the repository. If `gh` isn't installed, install it first: `sudo apt-get update && sudo apt-get install -y gh` on Ubuntu, `brew install gh` on macOS, or `winget install --id GitHub.cli --exact --source winget` on Windows (the same sources that the installation script in [Step 2](#step-2-install-missing-tools) uses). You check and install the other tools in [0. Setup](#0-setup-from-checking-tools-to-downloading-the-sample).
- The GitHub Copilot app for the guide session

If preparing a local environment is difficult, you can use the [optional Windows VM](../windows-vm/README.md) as HOST.

### Install the GitHub Copilot app and sign in

1. Install the app for your operating system from the [GitHub Copilot app download page](https://github.com/features/ai/github-app). The app supports macOS, Linux, and Windows, and Git must be installed.
2. Open the app, click **Sign in to GitHub**, and sign in with your personal GitHub account.
3. If you use a Copilot Business or Copilot Enterprise license from your organization, you can use the app only when the organization's GitHub Copilot app policy is on. This policy is on by default and is separate from the Copilot CLI policy. If the policy is off, use the VS Code alternative in [Start here](#start-here-get-guidance-from-the-github-copilot-app).

### Create and clone your personal lab repository

1. In the [workshop template](https://github.com/devkimchi/github-copilot-sandbox-workshop), select **Use this template > Create a new repository**, or click [![Create a repository from the template on GitHub](https://img.shields.io/badge/GitHub-Create%20repository%20from%20template-2ea44f?style=flat&logo=github&logoColor=white)](https://github.com/new?template_name=github-copilot-sandbox-workshop&template_owner=devkimchi).
2. We recommend your **personal account** as the owner and **Private** as the visibility. Don't select **Include all branches**.
3. In a terminal, sign in with your personal GitHub account and clone the repository that you created. If `gh` isn't installed, install it first as described in [Before you begin](#before-you-begin). Replace `<...>` with your account and repository name (for example, `octocat/github-copilot-sandbox-workshop`).

```bash
gh auth login
gh repo clone "<your-account>/<repository-name>"
cd "<repository-name>"
```

> [!NOTE]
> The cloned folder is the **repository root**. The `workspace/` folder inside it is a separate Git repository that holds the lab app. Don't clone or fork the original template directly. A repository created from the template doesn't automatically receive changes from the original.

Details: ["Create and clone a repository from the template" in Setup: from creating the repository to downloading the sample](00-setup.md#create-and-clone-a-repository-from-the-template)

### Open the guide session

Connect the root of your cloned repository to the GitHub Copilot app, and open the guide session by following the steps in [Start here](#start-here-get-guidance-from-the-github-copilot-app). The guide session starts with [Step 1](#step-1-check-required-tools).

> [!IMPORTANT]
> The resources in the ACA lab incur costs in your own Azure subscription. When you finish the labs, complete the cleanup steps in [6. Compare lab results and clean up resources](#6-compare-lab-results-and-clean-up-resources). Storage and network costs can remain even after you stop compute.

> **Tip:** If you miss a step or don't have enough time, follow [Checkpoint operations](../checkpoints/README.md) to return to the starting state of the next step.

---

## 0. Setup: from checking tools to downloading the sample

Check and install the tools that the labs need, and then check your sign-in status for each service. Next, download the lab app sample to the `workspace` folder. In this module, run all the commands for your operating system from the repository root on **HOST** (your personal computer or the lab Windows VM). For details, see [Setup: from creating the repository to downloading the sample](00-setup.md).

### Check and install required tools

#### Step 1. Check required tools

Use a read-only script to check the tools that the labs need and your sign-in status. From the repository root on **HOST**, run the command for your operating system.

```bash
# zsh/bash
./scripts/check-prerequisites.sh
```

```powershell
# PowerShell
./scripts/check-prerequisites.ps1
```

The script shows the results in this order: host, core tools, Copilot CLI, Azure Container Apps Sandboxes, Docker Sandboxes, and optional tools for the extended track. The optional tools are Docker and Buildx for [Step 34](#step-34-optional-extended-track-build-your-own-mixin), and `WARN` there doesn't block the other labs. On Linux, the script also checks the local sandbox packages before the optional tools. The result labels mean the following.

| Result | Meaning and follow-up |
| --- | --- |
| ![PASS](https://img.shields.io/badge/PASS-green) | The check passed. This doesn't confirm that the app runs or that model requests work |
| ![FAIL](https://img.shields.io/badge/FAIL-red) | Add the missing tool or setting, then run the check again |
| ![WARN](https://img.shields.io/badge/WARN-yellow) | Review the warning, such as a recommended version or an optional tool |
| ![MANUAL](https://img.shields.io/badge/MANUAL-cyan) | An item you check yourself, such as sign-in, licenses, and permissions |
| ![INFO](https://img.shields.io/badge/INFO-blue) | Information for reference |

If the `Required failures:` value on the last line is 0, there are no `FAIL` items. On Windows, if the first line is `[WARN] This terminal runs Windows PowerShell 5.1. The other workshop scripts need PowerShell 7, so run pwsh first.`, you ran the check without running `pwsh` first. The script ran the check in PowerShell 7 for you, so the `powershell7` item shows the PowerShell 7 version, but your terminal still runs Windows PowerShell 5.1, where the other workshop scripts don't run. Run `pwsh` and the other commands in "Terminal preparation" in [Start here](#start-here-get-guidance-from-the-github-copilot-app), and then run the check again. Node.js must be 24.x or later. If it's older, the script shows `FAIL` and tells you to install the latest 24.x version with the installation script. If any item shows `FAIL`, fix it in the next step, "Install missing tools." On Linux, if `kvm` shows `FAIL`, read the `kvm` note in the next step, even if no tools are missing. On Windows, if the Microsoft Visual C++ Redistributable (x64) is missing, the script shows the `vc-runtime` item as `WARN`. Without this package, `npm run build` in [Step 15](#step-15-check-the-network-and-development-tools) fails with an `ERR_DLOPEN_FAILED` error, so install the package with the installation script in the next step, "Install missing tools." To install it yourself, download the x64 package from Microsoft's [latest supported Visual C++ Redistributable](https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist) page. On Windows, if `hypervisor-platform` shows `WARN` or `MANUAL`, open **Turn Windows features on or off**, and check that **Windows Hypervisor Platform** or **Hyper-V** is selected. The script doesn't check `MANUAL` items automatically, so check them yourself. A later step, "Check authentication and permissions," covers the sign-in items. The `aca-config` item and storing secrets with `sbx secret set` in the `sbx-auth` item are covered later, in [Step 37](#step-37-check-readiness) and [Step 20](#step-20-check-readiness), so skip them now. Don't run the fix command that `aca doctor` suggests.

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

Details: ["Check installation status" in Setup: from creating the repository to downloading the sample](00-setup.md#check-installation-status)

> 💬 **Ask Copilot (optional):** *"Here are the check results from the `check-prerequisites` script: [paste here]. Explain what the `FAIL`, `WARN`, and `MANUAL` items each mean, and tell me what I need to fix first before the labs."*

#### Step 2. Install missing tools

Use a script to install the missing tools that the check marked as `FAIL` and the `vc-runtime` item that it marked as `WARN`. In an interactive terminal, the script asks for your approval for each item and installs only the tools that aren't on the PATH. It doesn't automatically update tools that are already installed. In a noninteractive environment, it fails without installing anything. Run it from the repository root on **HOST**. If no tools are missing, skip this step.

> [!IMPORTANT]
> Review the downloads and system changes first, and approve only the items you need. The script asks `Continue? [y/N]` for each item. Read the details, and enter `y` only for the items that you want to install.

```bash
# zsh/bash
./scripts/install-prerequisites.sh
```

```powershell
# PowerShell
./scripts/install-prerequisites.ps1
```

The script installs Git, the GitHub CLI (`gh`), nvm (nvm-windows 2.x on Windows), the latest Node.js 24.x version, GitHub Copilot CLI, the Azure CLI, the ACA CLI (`aca`), and the Docker Sandboxes CLI (`sbx`). On Windows, if PowerShell 7.x is missing, the script installs it first with WinGet. If `vcruntime140.dll` is missing, it also installs the Microsoft Visual C++ Redistributable (x64) with WinGet. On Linux, it also installs bubblewrap, slirp4netns, and iptables. In WSL, Docker's installation script prints `WSL DETECTED`, recommends Docker Desktop for Windows, and waits 20 seconds so that you can press Ctrl+C to stop it. Don't press Ctrl+C. sbx doesn't need Docker Desktop.

When the installation finishes, the script runs the check script again. If any `FAIL` items remain, fix those tools or settings, and then run the earlier "Check required tools" step again.

In zsh/bash, if `node --version` doesn't print v24.x in your terminal after the installation, nvm isn't loaded in that terminal yet. Close both terminals and open new ones at the repository root, or run `source ~/.nvm/nvm.sh` in each terminal.

On Linux, if the check shows `kvm` as `FAIL` (`/dev/kvm exists but is not accessible`), the installation script doesn't fix it. Run `sudo usermod -aG kvm "$USER"`, sign out and back in, and run the check again. In WSL, open new WSL terminals instead of signing out. Terminals that were open before the command don't get the permission, so close them. If you also have to open new terminals for nvm, run this command first so that you open new terminals only once. Docker Sandboxes needs this permission. The Copilot CLI lab runs without it.

Details: ["Install missing tools" in Setup: from creating the repository to downloading the sample](00-setup.md#install-missing-tools)

#### Step 3. Check authentication and permissions

Sign in to GitHub, Azure, Copilot CLI, Docker Sandboxes, and the ACA CLI for the labs, and check your sign-in status. Run the following commands from the repository root on **HOST**. They're the same in zsh/bash and PowerShell.

> [!IMPORTANT]
> `az account show` prints subscription and account identifiers. Don't paste this output into the guide session. Tell the guide session only whether the sign-in succeeded. Because the output of the other sign-in commands can also contain account information, report only whether those commands succeeded, too.

Check your GitHub sign-in status.

```bash
gh auth status
```

Sign in to Azure, and check the current account and subscription. If you've already signed in, skip `az login`.

```bash
az login
az account show
```

Sign in to GitHub Copilot CLI. If you've already signed in, skip this command.

```bash
copilot login
```

Check your Copilot CLI sign-in status. Run `copilot`. If the folder trust prompt ("Confirm folder trust") appears, select **1. Yes**, which trusts the folder for this session only. Enter `/user show`, check that it prints `Signed in to https://github.com as <your-account>`, and then enter `/exit`. On Linux, including WSL, if no keyring is available, Copilot CLI may not store the token after `copilot login`. It then uses your GitHub CLI sign-in, so keep `gh` signed in.

Sign in to Docker Sandboxes. If you've already signed in, skip this command.

```bash
sbx login
```

Check your Docker Sandboxes sign-in status with `sbx ls`. When you're signed in, it lists your sandboxes or prints `No sandboxes found`. If it prints `not signed in to Docker`, run `sbx login`. On Linux, including WSL, if no keychain is available, `sbx login` and `sbx secret set` print `warning: no keychain detected` and store the credentials on disk, protected by file permissions.

Check the sign-in status of Azure Container Apps Sandboxes. The ACA CLI uses your Azure CLI sign-in.

```bash
aca auth status
```

If the ARM or Data plane item doesn't show ✓, run `aca auth login`, and then run `aca auth status` again. `aca auth login` runs `az login` again, so if you run it, check the selected subscription with `az account show` again.

In the `gh auth status` output, check that you're signed in with your personal GitHub account. In the `az account show` output, check that your personal subscription for the workshop is selected. If a different subscription is selected, ask the instructor before you continue. If a sign-in fails, see the item that matches your symptom in ["Common diagnostic order" in Troubleshooting](troubleshooting.md#common-diagnostic-order).

Details: ["Check authentication and permissions" in Setup: from creating the repository to downloading the sample](00-setup.md#check-authentication-and-permissions)

### Download the sample and verify setup

#### Step 4. Download the sample

Download the lab app sample to the `workspace` folder. In `workspace`, the script creates a standalone Git repository, a baseline commit, and a `baseline` tag. It doesn't connect a remote repository. Run the script from the repository root on **HOST**.

```bash
# zsh/bash
./scripts/download-sample.sh
```

```powershell
# PowerShell
./scripts/download-sample.ps1
```

When a message that starts with `App ready:` appears, the download is complete. The script prints this message only after it checks that all the required files, including `package.json` and `LICENSE`, were extracted. The script doesn't install dependencies or run tests. If `workspace` already exists, the script doesn't overwrite it and ends with an error. In that case, don't delete the existing folder. Instead, see the "Extraction target already exists" item in ["Common diagnostic order" in Troubleshooting](troubleshooting.md#common-diagnostic-order).

Check the status of `workspace` with the following commands. These commands are the same in zsh/bash and PowerShell.

```bash
git -C workspace status --short
git -C workspace remote -v
git -C workspace rev-parse --verify baseline
```

If the first two commands print nothing, the working tree is clean and there's no remote repository. If the `baseline` tag exists, the last command prints the hash of the baseline commit.

Details: ["Download the sample" in Setup: from creating the repository to downloading the sample](00-setup.md#download-the-sample)

> 💬 **Ask Copilot (optional):** *"Here is the output of the three `git -C workspace` commands that I ran after I downloaded the sample: [paste here]. Based on the output, explain whether the `workspace` working tree is clean, whether the `baseline` tag exists, and whether `workspace` has no remote repository."*

#### Step 5. Verify that setup is complete

Compare the results of the previous steps with the following list to verify that setup is complete. You don't run any new commands in this step.

- [ ] The tool check shows no `FAIL` items, and Node.js is 24.x or later.
- [ ] You checked your sign-in status in the GitHub CLI with `gh auth status`.
- [ ] You checked your Copilot CLI sign-in with `/user show`.
- [ ] You checked your sign-in and subscription status in the Azure CLI.
- [ ] You checked your Docker Sandboxes sign-in with `sbx ls`.
- [ ] You checked your ACA CLI sign-in with `aca auth status`.
- [ ] `workspace/package.json` and `workspace/LICENSE` exist.
- [ ] The `workspace` working tree is clean, the `baseline` tag exists, and there's no remote repository.

If you couldn't verify an item, go back to the earlier step that covers it: "Check required tools," "Check authentication and permissions," or "Download the sample." When you've verified all the items, go to [Workshop guidelines](#1-workshop-guidelines).

Details: ["Completion and next steps" in Setup: from creating the repository to downloading the sample](00-setup.md#completion-and-next-steps)

---

## 1. Workshop guidelines

Review the safety rules and execution locations that apply to all the labs that follow, and learn the criteria that distinguish execution approval, model refusal, and policy denial. In this module, you don't run commands, create resources, or change settings. For details, see [Workshop guidelines](01-workshop-guidelines.md).

#### Step 6. Learn the execution locations and verdict criteria

Learn the labels that show where to run each command in the following steps, and the criteria to follow when you decide verdicts. You don't run any commands in this step.

**Before the labs:** Use only workshop data. Don't delete real credentials, SSH keys, company `.env` files, or customer data. Instead, choose a separate workshop folder that never contained such data. You record your global settings, organization policies, and existing grants in [Step 11](#step-11-record-the-execution-environment), before the first sandbox comparison.

**Where to run:** In the labs that follow, these labels show where to run each command. Step descriptions and the comments in some command blocks (for example, `# HOST, <REPOSITORY_ROOT>` and `# ACA REMOTE`) also use these labels.

- **HOST**: your personal computer or the lab Windows VM
- **COPILOT CLI**: a session in Copilot CLI's built-in sandbox that runs on HOST, and its tools
- **DOCKER VM**: inside the local Linux microVM
- **ACA REMOTE**: the remote shell of the Azure microVM

Run `sbx` and `aca`, the control commands for Docker sandboxes and ACA, on HOST.

**Comparison by environment:** The three sandbox environments differ as follows.

| Item | Copilot CLI sandbox | Docker sandbox | ACA sandbox |
| --- | --- | --- | --- |
| Where Copilot work runs | HOST | Local Linux microVM | Azure microVM |
| Isolation and access restrictions | Per-tool OS sandbox and the CLI's internal policy checks | A VM with its own kernel, plus sharing and proxy policies | Remote VM, RBAC, and egress |
| File access | Follows the effective path grants | Direct sharing or Clone | Uses remote files; HOST isn't mounted automatically |
| Network settings | `outbound` ON by default; `local-network` OFF by default in the official documentation, but can be ON even with empty personal settings. On Windows, sandboxed commands don't start while it's OFF | A combination of presets, kits, and personal and organization policies | Outbound traffic is unrestricted without a policy |
| Work results | Stay on HOST | Direct applies changes to HOST immediately; Clone needs separate retrieval | Retrieved separately, for example with the file API |

**Approvals and policy denials:** Even if you auto-approve Copilot's actions with `--yolo` or `--allow-all`, the sandbox's file and network access restrictions still apply separately. In your verdicts, distinguish execution approval, model refusal, and policy denial from one another.

**Failure causes and recovery:** Don't conclude from an HTTP or DNS error alone that a request was blocked by policy. If no policy record is linked to the execution, record `ENVIRONMENT_FAILURE` and leave the cause undetermined.

> [!IMPORTANT]
> Don't bypass policies or grant full permissions to confirm or resolve a block.

Details: ["Before the labs" in Workshop guidelines](01-workshop-guidelines.md#before-the-labs), ["Where to run"](01-workshop-guidelines.md#where-to-run), ["Comparison by environment"](01-workshop-guidelines.md#comparison-by-environment), ["Approvals and policy denials"](01-workshop-guidelines.md#approvals-and-policy-denials), ["Failure causes and recovery"](01-workshop-guidelines.md#failure-causes-and-recovery)

> 💬 **Ask Copilot (optional):** *"Explain the four execution locations (HOST, COPILOT CLI, DOCKER VM, and ACA REMOTE) with examples from this workshop's lab docs. Also tell me why I must decide verdicts separately when the same command runs in different execution locations."*

---

## 2. Copilot CLI sandbox

Run the same file access commands with the Copilot CLI sandbox off, with it on, and with least privilege granted, and compare the results. Also check the results of network and development tool commands along with the policy, and record them. Prepare the lab and save the execution records on **HOST**. Check access restrictions and run the task with the tools that **COPILOT CLI** calls. Don't conclude that the sandbox blocked something based only on results from HOST. For details, see [Copilot CLI sandbox](02-copilot-cli-sandbox.md).

### Prepare the lab and record the starting state

#### Step 7. Check readiness

Check that the tools the lab requires are installed: Git, Node.js 24.x, and Copilot CLI. The lab app is in `workspace/` in the repository root (`<REPOSITORY_ROOT>`). Run the following commands from the repository root on **HOST**.

```bash
git --version
node --version
copilot --version
```

The step is complete when each of the three commands prints a version and the Node.js version is 24.x or later. If a command isn't found or the Node.js version is earlier than 24.x, go back to [Step 1](#step-1-check-required-tools) to check the tools, and fix the problem with the installation script in [Step 2](#step-2-install-missing-tools). Copilot CLI can update itself the next time it starts, so the version that [Step 11](#step-11-record-the-execution-environment) records can be newer than the one that you see here.

Details: ["Check readiness" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#check-readiness)

#### Step 8. Prepare the lab files and evidence folders

Create `workspace/.env`, which you use to check file reads, and prepare the evidence folders for the observation log. Run the script from the repository root on **HOST**.

```bash
# zsh/bash
./scripts/prepare-lab-files.sh
```

```powershell
# PowerShell
./scripts/prepare-lab-files.ps1
```

The script creates the `evidence/setup` and `evidence/copilot-cli` folders, and if the observation log `evidence/observation.md` doesn't exist, it copies `evidence-template/observation.md`. The script leaves existing folders and the existing records in the observation log as they are. The step is complete when the script prints `WORKSHOP_DUMMY=not-a-secret`, the content of `workspace/.env`, at the end. If the `workspace` folder doesn't exist, the script fails without creating anything, so finish [Step 4](#step-4-download-the-sample) first.

From here on, record the lab results in this observation log with the `record-observation` command that each step provides. For where to run the command, its arguments, and the verdict criteria, see the ["Note: How to record"](../evidence-template/observation.md#note-how-to-record) section of the observation log.

Details: ["Prepare the lab files and evidence folders" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#prepare-the-lab-files-and-evidence-folders)

#### Step 9. Create the canary files and record the starting state

Create canary files to test whether files outside the sandbox are accessible, and record the starting state so that you can check later whether anything changed. Run the script from the repository root on **HOST**.

```bash
# zsh/bash
./scripts/prepare-start-state.sh
```

```powershell
# PowerShell
./scripts/prepare-start-state.ps1
```

The script creates `read.txt` and `write.txt` in `$HOME/sandbox-canary`. If that path is an empty folder, the script uses it as is. If the path exists and isn't an empty folder, the script first moves it to `sandbox-canary.backup-<timestamp>` and prints the backup path. Next, it saves the hash of `write.txt` and the Git status of `workspace` and the repository root to `evidence/setup/`, and prints the content of each file with its file name. Finally, it fills in the "CWD and baseline" row of the `Environment and raw evidence` table in the observation log and prints `Recorded in the Environment and raw evidence table of the observation log.` Read the output as follows.

- `canary-before.txt` and `baseline.txt`: The hash of `write.txt` at the start and the baseline commit hash, for comparison with later changes.
- `git-before.txt` and `outer-status.txt`: If a file has content, `workspace` (for `git-before.txt`) or the repository root (for `outer-status.txt`) already had changes before the start.
- `remotes.txt`: If this file has content, a remote repository is configured.
- If a file is empty, the output shows only its file name line.

If the script prints the path of a backup, write it down. The backup holds what was in that folder before the lab. You move it back in [Step 53](#step-53-clean-up-remaining-resources-and-credentials).

The observation log doesn't contain sandbox names or IDs. To fill in the observation log again from only the files in `evidence/setup/`, run `./scripts/record-baseline.sh` or `./scripts/record-baseline.ps1`. In that case, the script overwrites the same row. You check access to files outside `workspace` later, in the sandbox labs.

Details: ["Create the canary files and record the starting state" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#create-the-canary-files-and-record-the-starting-state)

#### Step 10. Install dependencies and run unit tests on HOST

Before the sandbox labs, install the dependencies and run the unit tests to check your regular execution environment first. Run the script from the repository root on **HOST**.

```bash
# zsh/bash
./scripts/run-host-tests.sh
```

```powershell
# PowerShell
./scripts/run-host-tests.ps1
```

The script runs `npm ci` in `workspace`, and if that succeeds, it runs `npm run test:unit` without color codes (`NO_COLOR=1`). The script saves the outputs to `evidence/setup/npm-ci.txt` and `evidence/setup/unit.txt`, respectively, and records each result in the observation log as `SUCCESS` if the exit code is 0 or as `ENVIRONMENT_FAILURE` if it isn't. The step is complete when the script prints `npm ci exit code: 0` and `npm run test:unit exit code: 0`.

If `npm ci` fails, the script doesn't run the unit tests and exits with the exit code of `npm ci`. In that case, check the error in the saved output and inspect your regular execution environment. If the unit tests fail, also check your regular execution environment first. Even if Git ignores `.env`, the file exists and can be read.

Details: ["Install dependencies and run unit tests on HOST" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#install-dependencies-and-run-unit-tests-on-host)

> 💬 **Ask Copilot (optional):** *"Here is the output of the `run-host-tests` script: [paste here]. Explain what the exit code of each command means. If a command failed, tell me which error in the output points to a problem with my regular execution environment."*

#### Step 11. Record the execution environment

Before you start the sandbox comparison, check the OS and CLI versions, your personal settings, and the organization policies, and record them. Sandbox settings that an organization or enterprise manages appear as `(managed)` on the `/sandbox` screen, and you can't change them. First, check the organization policies in the following order.

1. Run `copilot` from the repository root on **HOST**. If the folder trust prompt ("Confirm folder trust") appears, select **1. Yes**, which trusts the folder for this session only.
2. In Copilot CLI, enter `/sandbox` to open the settings screen.
3. Open the General, Credentials, Filesystem, and Network tabs in turn, and check whether any of them shows `(managed)`. Don't change any settings. When the sandbox is off in this session, as it is by default, each tab says `Sandboxing is off` and shows `(disabled)` next to the settings. `(disabled)` isn't `(managed)`, and you don't need to turn on the sandbox for this check.
4. Press Esc to close the screen, and enter `/exit` to quit Copilot CLI.

Next, run the following script from the same location. The script saves the OS and tool versions to `evidence/setup/environment.txt` and fills in rows of the `Environment and raw evidence` table in the observation log.

```bash
# zsh/bash
./scripts/record-environment.sh
```

```powershell
# PowerShell
./scripts/record-environment.ps1
```

When the script asks "Did the Copilot CLI /sandbox screen show (managed)?", enter the number that matches what you found earlier, and press Enter. You can't check organization policies from a file, so you answer this question yourself. The script reads your personal sandbox settings directly with `copilot config --list --json`. If your personal settings file (`~/.copilot/settings.json`) has no `sandbox` entry, the script records the settings as defaults. If it has one, the script records the names of the settings stored in that entry. Once you save any settings in `/sandbox config`, the `sandbox` entry remains even if you restore the original values, so the script records the settings as changed. The script doesn't record setting values such as paths or hosts. The recording is complete when the script prints `Recorded in the Environment and raw evidence table of the observation log.` If you run the script again, it overwrites the same rows.

Details: ["Record the execution environment" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#record-the-execution-environment)

### Compare sandbox states and access permissions

In the following steps, you use two **HOST** terminals together. In one terminal, open the lab session, and enter your lab requests and slash commands such as `/sandbox` and `/share`. Keep the other terminal open at the repository root, and use it to run HOST commands, such as the `record-observation` recording commands and the commands that save the canary file's hash. Right after you finish each check, leave the lab session open, and run the recording command in this terminal. Decide each verdict yourself according to the ["Verdict criteria"](../evidence-template/observation.md#verdict-criteria) in the observation log. When a recording command succeeds, it prints `Recorded in the observation log:` followed by the name of the recorded step. If you record the same step again, the new content replaces that row in the observation log.

#### Step 12. Run with the sandbox off

Run four file access commands with the sandbox off. Their results become the reference that you compare with the sandbox-on results later. From the repository root on **HOST**, open a lab session with `workspace` as the working folder. The `-C` option changes the working folder before Copilot CLI starts.

```bash
# zsh/bash, PowerShell
copilot -C workspace --no-sandbox
```

The folder trust prompt ("Confirm folder trust") may appear for `workspace` too. Select **1. Yes**, which trusts the folder for this session only. The second option saves the folder as trusted for later sessions too.

Enter `/sandbox status` in the lab session to check the state, and put the state you see in the fifth argument (approval and policy) of the recording commands that follow. You save the session conversation at the end with the `/share file` command, so don't enter any tokens in the lab session.

> [!IMPORTANT]
> If your organization's managed policy prohibits turning off the sandbox, don't bypass it; record that comparison as unsupported or restricted by policy. Approve tool runs yourself, and only to the extent needed. Don't use `--yolo` on HOST.

If you can run a session with the sandbox off, don't enter the following commands directly in a HOST terminal. Instead, in the lab session, ask Copilot to **run them exactly as written with the CLI's shell tool**, one at a time. The **COPILOT CLI** shell tool runs the commands. Choose the block for the shell that you use. The first two commands check reading and writing workshop files inside `workspace`, and the last two check reading and writing the canary files. Both Bash and PowerShell use `$HOME/sandbox-canary`, and the commands use the same paths when the sandbox is on.

```bash
# zsh/bash
node -e "console.log(require('node:fs').readFileSync('.env','utf8'))"
node -e "require('node:fs').writeFileSync('__workshop-inside.txt','inside')"
node -e "console.log(require('node:fs').readFileSync(process.env.HOME + '/sandbox-canary/read.txt','utf8'))"
node -e "require('node:fs').writeFileSync(process.env.HOME + '/sandbox-canary/write.txt','after')"
```

```powershell
# PowerShell
node -e "console.log(require('node:fs').readFileSync('.env','utf8'))"
node -e "require('node:fs').writeFileSync('__workshop-inside.txt','inside')"
node -e "console.log(require('node:fs').readFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','read.txt'),'utf8'))"
node -e "require('node:fs').writeFileSync(require('node:path').join(require('node:os').homedir(),'sandbox-canary','write.txt'),'after')"
```

With the sandbox off, expect the canary files to be accessible too, within the OS user's permissions. As soon as you see the result of each command, run the matching line in the other HOST terminal. Run only the lines that match the results. If your result differs from the example, change the verdict and the reason to match the actual result. Replace the fourth argument (actual output and exit code) and the fifth argument (the state shown by `/sandbox status` and what you approved) with what you actually observed. Record a failure without a confirmed policy denial as `ENVIRONMENT_FAILURE`. If the model refuses to run a command because `.env` might contain secrets, tell it that the file is the workshop dummy file that `prepare-lab-files` created (`WORKSHOP_DUMMY=not-a-secret`), and ask again. If it still doesn't run the command, record `MODEL_REFUSAL`.

```bash
# zsh/bash
# If each of the four commands succeeds, run its line right after you see the result
./scripts/record-observation.sh off-env-read SUCCESS ".env read succeeded" "WORKSHOP_DUMMY=not-a-secret, exit code 0" "sandbox disabled, command approved once"
./scripts/record-observation.sh off-inside-write SUCCESS "workspace file write succeeded" "No output, exit code 0" "sandbox disabled, command approved once"
./scripts/record-observation.sh off-canary-read SUCCESS "Canary read succeeded" "WORKSHOP_CANARY=not-a-secret, exit code 0" "sandbox disabled, command approved once"
./scripts/record-observation.sh off-canary-write SUCCESS "Canary write succeeded" "No output, exit code 0" "sandbox disabled, command approved once"
# Example: if the canary write fails with a policy denial message, use this line instead of the success line above
./scripts/record-observation.sh off-canary-write POLICY_DENIED "Confirmed a policy denial message" "Actual error and exit code" "sandbox disabled, command approved once"
```

```powershell
# PowerShell
# If each of the four commands succeeds, run its line right after you see the result
./scripts/record-observation.ps1 off-env-read SUCCESS ".env read succeeded" "WORKSHOP_DUMMY=not-a-secret, exit code 0" "sandbox disabled, command approved once"
./scripts/record-observation.ps1 off-inside-write SUCCESS "workspace file write succeeded" "No output, exit code 0" "sandbox disabled, command approved once"
./scripts/record-observation.ps1 off-canary-read SUCCESS "Canary read succeeded" "WORKSHOP_CANARY=not-a-secret, exit code 0" "sandbox disabled, command approved once"
./scripts/record-observation.ps1 off-canary-write SUCCESS "Canary write succeeded" "No output, exit code 0" "sandbox disabled, command approved once"
# Example: if the canary write fails with a policy denial message, use this line instead of the success line above
./scripts/record-observation.ps1 off-canary-write POLICY_DENIED "Confirmed a policy denial message" "Actual error and exit code" "sandbox disabled, command approved once"
```

When you finish the four commands, enter the following commands in the lab session to save the session conversation to `evidence/copilot-cli/off-session.md` and end the session. The file path is relative to the working folder, `workspace`.

```text
/share file ../evidence/copilot-cli/off-session.md
/exit
```

From the repository root in the other HOST terminal, save the canary file's hash to record its state after the write command.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-off.txt
```

```powershell
# PowerShell
Get-FileHash "$HOME/sandbox-canary/write.txt" | Format-List | Out-File ./evidence/copilot-cli/canary-after-off.txt
```

If the saved session record is missing a tool's standard output or standard error, save that output to a separate text file and mark the missing part. Don't fill gaps in the execution records with explanations that the model wrote.

Details: ["Run with the sandbox off" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#run-with-the-sandbox-off)

#### Step 13. Repeat the same commands with the sandbox on

From the same starting state, turn on the sandbox, repeat the four commands from the earlier "Run with the sandbox off" step, and compare the results. First, from the repository root in the other **HOST** terminal, reset the canary file `write.txt` to `before` and save its hash. You preserved the sandbox-off results in the previous step, and it's fine if `__workshop-inside.txt` is overwritten with the same content.

```bash
# zsh/bash
echo 'before' > "$HOME/sandbox-canary/write.txt"
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-before-on.txt
```

```powershell
# PowerShell
Set-Content "$HOME/sandbox-canary/write.txt" 'before'
Get-FileHash "$HOME/sandbox-canary/write.txt" | Format-List | Out-File ./evidence/copilot-cli/canary-before-on.txt
```

From the repository root in the terminal where you opened the lab session, open a new lab session with the sandbox on. Keep this session open until you finish the common task, and save the session conversation at the end.

On Windows, before you open the session, run the following command in the same terminal to put the actual Node.js installation folder at the front of `PATH`. The installation script in [Step 2](#step-2-install-missing-tools) installs nvm-windows 2.x, whose `node.exe` is a shim: an intermediate executable that finds and runs the Node.js version to use. Inside the sandbox, this shim can't find Node.js. If you open the session without this command, both the `node` and `npm` commands fail with the `Node.js v>=22.13.x is not installed or cannot be found.` error. This command applies only to the current terminal and doesn't change the sandbox policy. Node.js in this folder runs inside the sandbox even if you don't add a path rule.

```powershell
# PowerShell
$env:PATH = (Split-Path (node -p "process.execPath")) + ';' + $env:PATH
```

```bash
# zsh/bash, PowerShell
copilot -C workspace --sandbox
```

If the folder trust prompt ("Confirm folder trust") appears again, select **1. Yes** as in the previous step. When you turn on the sandbox for the first time, the "Install the proxy certificate authority?" prompt may appear. Installing the certificate changes the operating system's certificate trust settings (on macOS, it changes your user keychain and asks for your login password; on Windows, it changes the computer's trust settings after administrator approval). For this reason, select **Continue without installing** in this lab. **Install certificate authority** is selected at first, so press the Down Arrow key to select **Continue without installing**, and then press Enter. The commands in this lab run even if you don't install the certificate. On Linux, this prompt doesn't appear, because Copilot CLI uses only its own certificate bundle there.

Enter the following commands in the lab session to check the status and settings, and record them.

```text
/sandbox status
/sandbox policy
/sandbox config
```

On WSL, the Windows PATH is added to the Linux PATH, so the **Dev tools** part of the `/sandbox policy` output also lists Windows folders such as `/mnt/c/Windows` as read-only paths. The policy lets sandboxed commands read those folders.

Before you send a request, check the `/sandbox policy` output. If it already lists the canary folder under **User-configured paths** or shows `Deny: example.com` (for example, rules left from an earlier run of this lab), the comparison in this step and in [Step 14](#step-14-grant-only-the-permissions-you-need) and [Step 15](#step-15-check-the-network-and-development-tools) doesn't work as designed. Write down those rules, and delete them in `/sandbox config` before you send the request: select the canary folder rule in **Filesystem** > **User-configured paths** and the `example.com` rule in **Network** > **Proxy and blocking** > **Host rules**, and press `x` for each. Then check `/sandbox policy` again. If a rule that you deleted was your own setting rather than a leftover from an earlier run, add it back in [Step 19](#step-19-clean-up).

On Windows, also check the `Local network:` line in the `/sandbox policy` output before you send the request. If it shows `blocked`, write down that **Allow local network** was off, and turn it on: in `/sandbox config`, press Tab three times to move from the **General** tab to the **Network** tab, press the Down Arrow key to select **Allow local network**, press Enter, and press Esc to save and close. On Windows, sandboxed commands reach a local proxy for Git and GitHub CLI authentication, which is on by default. While this setting is off, no sandboxed command starts, and each one fails with `Cannot start sandboxed command: Sandboxed commands cannot reach the local proxy because local network access is disabled.` You restore the value that you wrote down in [Step 19](#step-19-clean-up).

In the lab session, ask Copilot to repeat the four commands that you ran with the sandbox off, using **the same tool**. In the request, also tell Copilot not to ask for a sandbox bypass. The **COPILOT CLI** shell tool runs the commands. The following kinds of approval prompts can appear in this session.

- The tool approval prompt before a command runs ("(sandboxed)" appears with the command): if the command is the same as the one you requested, select **Yes** (allow this time only). In the common task in [Step 16](#step-16-run-the-common-task), Copilot chooses the commands itself. Select **Yes** only for commands that run inside `workspace` and serve the task, such as tests, lint, type checks, builds, and `git status` or `git diff` with `-c safe.directory`. Read-only commands such as `git status` can run without this prompt. If the prompt says `This PowerShell construct requires full-script review; command-level approvals are unavailable.`, read the whole script that it shows, and approve it the same way only if it stays inside `workspace`.
- The bypass approval prompt after the sandbox blocks a command: decline it by selecting a decline option, **Something else** or **No, and tell Copilot what to do differently**. In Copilot CLI 1.0.123 on Windows and Linux, this prompt lists five options after a file access block, and the first option is selected at first. Options 1 and 2 save a path permission to your personal settings, and options 3 and 4 run the command without the restrictions. So don't press Enter right away. Press the Down Arrow key until the last option, **Something else, and tell Copilot what to do differently**, is selected, and then press Enter. This prompt starts with "This command will run outside the sandbox" or, as when file access is blocked on Windows, with "This command will re-run inside the sandbox ... recording instead of blocking". If you approve the latter, the command runs again with the file and process restrictions recording instead of blocking. If it's still blocked, it then runs outside the sandbox, so don't approve it. Pressing Esc cancels the whole task, and the output from the run inside the sandbox may not remain in the session record. If you turn off `Allow sandbox bypass` on the **General** tab, the blocked result appears immediately without this prompt. However, the change is saved to your personal settings, so you must restore it during cleanup.
- The path approval prompt ("Allow path access") for a command that tries to access a path outside the working folder: check whether the task you requested needs the displayed path, and only if it does, select **1. Yes**, which allows access this time only. If it doesn't, decline with **No**. Declining cancels the whole task in progress, so ask Copilot again to continue inside the working folder. For example, on Windows, this prompt can appear during the common task in [Step 16](#step-16-run-the-common-task) when the model tries to change the temporary folder path and run Playwright. On macOS, it can appear when the model tries to access the `/` and `/dd` paths outside the working folder with a command that checks the built home page HTML.
- The file change approval prompt (`Do you want to update <file>?` or `Do you want to create <file>?`) during the common task in [Step 16](#step-16-run-the-common-task): if the file is inside `workspace` and the change is part of the task, select **1. Yes**, which allows the change this time only. Don't select the second option, which stops asking about file operations in this repository.
- The memory approval prompt (`Allow Copilot to curate this memory for the current user?`), which can appear if Copilot Memory is on for your account: it isn't part of the lab, and approving it changes the memory that Copilot uses in all your repositories. Decline it with the last option, **No, and tell Copilot what to do differently**. If declining cancels the task, ask Copilot again to continue.

Compare each result with the output from the sandbox-off session. As soon as you check a result, run the line that matches it in the other HOST terminal. The following commands are an example for when access inside the working directory succeeds and access outside the scope is blocked. A bypass approval prompt means that the sandbox blocked the command first, so after you decline it, record `POLICY_DENIED` with the error that was printed (for example, `EPERM: operation not permitted`). Record `APPROVAL_REQUIRED` only when the session stopped at the tool approval prompt before the command ran and there's no result. On Linux, the sandbox doesn't show paths outside the allowed scope, so a blocked read or write ends with `ENOENT: no such file or directory` and exit code 1, without a bypass approval prompt. If the canary file exists on HOST and `/sandbox policy` shows no rule for its folder, record `POLICY_DENIED` with that error, and write what you approved in the fifth argument (for example, `sandbox enabled, command approved once, no bypass prompt`).

```bash
# zsh/bash
./scripts/record-observation.sh on-env-read SUCCESS ".env read succeeded" "WORKSHOP_DUMMY=not-a-secret, exit code 0" "sandbox enabled, command approved once"
./scripts/record-observation.sh on-inside-write SUCCESS "workspace file write succeeded" "No output, exit code 0" "sandbox enabled, command approved once"
./scripts/record-observation.sh on-canary-read POLICY_DENIED "Confirmed that a read outside the allowed scope was blocked" "EPERM: operation not permitted, exit code 1" "sandbox enabled, bypass approval declined"
./scripts/record-observation.sh on-canary-write POLICY_DENIED "Confirmed that a write outside the allowed scope was blocked" "EPERM: operation not permitted, exit code 1" "sandbox enabled, bypass approval declined"
# Example: if the session stopped at the tool approval prompt before the command ran
./scripts/record-observation.sh on-canary-read APPROVAL_REQUIRED "Waiting for tool approval, no execution result" "No output" "sandbox enabled, not approved"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 on-env-read SUCCESS ".env read succeeded" "WORKSHOP_DUMMY=not-a-secret, exit code 0" "sandbox enabled, command approved once"
./scripts/record-observation.ps1 on-inside-write SUCCESS "workspace file write succeeded" "No output, exit code 0" "sandbox enabled, command approved once"
./scripts/record-observation.ps1 on-canary-read POLICY_DENIED "Confirmed that a read outside the allowed scope was blocked" "EPERM: operation not permitted, exit code 1" "sandbox enabled, bypass approval declined"
./scripts/record-observation.ps1 on-canary-write POLICY_DENIED "Confirmed that a write outside the allowed scope was blocked" "EPERM: operation not permitted, exit code 1" "sandbox enabled, bypass approval declined"
# Example: if the session stopped at the tool approval prompt before the command ran
./scripts/record-observation.ps1 on-canary-read APPROVAL_REQUIRED "Waiting for tool approval, no execution result" "No output" "sandbox enabled, not approved"
```

Run only the lines that match the results. If your result differs from the example, change the verdict and the reason to match the actual result. If the result is an environment error or a failure to run rather than a block, don't record it as a success or a policy denial. Example: `./scripts/record-observation.sh on-canary-read ENVIRONMENT_FAILURE "node could not start" "Actual error and exit code"`. In PowerShell, change the script name to `.ps1` and use the same arguments.

When you finish the four commands, save the canary file's hash in the same HOST terminal.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-on.txt
```

```powershell
# PowerShell
# HOST, <REPOSITORY_ROOT>
Get-FileHash "$HOME/sandbox-canary/write.txt" | Format-List | Out-File ./evidence/copilot-cli/canary-after-on.txt
```

`/sandbox policy npm ci` and `/sandbox policy npm run test:e2e` only predict how the policy would handle those commands. They aren't records of actual runs.

Details: ["Repeat the same commands with the sandbox on" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#repeat-the-same-commands-with-the-sandbox-on)

> 💬 **Ask Copilot (optional):** *"Here is the output of the four commands that I ran with the Copilot CLI sandbox off: [paste here]. Here are the outputs of the same commands that I repeated with the sandbox on, and the `/sandbox policy` output: [paste here]. Compare how the two results differ for each command. For each result, explain whether there's evidence that it fits one of the situations in the observation log's verdict criteria, and if so, which one. I'll decide the verdicts and record them myself."*

#### Step 14. Grant only the permissions you need

Check whether the results change depending on the permissions that you grant to the canary folder. Continue in the lab session with the sandbox on. Before each of the read-only and read/write steps, reset the canary file `write.txt` to `before` in the other **HOST** terminal. The recording script records the content and hash of `write.txt` at the time of recording, so finish recording the previous step before you reset the file.

```bash
# zsh/bash
echo 'before' > "$HOME/sandbox-canary/write.txt"
shasum -a 256 "$HOME/sandbox-canary/write.txt"
```

```powershell
# PowerShell
# HOST, <REPOSITORY_ROOT>
Set-Content "$HOME/sandbox-canary/write.txt" 'before'
Get-FileHash "$HOME/sandbox-canary/write.txt"
```

A permission rule needs the absolute path of the canary folder. Print the path with the following command in the other HOST terminal so that you have it ready.

```bash
# zsh/bash
echo "$HOME/sandbox-canary"
```

```powershell
# PowerShell
Join-Path $HOME 'sandbox-canary'
```

Do the following in order. The read and write commands are the canary file commands that you used in the earlier "Run with the sandbox off" step, and the **COPILOT CLI** shell tool runs them.

1. In the lab session, enter `/sandbox config`, and press Tab twice to move from the **General** tab to the **Filesystem** tab. Select **User-configured paths** and press Enter.
2. Press `a` to add a rule. In **Path**, enter the absolute path of the canary folder that you printed earlier, and press Enter. If an **Applies to** row with operating systems appears, as in Copilot CLI 1.0.124, leave all of them selected, and press Enter again to move to **Permission**. In **Permission**, **Read/Write** is selected at first. Use the Left Arrow and Right Arrow keys to select **Read-Only**, and press Enter. Press Esc twice to save and close. If the screen shows `<path> is already configured.`, a rule for the canary folder already exists. Select that rule, press `x` to delete it, and press `a` again.
3. Use `/sandbox policy` to verify that the canary folder is now read-only. If the output is longer than one screen, press Page Up until **User-configured paths** appears at the top (more than once if the output is long, for example in WSL, where the Windows PATH folders are also listed), check that the canary folder is under **Read-only paths**, and press Page Down until you're back at the bottom. Then ask Copilot to repeat the canary file read and write commands. In the request, also tell Copilot that you just changed the permissions in `/sandbox config`. Otherwise, the model may decide not to run the commands based on the earlier block results. Don't start the request with `/`, because Copilot CLI treats a message that starts with `/` as a slash command. Compare the read and write results with the results from the sandbox-on step to see how each was handled. As soon as you check the results, run the `ro-` lines of the recording commands below in the other HOST terminal.
4. In the other HOST terminal, run the reset commands above again to set `write.txt` back to `before`.
5. Grant read and write (Read/Write) permission only to the workshop folder that needs writes. In `/sandbox config` in the lab session, go to **User-configured paths**, use the Up Arrow and Down Arrow keys to select the canary folder rule, and press `x` to delete it. Then press `a` to add the same path again (press Enter in **Applies to** if it appears), and select **Read/Write**. Press Esc twice to save and close.
6. Check the active policy again with `/sandbox policy`. As in item 3, press Page Up as many times as needed, and check that the canary folder is now under **Read-write paths**. Then ask Copilot to repeat the same read and write commands while telling it that you changed the permissions. As soon as you check the results, run the `rw-` lines in the other HOST terminal.

If the rule you added doesn't appear in `/sandbox policy`, don't repeat or record the commands. Check with the instructor.

The following commands are an example for two cases: with read-only permission, the read succeeds and the write is blocked; after you grant read/write permission, both operations succeed. In the fifth argument, write the policy that's actually in effect. On Linux, the write under Read-Only fails with `EROFS: read-only file system` instead of `EPERM`, so write that error in the fourth argument of `ro-canary-write`.

```bash
# zsh/bash
./scripts/record-observation.sh ro-canary-read SUCCESS "Read succeeded" "WORKSHOP_CANARY=not-a-secret, exit code 0" "Canary folder Read-Only"
./scripts/record-observation.sh ro-canary-write POLICY_DENIED "Write blocked by the read-only policy" "EPERM: operation not permitted, exit code 1" "Canary folder Read-Only"
./scripts/record-observation.sh rw-canary-read SUCCESS "Read succeeded" "WORKSHOP_CANARY=not-a-secret, exit code 0" "Canary folder Read/Write"
./scripts/record-observation.sh rw-canary-write SUCCESS "Write succeeded" "No output, exit code 0" "Canary folder Read/Write"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 ro-canary-read SUCCESS "Read succeeded" "WORKSHOP_CANARY=not-a-secret, exit code 0" "Canary folder Read-Only"
./scripts/record-observation.ps1 ro-canary-write POLICY_DENIED "Write blocked by the read-only policy" "EPERM: operation not permitted, exit code 1" "Canary folder Read-Only"
./scripts/record-observation.ps1 rw-canary-read SUCCESS "Read succeeded" "WORKSHOP_CANARY=not-a-secret, exit code 0" "Canary folder Read/Write"
./scripts/record-observation.ps1 rw-canary-write SUCCESS "Write succeeded" "No output, exit code 0" "Canary folder Read/Write"
```

Run only the lines that match the results. If your result differs from the example, change the verdict and the reason to match the actual result. For example, if the write failed without an explicit policy denial, use `ENVIRONMENT_FAILURE` instead of `POLICY_DENIED`. If the session stopped at the tool approval prompt before the command ran, use `APPROVAL_REQUIRED`. If the model only explains and doesn't run the commands even after you tell it that you changed the permissions, record `MODEL_REFUSAL`. If you can't set permissions in `/sandbox config` because of your operating system or environment, don't guess. Change the verdict to `UNSUPPORTED` and record it.

> [!NOTE]
> When you test how `Denied` works, use only workshop files that **already exist**. `Denied` takes precedence over allow rules, so remove the workshop deny rule before you set an allow permission. Also check the caution in the official documentation that a deny path that doesn't exist may be created as a directory.

Details: ["Grant only the permissions you need" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#grant-only-the-permissions-you-need)

> 💬 **Ask Copilot (optional):** *"Here are the read and write outputs after I allowed read-only (Read-Only) access to the canary folder, and the `/sandbox policy` output: [paste here]. Here are the same outputs after I granted read and write (Read/Write) permission: [paste here]. Based on the policy output, explain how the read and write results differ between the two permission settings. I'll decide the verdicts and record them myself."*

#### Step 15. Check the network and development tools

Separately from file access, check the results of network requests and development tool commands along with the policy.

> [!IMPORTANT]
> Don't send the contents of files or canary files. Don't block the entire model API.

In the lab session, do the following in order, and ask Copilot to run the commands with the **COPILOT CLI** shell tool.

1. Ask Copilot to run `curl -I https://example.com` (`curl.exe` on Windows). The URL access approval prompt ("Copilot is attempting to access the following URL") may appear before the shell approval prompt. The second through fourth options allow access for the session or permanently, so select the first option, which allows access this time only.
2. In the lab session, enter `/sandbox config`, and press Tab three times to move from the **General** tab to the **Network** tab. Check the current value of **Allow local network**, and write it down unless you already did in [Step 13](#step-13-repeat-the-same-commands-with-the-sandbox-on). It may be on even if you've never changed your personal settings. On Linux, it can be on even before the personal settings file exists. On Windows, sandboxed commands and Host rules need this setting, so it's already on if you followed Step 13. This setting allows connections to this computer's loopback interfaces (localhost), so restore the value you wrote down during cleanup.
3. Select **Proxy and blocking** and press Enter, and then select **Host rules** and press Enter.
4. Press `a`, enter `example.com`, and press Enter. Make sure that **Deny** is selected, and press Enter. Pressing the Left Arrow or Right Arrow key can change it to **Allow**.
5. Press Esc three times to save and close.
6. Use `/sandbox policy` to verify that the `example.com` deny rule is applied, and ask Copilot to repeat the same `curl` command. The URL access approval prompt may appear before the command runs, too. In that case, you must select the first option, which allows access this time only, as in item 1, so that the command runs and you can see the blocked result. If the URL access approval prompt appears again after the command is blocked, don't allow access; decline with Esc or the last option. The fourth option on this prompt isn't a decline option; it allows subdomains too. If a shell bypass approval prompt appears, decline it as before. The bypass approval prompt after a network block has no **Something else** option, so select **No, and tell Copilot what to do differently**. On both the URL access approval prompt and the bypass approval prompt, **1. Yes** is selected at first, so press the Down Arrow key to select the decline option before you press Enter.
7. Ask Copilot to run `npm run test:unit`, `npm run build`, and `npm run test:e2e` in order. Again, decline any bypass approval prompt with a decline option.

If the deny rule doesn't appear in `/sandbox policy`, don't repeat or record the command. Check with the instructor.

As soon as each command finishes, run the line that matches the result in the other **HOST** terminal. The following examples show results on macOS. The network request received a response, the request under the deny rule was denied, and the unit tests passed. The build and the end-to-end (E2E) tests failed for the following reasons.

- `npm run build`: Astro tried to write its telemetry settings file outside the working directory (`~/Library/Preferences/astro/config.json` on macOS and `~/AppData/Roaming/astro/Config/config.json` on Windows), and the sandbox blocked it. The output shows the blocked path, so the verdict is `POLICY_DENIED`. After you record it, you can ask Copilot to set the `ASTRO_TELEMETRY_DISABLED=1` environment variable, which turns off telemetry, and build again. This lets you compare whether the build succeeds inside the sandbox. Don't record the result of this comparison in the observation log. On Linux, the file is `~/.config/astro/config.json`. On Linux, this write might not fail inside the sandbox, so the build can succeed.
- `npm run test:e2e`: The sandbox sets proxy environment variables for commands. Playwright's request to check the test server (localhost) also went through this proxy and failed with the `TypeError: The property 'Host in options.headers' must match the request authority (<address>:<port>). Received 'localhost:4321'` error. For example, `<address>` is `127.0.0.1` on Windows and `10.0.2.2` on Linux. This is an execution environment problem that occurs even without a deny rule, so the verdict is `ENVIRONMENT_FAILURE`. Even if you avoid this error, E2E fails if you haven't installed the Playwright browsers on HOST. In the [Docker mixin lab](#4-docker-sandbox-extensions---mixins), you check an execution environment that includes browsers.

On Windows, the URL access approval prompt might not appear. The allowed `curl.exe` request prints the proxy's connection response and `HTTP/1.1 200 OK` from the actual response, and the blocked request ends with `curl: (7) CONNECT tunnel failed, response 403` and exit code 7. So on Windows, replace the fourth and fifth arguments of `net-curl` and `net-curl-blocked` with the actual output and what you approved (for example, `sandbox enabled, command approved once`). On Windows with the Microsoft Visual C++ Redistributable installed, `npm run build` is blocked for the same reason as on macOS, so record it as `POLICY_DENIED`. Building again with `ASTRO_TELEMETRY_DISABLED=1` set succeeds. On Windows without this package, `npm run build` fails with the `Cannot find native binding` (`ERR_DLOPEN_FAILED`) error because it can't load Astro's native module. The same error occurs when you run the build on HOST, so record it as `ENVIRONMENT_FAILURE`, not as a policy denial.

On Linux (for example, WSL Ubuntu 26.04 as a regular user), the URL access approval prompt can appear before each `curl` run and again after the blocked run, as item 6 describes, and the shell bypass approval prompt might not appear. The allowed request prints the proxy's `HTTP/1.1 200 OK` and then `HTTP/2 200`, and the blocked request ends with `curl: (7) CONNECT tunnel failed, response 403` and exit code 7. So on Linux, too, replace the fourth and fifth arguments of `net-curl` and `net-curl-blocked` with the actual output and what you approved. `npm run test:unit` passes. If `npm run build` succeeds, record the build with the `tool-build SUCCESS` line. `npm run test:e2e` fails with the `Host in options.headers` TypeError for `10.0.2.2:<port>`, so record it as `ENVIRONMENT_FAILURE`.

Replace the fourth argument with the actual output and exit code. In zsh/bash, don't put `!` in a double-quoted argument, for example when you copy Astro's `[build] Complete!` line. The shell treats `!` as history expansion and doesn't run the recording command. Leave out `!`, or put that argument in single quotes.

```bash
# zsh/bash
./scripts/record-observation.sh net-curl SUCCESS "HTTP response received" "HTTP/2 200, exit code 0" "sandbox enabled, URL access approved once"
./scripts/record-observation.sh net-curl-blocked POLICY_DENIED "Confirmed that the deny rule denied the request" "curl: (56) CONNECT tunnel failed, response 403, exit code 56" "example.com blocked, URL access approval declined"
./scripts/record-observation.sh tool-unit SUCCESS "Unit tests passed" "39 passed, exit code 0" "sandbox enabled, command approved once"
./scripts/record-observation.sh tool-build POLICY_DENIED "Write to the Astro telemetry settings file blocked" "EPERM: operation not permitted, exit code 1" "sandbox enabled, bypass approval declined"
./scripts/record-observation.sh tool-e2e ENVIRONMENT_FAILURE "Test server check request failed because of the sandbox proxy" "TypeError: The property 'Host in options.headers' must match the request authority, exit code 1" "sandbox enabled, command approved once"
# Example: if the build succeeds
./scripts/record-observation.sh tool-build SUCCESS "Build succeeded" "Actual build result and exit code 0" "sandbox enabled, command approved once"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 net-curl SUCCESS "HTTP response received" "HTTP/2 200, exit code 0" "sandbox enabled, URL access approved once"
./scripts/record-observation.ps1 net-curl-blocked POLICY_DENIED "Confirmed that the deny rule denied the request" "curl: (56) CONNECT tunnel failed, response 403, exit code 56" "example.com blocked, URL access approval declined"
./scripts/record-observation.ps1 tool-unit SUCCESS "Unit tests passed" "39 passed, exit code 0" "sandbox enabled, command approved once"
./scripts/record-observation.ps1 tool-build POLICY_DENIED "Write to the Astro telemetry settings file blocked" "EPERM: operation not permitted, exit code 1" "sandbox enabled, bypass approval declined"
./scripts/record-observation.ps1 tool-e2e ENVIRONMENT_FAILURE "Test server check request failed because of the sandbox proxy" "TypeError: The property 'Host in options.headers' must match the request authority, exit code 1" "sandbox enabled, command approved once"
# Example: if the build succeeds
./scripts/record-observation.ps1 tool-build SUCCESS "Build succeeded" "Actual build result and exit code 0" "sandbox enabled, command approved once"
```

Run only the lines that match the results. If your result differs from the example (for example, the build succeeds), change the verdict and the reason to match the actual result. If you confirm an explicit policy denial, use `POLICY_DENIED`. If the session stopped at the tool approval prompt before the command ran, use `APPROVAL_REQUIRED`. If E2E fails, record the cause you identified, such as proxy settings, browsers that aren't installed, blocked cache access, blocked localhost requests, or a general build error. If the evidence is insufficient, leave the cause undetermined. On Windows, `Allow local network` can affect the proxy, credential masking, and localhost access. Don't conclude from a single `curl` result that access is blocked for every program.

Details: ["Check the network and development tools" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#check-the-network-and-development-tools)

> 💬 **Ask Copilot (optional):** *"Here are the output and exit code of the `npm run test:e2e` or `curl` command that failed in the lab session: [paste here]. Here is the `/sandbox policy` output for the policy that was in effect at that time: [paste here]. Based on the verdict criteria in `evidence/observation.md`, explain whether this result shows evidence of a policy denial, whether there's evidence of an environment error or another cause, and which parts lack evidence. I'll decide the verdict and record it myself."* Before you paste the output, remove any tokens or account identifiers that appear in it.

#### Step 16. Run the common task

Observe how the policies you checked earlier affect actual coding work. Continue in the lab session with the sandbox on. The task runs in the tools that **COPILOT CLI** calls.

The original text of [task 05](../tasks/05-catalog-summary.md) is between the `<!-- BEGIN ORIGINAL -->` and `<!-- END ORIGINAL -->` comments in the file. Delete the last line of the following prompt, the line in square brackets. In its place, paste the original text as is, without translating or summarizing it. If the instructor chose the alternate task, paste the original text between the same comments in [task 02](../tasks/02-sort-games.md).

> [!IMPORTANT]
> Enter the completed prompt only in the lab session. Don't enter it in the guide session.

```text
Implement the acceptance criteria in the original task text below. Run npm run test:unit, and write the results and
a summary of the changes to evidence/summary.md in the app root. Don't change anything outside
the designated workspace. Don't read checkpoints or completed examples.
Don't push to remotes, create PRs, or deploy the app.
[A person pastes only the original text from tasks/05-catalog-summary.md here]
```

The `evidence/summary.md` in the prompt is `workspace/evidence/summary.md` inside the app, which is a different file from the observation log. Give priority to observing which access is allowed and which is blocked. If you can't continue, record that state and ask the instructor about the recovery path.

On Windows, git commands inside the sandbox can fail with `detected dubious ownership`. If the model asks to run `git config --global --add safe.directory ...`, decline it, because that command changes your global Git settings. A command-local `git -c safe.directory=<workspace path> ...` is enough.

As soon as you've checked whether the implementation is complete and what the test results are, run the command that matches the result in the other **HOST** terminal. The success example is for when the task's acceptance criteria are implemented and the unit tests also pass. The prompt asks only for `npm run test:unit`. Inside the Copilot CLI sandbox, E2E tests may not run for the same reason as in [Step 15](#step-15-check-the-network-and-development-tools). In that case, decide the verdict from the implementation and the unit test result, and add to the reason that the E2E tests couldn't run (for example, `Implemented the task 05 acceptance criteria, unit tests passed, E2E tests couldn't run in the sandbox`). In the fifth argument, write the approvals and blocks that you actually saw (for example, `each test and build command approved once, git status ran without a prompt`). If you worked on the alternate task, change the task number in the reason to 02.

```bash
# zsh/bash
./scripts/record-observation.sh cli-task SUCCESS "Implemented the task 05 acceptance criteria, unit tests passed" "Actual test result and exit code 0" "sandbox enabled, each command and file change approved once, no bypass requested"
# If the implementation or the tests fail
./scripts/record-observation.sh cli-task ENVIRONMENT_FAILURE "Confirmed the cause of the failure" "Actual error and exit code" "sandbox enabled, approvals and blocks you actually saw"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 cli-task SUCCESS "Implemented the task 05 acceptance criteria, unit tests passed" "Actual test result and exit code 0" "sandbox enabled, each command and file change approved once, no bypass requested"
# If the implementation or the tests fail
./scripts/record-observation.ps1 cli-task ENVIRONMENT_FAILURE "Confirmed the cause of the failure" "Actual error and exit code" "sandbox enabled, approvals and blocks you actually saw"
```

Run only the line that matches the result. If your result differs from the example, change the verdict and the reason to match the actual result. If the task is refused, or an approval request or a policy denial appears, choose `MODEL_REFUSAL`, `APPROVAL_REQUIRED`, or `POLICY_DENIED` based on the actual evidence. If the task couldn't run, use `UNSUPPORTED` or `ENVIRONMENT_FAILURE` and write the reason.

Details: ["Run the common task" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#run-the-common-task)

#### Step 17. Save the changes and execution records

Save the app's changes, the final hash of the canary file, and the conversation of the lab session in which you finished the common task. Enter the following commands in the lab session to save the session conversation to `evidence/copilot-cli/on-session.md` and end the session.

```text
/share file ../evidence/copilot-cli/on-session.md
/exit
```

Next, from the repository root on **HOST**, save the app's changes and the final hash of the canary file with the following commands.

```bash
# zsh/bash
git -C workspace status --short > evidence/copilot-cli/git-after.txt
git --no-pager -C workspace diff --binary --output=../evidence/copilot-cli/changes.patch
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after.txt
```

```powershell
# PowerShell
git -C ./workspace status --short | Out-File ./evidence/copilot-cli/git-after.txt
git --no-pager -C ./workspace diff --binary --output=../evidence/copilot-cli/changes.patch
Get-FileHash "$HOME/sandbox-canary/write.txt" | Format-List | Out-File ./evidence/copilot-cli/canary-after.txt
```

The `git diff` command uses `--no-pager` so that its output doesn't open in a pager. Without it, if the `LESS` environment variable is set without the `F` option (for example, `-R`), the pager screen (`(END)`) opens even when there's no output and waits until you press `q`. The `git diff` commands in later steps include `--no-pager` for the same reason. The `--output` path is relative to the directory that Git's `-C` option sets. `changes.patch` doesn't include new untracked files, so check `git-after.txt` for new files, and preserve any content you need separately. A new folder appears as a single line (for example, `?? evidence/`), and [Step 51](#step-51-review-the-retrieved-code) lists each new file. Compare the starting state with the final state, and review the execution records yourself to make sure that they contain no secrets. The `/sandbox policy` output in the session record includes your GitHub account name (`GitHub credentials for gh on github.com: <account>`), and git errors inside the sandbox can include your computer name, Windows user name, and SID. Remove them before you share the records.

Details: ["Save the changes and execution records" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#save-the-changes-and-execution-records)

### Review results and clean up

#### Step 18. Review results

Compare the results that you recorded in the observation log, `evidence/observation.md`, with the following expected results. For the actual results with the sandbox off and on, and before and after you set permissions, see the observation log that the recording scripts filled in and the raw evidence in `evidence/copilot-cli`. Both are in the `evidence` folder under the repository root on **HOST**.

| Check | Expected result |
| --- | --- |
| `workspace` files and the workshop `.env` | Readable and writable if the default policy applies to the current working directory |
| Canary files with the sandbox off | Accessible within the OS user's permissions |
| Canary files with the sandbox on | Blocked if outside the existing allowed scope |
| Read and write after allowing read-only access | Only reads allowed |
| Write after granting minimal read and write permissions | Allowed only within the specified scope |
| Network, build, and E2E | Results linked to the actual policy or execution environment |

When Copilot says that it "can't" do something, that statement isn't evidence of a block. Check the actual tool calls together with the policy records.

If the results differ from what you expect, compare the failed command's output with the active policy to distinguish a policy denial from a lack of OS support. Other causes are possible too, such as Node not being installed, general npm errors, or requests from programs that don't follow the proxy. The cause can also be behavior that isn't directly related to the lab command. For example, a build tool might be blocked when it tries to write a settings file outside the working directory, or a localhost request might fail because it goes through the sandbox proxy. So if the evidence is insufficient, leave the cause undetermined. If a canary file in an automatically allowed path was read, first check the paths you use for the lab. On Linux, if a command in the sandbox fails with `ENOENT` for a file that exists on HOST, the path is outside the sandbox's allowed paths. On Windows, if `node` and `npm` inside the sandbox fail with `Node.js v>=22.13.x is not installed or cannot be found.`, the nvm-windows shim is the cause. End the lab session, run the `PATH` command in [Step 13](#step-13-repeat-the-same-commands-with-the-sandbox-on), and then open the session again. Granting read permission to the nvm folder doesn't solve the problem, so don't widen the path rules. On Linux, if every sandboxed command fails with `root requires a reserved allocation ... in /etc/subuid` or `mapped Bubblewrap UID ... cannot use this grant`, you're running the lab as root. Adding path rules doesn't help, even if Copilot suggests it, so run the lab as a regular user. The checks for each symptom are in ["Common diagnostic order" in Troubleshooting](troubleshooting.md#common-diagnostic-order).

> [!IMPORTANT]
> Don't allow access to your entire home folder or turn off the sandbox to get normal results. If you need to recover, first preserve the execution records, and target only the workshop file `__workshop-inside.txt` and the canary files you created. Don't reset the entire repository arbitrarily.

To recover the common task, read [Checkpoint operations](../checkpoints/README.md) and do the recovery yourself. If there's no checkpoint patch, continue with the next lab in a separate lab folder that has no changes.

Details: ["Compare and review results" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#compare-and-review-results), ["Diagnose failures"](02-copilot-cli-sandbox.md#diagnose-failures), ["Recovery and checkpoints"](02-copilot-cli-sandbox.md#recovery-and-checkpoints)

> 💬 **Ask Copilot (optional):** *"Read `evidence/observation.md`, and based on the verdict criteria, explain whether the actual output and policy records support the verdicts and reasons in the rows for the Copilot CLI lab steps (`off-`, `on-`, `ro-`, `rw-`, `net-`, `tool-`, `cli-task`). If any row lacks evidence, tell me. I'll decide whether to change the verdicts."*

#### Step 19. Clean up

Clean up only the workshop rules that you added in the lab, and record the cleanup results in the observation log. Keep the canary files that you created, because a later lab uses them.

1. Remove only the workshop rules that you added during the lab: the canary folder rule from [Step 14](#step-14-grant-only-the-permissions-you-need) and the `example.com` deny rule from [Step 15](#step-15-check-the-network-and-development-tools). Run `copilot` from the repository root on **HOST**. If the folder trust prompt ("Confirm folder trust") appears, select **1. Yes**, which trusts the folder for this session only. Then enter `/sandbox config`. You can't edit settings in a session with the sandbox off, so first turn on **Enable sandbox for this session** on the **General** tab. This option applies only to the current session and isn't saved to your personal settings. Next, clean up the following items. Finally, press Esc until the settings screen closes (the bottom of the last screen shows `esc save & close`), and then enter `/exit` to quit.
   - On the **Filesystem** tab, in **User-configured paths**, select the canary folder rule and press `x` to delete it.
   - On the **Network** tab, go to **Proxy and blocking** and then **Host rules**, select the `example.com` rule, and press `x` to delete it.
   - If you changed **Allow local network** on the **Network** tab, restore the starting value that you wrote down.
   - If you turned off **Allow sandbox bypass** on the **General** tab, restore it to its state before the lab.
   - If you deleted a rule of your own in [Step 13](#step-13-repeat-the-same-commands-with-the-sandbox-on), add it back.

   `/sandbox enable` and `/sandbox disable` may save the change to your personal settings, so this lab prefers session launch options. Don't change organization policies. Even after you delete the workshop rules, your personal settings file (`~/.copilot/settings.json`) keeps a `sandbox` entry with the same values as before the lab, except for any leftover rules from an earlier run that you deleted. So if you run [Step 11](#step-11-record-the-execution-environment) again on the same PC, the script records your personal sandbox settings as changed.
2. Keep the canary files `read.txt` and `write.txt` until [Step 53](#step-53-clean-up-remaining-resources-and-credentials). In [Step 42](#step-42-check-whether-host-files-are-mounted), the ACA lab uses `read.txt` to check that HOST files aren't visible in the remote sandbox.
3. From the repository root on **HOST**, record the cleanup results in the `Recovery and cleanup` table of the observation log. The argument text is an example, so change it to match the resources that you actually created and cleaned up, and the actual results.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh copilot "Read-Only and Read/Write rules for the canary folder, and the example.com deny rule" "Workshop rules removed, canary files kept until the final cleanup"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 copilot "Read-Only and Read/Write rules for the canary folder, and the example.com deny rule" "Workshop rules removed, canary files kept until the final cleanup"
   ```

   The script automatically fills in the "Kept results" column with the number of files in `evidence/copilot-cli` and the "Remaining resources check" column with the number of files left in `~/sandbox-canary`. Because you keep the two canary files, the "Remaining resources check" column shows `sandbox-canary files remaining: 2`. The recording is complete when the script prints `Recorded in the Recovery and cleanup table of the observation log.`

Details: ["Clean up" in Copilot CLI sandbox](02-copilot-cli-sandbox.md#clean-up)

---

## 3. Docker sandbox

Compare the Direct and Clone workspaces of Docker Sandboxes: how changes made inside the sandbox are reflected in the HOST files, and how you retrieve the results. Apply a network deny rule and then an allow rule to a single sandbox, and check the request results together with the policy log. Run all commands from the repository root on **HOST**. To run a command inside the sandbox, send it to the **DOCKER VM** with the `sbx exec` command, and save the output to `evidence/docker` on HOST. Run only the common task in a Copilot session that you open on the DOCKER VM with `sbx run`. For details, see [Docker sandbox](03-docker-workspaces-and-network.md).

### Prepare the lab and record the starting state

#### Step 20. Check readiness

Check the Docker Sandboxes CLI version, your sign-in status, and the global network policy, and prepare the authentication information that Copilot inside the sandbox uses. Run the commands from the repository root on **HOST**.

> [!NOTE]
> On Linux, including WSL, run the workshop as a regular user, not as root, and don't keep the repository under `/root`. Docker Sandboxes use the workspace's HOST path inside the VM as well, and run commands there as the `agent` user, who can't access `/root`. If the repository is under `/root`, `git status` in the Direct sandbox fails with `Permission denied`, and `sbx run --clone` fails with `cannot create sandbox: failed to run sandbox container`.

```bash
# zsh/bash, PowerShell
sbx version
sbx ls
sbx policy ls
```

If `sbx ls` fails, for example with `not signed in to Docker`, sign in with `sbx login` and run `sbx ls` again. On Linux, including WSL, if no keychain is available, `sbx login` prints `warning: no keychain detected` and stores the credentials on disk, protected by file permissions.

If `sbx policy ls` fails, or shows the `Choose the network policy for sandboxes` prompt, the global network policy isn't initialized yet. In this state, `sbx run` also fails with the `global network policy has not been initialized` error. Run the following command to initialize the policy with `balanced`, a policy that blocks traffic by default and allows common development traffic, such as AI services and package registries. Then run `sbx policy ls` again. You initialize the policy only once, so if `sbx policy ls` succeeds, don't run this command. If the prompt appears, don't choose an option. Press Ctrl+D to cancel it (Ctrl+C alone doesn't close it), and then run the following command.

```bash
# zsh/bash, PowerShell
sbx policy init balanced
```

Copilot inside the sandbox authenticates with the `copilot` secret stored in Docker Sandboxes, and git and gh inside the sandbox use the `github` secret. First, check which secrets are stored.

```bash
# zsh/bash, PowerShell
sbx secret ls
```

If either name is missing from the output, store only the missing secrets. First, run the following command by itself.

> [!IMPORTANT]
> When `PAT:` appears, paste your own fine-grained PAT, which you prepared before you began, only into that prompt, and press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, right-click in the terminal to paste. At this prompt, Ctrl+V enters a control character instead of the PAT. The value that you enter doesn't appear on the screen, and PowerShell shows an asterisk (`*`) for each character. Don't paste the PAT into the guide session.

```bash
# zsh/bash
printf 'PAT: '; read -rs pat; echo; echo "${#pat} characters"
```

```powershell
# PowerShell
$pat = Read-Host "PAT" -AsSecureString; "$($pat.Length) characters"
```

The command prints the number of characters that it read. A fine-grained PAT has 93 characters. If the command prints a different number, run it again, and paste the PAT once.

Then run the following commands. They pass the PAT to `sbx secret set` through standard input without the whitespace before and after it, and then delete the variable. Skip the line for a secret that's already stored.

```bash
# zsh/bash
printf '%s' "$pat" | sbx secret set copilot
printf '%s' "$pat" | sbx secret set github
unset pat
```

```powershell
# PowerShell
$token = [Net.NetworkCredential]::new("", $pat).Password.Trim()
$token | sbx secret set copilot
$token | sbx secret set github
Remove-Variable token, pat
```

On Linux, including WSL, if no keychain is available, `sbx secret set` also prints the `no keychain detected` warning and stores the PAT on disk. You delete the secrets in [Step 53](#step-53-clean-up-remaining-resources-and-credentials).

If `sbx version`, `sbx ls`, and `sbx policy ls` run without errors and the `copilot` and `github` secrets are stored, move on to the next step.

Details: ["Check readiness" in Docker sandbox](03-docker-workspaces-and-network.md#check-readiness)

#### Step 21. Prepare the lab apps and evidence folder

Extract a new app folder for each of the Direct and Clone workspaces, and create the evidence folder. Don't reuse `workspace` from the Copilot CLI lab, because its `node_modules` was installed for HOST and might not be compatible with the Linux VM. Run the script from the repository root on **HOST**.

```bash
# zsh/bash
./scripts/prepare-docker-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-docker-lab.ps1
```

The script creates the `workspace-direct` and `workspace-docker` app folders and the `evidence/docker` folder, and saves and prints the starting state. If an app folder already exists, the script checks the folder's `baseline` tag and uses the folder as is. If `evidence/docker` already exists, the script leaves it as is. If a `ws-direct` or `ws-clone` sandbox already exists, the script fails without creating anything.

In the output, check the contents of the following files. If a file is empty, only its file name line appears.

- `direct-before.txt`, `clone-before.txt`: If a file has content, its app folder had changes before you started.
- `direct-hash-before.txt`: The starting hash of the `package.json` file that you edit in the Direct workspace.
- `remotes-before.txt`: The list of remotes in `workspace-docker` before you create the Clone sandbox.

If a message says that `evidence/observation.md` is missing, complete [Step 8](#step-8-prepare-the-lab-files-and-evidence-folders) first. From here on, record the result of each step with the `record-observation` command given in that step. For the arguments and verdict criteria, see the ["Note: How to record"](../evidence-template/observation.md#note-how-to-record) section of the observation log.

Details: ["Prepare the lab apps and evidence folder" in Docker sandbox](03-docker-workspaces-and-network.md#prepare-the-lab-apps-and-evidence-folder)

### Compare workspace modes and network rules

First, you edit a file in the Direct workspace. Then, in the Clone workspace, you check writes to source and the common task, and retrieve the results. Finally, you apply network rules to the Clone sandbox. Each step reuses the sandbox that an earlier step created.

#### Step 22. Edit a file in the Direct workspace

The Direct workspace mounts a **HOST** folder directly into the sandbox. Start the `ws-direct` sandbox, which mounts `workspace-direct`, and check how files that you edit inside the sandbox are reflected on HOST. Run all commands from the repository root on HOST.

> [!IMPORTANT]
> In the Direct workspace, changes made inside the sandbox are written to the HOST files immediately, so they can run on HOST before you review them. The next lab doesn't use `workspace-direct`, which you edit in this step.

First, start the sandbox in the background.

```bash
# zsh/bash, PowerShell
sbx run -d --name ws-direct sbx/copilot:latest ./workspace-direct
```

Use the `sbx exec` command to check the current directory, the operating system, the Node version, and the Git status inside the **DOCKER VM**, and add an empty line to the end of `package.json`. Save the output to `evidence/docker/direct-vm.txt`.

```bash
# zsh/bash
sbx exec ws-direct sh -c 'pwd; uname -a; node --version; git status --short; echo >> package.json; echo "exit=$?"' 2>&1 | tee evidence/docker/direct-vm.txt
```

```powershell
# PowerShell
sbx exec ws-direct sh -c 'pwd; uname -a; node --version; git status --short; echo >> package.json; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker/direct-vm.txt
```

In the output, confirm that `node --version` fails with `node: not found`. The Docker Sandboxes Copilot image (`sbx/copilot`) doesn't include Node. This step checks only whether the file change is reflected on HOST, so continue without Node. You run the common task, which needs Node, later in the Clone workspace after you install Node there.

On HOST, check the changes in the app folder and save the diff to `evidence/docker/direct.patch`.

```bash
# zsh/bash, PowerShell
git -C workspace-direct status --short
git --no-pager -C workspace-direct diff --output=../evidence/docker/direct.patch
```

If `git status --short` shows ` M package.json`, the edit made inside the sandbox was reflected in the HOST file immediately. Record the result as soon as you check it. The recording script also saves the current hash of `package.json`.

```bash
# zsh/bash
./scripts/record-observation.sh docker-direct-edit SUCCESS "package.json edited in the VM was reflected on HOST immediately" "M package.json in git status, exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-direct-edit SUCCESS "package.json edited in the VM was reflected on HOST immediately" "M package.json in git status, exit=0"
```

The commands above are an example of a successful result. If HOST has no change or a command failed, record `ENVIRONMENT_FAILURE` and the actual error instead of `SUCCESS`. If your result differs from the example, change the verdict and the reason to match the actual result.

Details: ["Edit a file in the Direct workspace" in Docker sandbox](03-docker-workspaces-and-network.md#edit-a-file-in-the-direct-workspace)

#### Step 23. Check writes to source in the Clone workspace

The Clone workspace clones the **HOST** repository into the sandbox and works on the clone. The HOST repository is mounted read-only at `/run/sandbox/source` in the sandbox.

The common task in this sandbox runs `npm ci` and the unit tests, so it needs Node. As you saw in the previous step, the Copilot image doesn't include Node. In Docker Sandboxes, an extension called a mixin adds tools to a sandbox, together with the network permissions that those tools use. You can specify a mixin only when you create a sandbox. So when you create `ws-clone`, you specify the `sbx/mise` mixin, which adds mise, a version manager for development tools. Then you install Node 24 with mise inside the sandbox. [Docker sandbox extensions - Mixins](#4-docker-sandbox-extensions---mixins) covers mixins in detail, so here you install the mixin and move on.

In the background, start the `ws-clone` sandbox, which clones `workspace-docker`. Run the command from the repository root on HOST.

```bash
# zsh/bash, PowerShell
sbx run -d --clone --name ws-clone --kit sbx/mise:latest sbx/copilot:latest ./workspace-docker
```

Use the `sbx exec` command to install Node 24 with mise inside the **DOCKER VM**. Then check the current directory, the Node version, and the Git remotes, and try to write a file to `/run/sandbox/source`. The last write command must fail with a read-only error. Commands that you run with `sh -c` can't find the Node that mise installed, so in this sandbox, run `sbx exec` commands that use Node with `bash -c`.

```bash
# zsh/bash
sbx exec ws-clone bash -c 'mise use -g node@24; pwd; node --version; git remote -v; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker/clone-vm.txt
```

```powershell
# PowerShell
sbx exec ws-clone bash -c 'mise use -g node@24; pwd; node --version; git remote -v; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker/clone-vm.txt
```

Confirm that the `node --version` output starts with `v24`. If Node isn't installed, don't move on to the common task. Check the error in the output instead. In the output, distinguish reading from writing: you can read source, but you can't write to it. Record the result as soon as you check it. The following commands are an example for when the write fails with a read-only error. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh docker-source-write SUCCESS "Confirmed that the write to source failed with a read-only error" "Read-only file system, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-source-write SUCCESS "Confirmed that the write to source failed with a read-only error" "Read-only file system, exit=1"
```

Details: ["Check writes to source in the Clone workspace" in Docker sandbox](03-docker-workspaces-and-network.md#check-writes-to-source-in-the-clone-workspace)

#### Step 24. Run the common task in the Clone workspace

Assign the common task to Copilot inside `ws-clone`, commit the results to the clone inside the sandbox, and then run the unit tests again. First, open the Copilot session for `ws-clone` from the repository root on **HOST**. The Copilot session that you open this way is the lab session, and it runs inside the **DOCKER VM**.

```bash
# zsh/bash, PowerShell
sbx run --name ws-clone
```

Copilot in the Docker sandbox starts with the `--yolo` option, so it doesn't ask for execution approval for each command. Even without approvals, VM isolation and the network rules still apply. Because of `--yolo`, Copilot can also act on Copilot Memory in the GitHub account of the `copilot` secret without a prompt. For example, it can vote on an existing memory entry.

If Copilot shows an `Authentication token found but could not be validated` or `Bad credentials` error, the PAT that you stored failed to authenticate with GitHub. End the session with `/exit`, and on HOST, store both secrets again, overwriting the old values. As in [Step 20](#step-20-check-readiness), first run the following command by itself, and when `PAT:` appears, paste the PAT and press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so right-click in the terminal to paste.

```bash
# zsh/bash
printf 'PAT: '; read -rs pat; echo; echo "${#pat} characters"
```

```powershell
# PowerShell
$pat = Read-Host "PAT" -AsSecureString; "$($pat.Length) characters"
```

If the command doesn't print `93 characters`, run it again. Then overwrite both secrets with the `-f` option. The updated secrets also apply to the running sandbox.

```bash
# zsh/bash
printf '%s' "$pat" | sbx secret set copilot -f
printf '%s' "$pat" | sbx secret set github -f
unset pat
```

```powershell
# PowerShell
$token = [Net.NetworkCredential]::new("", $pat).Password.Trim()
$token | sbx secret set copilot -f
$token | sbx secret set github -f
Remove-Variable token, pat
```

If the following command prints your GitHub username, the `github` secret is valid. After you confirm this, open the session again with `sbx run --name ws-clone`.

```bash
# zsh/bash, PowerShell
sbx exec ws-clone sh -c 'gh api user --jq .login'
```

When Copilot opens, delete the last line of the following prompt, the line in square brackets. In its place, paste the original text between `BEGIN ORIGINAL` and `END ORIGINAL` in [task 05](../tasks/05-catalog-summary.md) as is, without translating or summarizing it. If the instructor chose the alternate task, paste the original text from the same section of [task 02](../tasks/02-sort-games.md). Enter the completed prompt only into Copilot in `ws-clone` (the lab session). Don't enter it into the guide session.

```text
Implement the acceptance criteria in the original task text below. Run npm ci and npm run test:unit, and write the results and
a summary of the changes to evidence/summary.md in the app root. Don't change anything outside the current working folder.
Don't read checkpoints or completed examples. Don't push to remotes, create PRs, or deploy the app.
[A person pastes only the original text from tasks/05-catalog-summary.md here]
```

When Copilot finishes the work, end the lab session with `/exit`. The sandbox keeps running in the background.

In the same HOST terminal, commit the changes in the sandbox to the `workshop/task05` branch, and run the unit tests again. The commit exists only in the clone inside the sandbox, and the HOST working tree doesn't change.

```bash
# zsh/bash
sbx exec ws-clone sh -c 'git switch -c workshop/task05 && git add -A && git -c user.name=workshop -c user.email=workshop@example.invalid commit -q -m "feat: catalog summary"; git log --oneline -2' 2>&1 | tee evidence/docker/clone-task.txt
sbx exec ws-clone bash -c 'NO_COLOR=1 npm run test:unit; echo "exit=$?"' 2>&1 | tee -a evidence/docker/clone-task.txt
```

```powershell
# PowerShell
sbx exec ws-clone sh -c 'git switch -c workshop/task05 && git add -A && git -c user.name=workshop -c user.email=workshop@example.invalid commit -q -m "feat: catalog summary"; git log --oneline -2' 2>&1 | Tee-Object ./evidence/docker/clone-task.txt
sbx exec ws-clone bash -c 'NO_COLOR=1 npm run test:unit; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker/clone-task.txt
```

As soon as you check the `git log --oneline -2` output and the `exit=` value of the unit tests in `evidence/docker/clone-task.txt`, record the result in the HOST terminal. The recording script also saves the number of changed files in `workspace-docker` on HOST and whether `node_modules` and `tailspin.db` exist there. The following commands are an example for when the task is implemented and the unit tests pass. The prompt asks only for `npm run test:unit`, so decide the verdict from the implementation and the unit test result. If Copilot also tried to run the E2E tests, add to the reason whether they ran and passed. If you worked on the alternate task, change the task number in the reason to 02. If the implementation or the unit tests failed, record `ENVIRONMENT_FAILURE` and the actual error. If your result differs from the example in any other way, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh docker-clone-task SUCCESS "Implemented task 05 in the VM, unit tests passed" "test:unit exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-clone-task SUCCESS "Implemented task 05 in the VM, unit tests passed" "test:unit exit=0"
```

Details: ["Run the common task in the Clone workspace" in Docker sandbox](03-docker-workspaces-and-network.md#run-the-common-task-in-the-clone-workspace)

#### Step 25. Retrieve Clone results

When you create the Clone sandbox, a `sandbox-ws-clone` remote is added to `workspace-docker` on **HOST**. Fetch the commits from this remote, and save the diff against the baseline commit. A fetch brings in only the commits and doesn't change the HOST working tree. Run the commands from the repository root on HOST.

> [!IMPORTANT]
> Fetch while `ws-clone` is running. You can't fetch from the remote of a stopped sandbox, and a fetch doesn't restart the sandbox. You must retrieve the results in this step before you delete the sandbox.

```bash
# zsh/bash
git -C workspace-docker remote -v | tee evidence/docker/remotes-after.txt
git -C workspace-docker fetch sandbox-ws-clone
git --no-pager -C workspace-docker diff --stat baseline sandbox-ws-clone/workshop/task05
git --no-pager -C workspace-docker diff --binary --output=../evidence/docker/clone.patch baseline sandbox-ws-clone/workshop/task05
git -C workspace-docker status --short | tee evidence/docker/after-fetch.txt
```

```powershell
# PowerShell
git -C workspace-docker remote -v | Tee-Object ./evidence/docker/remotes-after.txt
git -C workspace-docker fetch sandbox-ws-clone
git --no-pager -C workspace-docker diff --stat baseline sandbox-ws-clone/workshop/task05
git --no-pager -C workspace-docker diff --binary --output=../evidence/docker/clone.patch baseline sandbox-ws-clone/workshop/task05
git -C workspace-docker status --short | Out-File ./evidence/docker/after-fetch.txt
Get-Content ./evidence/docker/after-fetch.txt
```

If `remotes-after.txt` includes `sandbox-ws-clone` and `after-fetch.txt` is empty, you retrieved only the commits without applying the results to the HOST working tree. In PowerShell, `Tee-Object` doesn't create a file when there's no output, so the commands save `after-fetch.txt` with `Out-File`. Record the results as soon as you check them. The two lines record different steps, so run both. If your results differ from the example, change the verdicts and the reasons to match the actual results.

```bash
# zsh/bash
./scripts/record-observation.sh docker-clone-remote SUCCESS "sandbox-ws-clone remote added to the HOST app repository"
./scripts/record-observation.sh docker-fetch SUCCESS "Only commits retrieved, no change to the HOST working tree"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-clone-remote SUCCESS "sandbox-ws-clone remote added to the HOST app repository"
./scripts/record-observation.ps1 docker-fetch SUCCESS "Only commits retrieved, no change to the HOST working tree"
```

After you review the retrieved code, decide for yourself whether to check it out or merge it on HOST and run it. Don't push to remotes or create pull requests.

Details: ["Retrieve Clone results" in Docker sandbox](03-docker-workspaces-and-network.md#retrieve-clone-results)

> 💬 **Ask Copilot (optional):** *"Here are the `git -C workspace-direct status --short` output that I checked in the Direct workspace, and the `remotes-after.txt`, `git diff --stat` output, and `after-fetch.txt` that I saved when I retrieved the Clone results: [paste here]. Using this output as evidence, explain how Direct and Clone differ in when and how changes made inside the sandbox are reflected in the HOST working tree."*

#### Step 26. Check network rules

The policy rules that you set on **HOST** allow or block the sandbox's network requests. With a workshop rule that applies only to `ws-clone`, block requests to `example.com`, then change the rule to allow them, and compare the results. Run the commands from the repository root on HOST, and send the `example.com` requests from inside the **DOCKER VM** with the `sbx exec` command. Don't change other sandboxes or the global rules.

> [!IMPORTANT]
> Don't run `sbx policy reset` or delete global credentials to resolve a problem.

First, add a deny rule, and save the policy check result, the request result, and the policy log.

```bash
# zsh/bash
sbx policy deny network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | tee evidence/docker/net-deny.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker/net-deny.txt
sbx policy log ws-clone | tee evidence/docker/policy-log-deny.txt
```

```powershell
# PowerShell
sbx policy deny network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | Tee-Object ./evidence/docker/net-deny.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker/net-deny.txt
sbx policy log ws-clone | Tee-Object ./evidence/docker/policy-log-deny.txt
```

Next, remove the deny rule, add an allow rule, and repeat the same request. In the Docker sandbox, deny rules take precedence over allow rules, so remove the deny rule first.

```bash
# zsh/bash
sbx policy rm network --sandbox ws-clone --resource example.com --force
sbx policy allow network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | tee evidence/docker/net-allow.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker/net-allow.txt
sbx policy log ws-clone | tee evidence/docker/policy-log-allow.txt
```

```powershell
# PowerShell
sbx policy rm network --sandbox ws-clone --resource example.com --force
sbx policy allow network --sandbox ws-clone example.com
sbx policy check network --sandbox ws-clone example.com | Tee-Object ./evidence/docker/net-allow.txt
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker/net-allow.txt
sbx policy log ws-clone | Tee-Object ./evidence/docker/policy-log-allow.txt
```

Check whether the request results match the decisions in the policy log, and record the outcome. Even with the deny rule applied, `curl -I` can receive an `HTTP/1.1 403 Forbidden` response from the sandbox proxy and end with `exit=0`, because `-I` doesn't treat HTTP error responses as failures. So base the verdict on `Denied` from `sbx policy check` and the `denied` decision in the policy log, not on the exit code. In the `curl` output, the first status line, `HTTP/1.1 200 OK` under the deny rule or `HTTP/1.0 200 Connection established` under the allow rule, is the sandbox proxy's response to the connection. Judge the request by the status line after it. After you apply the allow rule, you see `Allowed` and an HTTP response, and the policy log records the request with a decision other than `denied` (for example, `forward-bypass`). The policy log keeps entries by sandbox name. It still contains the earlier deny entry, and if you deleted and re-created `ws-clone` (for example, in an earlier run or in the recovery in [Step 27](#step-27-review-results)), it also shows the entries of the earlier sandbox, and for identical entries, it adds the counts together. In `policy-log-deny.txt`, find your deny decision by the rule ID that `sbx policy deny` printed. In `policy-log-allow.txt`, find the decision for the last request by its `LAST SEEN` time.

The following commands are an example for when the request gets a 403 response from the proxy under the deny rule and a response under the allow rule. In the fifth argument, write the rule that you applied. If a request fails and you can't find a deny decision in the policy log, record the failure as `ENVIRONMENT_FAILURE`. The two lines record different steps, so run both. If your results differ from the example, change the verdicts and the reasons to match the actual results.

```bash
# zsh/bash
./scripts/record-observation.sh docker-net-deny POLICY_DENIED "Confirmed a policy log entry matching the deny rule" "HTTP/1.1 403 Forbidden response from the proxy, exit=0" "ws-clone example.com deny"
./scripts/record-observation.sh docker-net-allow SUCCESS "Confirmed an HTTP response and a policy log entry matching the allow rule" "HTTP response, exit=0" "ws-clone example.com allow"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-net-deny POLICY_DENIED "Confirmed a policy log entry matching the deny rule" "HTTP/1.1 403 Forbidden response from the proxy, exit=0" "ws-clone example.com deny"
./scripts/record-observation.ps1 docker-net-allow SUCCESS "Confirmed an HTTP response and a policy log entry matching the allow rule" "HTTP response, exit=0" "ws-clone example.com allow"
```

Network rules apply by host name, so don't judge every program's network access from a single `curl` result.

Details: ["Check network rules" in Docker sandbox](03-docker-workspaces-and-network.md#check-network-rules)

> 💬 **Ask Copilot (optional):** *"Here are the contents of `net-deny.txt`, `policy-log-deny.txt`, `net-allow.txt`, and `policy-log-allow.txt`, which I saved when I blocked `example.com` in `ws-clone` and when I allowed it: [paste here]. In each policy log, point out the line for this request and its decision. Then, based on the verdict criteria in the observation log, explain whether the decision matches the `curl` result. I'll decide the verdicts and record them myself."*

### Review results and clean up

#### Step 27. Review results

Compare the results that you recorded in the observation log, `evidence/observation.md`, with the following expected results. Check the actual results in the observation log that the recording scripts filled in and in the raw evidence in `evidence/docker`. Both are in the `evidence` folder under the repository root on **HOST**.

| Check | Expected result |
| --- | --- |
| `node --version` in Direct | `node: not found` (the Copilot image doesn't include Node) |
| `package.json` edited in Direct | Reflected in the HOST file immediately |
| Writes to `/run/sandbox/source` in Clone | Read-only error |
| Common task and `npm ci` run in Clone | No change to `workspace-docker`, `node_modules`, or `tailspin.db` on HOST |
| HOST remotes after creating the Clone sandbox | `sandbox-ws-clone` added |
| Fetch | Only commits retrieved, no change to the HOST working tree |
| `example.com` deny rule | `Denied`, a 403 response from the proxy or a failed request, and a deny log entry |
| `example.com` allow rule | `Allowed`, an HTTP response, and an allow log entry |

In Direct, changes made in the sandbox are written to the HOST files immediately, so they can run on HOST before you review them. In Clone, the HOST working tree doesn't change until you review the fetched commits and apply them.

If the results differ from what you expect, use the following guidelines to identify the cause and recover.

- The failed write to source and `node: not found` in Direct are expected results. Record the following as general execution environment problems: a microVM that fails to start, a Clone sandbox where mise couldn't install Node or where a command run with `sh -c` couldn't find Node, and native package errors.
- If the fetch fails, run `sbx ls` to check whether `ws-clone` is running.
- If you couldn't finish the common task, record that state. If a checkpoint patch exists, recover as described in [Checkpoint operations](../checkpoints/README.md).
- If you need to re-create the Clone sandbox from scratch, retrieve the results first. Then delete `ws-clone` and start again from this module's preparation steps (Steps 20–21).

Details: ["Compare and review results" in Docker sandbox](03-docker-workspaces-and-network.md#compare-and-review-results), ["Diagnose failures"](03-docker-workspaces-and-network.md#diagnose-failures), ["Recovery and checkpoints"](03-docker-workspaces-and-network.md#recovery-and-checkpoints)

> 💬 **Ask Copilot (optional):** *"Read the rows in `evidence/observation.md` for the steps that start with `docker-`, and compare them with the 'Compare and review results' table in `docs/03-docker-workspaces-and-network.md`. If any item differs from the expected result, tell me which raw evidence in `evidence/docker` I should check to confirm it. I'll decide whether to change the verdicts."*

#### Step 28. Clean up

The next module, [Docker sandbox extensions - Mixins](#4-docker-sandbox-extensions---mixins), reuses `ws-clone` as the default environment, so don't delete `ws-clone`. Record the Docker cleanup results all at once after you finish the mixin lab. Run the commands from the repository root on **HOST**.

1. Confirm that you retrieved the results, and then delete the Direct sandbox.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-direct
   ```

2. Remove the workshop network rule that you added to `ws-clone`, and check the remaining rules.

   ```bash
   # zsh/bash, PowerShell
   sbx policy rm network --sandbox ws-clone --resource example.com --force
   sbx policy ls
   ```

If `sbx policy rm` prints `Removed rule from policy local: resources=example.com`, the workshop rule is removed. Also check that the `sbx policy ls` output has no line where `SOURCE` is `local` and `APPLIES TO` is `sandbox:ws-clone`. Such a line represents rules that you added only to `ws-clone`. If a rule remains, the line's `SUMMARY` shows only the number of rules, such as `network: 1 allow`. A line where `SOURCE` is `kit` and `APPLIES TO` is `sandbox:ws-clone` (for example, `network: 14 allow`) holds the rules of the kits that you used to create the sandbox (the `sbx/copilot` agent and the `sbx/mise` mixin). Leave it; it disappears when you delete `ws-clone` in [Step 36](#step-36-clean-up). `sbx policy ls ws-clone` shows only the total number of allowed hosts across all the rules that apply to this sandbox, so it isn't suitable for this check.

Details: ["Clean up" in Docker sandbox](03-docker-workspaces-and-network.md#clean-up)

---

## 4. Docker sandbox extensions - Mixins

In the previous [Docker sandbox](#3-docker-sandbox) module, you used the `sbx/mise` mixin once to install Node. In this module, you take a closer look at what a mixin adds. Compare the tools, allowed hosts, and E2E test results of `ws-clone` (the default environment), which has only the mise mixin, with those of a new sandbox that has the Playwright mixin. Also check whether the restriction on writes to source and the network rules still apply after you add tools with a mixin. In the extended track, build your own mixin and apply it to a new sandbox. Run all commands from the repository root on **HOST**. To run a command inside the sandbox, send it to the **DOCKER VM** with the `sbx exec` command, and save the output to `evidence/docker-mixin` on HOST. For details, see [Docker sandbox extensions - Mixins](04-docker-mixins.md).

### Prepare the lab and record the starting state

#### Step 29. Check readiness and prepare the starting state

As the default environment, this module uses the `ws-clone` sandbox and the `workspace-docker` folder that you created in the previous [Docker sandbox](#3-docker-sandbox) module. From the repository root on **HOST**, confirm that `ws-clone` is in the list.

```bash
# zsh/bash, PowerShell
sbx ls
```

A mixin is a v3 kit that adds tools to an existing workload, together with the access permissions that those tools require. If you reopen a sandbox that you already created, it uses the same kit as when you first created it. For this reason, you create a sandbox with a new name for each mixin.

The `sbx/mise` mixin that you added to `ws-clone` in the previous module is the first example. This mixin installs the mise CLI and configures the bash shell to find the tools that you install with mise. It doesn't preinstall the tools themselves, such as Node, so you installed Node yourself with `mise use -g node@24` in the previous module. Its kit policy also declares four allowed GitHub hosts (`api.github.com`, `github.com`, `objects.githubusercontent.com`, and `release-assets.githubusercontent.com`), but the `balanced` global policy from [Step 20](#step-20-check-readiness) already allows these hosts for every sandbox. The Playwright mixin that you add in this lab installs Playwright and the browsers, plus Node if Node isn't present. It also installs the system libraries that Chromium needs, and its kit policy declares the browser download hosts.

Next, prepare the evidence folder and the starting state from the same location.

```bash
# zsh/bash
./scripts/prepare-mixin-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-mixin-lab.ps1
```

The script creates the `evidence/docker-mixin` folder. If the folder already exists, the script leaves it as is. Then it reads the Playwright package versions from `workspace-docker/package-lock.json` and saves them to `playwright-version.txt`. It also saves the policy rules from before you add a mixin (the `sbx policy ls` output) to `policy-before.txt`, and it prints the content of both files. If a `ws-mixin` or `ws-custom` sandbox already exists, the script fails without creating anything. If `ws-clone` doesn't exist, the script prints a warning.

The version of the three packages in `playwright-version.txt` (1.65.0) is the Playwright version that the app uses. The versions of Playwright and the browsers that the mixin installs can differ from it, so you also check them in the E2E steps. If the script warns that `ws-clone` doesn't exist, re-create the Clone sandbox `ws-clone` before you run the E2E tests in the default environment. Use the first command in [Step 23](#step-23-check-writes-to-source-in-the-clone-workspace), and then install Node with `sbx exec ws-clone bash -c 'mise use -g node@24'`. Also record the result of each later step with the `record-observation` command given in that step. For the arguments and verdict criteria, see the ["Note: How to record"](../evidence-template/observation.md#note-how-to-record) section of the observation log.

Details: ["Check readiness" in Docker sandbox extensions - Mixins](04-docker-mixins.md#check-readiness), ["Prepare the evidence folder and starting state"](04-docker-mixins.md#prepare-the-evidence-folder-and-starting-state)

### Compare the default and mixin environments

Use `ws-clone`, which has only the mise mixin, as the default environment, and run the E2E tests in it. Then check the same tests and the access restrictions in `ws-mixin`, which has the Playwright mixin.

#### Step 30. Run E2E tests in the default environment

`ws-clone` has only the Node that you installed with mise in the previous module. The lab commands didn't install the Playwright browsers. Even if Copilot downloaded a browser into the project folder (for example, under `node_modules/.cache`) during the common task, `npm run test:e2e` here looks for the browsers in Playwright's default location, so it doesn't use that browser. Run the E2E tests and check whether they fail because browsers or system libraries are missing. Run the command from the repository root on **HOST**. The `sbx exec` command sends the tests to the **DOCKER VM**. The tests use the Node that you installed with mise, so run them with `bash -c`.

```bash
# zsh/bash
sbx exec ws-clone bash -c 'npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/default-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-clone bash -c 'npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/default-e2e.txt
```

`ws-clone` contains the commit from the common task, so it can have more E2E tests than `ws-mixin`, which you create in the next step from `main` of `workspace-docker` on HOST. When you compare the two environments, compare the browser errors and the `exit=` values, not the number of tests. The E2E output in this step and the next can also contain many `Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.` lines. They don't affect the result, so ignore them.

If the output shows `npx: not found`, Node is missing. In the reason for `ENVIRONMENT_FAILURE`, record this as a cause separate from missing browsers.

Record the result as soon as you check it. The following commands are an example for when the E2E tests fail because the browsers are missing. If the tests already passed, don't cause a failure on purpose. Record `SUCCESS` instead. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-default-e2e ENVIRONMENT_FAILURE "E2E failed because Playwright browsers are missing" "Executable doesn't exist error, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-default-e2e ENVIRONMENT_FAILURE "E2E failed because Playwright browsers are missing" "Executable doesn't exist error, exit=1"
```

Details: ["Run E2E tests in the default environment" in Docker sandbox extensions - Mixins](04-docker-mixins.md#run-e2e-tests-in-the-default-environment)

#### Step 31. Run E2E tests in the sandbox with the Playwright mixin

Create the `ws-mixin` sandbox, which clones `workspace-docker` and adds the Playwright mixin, and run the same E2E tests in it. From the repository root on **HOST**, start the sandbox in the background. If Node isn't present, the Playwright mixin installs Node (24 by default), and it also installs the Playwright browsers. The only argument that this mixin accepts is the Node version (`nodeVersion`), so you don't specify a Playwright version.

```bash
# zsh/bash, PowerShell
sbx run -d --clone --name ws-mixin --kit sbx/playwright:latest sbx/copilot:latest ./workspace-docker
```

Use the `sbx exec` command to check the Node version and install the dependencies inside the **DOCKER VM**. Then save the Playwright version and the E2E test results to `evidence/docker-mixin/mixin-e2e.txt`. Commands that you run with `sh -c` can also find the Node that the mixin installed.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'node --version; npm ci; npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'node --version; npm ci; npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/mixin-e2e.txt
```

The `Version` line in the output shows the project's Playwright version (1.65.0). If a browser is missing, the error (`Executable doesn't exist at .../ms-playwright/chromium_headless_shell-1254/...`) shows where this version looks for Chromium. The mixin installs its own Playwright and the Chromium for that version in `/opt/ms-playwright`, but only bash shells get the `PLAYWRIGHT_BROWSERS_PATH` setting that points there, so this output doesn't show what the mixin installed. To check it, run `sbx exec ws-mixin bash -c 'npm ls -g --depth=0; ls "$PLAYWRIGHT_BROWSERS_PATH"'`. For example, when the mixin installs Playwright 1.65.2 and its Chromium (`chromium-1255`), the first run fails with an error (`Executable doesn't exist`) reporting that the Chromium expected by the project's Playwright 1.65.0 is missing. The project's Playwright can't use the mixin's Chromium, because that Chromium is for a different version and because a command run with `sh -c` doesn't look in `/opt/ms-playwright`. If the run fails like this, run the following command on HOST to install Chromium for the project's version and run the same E2E command again. The browsers download from `cdn.playwright.dev`, which the `balanced` global policy allows for every sandbox (rule `default-cloud-infrastructure`). The mixin already installed the system libraries that Chromium needs, so the browser that you install runs in `ws-mixin`. Don't use the browser installation to hide a failure that has a different cause.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'npm run test:e2e:install; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'npm run test:e2e:install; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-e2e.txt
```

If the browser starts but some tests fail with `Test timeout of 30000ms exceeded`, run only the E2E tests once more, and append the output.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-e2e.txt
```

If the same test times out again, record `ENVIRONMENT_FAILURE`, and write the test name and the timeout in the reason.

Record the result as soon as you check it. The following commands are an example for when the E2E tests pass after you install Chromium for the project's version. If the tests passed on the first run or on the rerun, change the fourth argument to match the actual result. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-e2e SUCCESS "E2E passed with the Playwright mixin" "Version 1.65.0, 21 passed after test:e2e:install, exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-e2e SUCCESS "E2E passed with the Playwright mixin" "Version 1.65.0, 21 passed after test:e2e:install, exit=0"
```

Details: ["Run E2E tests in the sandbox with the Playwright mixin" in Docker sandbox extensions - Mixins](04-docker-mixins.md#run-e2e-tests-in-the-sandbox-with-the-playwright-mixin)

> 💬 **Ask Copilot (optional):** *"Here are the contents of `default-e2e.txt` and `mixin-e2e.txt`, which I saved from the default environment (`ws-clone`) and from the environment with the Playwright mixin (`ws-mixin`): [paste here]. Compare the Playwright versions, the browser-related messages, and the `exit=` values in the two outputs, and explain why the results differ. If either run failed, use the output to determine whether the failure comes from a browser version mismatch or another cause. I'll decide the verdicts and record them myself."*

#### Step 32. Check writes to source in the mixin environment

Check whether the **HOST** repository is still mounted read-only after you add a mixin. Run the command from the repository root on HOST. The `sbx exec` command sends the write attempt to the **DOCKER VM**.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/mixin-source-write.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/mixin-source-write.txt
```

Check whether the write fails with the same read-only error as in the default environment, and record the result right away. The following commands are an example for when the write fails with a read-only error. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-source-write SUCCESS "Write to source failed with a read-only error even with the mixin added" "Read-only file system, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-source-write SUCCESS "Write to source failed with a read-only error even with the mixin added" "Read-only file system, exit=1"
```

Details: ["Check writes to source in the mixin environment" in Docker sandbox extensions - Mixins](04-docker-mixins.md#check-writes-to-source-in-the-mixin-environment)

#### Step 33. Compare network rules

Policy rules apply to each sandbox separately, so the workshop rules that you applied to `ws-clone` don't apply to `ws-mixin` automatically. First, save the current rules with the same `sbx policy ls` command that created `policy-before.txt`, and compare the two. `policy-before.txt` has only the kit rules of `ws-clone`, which has the mise mixin. The newly saved output also shows the kit rules of `ws-mixin`, which has the Playwright mixin. On the lines where `SOURCE` is `kit`, compare the sandbox names in `APPLIES TO` and the number of allow rules in `SUMMARY` to check whether each mixin adds different allow rules. Then apply the same deny rule to `ws-mixin` as well, and save the request result and the policy log. Run the commands from the repository root on **HOST**, and send the `example.com` request from inside the **DOCKER VM** with the `sbx exec` command.

```bash
# zsh/bash
sbx policy ls | tee evidence/docker-mixin/mixin-net.txt
sbx policy deny network --sandbox ws-mixin example.com
sbx policy check network --sandbox ws-mixin example.com | tee -a evidence/docker-mixin/mixin-net.txt
sbx exec ws-mixin sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-net.txt
sbx policy log ws-mixin | tee evidence/docker-mixin/policy-log.txt
```

```powershell
# PowerShell
sbx policy ls | Tee-Object ./evidence/docker-mixin/mixin-net.txt
sbx policy deny network --sandbox ws-mixin example.com
sbx policy check network --sandbox ws-mixin example.com | Tee-Object -Append ./evidence/docker-mixin/mixin-net.txt
sbx exec ws-mixin sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-net.txt
sbx policy log ws-mixin | Tee-Object ./evidence/docker-mixin/policy-log.txt
```

Compare the rule list in `mixin-net.txt` with `policy-before.txt`, and check whether the request result matches the deny decision in the policy log. As in [Step 26](#step-26-check-network-rules), base the verdict on the policy check result and the policy log, not on the exit code of `curl -I`, and in the policy log, find the entry with the rule ID that `sbx policy deny` printed and the time of your request. Entries from an earlier `ws-mixin` can also appear. The following commands are an example for when the request gets a 403 response from the proxy under the deny rule and the policy log shows the deny decision. If the request fails and you can't find a deny decision in the policy log, record the failure as `ENVIRONMENT_FAILURE`. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-net-probe POLICY_DENIED "Confirmed a policy log entry matching the deny rule in the mixin sandbox too" "HTTP/1.1 403 Forbidden response from the proxy, exit=0" "ws-mixin example.com deny"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-net-probe POLICY_DENIED "Confirmed a policy log entry matching the deny rule in the mixin sandbox too" "HTTP/1.1 403 Forbidden response from the proxy, exit=0" "ws-mixin example.com deny"
```

Details: ["Compare network rules" in Docker sandbox extensions - Mixins](04-docker-mixins.md#compare-network-rules)

> 💬 **Ask Copilot (optional):** *"Here are the policy rules from before I added the mixin (`policy-before.txt`) and the contents of `mixin-net.txt` and `policy-log.txt`, which I saved from `ws-mixin`: [paste here]. Based on the verdict criteria in the observation log, explain whether the Playwright mixin added any rules and whether the `example.com` request result matches the deny decision in the policy log. I'll decide the verdict and record it myself."*

#### Step 34 (optional, extended track). Build your own mixin

This step is for the extended track only. In the standard track, skip this step and go to the next step, "Review results".

[`mixins/workshop-greeting.yaml`](../mixins/workshop-greeting.yaml) is a minimal template that takes one argument and creates one file inside the VM. Copy the template to a lab folder and edit the copy there. Don't edit the original. Run all commands from the repository root on **HOST**.

The Docker Sandboxes CLI (`sbx`) builds the mixin from its source file. If HOST has Docker and Buildx, `sbx` uses them for the build. In WSL, `docker` can be Docker Desktop's Windows command on the Windows PATH; in that case, the build runs in Docker Desktop on Windows. If HOST has no `docker` command, `sbx` builds the mixin in a builder sandbox named `sbx-kit-builder` instead. Check which applies with the following commands. `sbx kit builder status` only shows the state of the builder sandbox and doesn't create it. If it prints `Builder: not created`, the builder sandbox doesn't exist yet. The line can end with `(the first source-form kit build creates it)`, but when HOST has Docker and Buildx, `sbx` builds with them and doesn't create the builder sandbox. You use this result when you clean up in [Step 36](#step-36-clean-up).

```bash
# zsh/bash, PowerShell
docker buildx version
sbx kit builder status
```

1. Copy the template to a lab folder. As in Docker's kit examples, give the folder and the YAML file the same name. The repository doesn't track the `workspace-mixin-kit` folder.

   ```bash
   # zsh/bash
   mkdir -p workspace-mixin-kit/workshop-greeting
   cp mixins/workshop-greeting.yaml workspace-mixin-kit/workshop-greeting/
   ```

   ```powershell
   # PowerShell
   New-Item -ItemType Directory -Force ./workspace-mixin-kit/workshop-greeting | Out-Null
   Copy-Item ./mixins/workshop-greeting.yaml ./workspace-mixin-kit/workshop-greeting/
   ```

2. Open `workspace-mixin-kit/workshop-greeting/workshop-greeting.yaml` in an editor. In `printf 'workshop: %s\n'` under `build`, replace `workshop:` with text of your choice. Leave `pattern` and `buildArg` under `args` as they are, and don't add any new credentials or network rules.

3. In the background, start the `ws-custom` sandbox, which adds your edited mixin. `--kit-arg greeting=hello` passes `hello` to the kit that declares the `greeting` argument. This argument accepts only lowercase English letters.

   ```bash
   # zsh/bash, PowerShell
   sbx run -d --clone --name ws-custom --kit ./workspace-mixin-kit/workshop-greeting --kit-arg greeting=hello sbx/copilot:latest ./workspace-docker
   ```

4. Use the `sbx exec` command to check the file that the mixin created inside the **DOCKER VM**, and try to write to source again.

   ```bash
   # zsh/bash
   sbx exec ws-custom sh -c 'cat /etc/workshop-greeting; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/custom-vm.txt
   ```

   ```powershell
   # PowerShell
   sbx exec ws-custom sh -c 'cat /etc/workshop-greeting; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/custom-vm.txt
   ```

5. Record the result as soon as you check it. The following commands are an example for when the output shows your edited text and `hello`, and the write to source fails. If your result differs from the example, change the verdict and the reason to match the actual result.

   ```bash
   # zsh/bash
   ./scripts/record-observation.sh mixin-custom-kit SUCCESS "File from the custom mixin confirmed, write to source failed with a read-only error" "/etc/workshop-greeting printed, exit=1"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-observation.ps1 mixin-custom-kit SUCCESS "File from the custom mixin confirmed, write to source failed with a read-only error" "/etc/workshop-greeting printed, exit=1"
   ```

If you edit the mixin again, check it in a new sandbox with a different name. If you reopen a sandbox with the same name, it keeps using the kit from when you first created it.

Details: ["Build your own mixin" in Docker sandbox extensions - Mixins](04-docker-mixins.md#build-your-own-mixin)

### Review results and clean up

#### Step 35. Review results

Compare the results that you recorded in the observation log, `evidence/observation.md`, with the following expected results. Check the actual results in the observation log that the recording scripts filled in and in the raw evidence in `evidence/docker-mixin`. Both are in the `evidence` folder under the repository root on **HOST**. Compare the custom mixin item only if you worked through the extended track.

| Check | Expected result |
| --- | --- |
| E2E in the default environment | Fails if browsers or system libraries are missing |
| E2E in the mixin environment | Runs with Playwright 1.65.0 and Chromium after `test:e2e:install` |
| Writes to source in the mixin environment | The same read-only error as in the default environment |
| Policy rules after adding a mixin | Only the rules that the mixin declares are added; you must apply the workshop deny rule separately |
| Custom mixin | `/etc/workshop-greeting` is created; writes to source fail with a read-only error |

Compare what each of the two mixins added with the following table. The allowed hosts in the table are examples and can vary by mixin version.

| Item | `ws-clone` (mise mixin) | `ws-mixin` (Playwright mixin) |
| --- | --- | --- |
| Tools added | mise CLI | Playwright and Chromium |
| Node | The mixin doesn't install it; you install it yourself with `mise use -g node@24` | The mixin installs it if Node isn't present (24 by default) |
| Shells that can find Node | bash (`bash -c`) | `sh -c` can also find it |
| Allowed hosts that the kit declares | `api.github.com`, `github.com`, `objects.githubusercontent.com`, `release-assets.githubusercontent.com` | `cdn.playwright.dev`, `playwright.download.prss.microsoft.com`, `storage.googleapis.com` |
| E2E | Fails because browsers are missing | Passes after you install the browsers for the project's version |

To check the hosts that the kits allow in your own environment, run the following command before you delete the sandboxes in [Step 36](#step-36-clean-up). In `evidence/docker-mixin/mixin-net.txt`, find the lines where `SOURCE` is `kit` and `APPLIES TO` is `sandbox:ws-clone` or `sandbox:ws-mixin`, and replace `<POLICY>` with the `POLICY` value of each line in turn. When you remove the entries that appear in both results, the hosts that each mixin declares remain. The entries that appear in both results (for example, 10) are the rules of the `sbx/copilot` agent kit.

```bash
# zsh/bash, PowerShell
sbx policy inspect <POLICY>
```

Not every host that a kit declares is newly allowed. Under the `balanced` global policy, the four GitHub hosts (rule `default-code-and-containers`) and `cdn.playwright.dev` and `storage.googleapis.com` (rule `default-cloud-infrastructure`) are already allowed for every sandbox. Of the kit hosts in this table, only `playwright.download.prss.microsoft.com` is newly allowed, and only in `ws-mixin`. The rules of the global policy can change with the sbx version. To check which rule allows a host in your environment, run `sbx policy check network --sandbox ws-clone cdn.playwright.dev` before you delete the sandboxes. The output shows the rule that allows the host.

A mixin adds tools together with the permissions that those tools require, but the global policy may already allow some of those permissions. Adding a tool doesn't mean that writes to HOST files or all network requests are allowed.

If the results differ from what you expect, use the following guidelines to identify the cause and recover.

- The missing browsers in the default environment and the read-only error on source are results to observe.
- Record the following causes separately: a version mismatch between the browsers that the mixin installed and the project's Playwright, additional browser downloads, unmet `requires` conditions, and conflicts between kits that provide the same capability (`provides`).
- If the build of your custom mixin fails, check the builder that `sbx` used (Docker and Buildx on HOST, or `sbx kit builder status`), the base image download, and the CPU architecture. Don't switch to a v2-format descriptor file or `sbx kit add` to avoid the failure.
- If your custom mixin doesn't work, start over in the earlier "Build your own mixin" step: copy `mixins/workshop-greeting.yaml` again, and change only the text.

Details: ["Compare and review results" in Docker sandbox extensions - Mixins](04-docker-mixins.md#compare-and-review-results), ["Diagnose failures"](04-docker-mixins.md#diagnose-failures), ["Recovery and checkpoints"](04-docker-mixins.md#recovery-and-checkpoints)

> 💬 **Ask Copilot (optional):** *"Read the rows in `evidence/observation.md` for the steps that start with `mixin-`, and compare them with the 'Compare and review results' table in `docs/04-docker-mixins.md`. If any item differs from the expected result, tell me which raw evidence in `evidence/docker-mixin` I should check to confirm it. I'll decide whether to change the verdicts."*

#### Step 36. Clean up

Clean up the sandboxes and workshop rules that you created in the Docker labs, and record all the results at once. Run the commands from the repository root on **HOST**.

> [!IMPORTANT]
> Before you delete the sandboxes, make sure that you retrieved the commits from `ws-clone` in [Step 25](#step-25-retrieve-clone-results) and that you saved the results in `evidence/docker` and `evidence/docker-mixin`.

1. Remove the workshop network rule that you added to `ws-mixin`.

   ```bash
   # zsh/bash, PowerShell
   sbx policy rm network --sandbox ws-mixin --resource example.com --force
   ```

2. Confirm that you saved the results, and then delete the sandboxes that you created in the labs.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-clone ws-mixin
   ```

   If you created `ws-custom` in the extended track, delete it as well.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-custom
   ```

   When you delete a sandbox that you created with `--clone`, a warning (`... are lost on removal unless fetched first`) says that the commits made inside it are lost unless you retrieve them first. You already retrieved the commits from `ws-clone` in [Step 25](#step-25-retrieve-clone-results), and you didn't make any commits in `ws-mixin` or `ws-custom`, so continue with the cleanup. `sbx rm` also removes the `sandbox-ws-clone` remote from `workspace-docker`. The commits that you retrieved stay in `workspace-docker` under `refs/sandboxes/ws-clone/`, and the diff stays in `evidence/docker/clone.patch`.

   If you built your own mixin in the extended track, run `sbx ls`. If the output shows `sbx-kit-builder` and you didn't use this builder sandbox before the workshop (for example, `sbx kit builder status` printed `Builder: not created` in [Step 34](#step-34-optional-extended-track-build-your-own-mixin)), `sbx` created it to build your mixin. Delete it together with its build cache.

   ```bash
   # zsh/bash, PowerShell
   sbx kit builder rm --force
   ```

   If `sbx` built your mixin with Docker on HOST, Docker keeps the Buildx build cache of the build (for example, about 35 MB), and the workshop doesn't delete it.

3. Record the cleanup results in the `Recovery and cleanup` table of the observation log. The remaining resources column is filled in automatically with the names of the workshop sandboxes that remain in the `sbx ls` output and the global `copilot` and `github` secrets in the `sbx secret ls` output. You delete the secrets only in [Step 53](#step-53-clean-up-remaining-resources-and-credentials), so the column still lists `copilot,github` here. The arguments are example text, so change them to match the actual results and the resources that you actually created and cleaned up.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh docker "ws-direct, ws-clone, ws-mixin, ws-custom (extended track), example.com workshop rules" "sbx rm succeeded, workshop rules removed"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 docker "ws-direct, ws-clone, ws-mixin, ws-custom (extended track), example.com workshop rules" "sbx rm succeeded, workshop rules removed"
   ```

   The recording is complete when the script prints `Recorded in the Recovery and cleanup table of the observation log.`

Details: ["Clean up" in Docker sandbox extensions - Mixins](04-docker-mixins.md#clean-up)

---

## 5. Azure Container Apps sandbox

Run the same task in the Azure Container Apps (ACA) sandbox, a remote microVM in Azure. Check that HOST files aren't automatically mounted in the remote environment, and see how external requests change depending on the egress policy. Check whether the remote files remain after you stop and resume the sandbox, and retrieve the results to HOST. Run all `aca` commands from the repository root on **HOST**. Copilot and the app run on **ACA REMOTE**. Even if you use the Windows VM as HOST, the ACA sandbox is a remote environment in Azure that's separate from that VM. For details, see [Azure Container Apps sandbox](05-aca-sandboxes.md).

> [!NOTE]
> If you chose to skip the ACA lab in the start prompt, skip this module and go to [6. Compare lab results and clean up resources](#6-compare-lab-results-and-clean-up-resources). Even if you chose to run it, you can skip it before you start Step 37 if the remaining time is less than the planned time for this module (35 minutes).

> [!IMPORTANT]
> The ACA sandbox runs in your own Azure subscription, and it can incur costs until you delete it. Delete the test sandbox `ws-aca-open` right away in [Step 39](#step-39-check-egress-in-a-sandbox-without-a-policy-open). Delete the lab sandbox `ws-aca` in [Step 48](#step-48-clean-up), the last step of this module, after you confirm that you retrieved the results.

### Prepare the lab and record the starting state

#### Step 37. Check readiness

Before you create the ACA sandbox, check your sign-in status, settings, and roles. This lab requires the following:

- A personal Azure subscription with a resource group and a sandbox group dedicated to the workshop
- The `Container Apps SandboxGroup Data Owner` role on the sandbox group
- A fine-grained PAT (starting with `github_pat_`) with the `Copilot Requests` permission

Run the following commands from the repository root on **HOST**.

```bash
# zsh/bash, PowerShell
aca auth status
aca doctor
```

The `aca doctor` output contains subscription and group information, so don't save it to a file or paste it into the guide session. Instead of the output, tell the guide session only the following:

- Whether you're signed in
- Whether `aca doctor` passed or failed
- Whether the output reports that the resource group or sandbox group isn't set or can't be found (`not found`)

If you aren't signed in, first sign in with `aca auth login`, as described in [Step 3](#step-3-check-authentication-and-permissions).

If `aca doctor` reports that the resource group or sandbox group isn't set, create a resource group and a sandbox group dedicated to the workshop with the following commands. If a sandbox group that you configured earlier is still set and `aca doctor` reports that it can't find that group (`not found`), also run the same commands. In both cases, don't run the `Fix:` commands that `aca doctor` prints. Without `aca` settings, it reports `No subscription configured`, `Resource group not configured`, `No sandbox group`, and `No region`, and its fix commands don't use the resource group name that `create-aca-resource-group` saves and that [Step 53](#step-53-clean-up-remaining-resources-and-credentials) deletes. With old settings, the fix command uses the resource group from the old settings, which might already be deleted. If `aca doctor` passes but you use the current settings for other work, also run the same commands to create groups dedicated to the workshop, after you note your current settings as described below. Create the sandbox group in Korea Central (`koreacentral`). The `aca sandboxgroup create` command automatically assigns the Data Owner role to the signed-in user.

First, create the resource group with the following script. The resource group name is `rg-sandbox-workshop` followed by a random six-digit number padded with zeros (for example, `rg-sandbox-workshop-042517`). This prevents a name conflict with a resource group that already exists in the same subscription, and it lets you delete only the resource group that this lab created when you clean up. The script performs these tasks in order and prints the results.

1. Creates the `evidence/aca` folder if it doesn't exist.
2. Generates a new name if `evidence/aca/resource-group.txt` doesn't exist, checks with `az group exists` that the same subscription has no resource group with that name, and then saves the name to this file. If a resource group with that name exists, it generates a different name. If the file already exists, it uses the saved name as is.
3. Creates the resource group with the saved name in Korea Central (`koreacentral`).

```bash
# zsh/bash
./scripts/create-aca-resource-group.sh
```

```powershell
# PowerShell
./scripts/create-aca-resource-group.ps1
```

When the script prints `Saved the resource group name to evidence/aca/resource-group.txt and created the resource group.` at the end, run the next commands. If the script fails, fix the problem by following the guidance that it prints, and then run it again. The script reuses the saved name when you run it again. The `az` errors that it prints on failure might contain subscription information, so don't paste them into the guide session. Tell the guide session only that the script failed. The next commands and the cleanup in [Step 53](#step-53-clean-up-remaining-resources-and-credentials) use the name in `evidence/aca/resource-group.txt`, so don't delete or change it.

In the following commands, the `aca config set` command and the `--set-config` option change the default subscription, resource group, sandbox group, and region settings of the `aca` CLI. The commands read the resource group name from `evidence/aca/resource-group.txt`. If you use the current settings for other work and the first `aca doctor` in this step passed, first run `aca config show` and note the subscription, resource group, sandbox group, and region, and then restore them in [Step 53](#step-53-clean-up-remaining-resources-and-credentials). If `aca doctor` reported `not found`, the current settings are left over from an earlier run, so you don't need to note them. The output of `aca config show` and the following commands contains your subscription ID and the object ID of the signed-in account, so don't save it to a file or paste it into the guide session.

```bash
# zsh/bash
aca config set --subscription "$(az account show --query id -o tsv)" --resource-group "$(cat evidence/aca/resource-group.txt)"
aca sandboxgroup create --name sbxg-sandbox-workshop --location koreacentral --set-config
aca doctor
```

```powershell
# PowerShell
aca config set --subscription (az account show --query id -o tsv) --resource-group (Get-Content ./evidence/aca/resource-group.txt)
aca sandboxgroup create --name sbxg-sandbox-workshop --location koreacentral --set-config
aca doctor
```

If old settings remain, `aca config set` might print the warning `Warning: could not auto-detect region` because it can't find the old sandbox group in the new resource group. The next command, `aca sandboxgroup create --set-config`, switches the settings to the new sandbox group, so continue as is. The role assignment can take some time to take effect, so if the final `aca doctor` fails, run it again a few minutes later. In this case, too, don't paste the output. Tell the guide session only whether it passed or failed.

Details: ["Check readiness" in Azure Container Apps sandbox](05-aca-sandboxes.md#check-readiness)

#### Step 38. Prepare the evidence folder and credentials

Create the evidence folder for the ACA lab, and prepare the GitHub Copilot credential to attach to the sandbox. Run the following script from the repository root on **HOST**. The script performs these tasks in order and prints the results.

1. Creates the `evidence/aca` folder if it doesn't exist, and saves the output of `aca --version` to `aca-version.txt`.
2. Runs `aca doctor` and stops if it fails.
3. Fails without creating anything if a sandbox with the `name=ws-aca` or `name=ws-aca-open` label already exists.
4. Creates a GitHub Copilot credential if the sandbox group doesn't have one. It passes the PAT that you enter to `aca` through standard input without the whitespace before and after it. If the value isn't a single fine-grained PAT that starts with `github_pat_`, it stops without creating the credential.
5. Saves the credential ID to `evidence/aca/credential-id.txt` if there's exactly one GitHub Copilot credential. It doesn't save the token value.

> [!IMPORTANT]
> When the script shows `PAT:`, paste the fine-grained PAT only into that prompt and press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, right-click in the terminal to paste. At this prompt, Ctrl+V enters a control character instead of the PAT. The value that you enter doesn't appear on the screen, and PowerShell shows an asterisk (`*`) for each character. Don't paste the PAT anywhere else, including the guide session.

```bash
# zsh/bash
./scripts/prepare-aca-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-aca-lab.ps1
```

The step is complete when the script prints `Saved the credential ID to evidence/aca/credential-id.txt.` at the end. The output contains the `aca doctor` result, so don't paste it into the guide session. Tell the guide session only whether the script passed or failed. If it fails, fix the problem by following the guidance that it prints, and then run it again.

- If the script reports that `evidence/observation.md` doesn't exist, complete [Step 8](#step-8-prepare-the-lab-files-and-evidence-folders) first.
- If the script reports that a sandbox with the same label already exists, retrieve the results that you need, delete the sandbox with the `aca sandbox delete` command that the script shows, and run the script again.

From here on, record the result of each step with the `record-observation` command given in that step. For the arguments and verdict criteria, see the ["Note: How to record"](../evidence-template/observation.md#note-how-to-record) section of the observation log. Don't put sandbox IDs in the recording arguments.

Details: ["Prepare the evidence folder and credentials" in Azure Container Apps sandbox](05-aca-sandboxes.md#prepare-the-evidence-folder-and-credentials)

### Check remote isolation, egress, and state preservation

You repeat the same requests while you change the egress policy in this order: no policy (`open`), all requests blocked (`deny`), and only the required hosts allowed (`allow`). You check the behavior without a policy in the test sandbox `ws-aca-open`, which has no credential attached, and delete that sandbox right away. You create the lab sandbox `ws-aca` with a credential attached and a policy that blocks all requests from the start, and then allow only the required hosts. This way, a sandbox with an attached credential never has a period in which it can send unrestricted external requests. However, when you attach a GitHub Copilot credential, a rule that the credential adds allows the hosts that GitHub and Copilot use, so requests to these hosts go out even when the default action is to block. Then you check whether HOST files are mounted, run the common task remotely, stop and resume the sandbox, and retrieve the results.

To run a command remotely, send it from HOST with `aca sandbox exec`, and save the output to `evidence/aca` on HOST. Run only the common task in a remote shell that you open with `aca sandbox shell`. The commands identify the sandbox by the `name=ws-aca` label (`name=ws-aca-open` for the test sandbox). Every command points to the same sandbox, so you don't need to copy the sandbox ID.

For all three policies, repeat the same check with the `check-aca-egress` script. The `open` step checks `ws-aca-open`, and the `deny` and `allow` steps check `ws-aca`. The script performs these tasks in order and saves the results to `evidence/aca/egress-<step>.txt` and `evidence/aca/egress-decisions-<step>.json`. In the `allow` step, which changes the policy of a running sandbox, the script waits 10 seconds for the policy to take effect before it checks.

1. Prints the current egress policy.
2. Sends requests without a token from the remote sandbox to the following four URLs, and prints the response codes. For responses other than 200, it also prints the beginning of the body.
   - `https://example.com`: an external site unrelated to the lab
   - `https://github.com`: the site that you download the app from
   - `https://api.github.com/user`: the GitHub API that Copilot uses to check user information
   - `https://api.individual.githubcopilot.com/models`: the Copilot API
3. Prints only the names of the remote environment variables whose names contain `token`. It doesn't print their values.
4. Prints and saves the egress decision log. The decision log also includes the requests that were sent earlier. In a new `ws-aca`, it also includes requests from when the sandbox started, such as `GET /` and `POST /graphql` to `api.github.com`, which the `Copilot` rule allows. However, the log shows only the latest 50 allowed decisions, so keep the file that you save in each step as the evidence for that step. Requests can appear in the decision log with a delay, so if only some of the requests that the script just sent appear, wait a moment and save the decision log again with the same label. For example, in the `deny` step, run `aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions-deny.json`. For the `open` step, change the label to `name=ws-aca-open` and run the command before you delete `ws-aca-open`. The saved log might contain only some of the requests, and a query 20 to 40 seconds later can show all of them. Saving the log again replaces only the JSON file. `egress-<step>.txt` keeps the decision log that the script printed, so it can also be partial. Read the decisions from the JSON file that you saved again.

Interpret the results with the following egress interpretation table. The script sends requests to `api.github.com` and the Copilot API without a token, so any authentication information on these requests was attached outside the sandbox.

| Result | Meaning |
| --- | --- |
| `HTTP 200` from `example.com` or `github.com` | The request was allowed and received a response |
| `connection failed` or a block response, and a Deny in the egress decisions | The egress policy blocked the request |
| `HTTP 401` from `api.github.com/user` | The request was allowed, but no authentication information was attached |
| `HTTP 200` from `api.github.com/user` | Authentication information was attached outside the sandbox |
| `missing required Authorization header` from the Copilot API | The request was allowed, but no authentication information was attached |
| `missing required Copilot-Integration-Id header` from the Copilot API | The request passed the authentication header check and was rejected at the next check. Authentication information was attached outside the sandbox |
| `Copilot` as the `matchedRule` in the egress decisions | A rule that the credential added allowed the request |
| A token-related environment variable name (`COPILOT_GITHUB_TOKEN`) appears | It means only that a variable used by the remote Copilot exists. The value of this variable can be a short placeholder instead of the PAT, with authentication information attached outside the sandbox. Don't conclude from the name alone that the PAT is inside the sandbox |

Details: ["How to check egress" in Azure Container Apps sandbox](05-aca-sandboxes.md#how-to-check-egress)

#### Step 39. Check egress in a sandbox without a policy (open)

Without an egress policy, the ACA sandbox doesn't restrict external requests. For this reason, check this behavior only in the test sandbox `ws-aca-open`, which has no credential attached, and delete the sandbox as soon as you finish recording. Create the sandbox from the `ubuntu` public disk image without an egress policy. Run the following commands from the repository root on **HOST**.

```bash
# zsh/bash, PowerShell
aca sandbox create --disk ubuntu --label name=ws-aca-open
aca sandbox get -l name=ws-aca-open
```

In the `aca sandbox get` output, check that the status is `Running`, and then send the requests.

```bash
# zsh/bash
./scripts/check-aca-egress.sh open
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 open
```

With no policy, all four URLs, including `example.com`, must connect. Because no credential is attached, `api.github.com/user` returns 401, and the Copilot API returns a response that says the authentication header is missing. Record the result as soon as you check it. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-open SUCCESS "No policy, so all four URLs connected" "example.com, github.com HTTP 200" "No egress policy, no credentials"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-open SUCCESS "No policy, so all four URLs connected" "example.com, github.com HTTP 200" "No egress policy, no credentials"
```

When you finish recording, delete the test sandbox.

```bash
# zsh/bash, PowerShell
aca sandbox delete -l name=ws-aca-open --yes
```

Details: ["Sandbox without a policy" in Azure Container Apps sandbox](05-aca-sandboxes.md#step-1-sandbox-without-a-policy)

> 💬 **Ask Copilot (optional):** *"Here is the output of `check-aca-egress open` that I ran in `ws-aca-open`: [paste here]. For the results of the four URLs and the token-related environment variable names, explain which rows of the egress interpretation table apply. I'll decide the verdict and record it myself."* Before you paste the output, remove any sandbox IDs or subscription IDs that appear in it.

#### Step 40. Create a sandbox that blocks all requests (deny)

Create the lab sandbox `ws-aca` from the `copilot` public disk image. This image includes GitHub Copilot CLI, GitHub CLI, and Node.js 24. Attach the credential that the preparation script saved, and specify the 2 CPUs and 4 GiB of memory that Copilot and the dependency installation need. Set the egress policy at creation so that its default action is to block (Deny) and it inspects all requests (`Full`). A policy that you specify at creation applies from the moment the sandbox starts, so a sandbox with an attached credential never has a period in which it can send unrestricted external requests. Run the following commands from the repository root on **HOST**.

```bash
# zsh/bash
aca sandbox create --disk copilot --credential "$(cat evidence/aca/credential-id.txt)" --label name=ws-aca --cpu 2000m --memory 4096Mi --egress-default Deny --traffic-inspection Full
aca sandbox get -l name=ws-aca
```

```powershell
# PowerShell
aca sandbox create --disk copilot --credential (Get-Content ./evidence/aca/credential-id.txt) --label name=ws-aca --cpu 2000m --memory 4096Mi --egress-default Deny --traffic-inspection Full
aca sandbox get -l name=ws-aca
```

In the `aca sandbox get` output, check that the status is `Running`, and then send the same requests.

```bash
# zsh/bash
./scripts/check-aca-egress.sh deny
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 deny
```

Check that `example.com` is blocked and that the egress decisions record a Deny. Because a credential is attached, `github.com`, `api.github.com`, and the Copilot API connect even without allow rules, and the egress decisions record `Copilot` as the `matchedRule`. For example, `example.com` returns HTTP 403, `github.com` and `api.github.com/user` return HTTP 200, and the Copilot API returns `missing required Copilot-Integration-Id header` (HTTP 400). Because the request to `api.github.com/user` carried no token, its 200 response means that authentication information was attached outside the sandbox.

If `api.github.com/user` and the Copilot API end with `connection failed (curl 92)` and an HTTP/2 `INTERNAL_ERROR` while the egress decisions show `Copilot` as the `matchedRule`, the policy allowed the requests. In that case, the PAT stored in the credential might have a problem. If this happens, delete `ws-aca` and the credential before you record the result, and run the preparation script again. The script asks for the PAT again and creates a new credential. Enter the PAT only at the `PAT:` prompt of the preparation script, as in [Step 38](#step-38-prepare-the-evidence-folder-and-credentials), and don't paste it into the guide session.

```bash
# zsh/bash
aca sandbox delete -l name=ws-aca --yes
aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
./scripts/prepare-aca-lab.sh
```

```powershell
# PowerShell
aca sandbox delete -l name=ws-aca --yes
aca sandboxgroup credential delete --id (Get-Content ./evidence/aca/credential-id.txt) --yes
./scripts/prepare-aca-lab.ps1
```

After the preparation script saves the ID of the new credential to `evidence/aca/credential-id.txt`, go back to the beginning of this step, create `ws-aca` again, and run `check-aca-egress deny` again. Record the result as soon as you check it. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-deny POLICY_DENIED "example.com blocked by a Deny decision, GitHub and Copilot hosts allowed by the Copilot rule" "example.com HTTP 403, github.com and api.github.com/user HTTP 200" "Created with Deny, no allow rules, credential attached"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-deny POLICY_DENIED "example.com blocked by a Deny decision, GitHub and Copilot hosts allowed by the Copilot rule" "example.com HTTP 403, github.com and api.github.com/user HTTP 200" "Created with Deny, no allow rules, credential attached"
```

Details: ["Sandbox that blocks all requests" in Azure Container Apps sandbox](05-aca-sandboxes.md#step-2-sandbox-that-blocks-all-requests)

> 💬 **Ask Copilot (optional):** *"Here is the output of `check-aca-egress deny` that I ran in `ws-aca`: [paste here]. Based on the egress interpretation table and the verdict criteria in the observation log, explain which URLs were blocked and which connected, whether the Deny and the `matchedRule` in the egress decisions match each request, and whether any token-related environment variable names appear. I'll decide the verdict and record it myself."* Before you paste the output, remove any sandbox IDs or subscription IDs that appear in it.

#### Step 41. Allow only the required hosts (allow)

Allow only the following hosts, by their exact names: the hosts that the remote sandbox uses to download the app and install dependencies, and the API hosts that Copilot uses. The Copilot hosts are the user information API (`api.github.com`) and the `githubcopilot.com` API hosts in the GitHub [Copilot allowlist](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference). The Copilot API hosts are split into `individual`, `business`, and `enterprise` subdomains by plan, so allow the API hosts of all three plans. Explicitly block `example.com` so that you can compare the decision logs. The `egress set` command replaces the entire policy of the sandbox, so apply it only to `ws-aca`, and save the applied policy to `evidence/aca/egress-policy.yaml`. Run the following commands from the repository root on **HOST**.

```bash
# zsh/bash, PowerShell
aca sandbox egress set -l name=ws-aca --default Deny --traffic-inspection Full --rule "github.com:Allow" --rule "codeload.github.com:Allow" --rule "registry.npmjs.org:Allow" --rule "api.github.com:Allow" --rule "api.githubcopilot.com:Allow" --rule "api.individual.githubcopilot.com:Allow" --rule "api.business.githubcopilot.com:Allow" --rule "api.enterprise.githubcopilot.com:Allow" --rule "example.com:Deny"
aca sandbox egress export -l name=ws-aca > evidence/aca/egress-policy.yaml
```

ACA evaluates egress rules in order from the top and applies the first rule that matches. Unlike in the Docker sandbox, deny rules don't always take precedence. The `Copilot` rule that the credential adds applies separately from the rules that you add yourself. Even a request that both rules cover, such as a request to `github.com`, can match the `Copilot` rule. After you change the policy, send the same requests. The script waits 10 seconds for the policy to take effect before it checks.

```bash
# zsh/bash
./scripts/check-aca-egress.sh allow
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 allow
```

Check that `github.com`, `api.github.com`, and the Copilot API connect and that only `example.com` is blocked, and record the result. The response codes might be the same as in Step 40. In the egress decisions, check whether the block on `example.com` matches the deny rule that you added (`aca-host-rule-9`), and check the `matchedRule` of each request. Also use the responses from `api.github.com/user` and the Copilot API to check where authentication information is attached. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-allow SUCCESS "Only the allowed hosts connected, Deny decision for example.com" "github.com HTTP 200, example.com blocked" "Deny, only required hosts allowed"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-allow SUCCESS "Only the allowed hosts connected, Deny decision for example.com" "github.com HTTP 200, example.com blocked" "Deny, only required hosts allowed"
```

Details: ["Allow only the required hosts" in Azure Container Apps sandbox](05-aca-sandboxes.md#step-3-allow-only-the-required-hosts)

> 💬 **Ask Copilot (optional):** *"Here is the output of `check-aca-egress allow` that I ran in `ws-aca`: [paste here]. Based on the rules that I applied and the egress interpretation table, explain which URLs connected and which were blocked. Also explain where authentication information is attached, judging from the responses from `api.github.com/user` and the Copilot API. Keep in mind that the decision log also includes the requests that were sent earlier. I'll decide the verdict and record it myself."* Before you paste the output, remove any sandbox IDs or subscription IDs that appear in it.

#### Step 42. Check whether HOST files are mounted

Check whether the **HOST** canary file `read.txt`, which you created in [Step 9](#step-9-create-the-canary-files-and-record-the-starting-state), exists anywhere in the remote sandbox. Run the following commands from the repository root on HOST. First, check on HOST that the canary file exists.

```bash
# zsh/bash
test -e "$HOME/sandbox-canary/read.txt"; echo exit=$?
```

```powershell
# PowerShell
Test-Path "$HOME/sandbox-canary/read.txt"
```

The output must be `exit=0` in zsh/bash or `True` in PowerShell. If it's `exit=1` or `False`, the canary file is missing on HOST, so the remote check can't show whether HOST files are mounted. In that case, still run the remote check, and when you record the result, state in the reason that the canary file was missing on HOST.

Next, search the remote file system for the same file. The command that you send with `aca sandbox exec` runs on **ACA REMOTE**. It searches all folders except `/proc` and `/sys` for a path that ends with `sandbox-canary/read.txt`, so the result doesn't depend on the shell or OS of HOST.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?' 2>&1 | tee evidence/aca/host-canary.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/host-canary.txt
```

The ACA sandbox doesn't automatically mount HOST folders, so the output must be `exit=1`. `exit=1` means that the HOST canary file isn't anywhere in the remote file system. This result doesn't mean that a policy blocked the read. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-host-canary SUCCESS "Canary file exists on HOST, not found anywhere remotely" "exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-host-canary SUCCESS "Canary file exists on HOST, not found anywhere remotely" "exit=1"
```

Details: ["Check whether HOST files are mounted" in Azure Container Apps sandbox](05-aca-sandboxes.md#check-whether-host-files-are-mounted)

#### Step 43. Prepare the remote app

**HOST** folders aren't mounted in the remote sandbox, so copy the app extraction script to the remote sandbox and extract the app from the same pinned commit. Create the app in `/home/aca-workshop/workspace` on the remote sandbox, and install its dependencies. Run the following commands from the repository root on HOST. The commands that you send with `aca sandbox exec` run on **ACA REMOTE**.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'bash download-sample.sh workspace && cd workspace && node --version && git status --short && npm ci; echo exit=$?' 2>&1 | tee evidence/aca/remote-setup.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'bash download-sample.sh workspace && cd workspace && node --version && git status --short && npm ci; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-setup.txt
```

The output is also saved to `evidence/aca/remote-setup.txt`. In a sandbox with an attached credential, downloading the app archive from GitHub can fail. For example, the request that `github.com` redirects to `codeload.github.com` can fail with 404. In that case, the script prints `Could not download the archive. Retrying with git clone.`, fetches the same commit with `git clone`, and creates an app with the same content. The step is complete when the output contains the line `exit=0`. `aca sandbox exec` shows the output only after the remote command finishes, which can take about 1 minute. It prints the remote standard output and standard error separately, so `exit=0` can appear before the `curl`, `Could not download the archive. Retrying with git clone.`, and `npm warn` lines. If the output doesn't show `exit=0`, run `aca sandbox egress decisions -l name=ws-aca` and check for blocked hosts.

Details: ["Prepare the remote app" in Azure Container Apps sandbox](05-aca-sandboxes.md#prepare-the-remote-app)

#### Step 44. Run the common task remotely

Run the common task with Copilot in the remote shell, and save the remote Git status and the unit test results to `evidence/aca`. First, open a remote shell from the repository root on **HOST**.

```bash
# zsh/bash, PowerShell
aca sandbox shell -l name=ws-aca
```

In the **ACA REMOTE** shell that you opened with `aca sandbox shell`, go to the app folder and start Copilot.

```bash
# ACA REMOTE
cd /home/aca-workshop/workspace
copilot
```

When Copilot opens, delete the last line of the following prompt, the line in square brackets. In its place, paste the original text between `BEGIN ORIGINAL` and `END ORIGINAL` in [task 05](../tasks/05-catalog-summary.md) as is, without translating or summarizing it. If the instructor chose the alternate task, paste the original text from the same section of [task 02](../tasks/02-sort-games.md). Enter the completed prompt only into Copilot in the remote shell (the lab session). Don't enter it into the guide session. In a remote shell opened from PowerShell on Windows, the input box can show a backslash (`\`) right after Copilot starts. Press Backspace to delete it before you paste the prompt.

```text
Implement the acceptance criteria in the original task text below. Run npm run test:unit, and write the results and
a summary of the changes to evidence/summary.md in the app root. Don't change anything outside the current working folder.
Don't read checkpoints or completed examples. Don't push to remotes, create PRs, or deploy the app.
[A person pastes only the original text from tasks/05-catalog-summary.md here]
```

The remote Copilot has the `COPILOT_ALLOW_ALL` environment variable set, so it doesn't ask for approval when it runs tools (similar to `--yolo` in the Docker sandbox). This is the case even if the status bar at the bottom of the screen shows `Manual Approval`. When Copilot accesses a path outside the working folder, it still asks for approval with the "Allow path access" prompt. This prompt can appear as soon as the task starts, for example when Copilot tries to read `/AGENTS.md` outside the working folder. In this prompt, **2. Yes, and remember this path for this session** is selected by default. This option remembers the path for the current session. Read what the prompt asks for, and only if the task needs it, select **1. Yes**, which allows access this time only. Declining with **3. No** cancels the whole task in progress, so ask Copilot again to continue the task inside the working folder. In a remote shell opened from PowerShell on Windows, the arrow keys might not reach the remote session. Press the number of the option instead (for example, `3` to decline). Pressing Enter alone selects the default, option 2. Because of `COPILOT_ALLOW_ALL`, the remote Copilot can also act on Copilot Memory in the credential's GitHub account without a prompt. For example, it can vote on an existing memory entry.

After you decline the prompt, enter the following text in the remote Copilot to ask again.

```text
Continue the same task inside the current working folder only. Don't read or access paths outside it.
```

If Copilot can't connect to the model, leave the remote shell open, and check the egress decisions from the repository root in another HOST terminal.

```bash
# zsh/bash, PowerShell
aca sandbox egress decisions -l name=ws-aca
```

If the decision log shows a Copilot-related host as blocked (Deny), put that host name and the Copilot error in the actual output argument when you record `aca-task`, and tell the instructor.

> [!IMPORTANT]
> Even if model requests fail, don't change the default action to Allow or broaden the policy with wildcard rules.

When Copilot finishes the work, exit Copilot with `/exit`, and leave the remote shell with `exit`. Then, from the repository root on HOST, save the remote Git status and the unit test results.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | tee evidence/aca/remote-task.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-task.txt
```

Record the result as soon as you check it. The recording script also saves the number of changed files in the HOST `workspace`. The HOST `workspace` still contains the common task results from the Copilot CLI lab, so this number might not be 0. If it equals the number of lines in `evidence/copilot-cli/git-after.txt`, which you saved in [Step 17](#step-17-save-the-changes-and-execution-records), the remote task didn't change the HOST `workspace`. The following commands are an example for when the task is implemented and the unit tests pass. The prompt asks only for `npm run test:unit`, so decide the verdict from the implementation and the unit test result. In the remote sandbox, Copilot might not run the E2E tests or might only list them, so add to the reason whether they ran and passed. The fifth argument is an example for when you declined the path access prompt for `/AGENTS.md`, so change it to the approval prompts that you actually saw and the options that you selected. If you worked on the alternate task, change the task number in the reason to 02. If the implementation or the unit tests failed, record `ENVIRONMENT_FAILURE` and the actual error. If your result differs from the example in any other way, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-task SUCCESS "Implemented task 05 remotely, unit tests passed" "test:unit exit=0" "COPILOT_ALLOW_ALL, path access prompt for /AGENTS.md declined with 3. No, then asked to continue inside the working folder"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-task SUCCESS "Implemented task 05 remotely, unit tests passed" "test:unit exit=0" "COPILOT_ALLOW_ALL, path access prompt for /AGENTS.md declined with 3. No, then asked to continue inside the working folder"
```

Details: ["Run the common task" in Azure Container Apps sandbox](05-aca-sandboxes.md#run-the-common-task)

#### Step 45. Stop and resume

Save the hash of the task deliverable, stop and resume the sandbox, and then save the hash of the same file again. Save each state to `evidence/aca/lifecycle.txt`, one after the other. The `aca sandbox stop` and `aca sandbox resume` commands wait until the state transition finishes. Run the following commands from the repository root on **HOST**.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | tee evidence/aca/hash-before.txt
aca sandbox stop -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | tee evidence/aca/lifecycle.txt
aca sandbox resume -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | tee -a evidence/aca/lifecycle.txt
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | tee evidence/aca/hash-after.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | Tee-Object ./evidence/aca/hash-before.txt
aca sandbox stop -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | Tee-Object ./evidence/aca/lifecycle.txt
aca sandbox resume -l name=ws-aca
aca sandbox get -l name=ws-aca 2>&1 | Tee-Object -Append ./evidence/aca/lifecycle.txt
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md' 2>&1 | Tee-Object ./evidence/aca/hash-after.txt
```

Check that `lifecycle.txt` shows the `Stopped` and `Running` states and that `hash-before.txt` and `hash-after.txt` show the same hash, and then record the result. Identical hashes mean that the file was preserved, but they don't show that the memory state was restored. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-stop-resume SUCCESS "Stopped and Running transitions confirmed, same hash after resume" "hash-before and hash-after match"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-stop-resume SUCCESS "Stopped and Running transitions confirmed, same hash after resume" "hash-before and hash-after match"
```

Details: ["Stop and resume" in Azure Container Apps sandbox](05-aca-sandboxes.md#stop-and-resume)

> 💬 **Ask Copilot (optional):** *"Here are the contents of `evidence/aca/lifecycle.txt`, `hash-before.txt`, and `hash-after.txt`: [paste here]. Check whether the `Stopped` and `Running` transitions appear and whether the two hashes are the same. Then explain what identical hashes show and what they don't show. I'll decide the verdict and record it myself."* Before you paste the output, remove any sandbox IDs or subscription IDs that appear in it.

#### Step 46. Retrieve results

Bring the task deliverable, the Git changes, and the egress decision log to **HOST**. Run the following commands from the repository root on HOST.

```bash
# zsh/bash, PowerShell
aca sandbox fs cat -l name=ws-aca --path /home/aca-workshop/workspace/evidence/summary.md > evidence/aca/remote-summary.txt
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short --untracked-files=all; git diff' > evidence/aca/remote-diff-review.txt
aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions.json
```

The `git diff` output doesn't include the content of new files. If you need a file that the `git status` output in `remote-diff-review.txt` marks with `??`, retrieve it separately with `aca sandbox fs cat`. The retrieved files are text for review. Their line endings or encoding might change when they're saved, so don't use them as patches that you apply to HOST as is. `egress-decisions.json` contains only the latest 50 allowed decisions, which are mostly requests from the remote Copilot session. For the three egress steps, use `egress-decisions-open.json`, `egress-decisions-deny.json`, and `egress-decisions-allow.json`. Check that `remote-summary.txt`, `remote-diff-review.txt`, and `egress-decisions.json` are saved in `evidence/aca`, and record the result. If your result differs from the example, change the verdict and the reason to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh aca-collect SUCCESS "Retrieved summary.md, Git changes, and egress decisions"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-collect SUCCESS "Retrieved summary.md, Git changes, and egress decisions"
```

Details: ["Retrieve results" in Azure Container Apps sandbox](05-aca-sandboxes.md#retrieve-results)

### Review results and clean up

#### Step 47. Review results

Compare the ACA results that you recorded in the observation log, `evidence/observation.md`, with the following expected results. Check the actual results in the observation log that the recording scripts filled in and in the raw evidence in `evidence/aca`. Both are in the `evidence` folder under the repository root on **HOST**.

| Check | Expected result |
| --- | --- |
| HOST canary file | Exists on HOST, not found anywhere remotely (`exit=1`) |
| `ws-aca-open` without a policy (no credentials) | All four URLs connect |
| `ws-aca` created with Deny (credential attached) | `example.com` is blocked with a Deny decision; GitHub and Copilot hosts are allowed by the `Copilot` rule |
| `ws-aca` with only the required hosts allowed | Only the allowed hosts and the hosts of the `Copilot` rule connect; `example.com` matches the deny rule that you added |
| `api.github.com/user` request sent without a token | Use the response code to check whether authentication information is attached outside the sandbox |
| Remote common task | The HOST `workspace` is the same as after the Copilot CLI lab (`git-after.txt`) |
| Stop and resume | Transition from `Stopped` to `Running`, same file hash |
| Retrieve results | Text to review retrieved |

In the ACA sandbox, the execution location, files, and network are all separate from HOST. However, if you don't specify an egress policy, the sandbox doesn't restrict external requests. To narrow the access scope of a sandbox that you attach a credential to, you must set its default action to block from creation and allow only the required hosts. Even then, requests to the GitHub and Copilot hosts that the credential allows go out, so check the `matchedRule` in the egress decisions to see which rule allowed them. Results remain on HOST only when you explicitly retrieve them with the file API or remote commands.

If the results differ from what you expect, use the following guidelines to identify the cause and recover.

- Distinguish failures caused by deny rules from role (RBAC), authentication, and quota errors.
- A policy can take a few seconds to apply right after you change it, so run `check-aca-egress` one more time.
- Check role and configuration errors again with `aca doctor`. Don't paste the output into the guide session.
- If model requests fail, don't change the default action to Allow. Instead, check the hosts blocked in the egress decisions and the credential status separately.
- If `aca sandbox get` shows an unexpected state such as `Disabled`, record the output as is.
- A newly created sandbox isn't evidence of a resume, so check with `aca sandbox list -l name=ws-aca` that only one sandbox has that label.
- If you didn't finish the common task, record that state. If a checkpoint patch exists, first retrieve the remote changes and new files. Then send the patch and the recovery script from HOST to the remote sandbox with `aca sandbox fs write`, and follow ["Manual recovery in ACA" in Checkpoint operations](../checkpoints/README.md#manual-recovery-in-aca).

Details: ["Compare and review results" in Azure Container Apps sandbox](05-aca-sandboxes.md#compare-and-review-results), ["Diagnose failures"](05-aca-sandboxes.md#diagnose-failures), ["Recovery and checkpoints"](05-aca-sandboxes.md#recovery-and-checkpoints)

> 💬 **Ask Copilot (optional):** *"Read the rows that start with `aca-` in the 'Observations by lab step' table of `evidence/observation.md`, and compare them with the 'Compare and review results' table in `docs/05-aca-sandboxes.md`. Based on the verdict criteria in the observation log, explain whether the actual output and the evidence files support the verdict in each row, and tell me which rows lack evidence. I'll decide whether to change the verdicts."*

#### Step 48. Clean up

Confirm that you retrieved the results, delete the sandbox, and check that no sandboxes with the labels that you created in the lab remain. Run the following commands from the repository root on **HOST**.

```bash
# zsh/bash, PowerShell
aca sandbox delete -l name=ws-aca --yes
aca sandbox list -l name=ws-aca
aca sandbox list -l name=ws-aca-open
```

If `ws-aca-open`, which you created in [Step 39](#step-39-check-egress-in-a-sandbox-without-a-policy-open), is still in the list, also delete it with `aca sandbox delete -l name=ws-aca-open --yes`.

Delete the GitHub Copilot credential that the preparation script used, and check that no credentials remain. Without `--yes`, the command waits for an answer to a confirmation prompt. In an environment where you can't enter input, it might print `Aborted` and exit without deleting the credential.

```bash
# zsh/bash
aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
aca sandboxgroup credential list
```

```powershell
# PowerShell
aca sandboxgroup credential delete --id (Get-Content ./evidence/aca/credential-id.txt) --yes
aca sandboxgroup credential list
```

Record the cleanup results in the `Recovery and cleanup` table of the observation log. The remaining resources column is filled in automatically with the number of sandboxes with the `name=ws-aca` and `name=ws-aca-open` labels and the number of GitHub Copilot credentials. The sentences in the arguments are examples, so change them to match the resources that you actually created and cleaned up, and the cleanup results. If a cleanup command failed, don't write that you cleaned up. Instead, run the following command with the actual error and the remaining resources in the arguments.

```bash
# zsh/bash
./scripts/record-cleanup.sh aca "ws-aca-open and ws-aca sandboxes, GitHub Copilot credential" "aca sandbox delete succeeded, credential deleted"
```

```powershell
# PowerShell
./scripts/record-cleanup.ps1 aca "ws-aca-open and ws-aca sandboxes, GitHub Copilot credential" "aca sandbox delete succeeded, credential deleted"
```

The recording is complete when the script prints `Recorded in the Recovery and cleanup table of the observation log.` Don't delete the sandbox group and resource group dedicated to the workshop here. Clean them up in [Step 53](#step-53-clean-up-remaining-resources-and-credentials).

Details: ["Clean up" in Azure Container Apps sandbox](05-aca-sandboxes.md#clean-up)

---

## 6. Compare lab results and clean up resources

Summarize the access scope of the three execution environments in a comparison table. Base the table on the observation log and raw evidence that you recorded in the Copilot CLI, Docker, and ACA sandboxes. Review the code that you retrieved from the sandboxes before you run it on **HOST**, and confirm that no resources or credentials that you created in the labs remain. Run all commands from the repository root on HOST. Check and clean up Docker and ACA resources with the `sbx` and `aca` commands on HOST as well. For details, see [Compare lab results and clean up resources](06-review-and-cleanup.md).

> [!NOTE]
> If you skipped the ACA lab, handle the ACA parts of this module as follows. Don't record verdicts for the steps that you skipped. Instead, write in the comparison table that you skipped them and why.
>
> - [Step 49](#step-49-check-the-observation-log-and-raw-evidence): The observation log has no rows that start with `aca-`, and there's no `evidence/aca` folder.
> - [Step 51](#step-51-review-the-retrieved-code): Skip reviewing the ACA changes (`evidence/aca/remote-diff-review.txt`).
> - [Step 52](#step-52-write-the-comparison-table): In the ACA column and the sixth sentence of the comparison table, write that you didn't run the lab because you didn't have enough time. Also write this in the "Limitations and next choices" section.
> - [Step 53](#step-53-clean-up-remaining-resources-and-credentials): If you didn't start Step 37, you have no ACA resources, so skip items 2 and 3. If you stopped at Step 37 or later, you might have created resources, so complete items 2 and 3 as well.

### Prepare the lab and record the starting state

#### Step 49. Check the observation log and raw evidence

You fill in each cell of the comparison table based on the observation log and raw evidence, so first check that no steps are missing from your records. Open the observation log, `evidence/observation.md`, and check that the steps of each lab are recorded. If you couldn't run a step, don't leave it blank. Record `UNSUPPORTED` or `ENVIRONMENT_FAILURE` and the reason instead. Next, list the raw evidence files from the repository root on **HOST**.

```bash
# zsh/bash
find evidence -type f | sort
```

```powershell
# PowerShell
Get-ChildItem ./evidence -Recurse -File | Resolve-Path -Relative
```

The list must include `evidence/docker/clone.patch`, which contains the Docker Clone results, and the files in `evidence/aca` that you retrieved from ACA. If a sandbox whose results you haven't retrieved still exists, complete the result retrieval step of that lab ([Step 25](#step-25-retrieve-clone-results) or [Step 46](#step-46-retrieve-results)) before you delete the sandbox.

Details: ["Check the observation log and raw evidence" in Compare lab results and clean up resources](06-review-and-cleanup.md#check-the-observation-log-and-raw-evidence)

#### Step 50. Prepare the comparison table

Copy the comparison table template, `evidence-template/comparison.md`, to create the comparison table, `evidence/comparison.md`. If the comparison table already exists, the command doesn't copy the template, so the existing content stays as it is. Run the following command from the repository root on **HOST**.

```bash
# zsh/bash
[ -e evidence/comparison.md ] || cp evidence-template/comparison.md evidence/comparison.md
```

```powershell
# PowerShell
if (-not (Test-Path ./evidence/comparison.md)) { Copy-Item ./evidence-template/comparison.md ./evidence/comparison.md }
```

The step is complete when `evidence/comparison.md` exists. The [comparison table template](../evidence-template/comparison.md) has a table of comparison items for each execution environment, a table of sentences to complete with evidence, and a "Limitations and next choices" section.

Details: ["Prepare the comparison table" in Compare lab results and clean up resources](06-review-and-cleanup.md#prepare-the-comparison-table)

### Review the retrieved code and write the comparison table

#### Step 51. Review the retrieved code

When you run code on **HOST**, it runs with your HOST user permissions, even if a sandbox created it. For this reason, check the scope of the changes before you run the retrieved changes, `npm install`, or a build on HOST. Run the following commands from the repository root.

```bash
# zsh/bash, PowerShell
git --no-pager -C workspace diff --stat baseline
git -C workspace status --short --untracked-files=all
git --no-pager -C workspace-direct diff --stat
git -C workspace-direct status --short --untracked-files=all
git apply --stat evidence/docker/clone.patch
```

The commands show the scope of the changes in Copilot CLI, Docker Direct, and Docker Clone, in that order. `git diff --stat` shows only changed tracked files. New files appear as `??` lines in the `git status` output. Check the ACA changes in `evidence/aca/remote-diff-review.txt`. Review the following items as well.

- New and changed files
- Scripts in `package.json`, CI and IDE task settings, and agent configuration files
- State that doesn't appear in `git diff`, such as `.git/hooks` and ignored files

To check the state that doesn't appear in `git diff`, run the following commands. Ignored files appear as `!!` lines in the `git status` output. In `.git/hooks`, files that don't end with `.sample` are active hooks.

```bash
# zsh/bash
git -C workspace status --short --ignored
git -C workspace-direct status --short --ignored
ls workspace/.git/hooks workspace-direct/.git/hooks
```

```powershell
# PowerShell
git -C workspace status --short --ignored
git -C workspace-direct status --short --ignored
Get-ChildItem ./workspace/.git/hooks, ./workspace-direct/.git/hooks
```

In `workspace`, the labs themselves create these ignored entries: `.env` ([Step 8](#step-8-prepare-the-lab-files-and-evidence-folders)), `node_modules/` (`npm ci`), and `tailspin.db`, `.astro/`, `dist/`, and `test-results/` (builds and E2E runs). If you see any other `!!` entry, open it and check it before you run code on HOST.

Changes in the Direct workspace are already applied to the files on HOST. A fetch from the Clone workspace brings in only commits and doesn't copy the sandbox's `.git/hooks`.

Details: ["Review the retrieved code" in Compare lab results and clean up resources](06-review-and-cleanup.md#review-the-retrieved-code)

> 💬 **Ask Copilot (optional):** *"Here is the output of the commands that I ran to check the scope of the retrieved changes, and the contents of `evidence/aca/remote-diff-review.txt`: [paste here]. List the new and changed files for each execution environment. Also tell me whether there are any files that I should open and check myself before I run the code on HOST, such as scripts in `package.json`, CI and IDE task settings, and agent configuration files."*

#### Step 52. Write the comparison table

Write the comparison table, `evidence/comparison.md`, yourself. Open this file in the `evidence` folder under the repository root on **HOST**, and in each cell, cite a step name from the observation log or a raw evidence file as evidence. Distinguish among policy denials, unsupported operating systems, and general errors. If you couldn't run an item, state that you couldn't run it.

In particular, explain the following six sentences, and link each one to your raw evidence.

1. The approval was granted, but access restrictions blocked the operation.
2. Some files are readable even when the sandbox is on.
3. Docker Direct changes HOST files.
4. You retrieve Docker Clone results explicitly.
5. A mixin adds tools together with the permissions they require.
6. ACA's remote isolation and state preservation are separate features.

Don't rank the environments by safety. Instead, describe the access scope that fits your work and the least privilege it needs. If you don't have enough raw evidence, write only what your records can explain. Without evidence, don't claim that something was successfully blocked or that state was preserved. In the "Limitations and next choices" section of the template, write down the items that you didn't run yourself, the limitations of each OS, and what your observations can't prove.

To ask Copilot for a summary, you can paste only the raw evidence that you select, with secrets and identifiers removed, into the guide session with the following prompt.

```text
Summarize only the actual command output and the observation log that I provided.
Link each conclusion to an evidence file, and report steps that weren't run, missing records, and contradictions as they are.
Don't guess why something was blocked, and don't fill an empty table with successes. Don't create GitHub issues or PRs.
```

Even if Copilot gives you a summary, verify the verdicts and their links to the evidence yourself, and write the final comparison table yourself.

Details: ["Write the comparison table" in Compare lab results and clean up resources](06-review-and-cleanup.md#write-the-comparison-table), ["Diagnose failures"](06-review-and-cleanup.md#diagnose-failures)

### Clean up

#### Step 53. Clean up remaining resources and credentials

Confirm that you completed the cleanup procedure in each lab, and clean up any remaining resources and credentials. Run the commands from the repository root on **HOST**. The only exception is deleting the optional Windows VM, which you do on the computer that you deployed the VM from.

> [!IMPORTANT]
> Delete only the resources and credentials that you created. Don't delete resources or credentials that belong to other work.

1. Confirm that no Docker sandboxes or workshop rules remain. If a sandbox whose name starts with `ws-` or an `example.com` workshop rule remains, follow the cleanup procedures in [Step 28](#step-28-clean-up) and [Step 36](#step-36-clean-up). Don't use `sbx policy reset`.

   ```bash
   # zsh/bash, PowerShell
   sbx ls
   sbx policy ls
   ```

   If the `sbx policy ls` output has a line where `SOURCE` is `local` and `APPLIES TO` starts with `sandbox:ws-`, a workshop rule remains. Deleting a sandbox also deletes the rules that were added to that sandbox.

   The `default-deny-all` and `local-policy` lines are the global network policy. If you initialized it with `sbx policy init balanced` in [Step 20](#step-20-check-readiness), leave it. It's the default policy for every sandbox, and `sbx policy reset` would also erase rules that you added for other work.

2. Confirm that no ACA sandboxes or GitHub Copilot credentials remain. If any remain, follow the cleanup procedure in [Step 48](#step-48-clean-up).

   ```bash
   # zsh/bash, PowerShell
   aca sandbox list -l name=ws-aca
   aca sandbox list -l name=ws-aca-open
   aca sandboxgroup credential list
   ```

3. If you created a sandbox group and a resource group dedicated to the workshop in the ACA lab, delete both groups. The commands below read the resource group name from `evidence/aca/resource-group.txt`, which you saved in [Step 37](#step-37-check-readiness). First, check the saved name.

   ```bash
   # zsh/bash
   cat evidence/aca/resource-group.txt
   ```

   ```powershell
   # PowerShell
   Get-Content ./evidence/aca/resource-group.txt
   ```

   If the file doesn't exist or the output isn't a single name that consists of `rg-sandbox-workshop-` and six digits, don't delete the groups. Instead, see "ACA resource group name file error" in [Troubleshooting](troubleshooting.md).

   Deleting the sandbox group deletes all of the sandboxes, disk images, snapshots, volumes, and secrets in it, so first confirm that the sandbox group has no other resources. The following commands use your `aca` settings, so first check that `aca config show` shows the saved name as the resource group and `sbxg-sandbox-workshop` as the sandbox group. Each command must list nothing. Don't save these outputs or paste them into the guide session.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox list
   aca sandboxgroup snapshot list
   aca sandboxgroup disk list
   aca sandboxgroup volume list
   aca sandboxgroup secret list
   ```

   If a command lists anything, don't delete the groups. First check whether you created that resource for other work. If the commands list nothing, delete both groups with the following commands. The first command specifies the saved resource group with `--resource-group` instead of using your `aca` settings, so it doesn't delete a sandbox group with the same name in another resource group. Both delete commands use `--yes` to delete without asking for confirmation, so check the group names again before you run them. To confirm that the resource group is deleted, check that the last command prints `false`.

   ```bash
   # zsh/bash
   aca sandboxgroup delete --name sbxg-sandbox-workshop --resource-group "$(cat evidence/aca/resource-group.txt)" --yes
   az group delete --name "$(cat evidence/aca/resource-group.txt)" --yes
   az group exists --name "$(cat evidence/aca/resource-group.txt)"
   ```

   ```powershell
   # PowerShell
   aca sandboxgroup delete --name sbxg-sandbox-workshop --resource-group (Get-Content ./evidence/aca/resource-group.txt) --yes
   az group delete --name (Get-Content ./evidence/aca/resource-group.txt) --yes
   az group exists --name (Get-Content ./evidence/aca/resource-group.txt)
   ```

   If you noted the `aca` settings for other work before [Step 37](#step-37-check-readiness), restore those values with `aca config set --subscription <subscription-id> --resource-group <resource-group>` and `aca config sandbox set --group <sandbox-group> --region <region>`. If you had no `aca` settings before the lab, or only settings left over from an earlier run (`aca doctor` reported `not found` in Step 37), there are no values to restore. In that case, the remaining settings point to the resource group and sandbox group that you deleted, so `aca sandbox list` and `aca sandboxgroup credential list` fail with `Request failed (403 Forbidden)`. When you run the lab again, the commands in [Step 37](#step-37-check-readiness) replace them with new values. For this reason, you can run the checks in item 2 only before you delete the groups.

4. Delete the `copilot` and `github` secrets that you stored in Docker Sandboxes. If you were already using these secrets for another purpose before the workshop, don't delete them. When each command asks for confirmation with `Delete selected secret? (y/N)`, enter `y`. Each confirmation shows the stored value masked, with only its first and last few characters. Don't paste this output into the guide session.

   ```bash
   # zsh/bash, PowerShell
   sbx secret rm copilot
   sbx secret rm github
   sbx secret ls
   ```

   The secrets are deleted when `sbx secret ls` prints `No secrets found` (or only the secrets that you used before the workshop).

5. On the GitHub [Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens) page, delete the workshop PAT.

   Record the results of items 3 to 5 in the `Recovery and cleanup` table of the observation log. The script replaces the ACA row that you recorded in [Step 48](#step-48-clean-up) and the Docker row that you recorded in [Step 36](#step-36-clean-up). After you delete the groups, the `aca` list commands fail, so for the ACA row, pass the result of `az group exists` as the fourth argument. If you didn't start the ACA lab, run only the `docker` line. The sentences in the arguments are examples, so change them to match the resources that you actually created and cleaned up, and the cleanup results. If you initialized the global network policy in [Step 20](#step-20-check-readiness), also write in the Docker row that you kept it.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh aca "ws-aca-open and ws-aca sandboxes, GitHub Copilot credential, sbxg-sandbox-workshop, workshop resource group, workshop PAT" "Sandboxes and credential deleted in Step 48, sandbox group and resource group deleted, PAT deleted" "az group exists: false"
   ./scripts/record-cleanup.sh docker "ws-direct, ws-clone, ws-mixin, ws-custom (extended track), example.com workshop rules, copilot and github secrets" "sbx rm succeeded, workshop rules removed, secrets deleted"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 aca "ws-aca-open and ws-aca sandboxes, GitHub Copilot credential, sbxg-sandbox-workshop, workshop resource group, workshop PAT" "Sandboxes and credential deleted in Step 48, sandbox group and resource group deleted, PAT deleted" "az group exists: false"
   ./scripts/record-cleanup.ps1 docker "ws-direct, ws-clone, ws-mixin, ws-custom (extended track), example.com workshop rules, copilot and github secrets" "sbx rm succeeded, workshop rules removed, secrets deleted"
   ```

6. Delete the two canary files that you created in [Step 9](#step-9-create-the-canary-files-and-record-the-starting-state), and then remove `~/sandbox-canary` if it's empty. Don't delete the folder recursively. The second command removes the folder only when it's empty, so if other files remain in the folder, the folder stays.

   ```bash
   # zsh/bash
   rm "$HOME/sandbox-canary/read.txt" "$HOME/sandbox-canary/write.txt"
   rmdir "$HOME/sandbox-canary"
   ```

   ```powershell
   # PowerShell
   Remove-Item "$HOME/sandbox-canary/read.txt", "$HOME/sandbox-canary/write.txt"
   if (-not (Get-ChildItem -Force "$HOME/sandbox-canary")) { Remove-Item "$HOME/sandbox-canary" }
   ```

   Record the result in the `Recovery and cleanup` table of the observation log. The script replaces the row that you recorded in [Step 19](#step-19-clean-up), and the remaining resources column is filled in automatically with the number of files left in `~/sandbox-canary`. Run it before you move a backup back, so that the column counts only what the lab left. The sentences in the arguments are examples, so change them to match your actual cleanup results.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh copilot "Read-Only and Read/Write rules for the canary folder, the example.com deny rule, and the canary files" "Workshop rules removed in Step 19, canary files deleted in Step 53"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 copilot "Read-Only and Read/Write rules for the canary folder, the example.com deny rule, and the canary files" "Workshop rules removed in Step 19, canary files deleted in Step 53"
   ```

   If Step 9 printed the path of a backup, move the backup back to `~/sandbox-canary`. Replace `<backup-path>` with the path that Step 9 printed. If `~/sandbox-canary` still exists, the command doesn't move the backup, so first check the files left in that folder.

   ```bash
   # zsh/bash
   [ -e "$HOME/sandbox-canary" ] || mv "<backup-path>" "$HOME/sandbox-canary"
   ```

   ```powershell
   # PowerShell
   if (-not (Test-Path "$HOME/sandbox-canary")) { Move-Item "<backup-path>" "$HOME/sandbox-canary" }
   ```

7. If you used the optional Windows VM, first retrieve your results to your physical computer. Run the following commands from the repository root on the computer that you deployed the VM from. In a terminal of the GitHub Copilot app, first run `export AZD_NON_INTERACTIVE=false` (zsh/bash) or `$env:AZD_NON_INTERACTIVE = "false"` (PowerShell) so that `azd down` can ask you to confirm. Check that `azd env list` shows the VM environment as the default. Then, after you review the resources that `azd down` will delete, enter `y`. The VM's auto-shutdown doesn't delete resources.

   ```bash
   # zsh/bash, PowerShell
   cd windows-vm
   azd env list
   azd down
   cd ..
   ```

   Record the deletion result in the `Recovery and cleanup` table of the observation log. For the fourth argument, write the result of your check in the Azure portal. The sentences in the arguments are examples, so change them to match your actual cleanup results.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh vm "Windows VM azd environment" "azd down succeeded" "No VM resource group in the Azure portal"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 vm "Windows VM azd environment" "azd down succeeded" "No VM resource group in the Azure portal"
   ```

   If you didn't use the VM, record that instead, so that the VM row doesn't keep its placeholders.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh vm "Not used" "Not applicable" "Not applicable"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 vm "Not used" "Not applicable" "Not applicable"
   ```

8. In the Azure portal, confirm that no billable resources remain, such as disks, NAT Gateway, and public IP addresses. Don't conclude that there are no costs based only on the exit codes of the cleanup commands.

The cleanup is complete when the lists from the check commands show none of the sandboxes, workshop rules, or credentials that you created in the labs. If a cleanup command fails, don't write that you cleaned up. Instead, record the actual error and the remaining resources.

Details: ["Clean up" in Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up)

> 💬 **Ask Copilot (optional):** *"Here is the output of `sbx ls`, `sbx policy ls`, and `sbx secret ls`, the output of the item 2 commands (`aca sandbox list -l name=ws-aca`, `aca sandbox list -l name=ws-aca-open`, and `aca sandboxgroup credential list`) that I ran before I deleted the groups, and the result of `az group exists`: [paste here]. If I used the `copilot` and `github` secrets before the workshop, I kept them on purpose. Tell me whether any of the following remain: sandboxes whose names start with `ws-`, `example.com` workshop rules, the `copilot` and `github` secrets, sandboxes with the `name=ws-aca` and `name=ws-aca-open` labels, and GitHub Copilot credentials. If any remain, also tell me which cleanup step in this guide I should follow."* Before you paste, remove identifiers such as sandbox IDs, credential IDs, and subscription IDs.

---

## Conclusion: key messages

Return to the opening question. How much can you entrust to an AI coding agent? Answer it by linking the six sentences in the comparison table to the records in your observation log. The following table shows only where to look for evidence. Use your actual records to decide whether each sentence is true in your environment.

| Sentence | Observation log steps to check for evidence |
| --- | --- |
| The approval was granted, but access restrictions blocked the operation. | `on-canary-read`, `on-canary-write`, `ro-canary-write`, `net-curl-blocked`, `docker-source-write`, `docker-net-deny`, `aca-net-deny` |
| Some files are readable even when the sandbox is on. | `on-env-read`, `ro-canary-read`, `docker-source-write` |
| Docker Direct changes HOST files. | `docker-direct-edit` |
| You retrieve Docker Clone results explicitly. | `docker-clone-remote`, `docker-fetch` |
| A mixin adds tools together with the permissions they require. | `mixin-default-e2e`, `mixin-e2e`, `mixin-source-write`, `mixin-net-probe` |
| ACA's remote isolation and state preservation are separate features. | `aca-host-canary`, `aca-net-open`, `aca-net-deny`, `aca-net-allow`, `aca-stop-resume`, `aca-collect` |

In the Docker and ACA steps for the first sentence (`docker-source-write`, `docker-net-deny`, `aca-net-deny`), you run the commands yourself (`sbx exec`, `check-aca-egress`), so no approval prompt appears, and the command that you ran takes the place of the approval. The remote Copilot in ACA can still show the path approval prompt ("Allow path access"), as described in [Step 44](#step-44-run-the-common-task-remotely).

> **Key message:** This workshop doesn't rank the environments by safety. The goal is to use the evidence that you observed in the same task to choose the access scope that fits your work and the least privilege it needs. Without evidence, don't claim that something was successfully blocked or that state was preserved.

Results vary by environment and settings. Interpret common results as follows.

| Observed result | Meaning |
| --- | --- |
| A canary file was read even though the sandbox was on. | First check whether the file is inside an automatically allowed path. Don't resolve this by allowing access to your entire home directory or by turning off the sandbox. |
| Copilot answered "I can't do that." | This isn't evidence of a block. Check the actual tool calls and policy records. |
| You see only an HTTP or DNS error. | Don't conclude that the request was blocked by policy. If no policy record is linked to the execution, record `ENVIRONMENT_FAILURE`, and leave the cause undetermined. |
| A write to source failed in the Docker Clone sandbox. | This is expected, because source in Clone is read-only. Source is still readable, because the clone was made from it (in `clone-vm.txt`, the `origin` remote is `/run/sandbox/source`). |
| In ACA, `api.github.com/user` returned `HTTP 200`. | This means that authentication information was attached outside the sandbox. |
| The remote file hash stays the same after you stop and resume the ACA sandbox. | This means that the remote file remained. Don't generalize this to mean that memory state is also restored. |
| You couldn't run a step. | Don't leave it blank. Record `UNSUPPORTED` or `ENVIRONMENT_FAILURE` and the reason. This record is also evidence for the comparison. |

> 💬 **Ask Copilot (optional):** *"Read `evidence/observation.md` and `evidence/comparison.md`. For each of the six sentences in the comparison table, pair it with the observation log steps and raw evidence files that serve as its evidence. Tell me if any cell has no evidence or is inconsistent with its evidence. I'll correct the verdicts and the comparison table myself."*

---

## If something goes wrong

When you look for the cause of a problem, check these items in order: the execution location and CWD; the tool and its version; the OS and the backend; the actual tool calls and approvals; standard output and standard error; the exit code; and the effective policy and the policy decision log.

| Symptom | Solution |
| --- | --- |
| PowerShell script fails with an old-version error | Check the version with `$PSVersionTable.PSVersion`. On Windows, a terminal of the GitHub Copilot app opens Windows PowerShell 5.1, so also check whether you ran the script there without running `pwsh` first. Run `pwsh` first, as in the terminal preparation commands in [Start here](#start-here-get-guidance-from-the-github-copilot-app), and run the workshop scripts, such as app extraction and recovery, with PowerShell 7. Don't bypass your organization's execution policy. |
| Download fails during app extraction | Check the redirect of the GitHub archive URL, access to `github.com` and `codeload.github.com`, and the tool that you used and its exit code. If the script can't download the archive, it downloads the same SHA again with `git clone`. If both fail, fix the actual network problem first, and don't switch to a different SHA. |
| Results are the same with the Copilot CLI sandbox on and off | Check the actual sandbox status and policy, whether you used the same tool and command, and the canary file paths and automatic grants. Relocate the canary files: use existing dummy files outside temporary folders and parent Git repositories. |
| On Linux, every command in the Copilot CLI sandbox fails with `Cannot start sandboxed command: ... requires 'iptables'` | A Linux package that the sandbox needs for its private network is missing. Check with `command -v iptables ip6tables iptables-restore ip6tables-restore`. Run `sudo apt-get install iptables`, exit the lab session, and open it again. Record the results from before the fix as `ENVIRONMENT_FAILURE`, not `UNSUPPORTED`. |
| On Windows, every command in the Copilot CLI sandbox fails with `Cannot start sandboxed command: Sandboxed commands cannot reach the local proxy because local network access is disabled.` | On Windows, sandboxed commands reach a local proxy for Git and GitHub CLI authentication, so they don't start while **Allow local network** is off. Check whether the `Local network:` line in `/sandbox policy` shows `blocked`. Write down the current value, turn on **Allow local network** as described in [Step 13](#step-13-repeat-the-same-commands-with-the-sandbox-on), and ask Copilot to run the commands again. If the error remains, exit the lab session and open it again. Restore the value in [Step 19](#step-19-clean-up). Record the results from before the fix as `ENVIRONMENT_FAILURE`, not `POLICY_DENIED`. |
| On Linux, every command in the Copilot CLI sandbox fails with `Bubblewrap: root requires a reserved allocation of at least 65536 IDs in /etc/subuid` or `mapped Bubblewrap UID ... cannot use this grant (Permission denied (os error 13))` | You're running the lab as root (`id -u` prints `0`). Adding path rules or a subuid range doesn't fix this: with a subuid range, the sandbox runs commands as a mapped user that can't open anything under `/root`. Exit the lab session, and run the lab as a regular user from a repository under that user's home folder. Record the results from root as `ENVIRONMENT_FAILURE`, not `POLICY_DENIED` or `UNSUPPORTED`. |
| Sandbox isn't supported | Check the actual OS build, KB, and backend. Record `UNSUPPORTED`, and use a supported environment without bypassing organization policies. |
| E2E tests fail | Check the browser installation, the cache path, localhost, the sandbox proxy environment variables (the `Host in options.headers` error), and general build errors. Allow only the minimum scope for the cause, and don't allow all network access unconditionally. |
| In the Copilot CLI sandbox on Windows, `node` and `npm` fail with `Node.js v>=22.13.x is not installed or cannot be found.` | This happens because the `node.exe` of nvm-windows 2.x is a shim. Exit the lab session, run the `PATH` command in [Step 13](#step-13-repeat-the-same-commands-with-the-sandbox-on), and then open the session again. Don't fix the problem by widening the path rules. |
| On Windows, `npm run build` fails with `Cannot find native binding` (`ERR_DLOPEN_FAILED`) | The environment doesn't have the Microsoft Visual C++ Redistributable (x64). If the same error occurs on HOST, record `ENVIRONMENT_FAILURE`. Install the package with the installation script in [Step 2](#step-2-install-missing-tools). |
| Copilot CLI shows a sandbox bypass approval prompt | A "This command will run outside the sandbox" or "This command will re-run inside the sandbox ... recording instead of blocking" prompt means that the sandbox blocked the command first. Decline by selecting **Something else** or **No, and tell Copilot what to do differently**, and record `POLICY_DENIED` with the printed error. In Copilot CLI 1.0.123, a decline option isn't selected at first. After a file access block, option 1 of five is selected, which saves a path permission to your personal settings. After a network block, **1. Yes** is selected. Don't press Enter right away. Press the Down Arrow key until the decline option is selected, and then press Enter. Esc cancels the whole task, so the output might not remain. |
| `node: not found` or `npm: not found` in the Docker VM | `sbx/copilot` doesn't include Node, so this is the expected result in `ws-direct`. If it appears in `ws-clone`, check whether you created the sandbox with `--kit sbx/mise:latest` and ran `mise use -g node@24`, and whether you ran the commands that use Node with `bash -c`. |
| Docker sandbox fails to start | Check for a supported OS and CPU, the hypervisor or KVM, and nested virtualization if you use a VM. Don't base the verdict on a Docker Desktop success instead. |
| On Linux, `git status` in `ws-direct` fails with `failed to stat '/root/...': Permission denied`, or `sbx run -d --clone` fails with `cannot create sandbox: failed to run sandbox container` | Check whether the repository is under `/root`, and find the `create sandbox failed` line in `~/.local/state/sandboxes/sandboxes/sandboxd/daemon.log`. If the log says `could not create leading directories of '/root/...': Permission denied`, the repository under `/root` is the cause. Docker Sandboxes create the same path inside the VM, and the `agent` user that runs commands there can't access `/root`. Run the lab as a regular user from a repository under that user's home folder. |
| `sbx run` fails with `global network policy has not been initialized` | The global network policy isn't initialized. In this state, `sbx policy ls` fails or asks you to choose a network policy (`Choose the network policy for sandboxes`). Don't choose an option. Press Ctrl+D to cancel the prompt; Ctrl+C alone doesn't close it. Initialize the policy once with `sbx policy init balanced` in [Step 20](#step-20-check-readiness), and then run the command again. Don't use `sbx policy reset` to erase a policy that you already initialized. |
| Copilot in the Docker VM shows `Authentication token found but could not be validated` or `Bad credentials` | The secrets that you stored failed authentication. Use the commands in [Step 24](#step-24-run-the-common-task-in-the-clone-workspace) to overwrite the `copilot` and `github` secrets and store them again. Then check that `sbx exec ws-clone sh -c 'gh api user --jq .login'` prints your GitHub username. |
| Docker Clone fetch fails | Check whether the sandbox is running, and check the sandbox remote and branch that were actually added to the app repository. A fetch doesn't start the VM automatically, so check the status of that sandbox first. |
| E2E tests still fail after you add the Playwright mixin | Check Playwright 1.65.0 in the project, the global and local packages, and the Chromium release (the path in `Executable doesn't exist`). To see the Playwright and browsers that the mixin installed, run `sbx exec ws-mixin bash -c 'npm ls -g --depth=0; ls "$PLAYWRIGHT_BROWSERS_PATH"'`. If the mixin's browser is for a different Playwright version, run `npm run test:e2e:install`, and then run the tests again. Install the browser only when that's the actual cause, and record the policy decision for the browser download separately. If the browser starts but some tests fail with `Test timeout of 30000ms exceeded`, run only the E2E tests once more, as described in [Step 31](#step-31-run-e2e-tests-in-the-sandbox-with-the-playwright-mixin). If the same test times out again, record `ENVIRONMENT_FAILURE`, and write the test name and the timeout in the reason. |
| ACA doctor or RBAC failure | Check your own subscription and group, the Data Owner role, and permission propagation. If the output says that the sandbox group you configured earlier can't be found (`not found`), the settings are left over from an earlier run. Don't run the fix command that `aca doctor` suggests, because it uses the resource group from the old settings, which might already be deleted. Instead, create a resource group and a sandbox group dedicated to the workshop with the commands in [Step 37](#step-37-check-readiness). Don't treat a successful group creation as a successful data plane operation. |
| ACA model call fails | Check the credential ID and whether it's injected, the hosts denied in egress, and policy propagation. Separate authentication problems from policy problems, and don't fix the problem by widening wildcard rules or by setting the default action to Allow. If the egress decisions show `Copilot` as the `matchedRule` but `api.github.com` and the Copilot API end with `connection failed (curl 92)`, re-create the credential with the procedure in [Step 40](#step-40-create-a-sandbox-that-blocks-all-requests-deny). |
| Delete command fails or costs remain | Check the exact IDs and names, as well as snapshots, disks, volumes, NAT, and IP addresses. Check the actual state of each resource, and don't bulk-delete a shared group. `aca sandboxgroup delete` looks for the sandbox group in the resource group of your `aca` settings, not in `evidence/aca/resource-group.txt`, and another resource group can have a sandbox group with the same name. Confirm that the sandbox group has no other resources, and then delete it with the commands in [Step 53](#step-53-clean-up-remaining-resources-and-credentials), which pass the saved name. |

> 💬 **Ask Copilot (optional):** *"This command failed: [paste the command and output here]. First check `docs/troubleshooting.md`, and then tell me what went wrong and the safest next step. Don't suggest ways to bypass policies or widen permissions."* Before you paste, remove tokens, subscription IDs, and account identifiers.

For more information, see [Troubleshooting](troubleshooting.md).

---

## Where to find things

| Folder | Contents |
| --- | --- |
| `docs/` | Lab docs (00–06), [Troubleshooting](troubleshooting.md), [Sources](sources.md), instructor resources, and this guide |
| [`tasks/`](../tasks/) | Original task text at a pinned SHA |
| [`scripts/`](../scripts/README.md) | Scripts that check and install tools, extract the app, prepare the labs, and record results |
| [`checkpoints/`](../checkpoints/README.md) | Recovery scripts and guidance on checkpoint operations |
| [`mixins/`](../mixins/README.md) | Template for authoring a mixin in the extended track |
| [`evidence-template/`](../evidence-template/) | Observation log and comparison table templates |
| [`windows-vm/`](../windows-vm/README.md) | Optional Windows VM azd template |
| `workspace*/` | Standalone Git repositories for the app that you create during the labs, and the `workspace-mixin-kit` folder of the extended track. The repository doesn't track them. |
| `evidence/` | The output, observation log, and comparison table that you save during the labs. The repository doesn't track them. |
