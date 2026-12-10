# Scripts

## Output language

`check-prerequisites` and `install-prerequisites` print messages only in English. The other scripts print their messages in English (`en`) or Korean (`ko`), and the default language is English. When you save a language in the `.workshop-lang` file at the repository root, the scripts that you run afterward use that language. To print messages in Korean, run the following command with `<language>` replaced by `ko`. Git doesn't track the `.workshop-lang` file.

```powershell
Set-Content -Path ./.workshop-lang -Value <language>
```

```bash
echo <language> > .workshop-lang
```

To change the language only in the current terminal, set the `WORKSHOP_LANG` environment variable. For example, run `export WORKSHOP_LANG=ko` in zsh/bash or `$env:WORKSHOP_LANG = 'ko'` in PowerShell. The environment variable takes precedence over the `.workshop-lang` file. If you set a value other than `en` or `ko`, the scripts print a warning in both languages and use the default language. `workshop-language.sh` and `workshop-language.ps1` handle the language selection.

The `prepare-lab-files` script copies the observation log template for the language: `evidence-template/observation.md` for English and `localizations/ko/evidence-template/observation.md` for Korean. The recording scripts detect the language of the observation log from the table headers in `evidence/observation.md` and record rows in that language, but they print console messages in the output language.

The following scripts don't read the `.workshop-lang` file and check only the `WORKSHOP_LANG` environment variable: `download-sample.sh` and `checkpoints/restore-checkpoint.sh`, which run standalone in ACA sandboxes, and `windows-vm/scripts/install-vm-tools.ps1` and `update-vm-tools.ps1`, which run in the lab Windows VM.

## Check and install prerequisites

Run these scripts from the repository root. They print messages only in English. The check runs in this order: Host, Core tools, GitHub Copilot CLI, Azure Container Apps Sandboxes, Docker Sandboxes, and Optional (extended track). The installation runs in this order: Core tools, GitHub Copilot CLI, Azure Container Apps Sandboxes, and Docker Sandboxes. On Linux, the scripts also check and install Local sandbox packages after Docker Sandboxes. The last group of the check, Optional (extended track), checks Docker and Buildx, which sbx can use to build the custom mixin in the extended track of [Docker sandbox extensions - Mixins](../docs/04-docker-mixins.md). A `WARN` in this group doesn't block the other labs. Status and group messages are color-coded by PASS, FAIL, WARN, MANUAL, and INFO.

| Script | What it does |
| --- | --- |
| `check-prerequisites.ps1`, `check-prerequisites.sh` | Checks the following without changing anything: the OS, PowerShell 7 on Windows, the Microsoft Visual C++ Redistributable (x64) on Windows, Git, GitHub CLI, the Node.js version manager and version, npm, Copilot CLI, `sbx`, Azure CLI, `aca`, and the sign-in status. For GitHub sign-in, it tells you to check it yourself with `gh auth status`. On Windows, it also checks that Windows Hypervisor Platform or Hyper-V is enabled. On Linux, it also checks that you run it as a regular user, not as root, and it checks `bubblewrap`, `slirp4netns`, `iptables`, and KVM access. In WSL, it tells you when `az` or `docker` is a Windows command from the Windows PATH. If a required item fails, it exits with a nonzero code. |
| `install-prerequisites.ps1`, `install-prerequisites.sh` | In an interactive terminal, checks the items group by group and installs only the tools that aren't on the PATH. It also installs GitHub CLI and, on Windows, PowerShell 7. On Windows, it installs the Microsoft Visual C++ Redistributable (x64) if `vcruntime140.dll` is missing. On Linux, it installs the local sandbox packages (`bubblewrap`, `slirp4netns`, and `iptables`). At the end, it runs the check script again. On macOS and Linux, it then repeats the manual steps that remain, such as opening new terminals after it installs nvm or Node.js and, on Linux, adding your user to the `kvm` group. In a noninteractive environment, it fails without installing anything. |

```powershell
# Windows, PowerShell 7
./scripts/check-prerequisites.ps1
./scripts/install-prerequisites.ps1
```

```bash
# macOS, Linux
./scripts/check-prerequisites.sh
./scripts/install-prerequisites.sh
```

For Git, GitHub CLI, Azure CLI, Copilot CLI, `sbx`, and `aca`, the install script installs the version that the package repository or the official installer provides at installation time. It doesn't update existing installations automatically; when you need an update, apply it yourself through the original installation method. The check script checks whether the tools are installed and meet the minimum requirements, but it doesn't check whether they're the latest versions.

The install script installs the latest Node.js 24.x with nvm on macOS and Linux, and with nvm-windows 2.x on Windows. It doesn't automatically remove Node.js that was installed outside nvm. It uses WinGet on Windows, Homebrew on macOS, and apt on Ubuntu-based Linux. If neither Windows Hypervisor Platform nor Hyper-V is enabled, enable Windows Hypervisor Platform and restart the computer yourself. `terminal-output.sh` and `powershell-bootstrap.ps1` are shared helpers for output and initialization.

## Extract the app

Run the scripts from the repository root in PowerShell 7 or later, or in Bash. The scripts require Git, curl, and tar. To avoid the `curl` alias in Windows PowerShell 5.1, the `.ps1` script calls `curl.exe` and `tar.exe` explicitly.

```powershell
pwsh -File ./scripts/download-sample.ps1
```

```bash
bash scripts/download-sample.sh
```

The default target is `workspace` directly under the current folder. If you need a separate folder, as in the Docker sandbox lab, specify `-Target workspace-<name>`, or pass `workspace-<name>` as the first argument. The scripts don't overwrite an existing target. They automatically clean up only the temporary download and extraction folder. If a Git step fails and leaves a partial workspace, they keep it and report the error. Check a failed target yourself and **start again with a different name**.

The scripts download the archive at the pinned SHA `9cd9a450f923c7a084bd47d661877d82ff710826` and extract only the listed paths. They download the archive of the whole snapshot over the network, but only the app files remain in the final folder. If the archive download fails, they get the same repository with `git clone`, package the pinned SHA with `git archive`, and extract the same list. This fallback is for environments that block archive downloads, such as an ACA sandbox with a credential attached. The scripts exclude `.github/`, `.vscode/`, `.devcontainer/`, and the original documents. They keep the original `.gitignore` and the MIT `LICENSE`.

The scripts create a baseline commit and the `baseline` tag on `main` in a new standalone Git repository, and they don't add a remote. The original SHA differs from the SHA of the local baseline commit, and participants don't need to have the same local SHA. `core.autocrlf=false` is a local setting of the new workspace. The pinned SHA fixes the original content; the scripts don't verify the checksum of the archive.

When the extraction finishes, check the result with the following commands.

```powershell
git -C ./workspace status --short
git -C ./workspace remote -v
git -C ./workspace ls-files
git -C ./workspace rev-parse baseline
git status --short --ignored
```

If the extraction succeeded, the workspace has no changes and no remote, and it tracks only the app files. In the outer repository, `workspace/` appears as an ignored item.

The scripts don't run `npm ci`, tests, Copilot, Docker, or Azure. For the next procedure, see the [Copilot CLI sandbox lab](../docs/02-copilot-cli-sandbox.md).

## Observation log

In the Copilot CLI, Docker Sandboxes, and ACA Sandboxes labs ([02](../docs/02-copilot-cli-sandbox.md) through [05](../docs/05-aca-sandboxes.md)), run the following script from the repository root in a HOST terminal right after you run a command. The script records one row per step in the "Observations by lab step" table of `evidence/observation.md`. If a row for the same step exists, the script replaces that row; otherwise, it appends the row to the end of the table.

```powershell
./scripts/record-observation.ps1 <step> <verdict> "<reason>" ["<actual-output-and-exit-code>"] ["<approval-and-policy>"]
```

```bash
./scripts/record-observation.sh <step> <verdict> "<reason>" ["<actual-output-and-exit-code>"] ["<approval-and-policy>"]
```

You decide the verdict and the reason and pass them as arguments. The script fills in the location, the command, the expected result, and the evidence file path for the step. Step names start with `host-`, `off-`, `on-`, `ro-`, `rw-`, `net-`, `tool-` (Copilot CLI), `cli-task` (the Copilot CLI common task), `docker-` (Docker), `mixin-` (mixin), or `aca-` (ACA). If you run the script without arguments, it prints the full list.

The script fills in the before/after state cell differently for each lab.

| Step | HOST state recorded |
| --- | --- |
| Copilot CLI | The content of `~/sandbox-canary/write.txt` and the beginning of its SHA-256 hash, whether `workspace/__workshop-inside.txt` exists, and the number of changed files in `workspace` |
| `docker-direct-edit` | The beginning of the SHA-256 hash of `workspace-direct/package.json` and the number of changed files |
| Other `docker-` and `mixin-` steps | The number of changed files in `workspace-docker`, and whether `node_modules` and `tailspin.db` exist |
| `aca-` | A note that the target is the remote sandbox, and the number of changed files in the HOST `workspace` |

If you omit the optional arguments, the script records "See the evidence file". It escapes the table separator `|`. If the step or the verdict isn't in the list, the script fails without recording anything.

Prepare the lab files and the evidence folders in the "Prepare the lab files and evidence folders" section.

```powershell
./scripts/prepare-lab-files.ps1
```

```bash
./scripts/prepare-lab-files.sh
```

The script creates the `evidence/setup` and `evidence/copilot-cli` folders, and it copies the template only if `evidence/observation.md` doesn't exist. It writes `workspace/.env` and then prints the result of each action and the content of `.env`. If the `workspace` folder doesn't exist, the script fails without creating anything.

In the "Create the canary files and record the starting state" section, prepare and record the starting state in a single run.

```powershell
./scripts/prepare-start-state.ps1
```

```bash
./scripts/prepare-start-state.sh
```

The script creates the canary files in `$HOME/sandbox-canary`. If that path is an empty folder, the script uses it as is. If the path already exists and isn't an empty folder, the script first moves it to `sandbox-canary.backup-<timestamp>` and prints the path of the backup. Write the path down. The backup holds what was in that path before the lab, and you move it back in [Clean up](../docs/06-review-and-cleanup.md#clean-up) at the end of the workshop. The script saves the `write.txt` hash and the Git status of `workspace` and the repository root to `evidence/setup/`, and it prints their content. Finally, it runs the `record-baseline` script. If the `workspace` repository or the `baseline` tag doesn't exist, the script fails without creating anything.

The `record-baseline` script fills in the "CWD and baseline" row of the `Environment and raw evidence` table in `evidence/observation.md`. To record the row again from the saved files only, run the script on its own.

```powershell
./scripts/record-baseline.ps1
```

```bash
./scripts/record-baseline.sh
```

The script records the `workspace` path, the baseline commit hash in `baseline.txt`, the numbers of changed files in `git-before.txt` and `outer-status.txt`, and the number of remotes in `remotes.txt`. If you run it again, it overwrites the same row. It doesn't record sandbox names or IDs. It fails if a starting state file is missing or the baseline commit hash is empty.

Install the dependencies and run the unit tests on HOST in the "Install dependencies and run unit tests on HOST" section.

```powershell
./scripts/run-host-tests.ps1
```

```bash
./scripts/run-host-tests.sh
```

The script runs `npm ci` and then `NO_COLOR=1 npm run test:unit` in `workspace`, and it saves their output to `evidence/setup/npm-ci.txt` and `evidence/setup/unit.txt`. Based on the exit codes, it records the `host-npm-ci` and `host-unit` steps in the observation log as `SUCCESS` or `ENVIRONMENT_FAILURE`. If `npm ci` fails, the script skips the unit tests and exits with the failing exit code. If `workspace/package.json` or `evidence/observation.md` doesn't exist, the script fails without running anything.

Record the OS, the tool versions, and the initial settings in the `Environment and raw evidence` table with the `record-environment` script.

```powershell
./scripts/record-environment.ps1
```

```bash
./scripts/record-environment.sh
```

The script collects the OS and the architecture, the HOST shell, and the versions of `copilot`, `node`, `npm`, `git`, `sbx`, and `aca`. It saves them to `evidence/setup/environment.txt` and overwrites three rows. It records a tool that isn't installed as "not installed". For the personal sandbox settings, it reads the `sandbox` entries from `copilot config --list --json`. If there are no entries, it records that the settings are at their defaults; otherwise, it records the names of the stored settings. If an entry remains after you restore the original value, the script records the setting as changed. It records only on and off values; for values such as paths or hosts, it keeps only the setting name. For the organization policy, it asks you to select by number whether the Copilot CLI `/sandbox` screen showed `(managed)`. If it can't read input, it records "Organization policy not checked".

After you clean up a lab, overwrite the row for the target in the `Recovery and cleanup` table with the `record-cleanup` script.

```powershell
./scripts/record-cleanup.ps1 <copilot|docker|aca|vm> "<resources-and-settings-you-created>" "<cleanup-or-recovery-commands-and-actual-results>" ["<remaining-resources-check>"]
```

```bash
./scripts/record-cleanup.sh <copilot|docker|aca|vm> "<resources-and-settings-you-created>" "<cleanup-or-recovery-commands-and-actual-results>" ["<remaining-resources-check>"]
```

In the "Kept results" cell, the script automatically records the number of files in the `evidence/` folder for the target. If you omit the remaining resources check, the script records the following instead: for `copilot`, the number of files left in `~/sandbox-canary`; for `docker`, the names of the workshop sandboxes (`ws-direct`, `ws-clone`, `ws-mixin`, and `ws-custom`) and the mixin builder sandbox (`sbx-kit-builder`) in the `sbx ls -q` output, and the global `copilot` and `github` secrets in the `sbx secret ls` output; and for `aca`, the number of sandboxes with the `name=ws-aca` and `name=ws-aca-open` labels and the number of GitHub Copilot credentials. The script doesn't check `vm` automatically, so pass your check result as an argument. Don't put sandbox IDs, subscription IDs, or tokens in the arguments.

## Prepare the Docker and ACA labs

Run these scripts from the repository root on HOST in the "Prepare the lab and record the starting state" section of each lab. All three scripts fail if `evidence/observation.md` doesn't exist.

| Script | Lab | What it does |
| --- | --- | --- |
| `prepare-docker-lab.ps1`, `prepare-docker-lab.sh` | [Docker sandbox](../docs/03-docker-workspaces-and-network.md) | Fails if the `ws-direct` or `ws-clone` sandbox already exists. If `workspace-direct` or `workspace-docker` doesn't exist, creates it with the app extraction script; if it exists, checks its `baseline` tag and reuses it. Saves the Git status of both apps, the `workspace-direct/package.json` hash, and the list of `workspace-docker` remotes to `evidence/docker`, and prints them. |
| `prepare-mixin-lab.ps1`, `prepare-mixin-lab.sh` | [Docker sandbox extensions - Mixins](../docs/04-docker-mixins.md) | Fails if the `ws-mixin` or `ws-custom` sandbox already exists. Saves the Playwright package versions of `workspace-docker` and the `sbx policy ls` output to `evidence/docker-mixin`, and prints them. Warns if `ws-clone` doesn't exist. |
| `prepare-aca-lab.ps1`, `prepare-aca-lab.sh` | [Azure Container Apps sandbox](../docs/05-aca-sandboxes.md) | Saves the `aca --version` output to `evidence/aca` and runs `aca doctor`. Fails if a sandbox with the `name=ws-aca` or `name=ws-aca-open` label already exists. If the sandbox group has no GitHub Copilot credential, creates one with `aca sandboxgroup credential create`. It reads the PAT as hidden input and passes it through standard input without the whitespace before and after it. If you pipe the PAT to the script, the script uses that value instead of asking. Saves the credential ID to `evidence/aca/credential-id.txt` only when exactly one credential exists. Doesn't save or print the token value. |

```powershell
./scripts/prepare-docker-lab.ps1
./scripts/prepare-mixin-lab.ps1
./scripts/prepare-aca-lab.ps1
```

```bash
./scripts/prepare-docker-lab.sh
./scripts/prepare-mixin-lab.sh
./scripts/prepare-aca-lab.sh
```

When you create the dedicated workshop resource group in the [Check readiness](../docs/05-aca-sandboxes.md#check-readiness) section of the ACA lab, run the `create-aca-resource-group` script. Run this script before `prepare-aca-lab`. It runs even if `evidence/observation.md` doesn't exist.

```powershell
./scripts/create-aca-resource-group.ps1
```

```bash
./scripts/create-aca-resource-group.sh
```

The script creates the `evidence/aca` folder if it doesn't exist. It creates a resource group name by appending a random six-digit number, padded with zeros, to `rg-sandbox-workshop` (for example, `rg-sandbox-workshop-042517`). It generates the number with `/dev/urandom` in Bash and with `Get-Random` in PowerShell. It checks with `az group exists` that the subscription has no resource group with the same name; if one exists, it generates another name, up to 10 times. It saves the name to `evidence/aca/resource-group.txt` and then creates the resource group in Korea Central (`koreacentral`) with `az group create`. It doesn't print the `az group create` result, which contains the subscription ID. If the file already exists, the script reuses the saved name instead of generating a new one, so it uses the same name when you run it again after the resource group creation fails. The script fails if the file doesn't contain exactly one name that consists of `rg-sandbox-workshop-` and six digits, if `az group exists` can't check the name, or if all 10 names are already taken. Later, `aca config set --resource-group` and the cleanup commands read the name from this file.

In each egress step of the ACA lab, repeat the same check with the `check-aca-egress` script. The argument is one of `open` (`ws-aca-open`, created without a credential or an egress policy), `deny` (`ws-aca`, created with the Deny policy), or `allow` (`ws-aca` with only the required hosts allowed).

```powershell
./scripts/check-aca-egress.ps1 <open|deny|allow>
```

```bash
./scripts/check-aca-egress.sh <open|deny|allow>
```

The script prints the egress policy of the sandbox that matches the argument. Then it sends requests without a token from the remote sandbox to `https://example.com`, `https://github.com`, `https://api.github.com/user`, and `https://api.individual.githubcopilot.com/models`, and prints the response codes. For responses other than 200, it also prints the first 120 bytes of the body. For remote environment variables whose names contain `token`, it prints only the names. It saves the results and the egress decision log to `evidence/aca/egress-<step>.txt` and `evidence/aca/egress-decisions-<step>.json`. In the `allow` step, which changes the policy while the sandbox runs, the script waits 10 seconds for the policy to take effect before it checks.
