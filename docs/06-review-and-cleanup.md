# Compare lab results and clean up resources

## Goals

Summarize the access scope of the three execution environments in a comparison table. Base the table on the observation log and raw evidence that you recorded in the Copilot CLI, Docker, and ACA sandboxes. Review the code that you retrieved from the sandboxes before you run it on HOST, and confirm that no resources or credentials that you created in the labs remain.

If you skipped the [Azure Container Apps sandbox](05-aca-sandboxes.md) lab, the observation log has no `aca-` rows and there's no `evidence/aca` folder, which is expected. Skip reviewing the ACA changes and cleaning up ACA resources. In the ACA column, the sixth sentence, and the "Limitations and next choices" section of the comparison table, write that you didn't run the lab. If you started the ACA lab but didn't finish it, you might have created resources, so follow the cleanup procedure as written.

## Where to run

Run all commands from the repository root on **HOST**. Check and clean up Docker and ACA resources with the `sbx` and `aca` commands on HOST as well.

When the commands differ by shell, they appear in separate zsh/bash and PowerShell blocks. When they're the same, they appear in a single block.

## Prepare the lab and record the starting state

### Check the observation log and raw evidence

Open `evidence/observation.md` and check that the steps of each lab are recorded. If you couldn't run a step, don't leave it blank. Record `UNSUPPORTED` or `ENVIRONMENT_FAILURE` and the reason instead. Run the following command to list the raw evidence files.

```bash
# zsh/bash
find evidence -type f | sort
```

```powershell
# PowerShell
Get-ChildItem ./evidence -Recurse -File | Resolve-Path -Relative
```

The retrieved Docker Clone results must be in `evidence/docker/clone.patch`, and the retrieved ACA results must be in `evidence/aca`. If a sandbox whose results you haven't retrieved still exists, follow the result retrieval procedure in that lab before you delete the sandbox.

### Prepare the comparison table

Copy the comparison table template to `evidence/comparison.md`. If the file already exists, leave its content as it is.

```bash
# zsh/bash
[ -e evidence/comparison.md ] || cp evidence-template/comparison.md evidence/comparison.md
```

```powershell
# PowerShell
if (-not (Test-Path ./evidence/comparison.md)) { Copy-Item ./evidence-template/comparison.md ./evidence/comparison.md }
```

## Review the retrieved code

When you run code on HOST, it runs with your HOST user permissions, even if a sandbox created it. Before you run the retrieved changes, `npm install`, or a build on HOST, check the scope of the changes.

```bash
# zsh/bash, PowerShell
git --no-pager -C workspace diff --stat baseline
git -C workspace status --short --untracked-files=all
git --no-pager -C workspace-direct diff --stat
git -C workspace-direct status --short --untracked-files=all
git apply --stat evidence/docker/clone.patch
```

The commands show the scope of the changes in Copilot CLI, Docker Direct, and Docker Clone, in that order. The `--no-pager` option shows the output directly in the terminal instead of opening it in a pager. `git diff --stat` shows only changed tracked files. New files appear as `??` lines in the `git status` output. Check the ACA changes in `evidence/aca/remote-diff-review.txt`. Review the following items as well.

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

In `workspace`, the labs themselves create these ignored entries: `.env` ([lab file preparation](02-copilot-cli-sandbox.md#prepare-the-lab-files-and-evidence-folders) in the Copilot CLI lab), `node_modules/` (`npm ci`), and `tailspin.db`, `.astro/`, `dist/`, and `test-results/` (builds and E2E runs). If you see any other `!!` entry, open it and check it before you run code on HOST.

Changes in the Direct workspace are already applied to the files on HOST. A fetch from the Clone workspace brings in only commits and doesn't copy the sandbox's `.git/hooks`.

## Write the comparison table

Write `evidence/comparison.md` yourself. In each cell, cite a step name from the observation log or a raw evidence file as evidence. Distinguish among policy denials, unsupported operating systems, and general errors. If you couldn't run an item, state that you couldn't run it.

In particular, explain the following six sentences, and link each one to your raw evidence.

1. The approval was granted, but access restrictions blocked the operation.
2. Some files are readable even when the sandbox is on.
3. Docker Direct changes HOST files.
4. You retrieve Docker Clone results explicitly.
5. A mixin adds tools together with the permissions they require.
6. ACA's remote isolation and state preservation are separate features.

In the Docker and ACA steps for the first sentence (`docker-source-write`, `docker-net-deny`, `aca-net-deny`), you run the commands yourself (`sbx exec`, `check-aca-egress`), so no approval prompt appears, and the command that you ran takes the place of the approval. The remote Copilot in ACA can still show the path approval prompt ("Allow path access"), as described in [Run the common task](05-aca-sandboxes.md#run-the-common-task).

Don't rank the environments by safety. Describe the access scope that fits your work and the least privilege it needs.

To ask Copilot for a summary, provide only the raw evidence that you select, with secrets and identifiers removed. You decide the verdicts and write the final comparison table yourself.

```text
Summarize only the actual command output and the observation log that I provided.
Link each conclusion to an evidence file, and report steps that weren't run, missing records, and contradictions as they are.
Don't guess why something was blocked, and don't fill an empty table with successes. Don't create GitHub issues or PRs.
```

## Diagnose failures

If you don't have enough raw evidence, write only what your records can explain. Without evidence, don't claim that something was successfully blocked or that state was preserved. If a cleanup command fails, don't write that you cleaned up. Instead, record the actual error and the remaining resources.

## Clean up

Confirm that you completed the cleanup procedure in each lab, and clean up any remaining resources and credentials. Don't delete resources or credentials that belong to other work.

1. Confirm that no Docker sandboxes or workshop rules remain. If a sandbox whose name starts with `ws-` or an `example.com` workshop rule remains, follow the cleanup procedure in [Docker sandbox extensions - Mixins](04-docker-mixins.md). Don't use `sbx policy reset`.

   ```bash
   # zsh/bash, PowerShell
   sbx ls
   sbx policy ls
   ```

   If the `sbx policy ls` output has a line where `SOURCE` is `local` and `APPLIES TO` starts with `sandbox:ws-`, a workshop rule remains. Deleting a sandbox also deletes the rules that were added to that sandbox.

   The `default-deny-all` and `local-policy` lines are the global network policy. If you initialized it with `sbx policy init balanced` in the [Check readiness](03-docker-workspaces-and-network.md#check-readiness) section of the Docker lab, leave it. It's the default policy for every sandbox, and `sbx policy reset` would also erase rules that you added for other work.

2. Confirm that no ACA sandboxes or GitHub Copilot credentials remain. If any remain, follow the cleanup procedure in the [Azure Container Apps sandbox](05-aca-sandboxes.md) lab.

   ```bash
   # zsh/bash, PowerShell
   aca sandbox list -l name=ws-aca
   aca sandbox list -l name=ws-aca-open
   aca sandboxgroup credential list
   ```

3. If you created a sandbox group and a resource group dedicated to the workshop in the ACA lab, delete both groups. The commands below read the resource group name from `evidence/aca/resource-group.txt`, which you saved in the [Check readiness](05-aca-sandboxes.md#check-readiness) section of the ACA lab. First, check the saved name.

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

   If you noted the `aca` settings for other work before the ACA lab, restore those values with `aca config set --subscription <subscription-id> --resource-group <resource-group>` and `aca config sandbox set --group <sandbox-group> --region <region>`. If you had no `aca` settings before the lab, or only settings left over from an earlier run (`aca doctor` reported `not found` when you prepared the ACA lab), there are no values to restore. In that case, the remaining settings point to the resource group and sandbox group that you deleted, so `aca sandbox list` and `aca sandboxgroup credential list` fail with `Request failed (403 Forbidden)`. When you run the lab again, the commands for [preparing the ACA lab](05-aca-sandboxes.md#check-readiness) replace them with new values. For this reason, you can run the checks in item 2 only before you delete the groups.

4. Delete the `copilot` and `github` secrets that you stored in Docker Sandboxes. If you were already using these secrets for another purpose before the workshop, don't delete them. When each command asks for confirmation with `Delete selected secret? (y/N)`, enter `y`. Each confirmation shows the stored value masked, with only its first and last few characters. Don't paste this output into the guide session.

   ```bash
   # zsh/bash, PowerShell
   sbx secret rm copilot
   sbx secret rm github
   sbx secret ls
   ```

   The secrets are deleted when `sbx secret ls` prints `No secrets found` (or only the secrets that you used before the workshop).

5. On the GitHub [Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens) page, delete the workshop PAT.

   Record the results of items 3 to 5 in the `Recovery and cleanup` table of the observation log. The script replaces the ACA row that you recorded in the [Clean up](05-aca-sandboxes.md#clean-up) section of the ACA lab and the Docker row that you recorded in the [Clean up](04-docker-mixins.md#clean-up) section of the mixin lab. After you delete the groups, the `aca` list commands fail, so for the ACA row, pass the result of `az group exists` as the fourth argument. If you didn't start the ACA lab, run only the `docker` line. The sentences in the arguments are examples, so change them to match the resources that you actually created and cleaned up, and the cleanup results. If you initialized the global network policy in the [Check readiness](03-docker-workspaces-and-network.md#check-readiness) section of the Docker lab, also write in the Docker row that you kept it.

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

6. Delete the two canary files that you created in the [Create the canary files and record the starting state](02-copilot-cli-sandbox.md#create-the-canary-files-and-record-the-starting-state) section of the Copilot CLI lab, and then remove `~/sandbox-canary` if it's empty. Don't delete the folder recursively. The second command removes the folder only when it's empty, so if other files remain in the folder, the folder stays.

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

   Record the result in the `Recovery and cleanup` table of the observation log. The script replaces the row that you recorded in the [Clean up](02-copilot-cli-sandbox.md#clean-up) section of the Copilot CLI lab, and the remaining resources column is filled in automatically with the number of files left in `~/sandbox-canary`. Run it before you move a backup back, so that the column counts only what the lab left. The sentences in the arguments are examples, so change them to match your actual cleanup results.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh copilot "Read-Only and Read/Write rules for the canary folder, the example.com deny rule, and the canary files" "Workshop rules removed in Step 19, canary files deleted in Step 53"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 copilot "Read-Only and Read/Write rules for the canary folder, the example.com deny rule, and the canary files" "Workshop rules removed in Step 19, canary files deleted in Step 53"
   ```

   If the script printed the path of a backup when you created the canary files, move the backup back to `~/sandbox-canary`. Replace `<backup-path>` with that path. If `~/sandbox-canary` still exists, the command doesn't move the backup, so first check the files left in that folder.

   ```bash
   # zsh/bash
   [ -e "$HOME/sandbox-canary" ] || mv "<backup-path>" "$HOME/sandbox-canary"
   ```

   ```powershell
   # PowerShell
   if (-not (Test-Path "$HOME/sandbox-canary")) { Move-Item "<backup-path>" "$HOME/sandbox-canary" }
   ```

7. If you used the optional Windows VM, first retrieve your results to your physical computer. Run the following commands from the repository root on the computer that you deployed the VM from. In a terminal of the GitHub Copilot app, first run `export AZD_NON_INTERACTIVE=false` (zsh/bash) or `$env:AZD_NON_INTERACTIVE = "false"` (PowerShell) so that `azd down` can ask you to confirm. Check that `azd env list` shows the VM environment as the default. Then, after you review the resources that `azd down` will delete, enter `y`. Auto-shutdown doesn't delete resources.

   ```bash
   # zsh/bash, PowerShell
   cd windows-vm
   azd env list
   azd down
   cd ..
   ```

   Record the deletion result in the `Recovery and cleanup` table of the observation log. For the fourth argument, write the result of your check in the Azure portal.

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
