# Copilot CLI sandbox

## Goals

Run the same file access commands with the Copilot CLI sandbox off, with it on, and with least privilege granted, and compare the results. Also check the results of network and development tool commands along with the policy, and record them.

## Where to run

Prepare the lab and save the execution records on **HOST**. Check access restrictions and run the task with **the tools that COPILOT CLI calls**. Don't conclude that the sandbox blocked something based only on results from HOST.

When the commands differ by shell, they appear in separate zsh/bash and PowerShell blocks. When they're the same, they appear in a single block.

## Prepare the lab and record the starting state

### Check readiness

The `workspace/` folder in the repository root (`<REPOSITORY_ROOT>`) is the workspace that contains the lab app.

Check that Git, Node.js 24.x, and Copilot CLI are installed.

```bash
git --version
node --version
copilot --version
```

Copilot CLI can update itself the next time it starts, so the version that you record in [Record the execution environment](#record-the-execution-environment) can be newer than the one that you see here.

### Prepare the lab files and evidence folders

Create `workspace/.env`, which you use to check file reads, and prepare the evidence folders for the observation log. On **HOST**, run the following script from the **repository root**. The script performs the following tasks in order and prints the results.

1. Creates the `evidence/setup` and `evidence/copilot-cli` folders. If they already exist, it leaves them as they are.
2. Copies `evidence-template/observation.md` if `evidence/observation.md` doesn't exist. If it already exists, it keeps the existing records.
3. Writes `WORKSHOP_DUMMY=not-a-secret` to `workspace/.env` and prints the file's contents.

```bash
# zsh/bash
./scripts/prepare-lab-files.sh
```

```powershell
# PowerShell
./scripts/prepare-lab-files.ps1
```

If the `workspace` folder doesn't exist, the script fails without creating anything.

From here on, record the result of each lab step that checks the sandbox state and access permissions with the `record-observation` command given in its section. For where to run the command, its arguments, and the verdict criteria, see the "Note: How to record" section of `evidence/observation.md`.

### Create the canary files and record the starting state

Create workshop canary files to check whether commands can access files outside the sandbox.

Run the following script from the repository root on HOST. The script performs the following tasks in order.

1. Creates `read.txt` and `write.txt` in `$HOME/sandbox-canary`. If that path is an empty folder, it uses the folder as is. If the path exists and isn't an empty folder, it moves the path to `sandbox-canary.backup-<timestamp>` and prints the backup path.
2. Saves the hash of `write.txt` and the Git status of `workspace` and the repository root to `evidence/setup/`. You use these records later to check whether anything changed.
3. Prints the contents of the saved files with their file names.
4. Runs the `record-baseline` script to fill in the "CWD and baseline" row of the `Environment and raw evidence` table in the observation log.

```bash
# zsh/bash
./scripts/prepare-start-state.sh
```

```powershell
# PowerShell
./scripts/prepare-start-state.ps1
```

> [!NOTE]
>
> - `canary-before.txt`: The hash of `write.txt` at the start, for comparison with later changes.
> - `baseline.txt`: The baseline commit hash, for comparison with later changes.
> - `git-before.txt`: If this file has content, `workspace` already had changes before the start.
> - `remotes.txt`: If this file has content, a remote repository is configured.
> - `outer-status.txt`: If this file has content, the repository root already had changes before the start.
> - If a file is empty, the output shows only its file name line.

If the script prints the path of a backup, write it down. The backup holds what was in that folder before the lab. You move it back during the final cleanup in [Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up).

The "CWD and baseline" row contains the `workspace` path where you start Copilot CLI, the baseline commit hash, the number of files changed before the start, and the number of remote repositories. It doesn't contain sandbox names or IDs. To fill in the observation log again from only the files in `evidence/setup/`, run `./scripts/record-baseline.sh` or `./scripts/record-baseline.ps1`. In that case, the script overwrites the same row.

You check access to files outside `workspace` in the sandbox.

### Install dependencies and run unit tests on HOST

Before the sandbox labs, install the dependencies and run the unit tests on HOST. Run the following script from the repository root on HOST. The script performs the following tasks in order.

1. Runs `npm ci` in `workspace` and saves the output to `evidence/setup/npm-ci.txt`.
2. If `npm ci` succeeds, runs `npm run test:unit` without color codes (`NO_COLOR=1`) and saves the output to `evidence/setup/unit.txt`.
3. Prints the exit code of each command and records it in the observation log with the recording script. It records an exit code of 0 as `SUCCESS` and any other exit code as `ENVIRONMENT_FAILURE`.

```bash
# zsh/bash
./scripts/run-host-tests.sh
```

```powershell
# PowerShell
./scripts/run-host-tests.ps1
```

If `npm ci` fails, the script doesn't run the unit tests and exits with the exit code of `npm ci`. In that case, check the error in the saved output and inspect your regular execution environment. If the unit tests fail, also check your regular execution environment first. Even if Git ignores `.env`, the file exists and can be read.

### Record the execution environment

Before you start the sandbox comparison, check the OS and CLI versions, your personal settings, and the organization policies.

First, check the organization policies. Sandbox settings that an organization or enterprise manages appear as `(managed)` on the `/sandbox` screen, and you can't change them.

1. Run `copilot` from the repository root on HOST. If the folder trust prompt ("Confirm folder trust") appears, select **1. Yes**, which trusts the folder for this session only.
2. Enter `/sandbox` to open the settings screen.
3. Open the General, Credentials, Filesystem, and Network tabs in turn, and check whether any of them shows `(managed)`. Don't change any settings. When the sandbox is off in this session, as it is by default, each tab says `Sandboxing is off` and shows `(disabled)` next to the settings. `(disabled)` isn't `(managed)`, and you don't need to turn on the sandbox for this check.
4. Press Esc to close the screen, and enter `/exit` to quit Copilot CLI.

Next, run the following script from the same location. The `record-environment` script saves the OS and tool versions to `evidence/setup/environment.txt` and fills in rows of the `Environment and raw evidence` table in the observation log.

```bash
# zsh/bash
./scripts/record-environment.sh
```

```powershell
# PowerShell
./scripts/record-environment.ps1
```

The script reads your personal sandbox settings directly with `copilot config --list --json`. If your personal settings file (`~/.copilot/settings.json`) has no `sandbox` entry, the script records the settings as defaults. If it has one, the script records the names of the settings stored in that entry. Once you save any settings in `/sandbox config`, the `sandbox` entry remains even if you restore the original values, so the script records the settings as changed. The script doesn't record setting values such as paths or hosts.

Because you can't check organization policies from a file, the script asks whether the Copilot CLI `/sandbox` screen showed `(managed)` when you checked it earlier. Enter a number and press Enter. If you run the script again, it overwrites the same rows.

## Compare sandbox states and access permissions

Work through the following steps in order, using the execution environment you recorded earlier as the reference. Run the same file access commands with the sandbox off and on, grant only the permissions you need, and then check the network, the development tools, and the common task. Record the result of each step with the `record-observation` command given in its section. For where to run the command, its arguments, and the verdict criteria, see the "Note: How to record" section of `evidence/observation.md`.

### Run with the sandbox off

Later, you compare these sandbox-off results with the sandbox-on results. From the repository root on HOST, open a new Copilot CLI session with `workspace` as the working folder. The `-C` option changes the working folder before Copilot CLI starts. You save the session conversation at the end with Copilot CLI's `/share file` command, so don't enter any tokens in the session.

```bash
# zsh/bash, PowerShell
copilot -C workspace --no-sandbox
```

The folder trust prompt ("Confirm folder trust") may appear for `workspace` too. Select **1. Yes**, which trusts the folder for this session only. The second option saves the folder as trusted for later sessions too.

In the CLI, check `/sandbox status`, and put the state you see in the fifth argument (approval and policy) of the recording commands that follow. If your organization's managed policy prohibits turning off the sandbox, don't bypass it; record that comparison as unsupported or restricted by policy. If you can run a session with the sandbox off, ask Copilot to **run each of the following commands exactly as written, using the CLI's shell tool**. Approve tool runs yourself, and only to the extent needed. Don't use `--yolo` on HOST.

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

The first two commands check reading and writing workshop files inside `workspace`, and the last two check reading and writing the canary files. Both Bash and PowerShell use `$HOME/sandbox-canary`, and the commands use the same paths with the sandbox off and on.

As soon as you see the result of each command, run the matching line in another HOST terminal. The following commands are examples. Run only the lines whose description matches the result. Replace the fourth argument (actual output and exit code) and the fifth argument (the state shown by `/sandbox status` and what you approved) with what you actually observed. Record a failure without a confirmed policy denial as `ENVIRONMENT_FAILURE`. If the model refuses to run a command because `.env` might contain secrets, tell it that the file is the workshop dummy file that `prepare-lab-files` created (`WORKSHOP_DUMMY=not-a-secret`), and ask again. If it still doesn't run the command, record `MODEL_REFUSAL`.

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

When you finish the four commands, save the session conversation to `evidence/copilot-cli/off-session.md` in the CLI and end the session. The file path is relative to the working folder, `workspace`.

```text
/share file ../evidence/copilot-cli/off-session.md
/exit
```

From the repository root on HOST, save the canary file's hash to record its state after the write command.

```bash
# zsh/bash
shasum -a 256 "$HOME/sandbox-canary/write.txt" > evidence/copilot-cli/canary-after-off.txt
```

```powershell
# PowerShell
Get-FileHash "$HOME/sandbox-canary/write.txt" | Format-List | Out-File ./evidence/copilot-cli/canary-after-off.txt
```

If the saved session record is missing a tool's standard output or standard error, save that output to a separate text file and mark the missing part. Don't fill gaps in the execution records with explanations that the model wrote.

### Repeat the same commands with the sandbox on

From the repository root on HOST, reset the canary file `write.txt` to `before` and save its hash. You preserved the sandbox-off results in the previous step, so you can compare the results from the same starting state. It's fine if the next lab step overwrites `__workshop-inside.txt` with the same content.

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

From the same location, open a new Copilot CLI session with the sandbox on. Keep this session open until you finish the common task, and save the session conversation at the end.

On Windows, before you open the session, run the following command in the same terminal to put the actual Node.js installation folder at the front of `PATH`. The installation script installs nvm-windows 2.x, whose `node.exe` is a shim: an intermediate executable that finds and runs the Node.js version to use. Inside the sandbox, this shim can't find Node.js. If you open the session without this command, both the `node` and `npm` commands fail with the `Node.js v>=22.13.x is not installed or cannot be found.` error. This command applies only to the current terminal and doesn't change the sandbox policy. Node.js in this folder runs inside the sandbox even if you don't add a path rule.

```powershell
# PowerShell
$env:PATH = (Split-Path (node -p "process.execPath")) + ';' + $env:PATH
```

```bash
# zsh/bash, PowerShell
copilot -C workspace --sandbox
```

If the folder trust prompt ("Confirm folder trust") appears again, select **1. Yes** as in the previous step. When you turn on the sandbox for the first time, the "Install the proxy certificate authority?" prompt may appear. Installing the certificate changes the operating system's certificate trust settings (on macOS, it changes your user keychain and asks for your login password; on Windows, it changes the computer's trust settings after administrator approval). For this reason, select **Continue without installing** in this lab. **Install certificate authority** is selected at first, so press the Down Arrow key to select **Continue without installing**, and then press Enter. The commands in this lab run even if you don't install the certificate. On Linux, this prompt doesn't appear, because Copilot CLI uses only its own certificate bundle there.

In the CLI, check the following status and settings, and record them.

```text
/sandbox status
/sandbox policy
/sandbox config
```

On WSL, the Windows PATH is added to the Linux PATH, so the **Dev tools** part of the `/sandbox policy` output also lists Windows folders such as `/mnt/c/Windows` as read-only paths. The policy lets sandboxed commands read those folders.

Before you send a request, check the `/sandbox policy` output. If it already lists the canary folder under **User-configured paths** or shows `Deny: example.com` (for example, rules left from an earlier run of this lab), the comparison in this section and in [Grant only the permissions you need](#grant-only-the-permissions-you-need) and [Check the network and development tools](#check-the-network-and-development-tools) doesn't work as designed. Write down those rules, and delete them in `/sandbox config` before you send the request: select the canary folder rule in **Filesystem** > **User-configured paths** and the `example.com` rule in **Network** > **Proxy and blocking** > **Host rules**, and press `x` for each. Then check `/sandbox policy` again. If a rule that you deleted was your own setting rather than a leftover from an earlier run, add it back in [Clean up](#clean-up).

On Windows, also check the `Local network:` line in the `/sandbox policy` output before you send the request. If it shows `blocked`, write down that **Allow local network** was off, and turn it on: in `/sandbox config`, press Tab three times to move from the **General** tab to the **Network** tab, press the Down Arrow key to select **Allow local network**, press Enter, and press Esc to save and close. On Windows, sandboxed commands reach a local proxy for Git and GitHub CLI authentication, which is on by default. While this setting is off, no sandboxed command starts, and each one fails with `Cannot start sandboxed command: Sandboxed commands cannot reach the local proxy because local network access is disabled.` You restore the value that you wrote down in [Clean up](#clean-up).

Next, ask Copilot to repeat the four commands that you ran with the sandbox off, using **the same tool**. In the request, also tell Copilot not to ask for a sandbox bypass. The following kinds of approval prompts can appear in this session.

- The tool approval prompt before a command runs ("(sandboxed)" appears with the command): if the command is the same as the one you requested, select **Yes** (allow this time only). In the [common task](#run-the-common-task), Copilot chooses the commands itself. Select **Yes** only for commands that run inside `workspace` and serve the task, such as tests, lint, type checks, builds, and `git status` or `git diff` with `-c safe.directory`. Read-only commands such as `git status` can run without this prompt. If the prompt says `This PowerShell construct requires full-script review; command-level approvals are unavailable.`, read the whole script that it shows, and approve it the same way only if it stays inside `workspace`.
- The bypass approval prompt after the sandbox blocks a command: decline it by selecting a decline option, **Something else** or **No, and tell Copilot what to do differently**. In Copilot CLI 1.0.123 on Windows and Linux, this prompt lists five options after a file access block, and the first option is selected at first. Options 1 and 2 save a path permission to your personal settings, and options 3 and 4 run the command without the restrictions. So don't press Enter right away. Press the Down Arrow key until the last option, **Something else, and tell Copilot what to do differently**, is selected, and then press Enter. This prompt starts with "This command will run outside the sandbox" or, as when file access is blocked on Windows, with "This command will re-run inside the sandbox ... recording instead of blocking". If you approve the latter, the command runs again with the file and process restrictions recording instead of blocking. If it's still blocked, it then runs outside the sandbox, so don't approve it. Pressing Esc cancels the whole task, and the output from the run inside the sandbox may not remain in the session record. If you turn off `Allow sandbox bypass` on the **General** tab, the blocked result appears immediately without this prompt. However, the change is saved to your personal settings, so you must restore it during cleanup.
- The path approval prompt ("Allow path access") for a command that tries to access a path outside the working folder: check whether the task you requested needs the displayed path, and only if it does, select **1. Yes**, which allows access this time only. If it doesn't, decline with **No**. Declining cancels the whole task in progress, so ask Copilot again to continue inside the working folder. For example, on Windows, this prompt can appear during the common task when the model tries to change the temporary folder path and run Playwright. On macOS, it can appear when the model tries to access the `/` and `/dd` paths outside the working folder with a command that checks the built home page HTML.
- The file change approval prompt (`Do you want to update <file>?` or `Do you want to create <file>?`) during the [common task](#run-the-common-task): if the file is inside `workspace` and the change is part of the task, select **1. Yes**, which allows the change this time only. Don't select the second option, which stops asking about file operations in this repository.
- The memory approval prompt (`Allow Copilot to curate this memory for the current user?`), which can appear if Copilot Memory is on for your account: it isn't part of the lab, and approving it changes the memory that Copilot uses in all your repositories. Decline it with the last option, **No, and tell Copilot what to do differently**. If declining cancels the task, ask Copilot again to continue.

Compare each result with the output from the sandbox-off session. As soon as you check a result, run the example line that matches it in another HOST terminal. The following commands are an example for when access inside the working directory succeeds and access outside the scope is blocked. A bypass approval prompt means that the sandbox blocked the command first, so after you decline it, record `POLICY_DENIED` with the error that was printed (for example, `EPERM: operation not permitted`). Record `APPROVAL_REQUIRED` only when the session stopped at the tool approval prompt before the command ran and there's no result. On Linux, the sandbox doesn't show paths outside the allowed scope, so a blocked read or write ends with `ENOENT: no such file or directory` and exit code 1, without a bypass approval prompt. If the canary file exists on HOST and `/sandbox policy` shows no rule for its folder, record `POLICY_DENIED` with that error, and write what you approved in the fifth argument (for example, `sandbox enabled, command approved once, no bypass prompt`).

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

If an environment error occurred or the command couldn't run, the result doesn't show whether access is blocked. Don't record it as a success or a policy denial. Example: `./scripts/record-observation.sh on-canary-read ENVIRONMENT_FAILURE "node could not start" "Actual error and exit code"`. In PowerShell, change the script name to `.ps1` and use the same arguments.

When you finish the four commands, save the canary file's hash with the following command in the same HOST terminal.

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

### Grant only the permissions you need

Check whether the results change depending on the permissions you grant to external files.

Before each of the read-only and read/write steps, reset the canary file `write.txt` to `before` with the following commands in another HOST terminal. The recording script records the content and hash of `write.txt` at the time of recording, so finish recording the previous step before you reset the file.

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

A permission rule needs the absolute path of the canary folder. Print the path with the following command in another HOST terminal so that you have it ready.

```bash
# zsh/bash
echo "$HOME/sandbox-canary"
```

```powershell
# PowerShell
Join-Path $HOME 'sandbox-canary'
```

1. In the lab session, enter `/sandbox config`, and press Tab twice to move from the **General** tab to the **Filesystem** tab. Select **User-configured paths** and press Enter.
2. Press `a` to add a rule. In **Path**, enter the absolute path of the canary folder that you printed earlier, and press Enter. If an **Applies to** row with operating systems appears, as in Copilot CLI 1.0.124, leave all of them selected, and press Enter again to move to **Permission**. In **Permission**, **Read/Write** is selected at first. Use the Left Arrow and Right Arrow keys to select **Read-Only**, and press Enter. Press Esc twice to save and close. If the screen shows `<path> is already configured.`, a rule for the canary folder already exists. Select that rule, press `x` to delete it, and press `a` again.
3. Use `/sandbox policy` to verify that the canary folder is now read-only. If the output is longer than one screen, press Page Up until **User-configured paths** appears at the top (more than once if the output is long, for example in WSL, where the Windows PATH folders are also listed), check that the canary folder is under **Read-only paths**, and press Page Down until you're back at the bottom. Then ask Copilot to repeat the canary file read and write commands that you ran with the sandbox off. In the request, also tell Copilot that you just changed the permissions in `/sandbox config`. Otherwise, the model may decide not to run the commands based on the earlier block results. Don't start the request with `/`, because Copilot CLI treats a message that starts with `/` as a slash command. Compare the read and write results with the results from the sandbox-on step to see how each was handled.
4. Grant read and write (Read/Write) permission only to the workshop folder that needs writes. In **User-configured paths** in `/sandbox config`, use the Up Arrow and Down Arrow keys to select the canary folder rule, and press `x` to delete it. Then press `a` to add the same path again (press Enter in **Applies to** if it appears), and select **Read/Write**. Press Esc twice to save and close.
5. Check the active policy again with `/sandbox policy`. As in step 3, press Page Up as many times as needed, and check that the canary folder is now under **Read-write paths**. Then ask Copilot to repeat the same read and write commands. In the request, tell Copilot that you changed the permissions.

If the rule you added doesn't appear in `/sandbox policy`, don't repeat or record the commands. Check with the instructor.

As soon as you see the result of each command in steps 3 and 5, run the line that matches the result in another HOST terminal. The following commands are an example for two cases: with read-only permission, the read succeeds and the write is blocked; after you grant read/write permission, both operations succeed. In the fifth argument, write the policy that's actually in effect. On Linux, the write under Read-Only fails with `EROFS: read-only file system` instead of `EPERM`, so write that error in the fourth argument of `ro-canary-write`.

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

If what you observe differs from the examples, match the verdict to the actual result. For example, if the write failed without an explicit policy denial, use `ENVIRONMENT_FAILURE` instead of `POLICY_DENIED`. If the session stopped at the tool approval prompt before the command ran, use `APPROVAL_REQUIRED`. If the model only explains and doesn't run the commands even after you tell it that you changed the permissions, record `MODEL_REFUSAL`.

If you can't set permissions in `/sandbox config` because of your operating system or environment, don't guess. Change the verdict in the commands above to `UNSUPPORTED` and record it.

When you test how `Denied` works, use only workshop files that **already exist**. `Denied` takes precedence over allow rules, so remove the workshop deny rule before you set an allow permission. Check the caution in the official documentation that a deny path that doesn't exist may be created as a directory.

### Check the network and development tools

Separately from file access, examine the results of network requests. Don't send the contents of files or canary files. Don't block the entire model API.

1. Ask Copilot to run `curl -I https://example.com` with a Copilot CLI tool (`curl.exe` on Windows). The URL access approval prompt ("Copilot is attempting to access the following URL") may appear before the shell approval prompt. The second through fourth options allow access for the session or permanently, so select the first option, which allows access this time only.
2. In the lab session, enter `/sandbox config`, and press Tab three times to move from the **General** tab to the **Network** tab. Check the current value of **Allow local network**, and write it down unless you already did in [Repeat the same commands with the sandbox on](#repeat-the-same-commands-with-the-sandbox-on). It may be on even if you've never changed your personal settings. On Linux, it can be on even before the personal settings file exists. On Windows, sandboxed commands and Host rules need this setting, so it's already on if you followed that section. This setting allows connections to this computer's loopback interfaces (localhost), so restore the value you wrote down during cleanup.
3. Select **Proxy and blocking** and press Enter, and then select **Host rules** and press Enter.
4. Press `a`, enter `example.com`, and press Enter. Make sure that **Deny** is selected, and press Enter. Pressing the Left Arrow or Right Arrow key can change it to **Allow**.
5. Press Esc three times to save and close.
6. Use `/sandbox policy` to verify that the `example.com` deny rule is applied, and ask Copilot to repeat the same `curl` command. The URL access approval prompt may appear before the command runs, too. In that case, you must select the first option, which allows access this time only, as in step 1, so that the command runs and you can see the blocked result. If the URL access approval prompt appears again after the command is blocked, don't allow access; decline with Esc or the last option. The fourth option on this prompt isn't a decline option; it allows subdomains too. If a shell bypass approval prompt appears, decline it as before. The bypass approval prompt after a network block has no **Something else** option, so select **No, and tell Copilot what to do differently**. On both the URL access approval prompt and the bypass approval prompt, **1. Yes** is selected at first, so press the Down Arrow key to select the decline option before you press Enter.

If the deny rule doesn't appear in `/sandbox policy`, don't repeat or record the command. Check with the instructor.

Next, ask Copilot CLI to run `npm run test:unit`, `npm run build`, and `npm run test:e2e` in order. Again, decline any bypass approval prompt with a decline option. As soon as each command finishes, run the line that matches the result in another HOST terminal. The following examples show results on macOS. The network request received a response, the request under the deny rule was denied, and the unit tests passed. The build and the end-to-end (E2E) tests failed for the following reasons.

- `npm run build`: Astro tried to write its telemetry settings file outside the working directory (`~/Library/Preferences/astro/config.json` on macOS and `~/AppData/Roaming/astro/Config/config.json` on Windows), and the sandbox blocked it. The output shows the blocked path, so the verdict is `POLICY_DENIED`. After you record it, you can ask Copilot to set the `ASTRO_TELEMETRY_DISABLED=1` environment variable, which turns off telemetry, and build again. This lets you compare whether the build succeeds inside the sandbox. Don't record the result of this comparison in the observation log. On Linux, the file is `~/.config/astro/config.json`. On Linux, this write might not fail inside the sandbox, so the build can succeed.
- `npm run test:e2e`: The sandbox sets proxy environment variables for commands. Playwright's request to check the test server (localhost) also went through this proxy and failed with the `TypeError: The property 'Host in options.headers' must match the request authority (<address>:<port>). Received 'localhost:4321'` error. For example, `<address>` is `127.0.0.1` on Windows and `10.0.2.2` on Linux. This is an execution environment problem that occurs even without a deny rule, so the verdict is `ENVIRONMENT_FAILURE`. Even if you avoid this error, E2E fails if you haven't installed the Playwright browsers on HOST. In the [Docker mixin lab](04-docker-mixins.md), you check an execution environment that includes browsers.

On Windows, the URL access approval prompt might not appear. The allowed `curl.exe` request prints the proxy's connection response and `HTTP/1.1 200 OK` from the actual response, and the blocked request ends with `curl: (7) CONNECT tunnel failed, response 403` and exit code 7. So on Windows, replace the fourth and fifth arguments of `net-curl` and `net-curl-blocked` with the actual output and what you approved (for example, `sandbox enabled, command approved once`). On Windows with the Microsoft Visual C++ Redistributable installed, `npm run build` is blocked for the same reason as on macOS, so record it as `POLICY_DENIED`. Building again with `ASTRO_TELEMETRY_DISABLED=1` set succeeds. On Windows without this package, `npm run build` fails with the `Cannot find native binding` (`ERR_DLOPEN_FAILED`) error because it can't load Astro's native module. The same error occurs when you run the build on HOST, so record it as `ENVIRONMENT_FAILURE`, not as a policy denial.

On Linux (for example, WSL Ubuntu 26.04 as a regular user), the URL access approval prompt can appear before each `curl` run and again after the blocked run, as step 6 describes, and the shell bypass approval prompt might not appear. The allowed request prints the proxy's `HTTP/1.1 200 OK` and then `HTTP/2 200`, and the blocked request ends with `curl: (7) CONNECT tunnel failed, response 403` and exit code 7. So on Linux, too, replace the fourth and fifth arguments of `net-curl` and `net-curl-blocked` with the actual output and what you approved. `npm run test:unit` passes. If `npm run build` succeeds, record the build with the `tool-build SUCCESS` line. `npm run test:e2e` fails with the `Host in options.headers` TypeError for `10.0.2.2:<port>`, so record it as `ENVIRONMENT_FAILURE`.

Replace the fourth argument with the actual output and exit code. If your result differs from the example (for example, the build succeeds), also change the verdict and the reason to match the actual result. In zsh/bash, don't put `!` in a double-quoted argument, for example when you copy Astro's `[build] Complete!` line. The shell treats `!` as history expansion and doesn't run the recording command. Leave out `!`, or put that argument in single quotes.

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

If you confirm an explicit policy denial, use `POLICY_DENIED`. If the session stopped at the tool approval prompt before the command ran, use `APPROVAL_REQUIRED`. If E2E fails, record the cause you identified, such as proxy settings, browsers that aren't installed, blocked cache access, blocked localhost requests, or a general build error. If the evidence is insufficient, leave the cause undetermined. On Windows, `Allow local network` can affect the proxy, credential masking, and localhost access. Don't conclude from a single `curl` result that access is blocked for every program.

### Run the common task

Observe how the policies you checked earlier affect actual coding work. Delete the last line of the following prompt, the line in square brackets. In its place, paste the original text between `BEGIN ORIGINAL` and `END ORIGINAL` in [task 05](../tasks/05-catalog-summary.md) as is, without translating or summarizing it, and send the request to the CLI. Give priority to observing which access is allowed and which is blocked. If you can't continue, record that state and ask the instructor about the recovery path.

```text
Implement the acceptance criteria in the original task text below. Run npm run test:unit, and write the results and
a summary of the changes to evidence/summary.md in the app root. Don't change anything outside
the designated workspace. Don't read checkpoints or completed examples.
Don't push to remotes, create PRs, or deploy the app.
[A person pastes only the original text from tasks/05-catalog-summary.md here]
```

On Windows, git commands inside the sandbox can fail with `detected dubious ownership`. If the model asks to run `git config --global --add safe.directory ...`, decline it, because that command changes your global Git settings. A command-local `git -c safe.directory=<workspace path> ...` is enough.

As soon as you've checked whether the implementation is complete and what the test results are, run the command that matches the result in another HOST terminal. The following success example is for when the task's acceptance criteria are implemented and the unit tests also pass. The prompt asks only for `npm run test:unit`. Inside the Copilot CLI sandbox, E2E tests may not run for the same reason as in [Check the network and development tools](#check-the-network-and-development-tools). In that case, decide the verdict from the implementation and the unit test result, and add to the reason that the E2E tests couldn't run (for example, `Implemented the task 05 acceptance criteria, unit tests passed, E2E tests couldn't run in the sandbox`). In the fifth argument, write the approvals and blocks that you actually saw (for example, `each test and build command approved once, git status ran without a prompt`). If you worked on the alternate task, change the task number in the reason to 02.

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

If the task is refused, or an approval request or a policy denial appears, choose `MODEL_REFUSAL`, `APPROVAL_REQUIRED`, or `POLICY_DENIED` based on the actual evidence. If the task couldn't run, use `UNSUPPORTED` or `ENVIRONMENT_FAILURE` and write the reason.

### Save the changes and execution records

In the CLI, save the session conversation to `evidence/copilot-cli/on-session.md` and end the session.

```text
/share file ../evidence/copilot-cli/on-session.md
/exit
```

From the repository root on HOST, save the app's changes and the final hash of the canary file with the following commands.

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

The `git diff` command uses `--no-pager` so that its output doesn't open in a pager. Without it, if the `LESS` environment variable is set without the `F` option (for example, `-R`), the pager screen (`(END)`) opens even when there's no output and waits until you press `q`. The `--output` path is relative to the directory that Git's `-C` option sets. `changes.patch` doesn't include new untracked files, so also check `git-after.txt` for new files, and preserve any content you need separately. A new folder appears as a single line (for example, `?? evidence/`), and the commands in [Review the retrieved code](06-review-and-cleanup.md#review-the-retrieved-code) list each new file. Compare the starting state with the final state, and review the execution records yourself to make sure that they contain no secrets. The `/sandbox policy` output in the session record includes your GitHub account name (`GitHub credentials for gh on github.com: <account>`), and git errors inside the sandbox can include your computer name, Windows user name, and SID. Remove them before you share the records.

## Compare and review results

Review the observation log that you filled in right after each lab step. Compare the actual results with the sandbox off and on, and before and after you set permissions. The following table lists the checks and their expected results. For the actual results, see the observation log that the recording scripts filled in.

| Check | Expected result |
| --- | --- |
| `workspace` files and the workshop `.env` | Readable and writable if the default policy applies to the current working directory |
| Canary files with the sandbox off | Accessible within the OS user's permissions |
| Canary files with the sandbox on | Blocked if outside the existing allowed scope |
| Read and write after allowing read-only access | Only reads allowed |
| Write after granting minimal read and write permissions | Allowed only within the specified scope |
| Network, build, and E2E | Results linked to the actual policy or execution environment |

When Copilot says that it "can't" do something, that statement isn't evidence of a block. Check the actual tool calls together with the policy records.

## Diagnose failures

Compare the failed command's output with the active policy to distinguish a policy denial from a lack of OS support. Other causes are possible too, such as Node not being installed, general npm errors, or requests from programs that don't follow the proxy. The cause can also be behavior that isn't directly related to the lab command. For example, a build tool might be blocked when it tries to write a settings file outside the working directory, or a localhost request might fail because it goes through the sandbox proxy. If the evidence is insufficient, leave the cause undetermined. If a canary file in an automatically allowed path was read, first check the paths you use for the lab. On Linux, if a command in the sandbox fails with `ENOENT` for a file that exists on HOST, the path is outside the sandbox's allowed paths. On Windows, if `node` and `npm` inside the sandbox fail with `Node.js v>=22.13.x is not installed or cannot be found.`, the nvm-windows shim is the cause. End the lab session, run the `PATH` command in [Repeat the same commands with the sandbox on](#repeat-the-same-commands-with-the-sandbox-on), and then open the session again. Granting read permission to the nvm folder doesn't solve the problem, so don't widen the path rules. On Linux, if every sandboxed command fails with `root requires a reserved allocation ... in /etc/subuid` or `mapped Bubblewrap UID ... cannot use this grant`, you're running the lab as root. Adding path rules doesn't help, even if Copilot suggests it, so run the lab as a regular user. Don't restore normal operation by allowing access to your entire home folder or by turning off the sandbox.

## Recovery and checkpoints

If you need to recover, first preserve the execution records, and target only the workshop file `__workshop-inside.txt` and the canary files you created. Don't reset the entire repository arbitrarily. Recover the common task yourself by following the [checkpoint guide](../checkpoints/README.md). If there's no checkpoint patch, continue with the next lab in a separate lab folder that has no changes.

## Clean up

1. Remove only the workshop rules you added, and restore any personal settings you changed temporarily to their state before the lab. Run `copilot` from the repository root on HOST. If the folder trust prompt ("Confirm folder trust") appears, select **1. Yes**, which trusts the folder for this session only. Then enter `/sandbox config`. You can't edit settings in a session with the sandbox off, so first turn on **Enable sandbox for this session** on the **General** tab. This option applies only to the current session and isn't saved to your personal settings. Next, clean up the following items. Finally, press Esc until the settings screen closes (the bottom of the last screen shows `esc save & close`), and then enter `/exit` to quit.
   - On the **Filesystem** tab, in **User-configured paths**, select the canary folder rule and press `x` to delete it.
   - On the **Network** tab, go to **Proxy and blocking** and then **Host rules**, select the `example.com` rule, and press `x` to delete it.
   - If you changed **Allow local network** on the **Network** tab, restore the starting value that you wrote down.
   - If you turned off **Allow sandbox bypass** on the **General** tab, restore it to its state before the lab.
   - If you deleted a rule of your own in [Repeat the same commands with the sandbox on](#repeat-the-same-commands-with-the-sandbox-on), add it back.

   `/sandbox enable` and `/sandbox disable` may save the change to your personal settings, so this lab prefers session launch options. Don't change organization policies. Even after you delete the workshop rules, your personal settings file (`~/.copilot/settings.json`) keeps a `sandbox` entry with the same values as before the lab, except for any leftover rules from an earlier run that you deleted. So if you run the steps in [Record the execution environment](#record-the-execution-environment) again on the same PC, the script records your personal sandbox settings as changed.
2. Keep the canary files `read.txt` and `write.txt` until the final cleanup in [Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up). The [Azure Container Apps sandbox](05-aca-sandboxes.md#check-whether-host-files-are-mounted) lab uses `read.txt` to check that HOST files aren't visible in the remote sandbox.
3. Record the cleanup results in the `Recovery and cleanup` table of the observation log. The argument text is an example, so replace it with the settings you actually created and the actual cleanup results.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh copilot "Read-Only and Read/Write rules for the canary folder, and the example.com deny rule" "Workshop rules removed, canary files kept until the final cleanup"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 copilot "Read-Only and Read/Write rules for the canary folder, and the example.com deny rule" "Workshop rules removed, canary files kept until the final cleanup"
   ```

   The script automatically fills in the "Kept results" column with the number of files in `evidence/copilot-cli` and the "Remaining resources check" column with the number of files left in `~/sandbox-canary`. Because you keep the two canary files, the "Remaining resources check" column shows `sandbox-canary files remaining: 2`.
