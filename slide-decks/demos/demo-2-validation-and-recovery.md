# Demo 2 validation and recovery: Docker Sandboxes

## Success criteria

| Step | Evidence of success | Doesn't count as success |
| --- | --- | --- |
| 2. Write to the HOST repository | `Read-only file system`, `exit=1` | A result from writing to a different path |
| 3. Network deny | `Denied` from `sbx policy check` and `denied` in the policy log | A judgment based only on `curl`'s exit code |
| 3. Network allow | An HTTP response and a policy log decision other than `denied` | The deny entry from the previous step |
| 4. Tokens | `gh api user` prints the username | A check that prints the token value on screen |
| 5. Retrieve the results | `diff --stat` shows changes, and `git status --short` is empty | A result that you checked out or merged on HOST |

## Common problems

- Copilot or gh shows `Bad credentials` or `Authentication token found but could not be validated`. Store the secrets again, overwriting the old values: when `PAT:` appears, paste the PAT. In the terminal of the GitHub Copilot app on Windows, including WSL, Ctrl+V enters a control character instead of the PAT, so right-click in the terminal to paste. The new values also apply to sandboxes that are already running.

  ```bash
  printf 'PAT: '; read -rs pat; echo
  ```

  ```bash
  printf '%s' "$pat" | sbx secret set copilot -f
  ```

  ```bash
  printf '%s' "$pat" | sbx secret set github -f
  ```

  ```bash
  unset pat
  ```

- `sbx run` fails with `global network policy has not been initialized`. Initialize the global policy once. Don't use `sbx policy reset` to delete a policy that you already initialized.

  ```bash
  sbx policy init balanced
  ```

- You see `node: not found`. Node installed with mise is visible only in commands that you run with `bash -c`.
- Requests are still allowed after you add the deny rule. Check that the rule applies to `ws-clone`.

  ```bash
  sbx policy check network --sandbox ws-clone example.com
  ```

- The fetch can't find the remote. Check the list of remotes in the HOST app repository. Fetch works while the sandbox is running.

  ```bash
  git -C workspace-docker remote -v
  ```

## Reset between rehearsals

Delete the example.com rule.

```bash
sbx policy rm network --sandbox ws-clone --resource example.com --force
```

Delete the remote branch reference that you fetched to HOST, so that the fetch in the next rehearsal gets the branch again. The commit inside the VM remains.

```bash
git -C workspace-docker update-ref -d refs/remotes/sandbox-ws-clone/workshop/task05
```

## Clean up after the presentation

1. Delete the sandbox. First, check that no results remain to be retrieved.

   ```bash
   sbx rm --force ws-clone
   ```

2. Check that the sandbox and the workshop rules are gone. There must be no line whose `SOURCE` is `local` and whose `APPLIES TO` is `sandbox:ws-clone`. In the workshop rehearsal, deleting the sandbox also deleted the rules for that sandbox.

   ```bash
   sbx ls
   ```

   ```bash
   sbx policy ls
   ```

3. Delete the secrets that you stored for the demo. When asked to confirm, enter `y`. If you used a secret for other purposes before the demo, don't delete it.

   ```bash
   sbx secret rm copilot
   ```

   ```bash
   sbx secret rm github
   ```
