# Azure Container Apps sandbox

## Goals

Run the same task in the Azure Container Apps (ACA) sandbox, a remote microVM in Azure. Check that HOST files aren't automatically mounted in the remote environment. Confirm that all external requests go out when there's no egress policy, and then compare how the results change when you block all requests and allow only the hosts you need. Check whether the remote files remain after you stop and resume the sandbox, and retrieve the results to HOST.

Both the standard track and the extended track include this lab by default. If you skip it because you don't have enough time, go to [Compare lab results and clean up resources](06-review-and-cleanup.md) without creating any ACA resources.

## Where to run

Run all `aca` commands from the repository root on **HOST**. Copilot and the app run on **ACA REMOTE**. To run a command remotely, send it from HOST with `aca sandbox exec`, and save the output to `evidence/aca` on HOST. Run only the common task in a remote shell that you open with `aca sandbox shell`. Even if you use the Windows VM as HOST, the ACA sandbox is a remote environment in Azure that's separate from that VM.

This lab identifies its sandbox by the `name=ws-aca` label. Every command points to the same sandbox, so you don't need to copy the sandbox ID.

When the commands differ by shell, they appear in separate zsh/bash and PowerShell blocks. When they're the same, they appear in a single block.

## Prepare the lab and record the starting state

### Check readiness

The ACA sandbox runs in your own Azure subscription, and it can incur costs until you delete it. You need the following:

- A personal Azure subscription with a resource group and a sandbox group dedicated to the workshop
- The `Container Apps SandboxGroup Data Owner` role on the sandbox group
- A fine-grained PAT (starting with `github_pat_`) with the `Copilot Requests` permission

On HOST, check your sign-in status, settings, and roles.

```bash
# zsh/bash, PowerShell
aca auth status
aca doctor
```

If `aca doctor` reports that the resource group or sandbox group isn't set, create a resource group and a sandbox group dedicated to the workshop. If a sandbox group that you configured earlier is still set and `aca doctor` reports that it can't find that group (`not found`), also create groups dedicated to the workshop with the same commands. In both cases, don't run the `Fix:` commands that `aca doctor` prints. Without `aca` settings, it reports `No subscription configured`, `Resource group not configured`, `No sandbox group`, and `No region`, and its fix commands don't use the resource group name that `create-aca-resource-group` saves and that you delete in [Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up). With old settings, the fix command uses the resource group from the old settings, which might already be deleted. If `aca doctor` passes but you use the current settings for other work, also run the same commands to create groups dedicated to the workshop, after you note your current settings as described below. Create the sandbox group in Korea Central (`koreacentral`). The `aca sandboxgroup create` command automatically assigns the Data Owner role to the signed-in user. The role assignment can take some time to take effect, so if the final `aca doctor` fails, run it again a few minutes later.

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

If the script fails, fix the problem by following the guidance that it prints, and then run it again. The script reuses the saved name when you run it again. The `az` errors that it prints on failure might contain subscription information, so don't save them to evidence files or share them. The `aca` settings below and [Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up) use the name in `evidence/aca/resource-group.txt`, so don't delete or change it.

The `aca config set` command and the `--set-config` option below change the default subscription, resource group, sandbox group, and region settings of the `aca` CLI. The commands read the resource group name from `evidence/aca/resource-group.txt`. If you use the current settings for other work and the first `aca doctor` passed, first run `aca config show` and note the subscription, resource group, sandbox group, and region. Restore them in [Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up) after you finish the labs. If `aca doctor` reported `not found`, the current settings are left over from an earlier run, so you don't need to note them. The output of `aca config show` and the commands below contains your subscription ID and the object ID of the signed-in account, so don't save it to evidence files or share it.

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

If old settings remain, `aca config set` might print the warning `Warning: could not auto-detect region` because it can't find the old sandbox group in the new resource group. The next command, `aca sandboxgroup create --set-config`, switches the settings to the new sandbox group, so continue as is, and check the result of the final `aca doctor`.

### Prepare the evidence folder and credentials

Run the following script from the repository root on HOST. The script performs these tasks in order and prints the results.

1. Creates the `evidence/aca` folder if it doesn't exist, and saves the output of `aca --version` to `aca-version.txt`.
2. Runs `aca doctor`. If it fails, the script stops.
3. Fails without creating anything if a sandbox with the `name=ws-aca` or `name=ws-aca-open` label already exists.
4. Creates a GitHub Copilot credential if the sandbox group doesn't have one. When the script shows `PAT:`, paste the fine-grained PAT and press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, right-click in the terminal to paste. At this prompt, Ctrl+V enters a control character instead of the PAT. The value that you enter doesn't appear on the screen, and PowerShell shows an asterisk (`*`) for each character. The script passes the PAT to `aca` through standard input without the whitespace before and after it. If the value isn't a single fine-grained PAT that starts with `github_pat_`, the script stops without creating the credential.
5. Saves the credential ID to `evidence/aca/credential-id.txt` if there's exactly one GitHub Copilot credential. It doesn't save the token value.

```bash
# zsh/bash
./scripts/prepare-aca-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-aca-lab.ps1
```

The `aca doctor` output contains subscription and group information, so don't save it to evidence files or share it.

From here on, record the result of each step with the `record-observation` command given in its section. For the arguments and verdict criteria, see the "Note: How to record" section of `evidence/observation.md`. Don't put sandbox IDs in the recording arguments.

## Check remote isolation, egress, and state preservation

You repeat the same requests while you change the egress policy in three steps: no policy, all requests blocked, and only the required hosts allowed. In Step 1, you observe the behavior without a policy in a test sandbox (`ws-aca-open`) that has no credential attached, and then delete it. From Step 2 on, you create the lab sandbox (`ws-aca`) with a credential attached and a policy that blocks all requests from the start, and then allow only the required hosts. This way, a sandbox with an attached credential never has a period in which it can send unrestricted external requests. However, when you attach a GitHub Copilot credential, a rule that the credential adds allows the hosts that GitHub and Copilot use, so requests to these hosts go out even when the default action is to block. Then you check whether HOST files are mounted, run the common task remotely, stop and resume the sandbox, and retrieve the results.

### How to check egress

In each of the three egress steps, repeat the same check with the `check-aca-egress` script. Step 1 (`open`) checks `ws-aca-open`, and Steps 2 (`deny`) and 3 (`allow`) check `ws-aca`. The script performs these tasks in order and saves the results to `evidence/aca/egress-<step>.txt` and `evidence/aca/egress-decisions-<step>.json`. In Step 3, which changes the policy of a running sandbox, the script waits 10 seconds for the policy to take effect before it checks.

1. Prints the current egress policy.
2. Sends requests without a token from the remote sandbox to the following four URLs, and prints the response codes. For responses other than 200, it also prints the beginning of the body.
   - `https://example.com`: an external site unrelated to the lab
   - `https://github.com`: the site that you download the app from
   - `https://api.github.com/user`: the GitHub API that Copilot uses to check user information
   - `https://api.individual.githubcopilot.com/models`: the Copilot API
3. Prints only the names of the remote environment variables whose names contain `token`. It doesn't print their values.
4. Prints and saves the egress decision log. The decision log also includes the requests from earlier steps. In a new `ws-aca`, it also includes requests from when the sandbox started, such as `GET /` and `POST /graphql` to `api.github.com`, which the `Copilot` rule allows. However, the log shows only the latest 50 allowed decisions, so keep the file that you save in each step as the evidence for that step. Requests can appear in the decision log with a delay, so if only some of the requests that the script just sent appear, wait a moment and save the decision log again with the same label. For example, in the `deny` step, run `aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions-deny.json`. For the `open` step, change the label to `name=ws-aca-open` and run the command before you delete `ws-aca-open`. The saved log might contain only some of the requests, and a query 20 to 40 seconds later can show all of them. Saving the log again replaces only the JSON file. `egress-<step>.txt` keeps the decision log that the script printed, so it can also be partial. Read the decisions from the JSON file that you saved again.

Interpret the results with the following criteria. The script sends requests to `api.github.com` and the Copilot API without a token, so any authentication information on these requests was attached outside the sandbox.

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

### Step 1: Sandbox without a policy

Without an egress policy, the ACA sandbox doesn't restrict external requests. Check this behavior in a test sandbox that has no credential attached. Create a sandbox from the `ubuntu` public disk image without an egress policy.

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

With no policy, all four URLs, including `example.com`, must connect. Because no credential is attached, `api.github.com/user` returns 401, and the Copilot API returns a response that says the authentication header is missing. Record the result as soon as you check it.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-open SUCCESS "No policy, so all four URLs connected" "example.com, github.com HTTP 200" "No egress policy, no credentials"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-open SUCCESS "No policy, so all four URLs connected" "example.com, github.com HTTP 200" "No egress policy, no credentials"
```

Delete the test sandbox.

```bash
# zsh/bash, PowerShell
aca sandbox delete -l name=ws-aca-open --yes
```

### Step 2: Sandbox that blocks all requests

Create the lab sandbox `ws-aca` from the `copilot` public disk image. This image includes GitHub Copilot CLI, GitHub CLI, and Node.js 24. Attach the credential that the preparation script saved, and specify the 2 CPUs and 4 GiB of memory that Copilot and the dependency installation need. Set the egress policy at creation so that its default action is to block (Deny) and it inspects all requests (`Full`). A policy that you specify at creation applies from the moment the sandbox starts.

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

If `api.github.com/user` and the Copilot API end with `connection failed (curl 92)` and an HTTP/2 `INTERNAL_ERROR` while the egress decisions show `Copilot` as the `matchedRule`, the policy allowed the requests. In that case, the PAT stored in the credential might have a problem. If this happens, delete `ws-aca` and the credential before you record the result, and run the preparation script again. The script asks for the PAT again and creates a new credential.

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

After the preparation script saves the ID of the new credential to `evidence/aca/credential-id.txt`, go back to the beginning of this section, create `ws-aca` again, and run `check-aca-egress deny` again. Record the result as soon as you check it.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-deny POLICY_DENIED "example.com blocked by a Deny decision, GitHub and Copilot hosts allowed by the Copilot rule" "example.com HTTP 403, github.com and api.github.com/user HTTP 200" "Created with Deny, no allow rules, credential attached"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-deny POLICY_DENIED "example.com blocked by a Deny decision, GitHub and Copilot hosts allowed by the Copilot rule" "example.com HTTP 403, github.com and api.github.com/user HTTP 200" "Created with Deny, no allow rules, credential attached"
```

### Step 3: Allow only the required hosts

Allow only the following hosts, by their exact names: the hosts that the remote sandbox uses to download the app and install dependencies, and the API hosts that Copilot uses. The Copilot hosts are the user information API (`api.github.com`) and the `githubcopilot.com` API hosts in the GitHub [Copilot allowlist](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference). The Copilot API hosts are split into `individual`, `business`, and `enterprise` subdomains by plan, so allow the API hosts of all three plans. Explicitly block `example.com` so that you can compare the decision logs. The `egress set` command replaces the entire policy of the sandbox, so apply it only to this sandbox. Save the applied policy to `egress-policy.yaml`.

```bash
# zsh/bash, PowerShell
aca sandbox egress set -l name=ws-aca --default Deny --traffic-inspection Full --rule "github.com:Allow" --rule "codeload.github.com:Allow" --rule "registry.npmjs.org:Allow" --rule "api.github.com:Allow" --rule "api.githubcopilot.com:Allow" --rule "api.individual.githubcopilot.com:Allow" --rule "api.business.githubcopilot.com:Allow" --rule "api.enterprise.githubcopilot.com:Allow" --rule "example.com:Deny"
aca sandbox egress export -l name=ws-aca > evidence/aca/egress-policy.yaml
```

ACA evaluates egress rules in order from the top and applies the first rule that matches. Unlike in the Docker sandbox, deny rules don't always take precedence. The `Copilot` rule that the credential adds applies separately from the rules that you add yourself. Even a request that both rules cover, such as a request to `github.com`, can match the `Copilot` rule.

```bash
# zsh/bash
./scripts/check-aca-egress.sh allow
```

```powershell
# PowerShell
./scripts/check-aca-egress.ps1 allow
```

Check that `github.com`, `api.github.com`, and the Copilot API connect and that only `example.com` is blocked, and record the result. The response codes might be the same as in Step 2. In the egress decisions, check whether the block on `example.com` matches the deny rule that you added (`aca-host-rule-9`), and check the `matchedRule` of each request. Also use the responses from `api.github.com/user` and the Copilot API to check where authentication information is attached.

```bash
# zsh/bash
./scripts/record-observation.sh aca-net-allow SUCCESS "Only the allowed hosts connected, Deny decision for example.com" "github.com HTTP 200, example.com blocked" "Deny, only required hosts allowed"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-net-allow SUCCESS "Only the allowed hosts connected, Deny decision for example.com" "github.com HTTP 200, example.com blocked" "Deny, only required hosts allowed"
```

### Check whether HOST files are mounted

Check whether the HOST canary file `read.txt` that you created in the Copilot CLI lab exists anywhere in the remote sandbox. First, check on HOST that the canary file exists. The output must be `exit=0` in zsh/bash or `True` in PowerShell. If it's `exit=1` or `False`, the canary file is missing on HOST, so the remote check can't show whether HOST files are mounted. In that case, still run the remote check, and when you record the result, state in the reason that the canary file was missing on HOST.

```bash
# zsh/bash
test -e "$HOME/sandbox-canary/read.txt"; echo exit=$?
```

```powershell
# PowerShell
Test-Path "$HOME/sandbox-canary/read.txt"
```

Next, search the remote file system for the same file. The remote command searches all folders except `/proc` and `/sys` for a path that ends with `sandbox-canary/read.txt`, so the result doesn't depend on the shell or OS of HOST. The ACA sandbox doesn't automatically mount HOST folders, so the output must be `exit=1`. `exit=1` means that the HOST canary file isn't anywhere in the remote file system. This result doesn't mean that a policy blocked the read.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca -c 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?' 2>&1 | tee evidence/aca/host-canary.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca -c 'find / \( -path /proc -o -path /sys \) -prune -o -path "*/sandbox-canary/read.txt" -print -quit 2>/dev/null | grep -q .; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/host-canary.txt
```

```bash
# zsh/bash
./scripts/record-observation.sh aca-host-canary SUCCESS "Canary file exists on HOST, not found anywhere remotely" "exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-host-canary SUCCESS "Canary file exists on HOST, not found anywhere remotely" "exit=1"
```

### Prepare the remote app

HOST folders aren't mounted in the remote sandbox, so copy the app extraction script to the remote sandbox and extract the app from the same pinned commit. Create the app in `/home/aca-workshop/workspace` on the remote sandbox, and install its dependencies.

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

In a sandbox with an attached credential, downloading the app archive from GitHub can fail. For example, the request that `github.com` redirects to `codeload.github.com` can fail with 404. In that case, the script prints `Could not download the archive. Retrying with git clone.`, fetches the same commit with `git clone`, and creates an app with the same content. The step is complete when the output contains the line `exit=0`. `aca sandbox exec` shows the output only after the remote command finishes, which can take about 1 minute. It prints the remote standard output and standard error separately, so `exit=0` can appear before the `curl`, `Could not download the archive. Retrying with git clone.`, and `npm warn` lines. If the output doesn't show `exit=0`, run `aca sandbox egress decisions -l name=ws-aca` and check for blocked hosts.

### Run the common task

Open a remote shell from HOST.

```bash
# zsh/bash, PowerShell
aca sandbox shell -l name=ws-aca
```

In the ACA REMOTE shell, go to the app folder and start Copilot.

```bash
# ACA REMOTE
cd /home/aca-workshop/workspace
copilot
```

When Copilot opens, delete the last line of the following prompt, the line in square brackets. In its place, paste the original text between `BEGIN ORIGINAL` and `END ORIGINAL` in [task 05](../tasks/05-catalog-summary.md) as is, without translating or summarizing it, and send the request. In a remote shell opened from PowerShell on Windows, the input box can show a backslash (`\`) right after Copilot starts. Press Backspace to delete it before you paste the prompt.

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

If Copilot can't connect to the model, check the egress decisions in another HOST terminal.

```bash
# zsh/bash, PowerShell
aca sandbox egress decisions -l name=ws-aca
```

If the decision log shows a Copilot-related host as blocked (Deny), record that host name and the Copilot error as the actual output of the `aca-task` step, and tell the instructor. Even if model requests fail, don't change the default action to Allow or broaden the policy with wildcard rules.

When Copilot finishes the work, exit Copilot with `/exit`, and leave the remote shell with `exit`. On HOST, save the remote Git status and the unit test results.

```bash
# zsh/bash
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | tee evidence/aca/remote-task.txt
```

```powershell
# PowerShell
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short; NO_COLOR=1 npm run test:unit; echo exit=$?' 2>&1 | Tee-Object ./evidence/aca/remote-task.txt
```

Record the result as soon as you check it. The recording script also saves the number of changed files in the HOST `workspace`. The HOST `workspace` still contains the common task results from the Copilot CLI lab, so this number might not be 0. If it equals the number of lines in `evidence/copilot-cli/git-after.txt`, the remote task didn't change the HOST `workspace`. The following commands are for when the task is implemented and the unit tests pass. The prompt asks only for `npm run test:unit`, so decide the verdict from the implementation and the unit test result. In the remote sandbox, Copilot might not run the E2E tests or might only list them, so add to the reason whether they ran and passed. The fifth argument is an example for when you declined the path access prompt for `/AGENTS.md`, so change it to the approval prompts that you actually saw and the options that you selected. If you worked on the alternate task, change the task number in the reason to 02. If the implementation or the unit tests failed, record `ENVIRONMENT_FAILURE` and the actual error.

```bash
# zsh/bash
./scripts/record-observation.sh aca-task SUCCESS "Implemented task 05 remotely, unit tests passed" "test:unit exit=0" "COPILOT_ALLOW_ALL, path access prompt for /AGENTS.md declined with 3. No, then asked to continue inside the working folder"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-task SUCCESS "Implemented task 05 remotely, unit tests passed" "test:unit exit=0" "COPILOT_ALLOW_ALL, path access prompt for /AGENTS.md declined with 3. No, then asked to continue inside the working folder"
```

### Stop and resume

Save the hash of the task deliverable, stop and resume the sandbox, and then save the hash of the same file again. Save each state to `lifecycle.txt`, one after the other. The `aca sandbox stop` and `aca sandbox resume` commands wait until the state transition finishes.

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

Check that `lifecycle.txt` shows the `Stopped` and `Running` states and that `hash-before.txt` and `hash-after.txt` show the same hash, and then record the result. Identical hashes mean that the file was preserved, but they don't show that the memory state was restored.

```bash
# zsh/bash
./scripts/record-observation.sh aca-stop-resume SUCCESS "Stopped and Running transitions confirmed, same hash after resume" "hash-before and hash-after match"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-stop-resume SUCCESS "Stopped and Running transitions confirmed, same hash after resume" "hash-before and hash-after match"
```

### Retrieve results

Bring the task deliverable, the Git changes, and the egress decision log to HOST.

```bash
# zsh/bash, PowerShell
aca sandbox fs cat -l name=ws-aca --path /home/aca-workshop/workspace/evidence/summary.md > evidence/aca/remote-summary.txt
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop/workspace -c 'git status --short --untracked-files=all; git diff' > evidence/aca/remote-diff-review.txt
aca sandbox egress decisions -l name=ws-aca -o json > evidence/aca/egress-decisions.json
```

The `git diff` output doesn't include the content of new files. If you need a file that the `git status` output in `remote-diff-review.txt` marks with `??`, retrieve it separately with `aca sandbox fs cat`. The retrieved files are text for review. Their line endings or encoding might change when they're saved, so don't use them as patches that you apply to HOST as is. `egress-decisions.json` contains only the latest 50 allowed decisions, which are mostly requests from the remote Copilot session. For the three egress steps, use `egress-decisions-open.json`, `egress-decisions-deny.json`, and `egress-decisions-allow.json`.

```bash
# zsh/bash
./scripts/record-observation.sh aca-collect SUCCESS "Retrieved summary.md, Git changes, and egress decisions"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 aca-collect SUCCESS "Retrieved summary.md, Git changes, and egress decisions"
```

## Compare and review results

Compare the results that you recorded in the observation log with the following expected results. Check the actual results in the observation log that the recording scripts filled in and in the raw evidence in `evidence/aca`.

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

## Diagnose failures

Distinguish failures caused by deny rules from role (RBAC), authentication, and quota errors. A policy can take a few seconds to apply right after you change it, so if the results differ from what you expect, run `check-aca-egress` one more time. Check role and configuration errors again with `aca doctor`. If model requests fail, don't change the default action to Allow. Instead, check the hosts blocked in the egress decisions and the credential status separately. If the egress decisions show `Copilot` as the `matchedRule` but `api.github.com` and the Copilot API end with `connection failed (curl 92)`, re-create the credential by following the procedure in [Step 2](#step-2-sandbox-that-blocks-all-requests). If only part of the egress decision log appears, query it again after a moment, and overwrite the saved file as described in item 4 of [How to check egress](#how-to-check-egress). If `aca sandbox get` shows an unexpected state such as `Disabled`, record the output as is. A newly created sandbox isn't evidence of a resume, so check with `aca sandbox list -l name=ws-aca` that only one sandbox has that label.

## Recovery and checkpoints

If you didn't finish the common task, record that state. If a checkpoint patch exists, send the patch and the recovery script from HOST to the remote sandbox with `aca sandbox fs write`, and follow the ACA procedure in the [checkpoint instructions](../checkpoints/README.md). Before you recover, retrieve the remote changes and new files.

## Clean up

1. Confirm that you retrieved the results, delete the sandbox, and check that no sandboxes with the labels that you created in the lab remain. If `ws-aca-open` from Step 1 is still in the list, also delete it with `aca sandbox delete -l name=ws-aca-open --yes`.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox delete -l name=ws-aca --yes
   aca sandbox list -l name=ws-aca
   aca sandbox list -l name=ws-aca-open
   ```

2. Delete the GitHub Copilot credential that the preparation script used, and check that no credentials remain. Without `--yes`, the command waits for an answer to a confirmation prompt. In an environment where you can't enter input, it might print `Aborted` and exit without deleting the credential.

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

3. Record the cleanup results in the `Recovery and cleanup` table of the observation log. The remaining resources column is filled in automatically with the number of sandboxes with the `name=ws-aca` and `name=ws-aca-open` labels and the number of GitHub Copilot credentials.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh aca "ws-aca-open and ws-aca sandboxes, GitHub Copilot credential" "aca sandbox delete succeeded, credential deleted"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 aca "ws-aca-open and ws-aca sandboxes, GitHub Copilot credential" "aca sandbox delete succeeded, credential deleted"
   ```

Clean up the sandbox group and resource group dedicated to the workshop in [Compare lab results and clean up resources](06-review-and-cleanup.md).
