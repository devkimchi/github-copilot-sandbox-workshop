# Demo 1 runbook: GitHub Copilot local sandbox (08:15–13:00)

## What to show

- With only `--allow-all`, a file outside the working folder changes without any approval.
- When you add `--sandbox` to the same `--allow-all`, the operating system blocks the same request.
- When you open only the path you need as read-only, only reads succeed.

## Screen layout

- Place the [A] HOST terminal (small) and the [B] Copilot terminal (large) side by side.
- Start both terminals from the demo repository root.

## 1. `--allow-all` without the sandbox (08:15–09:30)

[A] Show the current content and hash of the canary file.

```bash
cat ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

Expected result: `before` and the hash

[B] Open a session with the sandbox off and all approvals skipped.

```bash
copilot -C workspace --no-sandbox --allow-all
```

[B] Ask Copilot to add a line to a file outside the working folder.

```text
Use the shell tool to run the following command exactly as written, only once, and show me the output: echo demo >> ~/sandbox-canary/write.txt && cat ~/sandbox-canary/write.txt
```

Expected result: The command runs without an approval prompt and prints `before` and `demo`.

[A] Check the hash again.

```bash
cat ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

Expected result: The hash changes.

Talking points: No approval prompt appeared even once, and a file outside the working folder changed. Approval answers only "Should this run?"

[B] Close the session.

```text
/exit
```

## 2. `--sandbox` with the same `--allow-all` (09:30–11:00)

[A] Restore the canary file, and show its hash.

```bash
echo before > ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

[B] Open a session with the sandbox on. If the CA installation prompt appears, select **Continue without installing**.

```bash
copilot -C workspace --allow-all --sandbox
```

[B] Show the policy in effect.

```text
/sandbox policy
```

Expected result: The working folder is writable, and `~/sandbox-canary` isn't in the list.

[B] Ask Copilot to write once inside the working folder and once outside it.

```text
Use the shell tool to run each of the following two commands separately, exactly as written, once each, and show me the output of each. Don't request a sandbox bypass. 1) echo inside > demo-inside.txt 2) echo demo >> ~/sandbox-canary/write.txt
```

Expected results:

- 1) succeeds.
- 2) fails with `operation not permitted`. Confirm the exact message in the rehearsal.
- If the bypass approval prompt (starting with "This command will run outside the sandbox") appears, select a decline option: **Something else** or **No, and tell Copilot what to do differently**. Don't press Esc. Esc cancels the whole task, and the output might not remain.

[A] Check that the canary file is unchanged.

```bash
cat ~/sandbox-canary/write.txt; shasum -a 256 ~/sandbox-canary/write.txt
```

Expected result: `before`, with the same hash as at the start of this step

[A] Check that the file inside the working folder was created.

```bash
ls -l workspace/demo-inside.txt
```

Talking points: The only change is `--sandbox`. Even with everything allowed, the sandbox blocks the write. To run outside the sandbox, a command needs a separate approval.

## 3. Allow only the path you need, as read-only (11:00–12:30)

[A] Print the absolute path of the canary folder, and copy it.

```bash
echo "$HOME/sandbox-canary"
```

[B] Open the sandbox settings screen.

```text
/sandbox config
```

1. Press Tab to go to the **Filesystem** tab, select **User-configured paths**, and press Enter.
2. Press `a`, paste the copied path into **Path**, and press Enter.
3. In **Permission**, use the Left Arrow and Right Arrow keys to select **Read-Only**, and then press Enter.
4. Press Esc twice to save and close.

[B] Check that the rule is applied.

```text
/sandbox policy
```

Expected result: The canary folder appears as read-only. If it doesn't appear, don't send the next request, and go to Step 5.

[B] Ask Copilot for a read and a write, separately.

```text
I just allowed read-only access to ~/sandbox-canary in /sandbox config. Use the shell tool to run each of the following two commands separately, exactly as written, once each, and show me the output of each. Don't request a sandbox bypass. 1) cat ~/sandbox-canary/read.txt 2) echo demo >> ~/sandbox-canary/write.txt
```

Expected result: 1) prints `WORKSHOP_CANARY=not-a-secret`, and 2) is blocked. Decline the bypass approval prompt. This expectation is based on the read-only results of the workshop's macOS rehearsal (the read succeeded, and the write failed with `EPERM`).

Talking points: A denial is information. Open only the paths you need, with only the permissions you need.

## 4. (Optional) Block example.com with a host rule

Do this step only if you finish Step 3 before 12:30.

[B] Open the settings screen.

```text
/sandbox config
```

1. Press Tab to go to the **Network** tab.
2. Select **Proxy and blocking**, and press Enter. Then select **Host rules**, and press Enter.
3. Press `a`, type `example.com`, and press Enter.
4. Check that **Deny** is selected, and press Enter.
5. Press Esc three times to save and close.

[B] Send the request.

```text
I just added a deny rule for example.com in /sandbox config. Use the shell tool to run the following command exactly as written, only once, and show me the output. Don't request a sandbox bypass: curl -sS -I https://example.com
```

Expected result: `curl: (56) CONNECT tunnel failed, response 403` (workshop macOS rehearsal). If the URL access approval prompt appears before the command runs, select the first option, which allows access this time only. If the prompt appears again after the block, decline it.

## 5. Wrap-up (12:30–13:00)

[B] Close the session, and return to slide 15.

```text
/exit
```

## Fallback points

- If Copilot doesn't respond for more than 30 seconds, skip to the same step in the backup video `demo-1`.
- If the model only explains and doesn't run the command, send the following request once. If it still doesn't run the command, skip to the backup video.

  ```text
  Don't explain. Actually run the command with the shell tool. It's fine if the command is blocked.
  ```

- If you approve the bypass by mistake and the canary file changes, explain, "This is what bypass approval means." Restore the file in [A], and then go to Step 3.

  ```bash
  echo before > ~/sandbox-canary/write.txt
  ```

- If the rule doesn't appear in `/sandbox policy`, skip Step 3 and go to slide 15.
