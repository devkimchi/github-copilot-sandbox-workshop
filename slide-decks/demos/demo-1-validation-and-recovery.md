# Demo 1 validation and recovery: GitHub Copilot local sandbox

## Success criteria

| Step | Evidence of success | Doesn't count as success |
| --- | --- | --- |
| 1. Without the sandbox | The hash checked on HOST changes | Only the model's explanation, with no command output |
| 2. `--sandbox` | A block error in the command output, and an unchanged hash on HOST | The model refuses to run the command (the model's judgment, not the sandbox's), or a different error such as file not found |
| 3. Read-only | Read output and a blocked write | Results obtained while the rule doesn't appear in `/sandbox policy` |
| 4. Host rule | `CONNECT tunnel failed, response 403` | A different network error, such as a name resolution failure or a timeout |

`/sandbox policy <command>` only predicts how the policy would handle a command. It isn't a record of an actual run, so don't use it to judge success.

## Common problems

- The model uses a built-in file tool instead of the shell, and the "Allow path access" prompt appears. For built-in tools, the CLI checks the policy itself, outside the operating system sandbox. Decline with **No**, and ask Copilot again to run the command "with the shell tool." You can connect this to the explanation on slide 10.
- You pressed Esc, and the task was canceled. Paste the same prompt again.
- The CA installation prompt appeared again. Select **Continue without installing**.
- An error says that the canary file doesn't exist. Run Step 1 of [Demo 1 setup](demo-1-setup.md) again.

## Reset between rehearsals

[A] Restore the canary file.

```bash
echo before > ~/sandbox-canary/write.txt
```

[A] Delete the file that you created inside the working folder.

```bash
rm -f workspace/demo-inside.txt
```

[B] Delete the rules that you added in the demo.

```bash
copilot -C workspace --sandbox
```

```text
/sandbox config
```

Select the canary folder rule in **User-configured paths** on the **Filesystem** tab and the `example.com` rule in **Host rules** on the **Network** tab, and press `x` for each. Press Esc to save and close the settings, and then close the session.

```text
/exit
```

## Clean up after the presentation

1. Delete the rules that you added in the demo. Follow the same [B] steps as in [Reset between rehearsals](#reset-between-rehearsals). If you made a backup, you can restore the backup instead. This also reverts any other settings that you changed after the backup.

   ```bash
   cp ~/.copilot/settings.json.demo-backup ~/.copilot/settings.json
   ```

2. Delete the two canary files. Don't delete the folder recursively.

   ```bash
   rm ~/sandbox-canary/read.txt ~/sandbox-canary/write.txt
   ```

3. If the canary folder is empty, delete it. If the folder contains other files, the command fails, and the folder remains.

   ```bash
   rmdir ~/sandbox-canary
   ```

4. If Step 1 of [Demo 1 setup](demo-1-setup.md) printed the path of a backup, and the previous step deleted the canary folder, move the backup back.

   ```bash
   mv <backup-path> ~/sandbox-canary
   ```
