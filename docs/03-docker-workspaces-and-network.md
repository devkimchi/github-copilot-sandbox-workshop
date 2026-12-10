# Docker sandbox

## Goals

Compare the Direct and Clone workspaces of Docker Sandboxes: how changes made inside the sandbox are reflected in the HOST files, and how you retrieve the results. Apply a network deny rule and then an allow rule to a single sandbox, and check the request results together with the policy log.

## Where to run

Run all commands from the repository root on **HOST**. To run a command inside the sandbox, send it from HOST to the **DOCKER VM** with `sbx exec`, and save the output to `evidence/docker` on HOST. Run only the common task in a Copilot session that you open on the DOCKER VM with `sbx run`.

Copilot in the Docker sandbox starts with the `--yolo` option, so it doesn't ask for execution approval for each command. Even without approvals, VM isolation and the network rules still apply. Because of `--yolo`, Copilot can also act on Copilot Memory in the GitHub account of the `copilot` secret without a prompt. For example, it can vote on an existing memory entry.

When the commands differ by shell, they appear in separate zsh/bash and PowerShell blocks. When they're the same, they appear in a single block.

## Prepare the lab and record the starting state

### Check readiness

Check the Docker Sandboxes CLI version, your sign-in status, and the global network policy. If `sbx ls` fails, for example with `not signed in to Docker`, sign in with `sbx login` and run `sbx ls` again. On Linux, including WSL, if no keychain is available, `sbx login` prints `warning: no keychain detected` and stores the credentials on disk, protected by file permissions.

> [!NOTE]
> On Linux, including WSL, run the workshop as a regular user, not as root, and don't keep the repository under `/root`. Docker Sandboxes use the workspace's HOST path inside the VM as well, and run commands there as the `agent` user, who can't access `/root`. If the repository is under `/root`, `git status` in the Direct sandbox fails with `Permission denied`, and `sbx run --clone` fails with `cannot create sandbox: failed to run sandbox container`.

```bash
# zsh/bash, PowerShell
sbx version
sbx ls
sbx policy ls
```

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

If either name is missing from the output, store only the missing secrets. First, run the following command by itself. When `PAT:` appears, paste the fine-grained PAT that you created during setup, and press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, right-click in the terminal to paste. At this prompt, Ctrl+V enters a control character instead of the PAT. The value that you enter doesn't appear on the screen, and PowerShell shows an asterisk (`*`) for each character.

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

On Linux, including WSL, if no keychain is available, `sbx secret set` also prints the `no keychain detected` warning and stores the PAT on disk. You delete the secrets in the [Clean up](06-review-and-cleanup.md#clean-up) section of the last lab.

### Prepare the lab apps and evidence folder

The Direct and Clone workspaces each use a newly extracted app folder. Don't reuse `workspace` from the Copilot CLI lab, because its `node_modules` was installed for HOST and might not be compatible with the Linux VM.

Run the following script from the repository root on HOST. The script performs these actions in order and prints the results.

1. If a `ws-direct` or `ws-clone` sandbox already exists, it fails without creating anything.
2. It creates the `workspace-direct` and `workspace-docker` app folders. If a folder already exists, it checks the folder's `baseline` tag and uses the folder as is.
3. It creates the `evidence/docker` folder. If the folder already exists, it leaves it as is.
4. It saves and prints the Git status of both apps, the hash of `workspace-direct/package.json`, and the list of remotes in `workspace-docker`.

```bash
# zsh/bash
./scripts/prepare-docker-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-docker-lab.ps1
```

> [!NOTE]
>
> - `direct-before.txt`, `clone-before.txt`: If a file has content, its app folder had changes before you started.
> - `direct-hash-before.txt`: The starting hash of the `package.json` file that you edit in the Direct workspace.
> - `remotes-before.txt`: The list of remotes in `workspace-docker` before you create the Clone sandbox.
> - If a file is empty, only its file name line appears in the output.

From here on, record the result of each step with the `record-observation` command given in its section. For the arguments and verdict criteria, see the "Note: How to record" section of `evidence/observation.md`.

## Compare workspace modes and network rules

First, you edit a file in the Direct workspace. Then, in the Clone workspace, you check writes to source and the common task, and retrieve the results. Finally, you apply network rules to the Clone sandbox. Each step reuses the sandbox that an earlier step created.

### Edit a file in the Direct workspace

The Direct workspace mounts a HOST folder directly into the sandbox. In the background, start a sandbox that mounts `workspace-direct`.

```bash
# zsh/bash, PowerShell
sbx run -d --name ws-direct sbx/copilot:latest ./workspace-direct
```

Inside the sandbox, check the current directory, the operating system, the Node version, and the Git status, and add an empty line to the end of `package.json`. Save the output to `evidence/docker/direct-vm.txt`.

```bash
# zsh/bash
sbx exec ws-direct sh -c 'pwd; uname -a; node --version; git status --short; echo >> package.json; echo "exit=$?"' 2>&1 | tee evidence/docker/direct-vm.txt
```

```powershell
# PowerShell
sbx exec ws-direct sh -c 'pwd; uname -a; node --version; git status --short; echo >> package.json; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker/direct-vm.txt
```

In the output, confirm that `node --version` fails with `node: not found`. The Docker Sandboxes Copilot image (`sbx/copilot`) doesn't include Node. Here you check only whether the file change is reflected on HOST, so continue without Node. You run the common task, which needs Node, later in the Clone workspace after you install Node there.

On HOST, check the changes in the app folder and save the diff. Use `--no-pager` with `git diff` so that the output doesn't open in a pager. Without it, depending on the `LESS` environment variable, the command can stop at the pager screen (`(END)`) even when there's no output.

```bash
# zsh/bash, PowerShell
git -C workspace-direct status --short
git --no-pager -C workspace-direct diff --output=../evidence/docker/direct.patch
```

If `git status --short` shows ` M package.json`, the edit made inside the sandbox was reflected in the HOST file immediately. Record the result with the following command as soon as you check it. The recording script also saves the current hash of `package.json`. If HOST has no change or a command failed, record `ENVIRONMENT_FAILURE` and the actual error instead of `SUCCESS`.

```bash
# zsh/bash
./scripts/record-observation.sh docker-direct-edit SUCCESS "package.json edited in the VM was reflected on HOST immediately" "M package.json in git status, exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-direct-edit SUCCESS "package.json edited in the VM was reflected on HOST immediately" "M package.json in git status, exit=0"
```

### Check writes to source in the Clone workspace

The Clone workspace clones the HOST repository into the sandbox and works on the clone. The HOST repository is mounted read-only at `/run/sandbox/source` in the sandbox.

The common task in this sandbox runs `npm ci` and the unit tests, so it needs Node. In Docker Sandboxes, an extension called a mixin adds tools to a sandbox, together with the network permissions that those tools use. You can specify a mixin only when you create a sandbox. So when you create `ws-clone`, you specify the `sbx/mise` mixin, which adds mise, a version manager for development tools. Then you install Node 24 with mise inside the sandbox. [Docker sandbox extensions - Mixins](04-docker-mixins.md) covers mixins in detail, so here you install the mixin and move on.

In the background, start a sandbox that clones `workspace-docker` and adds the `sbx/mise` mixin.

```bash
# zsh/bash, PowerShell
sbx run -d --clone --name ws-clone --kit sbx/mise:latest sbx/copilot:latest ./workspace-docker
```

Inside the sandbox, install Node 24 with mise. Then check the current directory, the Node version, and the Git remotes, and try to write a file to `/run/sandbox/source`. The last write command must fail with a read-only error. Commands that you run with `sh -c` can't find the Node that mise installed, so in this sandbox, run `sbx exec` commands that use Node with `bash -c`.

```bash
# zsh/bash
sbx exec ws-clone bash -c 'mise use -g node@24; pwd; node --version; git remote -v; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker/clone-vm.txt
```

```powershell
# PowerShell
sbx exec ws-clone bash -c 'mise use -g node@24; pwd; node --version; git remote -v; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker/clone-vm.txt
```

Confirm that the `node --version` output starts with `v24`. If Node isn't installed, don't move on to the common task. Check the error in the output instead.

Distinguish reading from writing: you can read source, but you can't write to it. Record the result as soon as you check it. The following commands are for when the write fails with a read-only error.

```bash
# zsh/bash
./scripts/record-observation.sh docker-source-write SUCCESS "Confirmed that the write to source failed with a read-only error" "Read-only file system, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-source-write SUCCESS "Confirmed that the write to source failed with a read-only error" "Read-only file system, exit=1"
```

### Run the common task in the Clone workspace

On HOST, open the Copilot session for `ws-clone`.

```bash
# zsh/bash, PowerShell
sbx run --name ws-clone
```

If Copilot shows an `Authentication token found but could not be validated` or `Bad credentials` error, the PAT that you stored failed to authenticate with GitHub. End the session with `/exit`, and on HOST, store both secrets again, overwriting the old values. As in [Check readiness](#check-readiness), first run the following command by itself, and when `PAT:` appears, paste the PAT and press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so right-click in the terminal to paste.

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

When Copilot opens, delete the last line of the following prompt, the line in square brackets. In its place, paste the original text between `BEGIN ORIGINAL` and `END ORIGINAL` in [task 05](../tasks/05-catalog-summary.md) as is, without translating or summarizing it, and send the request.

```text
Implement the acceptance criteria in the original task text below. Run npm ci and npm run test:unit, and write the results and
a summary of the changes to evidence/summary.md in the app root. Don't change anything outside the current working folder.
Don't read checkpoints or completed examples. Don't push to remotes, create PRs, or deploy the app.
[A person pastes only the original text from tasks/05-catalog-summary.md here]
```

When Copilot finishes the work, end the session with `/exit`. The sandbox keeps running in the background.

From HOST, commit the changes in the sandbox to the `workshop/task05` branch, and run the unit tests again. The commit exists only in the clone inside the sandbox, and the HOST working tree doesn't change.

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

Record the result as soon as you check it. The recording script also saves the number of changed files in `workspace-docker` on HOST and whether `node_modules` and `tailspin.db` exist there. The following commands are for when the task is implemented and the unit tests pass. The prompt asks only for `npm run test:unit`, so decide the verdict from the implementation and the unit test result. If Copilot also tried to run the E2E tests, add to the reason whether they ran and passed. If you worked on the alternate task, change the task number in the reason to 02. If the implementation or the unit tests failed, record `ENVIRONMENT_FAILURE` and the actual error.

```bash
# zsh/bash
./scripts/record-observation.sh docker-clone-task SUCCESS "Implemented task 05 in the VM, unit tests passed" "test:unit exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 docker-clone-task SUCCESS "Implemented task 05 in the VM, unit tests passed" "test:unit exit=0"
```

### Retrieve Clone results

When you create the Clone sandbox, a `sandbox-ws-clone` remote is added to `workspace-docker` on HOST. While the sandbox is running, fetch its commits and save the diff against the baseline commit. A fetch brings in only the commits and doesn't change the HOST working tree.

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

If `remotes-after.txt` includes `sandbox-ws-clone` and `after-fetch.txt` is empty, you retrieved only the commits without applying the results to the HOST working tree. In PowerShell, `Tee-Object` doesn't create a file when there's no output, so the commands save `after-fetch.txt` with `Out-File`. Record the result as soon as you check it.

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

After review, a person decides separately whether to check out or merge the retrieved code on HOST and run it. Don't push to remotes or create pull requests.

### Check network rules

The policy rules that you set on HOST allow or block the sandbox's network requests. With a workshop rule that applies only to `ws-clone`, block requests to `example.com`, then change the rule to allow them, and compare the results. Don't change other sandboxes or the global rules.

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

Check whether the request results match the decisions in the policy log, and record the outcome. Even with the deny rule applied, `curl -I` can receive an `HTTP/1.1 403 Forbidden` response from the sandbox proxy and end with `exit=0`, because `-I` doesn't treat HTTP error responses as failures. So base the verdict on `Denied` from `sbx policy check` and the `denied` decision in the policy log, not on the exit code. In the `curl` output, the first status line, `HTTP/1.1 200 OK` under the deny rule or `HTTP/1.0 200 Connection established` under the allow rule, is the sandbox proxy's response to the connection. Judge the request by the status line after it. After you apply the allow rule, you see `Allowed` and an HTTP response, and the policy log records the request with a decision other than `denied` (for example, `forward-bypass`). The policy log keeps entries by sandbox name. It still contains the earlier deny entry, and if you deleted and re-created `ws-clone` (for example, in an earlier run or to recover as described in [Recovery and checkpoints](#recovery-and-checkpoints)), it also shows the entries of the earlier sandbox, and for identical entries, it adds the counts together. In `policy-log-deny.txt`, find your deny decision by the rule ID that `sbx policy deny` printed. In `policy-log-allow.txt`, find the decision for the last request by its `LAST SEEN` time.

The following commands are for when the request gets a 403 response from the proxy under the deny rule and a response under the allow rule. In the fifth argument, write the rule that you applied. If a request fails and you can't find a deny decision in the policy log, record the failure as `ENVIRONMENT_FAILURE`.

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

## Compare and review results

Compare the results that you recorded in the observation log with the following expected results. Check the actual results in the observation log that the recording scripts filled in and in the raw evidence in `evidence/docker`.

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

In Direct, changes made in the sandbox are written to the HOST files immediately, so they can run on HOST before you review them. In Clone, the HOST working tree doesn't change until a person reviews the fetched commits and applies them.

## Diagnose failures

The failed write to source and `node: not found` in Direct are expected results. Record the following as general execution environment problems: a microVM that fails to start, a Clone sandbox where mise couldn't install Node or where a command run with `sh -c` couldn't find Node, and native package errors. If the fetch fails, run `sbx ls` to check whether `ws-clone` is running. You can't fetch from the remote of a stopped sandbox, and a fetch doesn't restart the sandbox. Network rules apply by host name, so don't judge every program's network access from a single `curl` result. Don't run `sbx policy reset` or delete global credentials to resolve a problem. If `sbx run` fails with the `global network policy has not been initialized` error, initialize the global policy with `sbx policy init balanced` from [Check readiness](#check-readiness). If Copilot inside the sandbox shows an authentication error such as `Bad credentials`, store the secrets again by following the procedure in [Run the common task in the Clone workspace](#run-the-common-task-in-the-clone-workspace).

## Recovery and checkpoints

The next lab doesn't use `workspace-direct`, which you edited in Direct. If you couldn't finish the common task, record that state. If a checkpoint patch exists, recover by following the [checkpoint instructions](../checkpoints/README.md). If you need to re-create the Clone sandbox from scratch, retrieve the results first, then delete `ws-clone` and start again from the preparation steps.

## Clean up

The next lab, [Docker sandbox extensions - Mixins](04-docker-mixins.md), reuses `ws-clone` as the default environment, so don't delete `ws-clone`. Record the Docker cleanup results all at once after you finish the mixin lab.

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

If `sbx policy rm` prints `Removed rule from policy local: resources=example.com`, the workshop rule is removed. Also check that the `sbx policy ls` output has no line where `SOURCE` is `local` and `APPLIES TO` is `sandbox:ws-clone`. Such a line represents rules that you added only to `ws-clone`. If a rule remains, the line's `SUMMARY` shows only the number of rules, such as `network: 1 allow`. A line where `SOURCE` is `kit` and `APPLIES TO` is `sandbox:ws-clone` (for example, `network: 14 allow`) holds the rules of the kits that you used to create the sandbox (the `sbx/copilot` agent and the `sbx/mise` mixin). Leave it; it disappears when you delete `ws-clone` in the [Clean up](04-docker-mixins.md#clean-up) section of the mixin lab. `sbx policy ls ws-clone` shows only the total number of allowed hosts across all the rules that apply to this sandbox, so it isn't suitable for this check.
