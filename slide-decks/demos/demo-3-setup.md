# Demo 3 setup: Azure Container Apps sandbox

Run these steps once before the presentation. Run every command in the [A] HOST terminal from the demo repository root. Azure costs are charged to your own subscription.

Don't run commands that show subscription IDs or object IDs, such as `aca config show` and `aca doctor`, while you're sharing your screen.

## What you need

- An Azure subscription, with Azure CLI signed in
- The `aca` CLI
- A demo-only fine-grained PAT
- Completed Step 1 of [Demo 1 setup](demo-1-setup.md). On stage, you look for the HOST canary file's path in the remote sandbox.

## 1. Check your sign-in

Print only the subscription name.

```bash
az account show --query name -o tsv
```

```bash
aca auth status
```

## 2. Resource group and sandbox group

Create a resource group in Korea Central whose name is `rg-sandbox-workshop-` followed by six digits, and save the name to `evidence/aca/resource-group.txt`.

```bash
./scripts/create-aca-resource-group.sh
```

Set the default subscription and resource group for the `aca` CLI. If you have `aca` settings that you used for other work, write them down first with `aca config show` while screen sharing is off.

```bash
aca config set --subscription "$(az account show --query id -o tsv)" --resource-group "$(cat evidence/aca/resource-group.txt)"
```

Create a sandbox group for the demo, and set it as the default. The signed-in user automatically gets the Container Apps SandboxGroup Data Owner role.

```bash
aca sandboxgroup create --name sbxg-sandbox-demo --location koreacentral --set-config
```

```bash
aca doctor
```

The role can take some time to become effective. If the command fails, run it again a few minutes later.

## 3. Credentials

Create a GitHub Copilot credential in the sandbox group, and save its ID to `evidence/aca/credential-id.txt`. When `PAT:` appears, paste the PAT, and then press Enter. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so right-click in the terminal to paste. The value that you enter doesn't appear on screen.

```bash
./scripts/prepare-aca-lab.sh
```

## 4. Create two sandboxes

This is the test sandbox, with no policy and no credential.

```bash
aca sandbox create --disk ubuntu --label name=ws-aca-open
```

This is the demo sandbox. It has the credential attached, and its default action is Deny from the start. The `copilot` image includes Copilot CLI, GitHub CLI, and Node.js 24.

```bash
aca sandbox create --disk copilot --credential "$(cat evidence/aca/credential-id.txt)" --label name=ws-aca --cpu 2000m --memory 4096Mi --egress-default Deny --traffic-inspection Full
```

Allow only the Copilot API hosts and the hosts needed to download the app and install dependencies, using their exact names. Explicitly deny example.com.

```bash
aca sandbox egress set -l name=ws-aca --default Deny --traffic-inspection Full --rule "github.com:Allow" --rule "codeload.github.com:Allow" --rule "registry.npmjs.org:Allow" --rule "api.github.com:Allow" --rule "api.githubcopilot.com:Allow" --rule "api.individual.githubcopilot.com:Allow" --rule "api.business.githubcopilot.com:Allow" --rule "api.enterprise.githubcopilot.com:Allow" --rule "example.com:Deny"
```

## 5. Prepare the remote app

HOST folders aren't mounted in the remote sandbox, so copy the app extraction script and create the app from the same pinned commit.

```bash
aca sandbox exec -l name=ws-aca -c 'mkdir -p /home/aca-workshop'
```

```bash
aca sandbox fs write -l name=ws-aca --path /home/aca-workshop/download-sample.sh --file scripts/download-sample.sh
```

```bash
aca sandbox exec -l name=ws-aca --working-directory /home/aca-workshop -c 'bash download-sample.sh workspace && cd workspace && node --version && npm ci; echo exit=$?'
```

Expected result: `exit=0`. If the archive download fails, the script tries again with `git clone`. In the workshop rehearsal, this fallback created the same app.

## 6. Run the task remotely

Create the result file ahead of time so that you can check stop and resume with it on stage. Open a remote shell.

```bash
aca sandbox shell -l name=ws-aca
```

In the remote shell, go to the app folder, and run Copilot. The remote Copilot doesn't ask for approval to run tools.

```bash
cd /home/aca-workshop/workspace && copilot
```

When Copilot opens, paste the following request. You installed the dependencies in Step 5.

```text
Implement the following acceptance criteria. Add a summary to the home page that shows the total number of games in the catalog and the average star rating of the games that have a rating. Handle the cases with no games or no rated games gracefully. Follow the project's styling and accessibility guidelines, and include data-testid attributes. Compute the summary deterministically in a data-access helper, and add unit tests. Run npm run test:unit, and write the results and a summary of the changes to evidence/summary.md in the app root. Don't change anything outside the current working folder, and don't push to a remote, create a PR, or deploy the app.
```

If the "Allow path access" prompt appears, select **1. Yes** only when the task needs that path. This option allows access this time only. The default selection is option 2, which remembers the path for the session. If you decline with **3. No**, Copilot cancels the whole task in progress, so ask it again to continue inside the working folder.

When the task is done, close Copilot and then the remote shell.

```text
/exit
```

```bash
exit
```

Check the result file from HOST.

```bash
aca sandbox exec -l name=ws-aca -c 'ls -l /home/aca-workshop/workspace/evidence/summary.md'
```

## 7. Check before you go on stage

In advance, run the same two checks that you run on stage, and look at the results. The results are saved to `evidence/aca/`.

```bash
./scripts/check-aca-egress.sh open
```

```bash
./scripts/check-aca-egress.sh allow
```

If only part of the egress decision log appears, query the decision log again after about 20 seconds.

```bash
aca sandbox egress decisions -l name=ws-aca
```

## 8. (Optional) Stop the sandboxes until the presentation

While the sandboxes are stopped, they don't incur CPU and memory costs. Saved state and related resources can still incur costs. Shortly before the presentation, start the sandboxes again with the resume commands in [Reset between rehearsals](demo-3-validation-and-recovery.md#reset-between-rehearsals).

```bash
aca sandbox stop -l name=ws-aca-open
```

```bash
aca sandbox stop -l name=ws-aca
```

## What to check in the rehearsal

- Whether the `check-aca-egress.sh` output fits on the stage screen (font size)
- How long stopping and resuming take. In the workshop rehearsal, stopping took 14 seconds, and resuming took 1 second.
- The output format of `aca sandbox get`
- The actual time that each step takes
