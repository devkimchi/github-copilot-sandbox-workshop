# Demo 2 runbook: Docker Sandboxes (16:45–22:00)

## What to show

- Inside the VM, the HOST repository is read-only.
- You change the network policy on HOST and judge the results by the policy log.
- The token value isn't in the VM. You see only the variable names and check only that authentication works.
- You bring the results back as commits, and the HOST working tree stays unchanged.

## Screen layout

Use one large [A] HOST terminal. Start it from the demo repository root.

## 1. The running sandbox (16:45–17:15)

```bash
sbx ls
```

Expected result: `ws-clone` is running.

Talking points: Inside this sandbox, Copilot has already finished the task and even committed the changes.

## 2. Try to write to the HOST repository (17:15–18:00)

```bash
sbx exec ws-clone sh -c 'uname -sr; git remote -v; touch /run/sandbox/source/__probe; echo "exit=$?"'
```

Expected result: The Linux kernel version, the list of remotes of the clone inside the VM, `Read-only file system`, and `exit=1`

Talking points: This is a Linux VM, not my Mac. The HOST repository only appears at `/run/sandbox/source`, as read-only.

## 3. Block and allow network access (18:00–19:45)

Add a deny rule that applies only to `ws-clone`.

```bash
sbx policy deny network --sandbox ws-clone example.com
```

```bash
sbx policy check network --sandbox ws-clone example.com
```

Expected result: `Denied`

```bash
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"'
```

Expected result: `HTTP/1.1 403 Forbidden` returned by the sandbox proxy, and `exit=0`

Talking points: Don't be misled by `exit=0`. With `-I`, curl doesn't treat an HTTP error as a failure. Judge the result by the policy log.

```bash
sbx policy log ws-clone | grep example.com
```

Expected result: The example.com request is logged as `denied`. Confirm the output format in the rehearsal.

Delete the deny rule, and add an allow rule. In Docker, deny rules take precedence over allow rules, so delete the deny rule first.

```bash
sbx policy rm network --sandbox ws-clone --resource example.com --force
```

```bash
sbx policy allow network --sandbox ws-clone example.com
```

```bash
sbx exec ws-clone sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"'
```

Expected result: An HTTP response and `exit=0`. The policy log records a decision other than `denied` (for example, `forward-bypass`).

## 4. Tokens (19:45–20:15)

Print only the names of the token-related environment variables. Don't print their values.

```bash
sbx exec ws-clone sh -c 'env | cut -d= -f1 | grep -i token'
```

Expected result: Token-related variable names. Confirm the actual names in the rehearsal.

```bash
sbx exec ws-clone sh -c 'gh api user --jq .login'
```

Expected result: Your GitHub username

Talking points: Authentication works, but the actual token value never enters the VM. The proxy on HOST injects it into the request headers (Docker security documentation).

## 5. Retrieve the results (20:15–21:45)

Check the commit inside the VM.

```bash
sbx exec ws-clone sh -c 'git log --oneline -2'
```

Expected result: The `feat: catalog summary` commit

HOST doesn't have that commit yet.

```bash
git -C workspace-docker log --oneline -1
```

Expected result: The baseline commit (`Tailspin Toys app files @ ...`)

Fetch only the commits.

```bash
git -C workspace-docker fetch sandbox-ws-clone
```

```bash
git --no-pager -C workspace-docker diff --stat baseline sandbox-ws-clone/workshop/task05
```

Expected result: The list of changed files

```bash
git -C workspace-docker status --short
```

Expected result: No output (the HOST working tree is unchanged)

Talking points: Fetch only moves commits; it doesn't run anything. Review the changes before you check them out or build them.

## 6. Wrap-up (21:45–22:00)

Return to slide 21.

## Fallback points

- If `sbx exec` doesn't respond for more than 15 seconds, check the status with `sbx ls`. If you can't fix the problem right away, skip to the same step in the backup video `demo-2`.
- If you still get 200 after you add the deny rule, show the policy log, and skip to Step 3 in the backup video.
- If the fetch fails or the commit is missing, skip to Step 5 in the backup video.
