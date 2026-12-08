# Checkpoint operations

These files aren't answer keys or grading materials. They're recovery materials that let you start the next comparison from the same baseline files when you run out of time.

| File | Purpose |
| --- | --- |
| `task05-result.patch` | Restores the result of the main task (Catalog summary) |
| `task02-result.patch` | Restores the result of the alternate task (Sort games) |
| `mixin-example/` | The finished version of the mixin that you build yourself in the extended track |

If a checkpoint patch doesn't exist, don't recover. Continue the next lab in a separate lab folder that has no changes. Don't provide an empty `.patch` as if it were a successful result. Each lab repeats the common task from the same baseline, so this folder doesn't keep cumulative patches. Recovery doesn't depend on commit SHAs or tags of the authoring repository, which might not be copied when you create a repository from the template. Instead, it uses the `baseline` tag and the file contents that the app extraction scripts create in each workspace as the reference.

## Before you use checkpoints

Exit the Copilot session, and stop the app processes. The backup **also includes ignored files, node_modules, and .git**, so it needs disk space and time. Use only workshop dummy secrets, and don't put real secrets in the workspace. If the backup contains sensitive information, don't share it.

The recovery target must be a **standalone Git repository** named `workspace` or `workspace-<name>`. The script doesn't accept the workshop repository itself or a linked worktree. Keep the patch and the backup outside the target. Don't run the script at the same time as other processes.

```powershell
# HOST, <REPOSITORY_ROOT>
pwsh -File ./checkpoints/restore-checkpoint.ps1 -Target ./workspace -Patch ./checkpoints/task05-result.patch
```

```bash
bash checkpoints/restore-checkpoint.sh workspace checkpoints/task05-result.patch
```

Recovery with Bash on Linux or ACA requires the `-m` option of GNU `realpath`. If macOS doesn't support it, don't force the script to run. Use the instructor's verified tool path or recover manually instead.

## Behavior and limitations

1. The script checks the target, the patch, and `baseline`.
2. It saves a full snapshot, a binary diff against baseline, and the status to a unique folder in `evidence/backup/`. If the backup fails, it doesn't start the recovery.
3. It continues only after a person checks the exact target and backup location and enters **RESTORE**.
4. It moves untracked files (except ignored files) to the backup folder. It uses `git restore --source=baseline --staged --worktree -- .` to restore tracked files and the index. **It doesn't move HEAD or the branch, and it keeps the existing commit history**.
5. It runs `git apply` only if `git apply --check` succeeds. If the check fails, it reports the error and stops. It doesn't pretend that an automatic rollback succeeded.

The script backs up ignored files but doesn't remove them from the workspace. If needed, review the **exact files and directories** of `node_modules`, the database, and caches yourself, and clean them up separately. To return to the previous state, including staged and unstaged changes and ignored files, extract the snapshot to a **new, separate folder** and check it there. Don't blindly overwrite the existing target.

After recovery, check `git diff baseline`, `git status --short`, and the actual test results. Then record the recovery in the observation log, with "Used the provided patch" as the reason argument of the `record-observation` script. If HEAD remains on an earlier feature commit, `git diff HEAD` can differ from the result against baseline.

## Manual recovery in ACA

On HOST, transfer the actual patch and the `.sh` recovery script with `aca sandbox fs write`. Check the remote paths in [Azure Container Apps sandbox](../docs/05-aca-sandboxes.md). On ACA REMOTE, run the script, for example, with `bash restore-checkpoint.sh /home/aca-workshop/workspace /home/aca-workshop/task05-result.patch /home/aca-workshop/backup`. The backup is created on the remote, so retrieve the evidence that you need before deletion.

## Creating patches during a rehearsal

Apply only a verified implementation to a clean baseline, stage new files as well, and then create the patch with `git diff --cached --binary baseline --output=<file-outside-the-target>`. In a separate clean extraction, check `git apply --check`, the patch application, and the app tests, and then add the patch to this folder. Record the generating tool and its version, the original SHA and file list, and the verification logs in the instructor records.

Copilot doesn't use this folder to solve the task. Don't claim that a prohibition in the prompt alone provides access control.
