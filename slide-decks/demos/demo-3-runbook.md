# Demo 3 runbook: Azure Container Apps sandbox (25:45–31:00)

## What to show

- Without an egress policy, every request goes out.
- With a default of Deny and an allowlist, requests go out only to the allowed hosts.
- If a request sent without a token gets 200, the authentication information was injected outside the sandbox.
- HOST files aren't in the remote sandbox, and remote files remain even after you stop and resume the sandbox.

## Screen layout

Use one large [A] HOST terminal. Start it from the demo repository root.

## 1. Check the status (25:45–26:15)

```bash
aca sandbox get -l name=ws-aca
```

Expected result: `Running`

Talking points: This is a microVM in Azure. My machine only sends commands.

## 2. The sandbox without a policy (26:15–27:15)

In `ws-aca-open`, which has neither a credential nor an egress policy, send requests to four URLs without a token.

```bash
./scripts/check-aca-egress.sh open
```

Expected results (workshop rehearsal):

- `example.com`, `github.com`: `HTTP 200`
- `api.github.com/user`: `HTTP 401`
- Copilot API: `missing required Authorization header`

Talking points: Without a policy, everything goes out. There's no credential, so no authentication information is attached either.

## 3. Default Deny and an allowlist (27:15–28:45)

Show the policy applied to `ws-aca`.

```bash
aca sandbox egress show -l name=ws-aca
```

Expected result: Deny as the default action, the list of allowed hosts, and Deny for `example.com`

Send requests to the same four URLs. The script waits 10 seconds before it checks. While it waits, explain that the rules are compared in order from the top and the first matching rule applies.

```bash
./scripts/check-aca-egress.sh allow
```

Expected results (workshop rehearsal):

- `example.com`: Blocked. In the decision log, it matches the deny rule that you added yourself.
- `github.com`, `api.github.com/user`: `HTTP 200`
- Copilot API: `missing required Copilot-Integration-Id header` (HTTP 400)
- `matchedRule` in the decision log: `Copilot` for the GitHub and Copilot hosts
- Token-related environment variable names: `COPILOT_GITHUB_TOKEN`. In the workshop rehearsal, its value was a placeholder, not a PAT.

Talking points: A request sent without a token got 200. The egress proxy outside the sandbox injects the authentication information. Attaching a credential adds a `Copilot` rule that allows the GitHub and Copilot hosts.

## 4. HOST files aren't in the remote sandbox (28:45–29:05)

Check that the HOST canary file exists on HOST, and then check whether the same path exists in the remote sandbox. `$HOME` expands on HOST.

```bash
test -e ~/sandbox-canary/read.txt; echo exit=$?
aca sandbox exec -l name=ws-aca -c "test -e '$HOME/sandbox-canary/read.txt'; echo exit=\$?"
```

Expected results: `exit=0` on HOST, and `exit=1` in the remote sandbox

Talking points: The policy didn't block this. The HOST files don't exist in the remote sandbox at all. HOST folders aren't mounted.

## 5. Stop and resume (29:05–30:35)

Check the hash of the result file.

```bash
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md'
```

Stop the sandbox. Wait until the state transition finishes.

```bash
aca sandbox stop -l name=ws-aca
```

Expected result: About 14 seconds (workshop rehearsal)

```bash
aca sandbox get -l name=ws-aca
```

Expected result: `Stopped`

Talking points: In the stopped state, the sandbox doesn't incur CPU and memory costs.

Resume the same sandbox.

```bash
aca sandbox resume -l name=ws-aca
```

Expected result: About 1 second (workshop rehearsal)

```bash
aca sandbox exec -l name=ws-aca -c 'sha256sum /home/aca-workshop/workspace/evidence/summary.md'
```

Expected result: The same hash as before the stop

Talking points: The state persists. Persistent state means that the data persists too, so you must manage its lifecycle and deletion.

## 6. Retrieve the results (30:35–31:00)

```bash
aca sandbox fs cat -l name=ws-aca --path /home/aca-workshop/workspace/evidence/summary.md | head -n 15
```

Talking points: What you bring to HOST is text for review. Don't run it as is.

Return to slide 27.

## Fallback points

- If `check-aca-egress.sh` runs for more than 30 seconds without finishing, skip to the same step in the backup video `demo-3`.
- If the stop or resume doesn't finish, skip to Step 5 in the backup video. Don't repeat the same command before the state transition finishes.
- If only part of the decision log appears, explain the results with the response codes in the output, and check the decision log again after the presentation.
