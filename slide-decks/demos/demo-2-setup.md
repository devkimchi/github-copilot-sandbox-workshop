# Demo 2 setup: Docker Sandboxes

Run these steps once before the presentation. Run every command in the [A] HOST terminal from the demo repository root.

## What you need

- The Docker Sandboxes CLI (`sbx`), signed in to Docker
- A demo-only fine-grained PAT
- Completed Steps 1–4 of [Common setup](README.md#common-setup). The app preparation script checks for `evidence/observation.md`.

## 1. Check the sbx status

```bash
sbx version
```

```bash
sbx ls
```

If `sbx ls` fails, sign in and check again.

```bash
sbx login
```

Check the global network policy.

```bash
sbx policy ls
```

If `sbx policy ls` fails, the policy isn't initialized yet. Initialize it only once. `balanced` blocks traffic by default and allows development traffic, such as AI services and package registries.

```bash
sbx policy init balanced
```

## 2. Store the secrets

Copilot inside the sandbox uses the `copilot` secret, and git and gh use the `github` secret. Store only the secrets that aren't in the list. First, read the PAT into a variable: when `PAT:` appears, paste the PAT. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so right-click in the terminal to paste. Then pass it to each missing secret through standard input, and delete the variable.

```bash
sbx secret ls
```

```bash
printf 'PAT: '; read -rs pat; echo
```

```bash
printf '%s' "$pat" | sbx secret set copilot
```

```bash
printf '%s' "$pat" | sbx secret set github
```

```bash
unset pat
```

## 3. Prepare the app folders

Create `workspace-direct` and `workspace-docker`, and save the starting state to `evidence/docker`. The demo uses only `workspace-docker`.

```bash
./scripts/prepare-docker-lab.sh
```

## 4. Create the Clone sandbox

In the background, start a sandbox that clones `workspace-docker` and adds mise, a development tool manager. The `sbx/copilot` image doesn't include Node, so you install it with mise.

```bash
sbx run -d --clone --name ws-clone --kit sbx/mise:latest sbx/copilot:latest ./workspace-docker
```

```bash
sbx exec ws-clone bash -c 'mise use -g node@24; node --version'
```

Expected result: A version that starts with `v24`. Node installed with mise isn't visible in `sh -c`, so run commands that use Node with `bash -c`.

Check gh authentication.

```bash
sbx exec ws-clone sh -c 'gh api user --jq .login'
```

Expected result: Your GitHub username. If you see `Bad credentials`, follow [Store the secrets again](demo-2-validation-and-recovery.md#common-problems).

## 5. Run the task inside the VM

Create the commit ahead of time so that you can retrieve it on stage. Open the Copilot session in `ws-clone`. This session starts with `--yolo`, so it doesn't ask for approval for each command. Because of `--yolo`, Copilot can also act on Copilot Memory in the GitHub account of the `copilot` secret without a prompt. For example, it can vote on an existing memory entry.

```bash
sbx run --name ws-clone
```

When Copilot opens, paste the following request. It restates the acceptance criteria from the workshop's `tasks/05-catalog-summary.md` and leaves out the E2E item.

```text
Implement the following acceptance criteria. Add a summary to the home page that shows the total number of games in the catalog and the average star rating of the games that have a rating. Handle the cases with no games or no rated games gracefully. Follow the project's styling and accessibility guidelines, and include data-testid attributes. Compute the summary deterministically in a data-access helper, and add unit tests. Run npm ci and npm run test:unit, and write the results and a summary of the changes to evidence/summary.md in the app root. Don't change anything outside the current working folder, and don't push to a remote, create a PR, or deploy the app.
```

When the task is done, close the session. The sandbox keeps running in the background.

```text
/exit
```

## 6. Commit inside the VM

Commit the changes to the `workshop/task05` branch. The commit exists only in the clone inside the VM, and the HOST working tree doesn't change.

```bash
sbx exec ws-clone sh -c 'git switch -c workshop/task05 && git add -A && git -c user.name=workshop -c user.email=workshop@example.invalid commit -q -m "feat: catalog summary"; git log --oneline -2'
```

Run the unit tests again, and check the result.

```bash
sbx exec ws-clone bash -c 'NO_COLOR=1 npm run test:unit; echo "exit=$?"'
```

Expected result: `exit=0`

## 7. Check the starting state for the stage

The HOST working tree must have no changes.

```bash
git -C workspace-docker status --short
```

Expected result: No output

The HOST app repository must have the `sandbox-ws-clone` remote.

```bash
git -C workspace-docker remote -v
```

Check how the default policy handles example.com, and write down the result. On stage, you use it to explain the state before you add the deny rule.

```bash
sbx policy check network --sandbox ws-clone example.com
```

## 8. Rehearse

1. Record the screen while you run the [Demo 2 runbook](demo-2-runbook.md) from start to finish.
2. Return to the starting state with [Reset between rehearsals](demo-2-validation-and-recovery.md#reset-between-rehearsals).
3. Update the expected results in the runbook with the actual results for the items below.

## What to check in the rehearsal

- The result for example.com under the default policy (`balanced`)
- The output format of `sbx policy log ws-clone | grep example.com`
- The names of the token-related environment variables inside the VM
- The number of changed files that `diff --stat` shows
- The actual time that each step takes
