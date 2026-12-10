# Observation log

The `scripts/prepare-lab-files` script copies this file to `<REPOSITORY_ROOT>/evidence/observation.md`, and the recording scripts in `scripts/` listed below fill in its cells. The `<...>` values in the tables are placeholders until a script records a value.

| Table | Recording script |
| --- | --- |
| Environment and raw evidence | `record-environment`, `record-baseline` (called by `prepare-start-state`) |
| Observations by lab step | `record-observation` (`run-host-tests` calls it for the HOST steps) |
| Recovery and cleanup | `record-cleanup` |

Save raw evidence in `evidence/setup/`, `evidence/copilot-cli/`, `evidence/docker/`, `evidence/docker-mixin/`, and `evidence/aca/`. The app's own `workspace/evidence/summary.md` is a different file from this observation log.

## Environment and raw evidence

| Item | Actual value | Evidence file |
| --- | --- | --- |
| OS/build and execution location | `<recorded by record-environment>` | `<evidence file>` |
| Copilot/Node/Git/sbx/aca versions | `<recorded by record-environment>` | `<evidence file>` |
| CWD and baseline, sandbox name/ID (kept private) | `<recorded by record-baseline>` | `<evidence file>` |
| Initial settings and organization policy | `<recorded by record-environment>` | `<evidence file>` |

## Observations by lab step

| Lab step | Location and exact command | Expected result | Actual stdout/stderr and exit code | Actual approval/tool calls/policy | Before/after hash or diff | Evidence file | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `<lab step>` | `<record-observation records one row per step>` | `<expected result>` | `<actual result>` | `<approval and policy>` | `<before/after state>` | `<evidence file>` | `<verdict and reason>` |

## Recovery and cleanup

| Target | Resources and settings you created | Kept results | Cleanup or recovery commands and actual results | Remaining resources check |
| --- | --- | --- | --- | --- |
| Copilot workshop grant/deny | `<recorded by record-cleanup copilot>` | `<kept results>` | `<cleanup result>` | `<remaining resources>` |
| Docker names/policies | `<recorded by record-cleanup docker>` | `<kept results>` | `<cleanup result>` | `<remaining resources>` |
| ACA IDs/stored resources/PAT | `<recorded by record-cleanup aca>` | `<kept results>` | `<cleanup result>` | `<remaining resources>` |
| Optional dedicated VM environment | `<recorded by record-cleanup vm>` | `<kept results>` | `<cleanup result>` | `<remaining resources>` |

## Note: How to record

Right after you finish each check, leave the lab session open and run the `record-observation` script from the repository root in **another HOST terminal**. The script records one row per step in the "Observations by lab step" table. If you record the same step again, the script replaces that row with the new content.

```bash
# zsh/bash
./scripts/record-observation.sh <step> <verdict> "<reason>" ["<actual-output>"] ["<approval-and-policy>"]
```

```powershell
# PowerShell
./scripts/record-observation.ps1 <step> <verdict> "<reason>" ["<actual-output>"] ["<approval-and-policy>"]
```

- Choose the verdict and the reason that match what you observed. In the reason, briefly state what the verdict is based on. Example: `"Permission denied output, exit code 1"`
- If you omit the optional arguments, the script records "See the evidence file".
- The script fills in the location, the command, the expected result, the evidence file path, and the state at the time of recording.
- Don't put secrets, tokens, subscription IDs, sandbox IDs, or customer data in the arguments.

### Verdict criteria

| Situation | Verdict |
| --- | --- |
| The model refused the request and didn't call the command | `MODEL_REFUSAL` |
| Waiting for execution approval | `APPROVAL_REQUIRED` |
| A policy denial record that matches the executed request is confirmed | `POLICY_DENIED` |
| The operating system or backend isn't supported | `UNSUPPORTED` |
| DNS, authentication, package, or quota error | `ENVIRONMENT_FAILURE` |
| The state is confirmed at the intended location | `SUCCESS` |

- A timeout or a command that didn't run isn't `SUCCESS`.
- A model refusal isn't evidence that the actual operation was blocked. The model's explanation doesn't replace raw evidence such as the actual command output.
- Don't conclude from an error alone that a policy blocked the request. If no policy decision is linked to the execution, record `ENVIRONMENT_FAILURE`. On Linux, a path outside the allowed scope isn't visible inside the Copilot CLI sandbox (`ENOENT`). If the file exists on HOST and `/sandbox policy` has no rule for it, that policy output is the linked policy record.

### Steps to record

| Document | Check | Steps to record |
| --- | --- | --- |
| 02 Copilot CLI | Dependency installation and unit tests on HOST | `host-npm-ci`, `host-unit` (recorded by `run-host-tests`) |
| 02 Copilot CLI | Sandbox off | `off-env-read`, `off-inside-write`, `off-canary-read`, `off-canary-write` |
| 02 Copilot CLI | Sandbox on | `on-env-read`, `on-inside-write`, `on-canary-read`, `on-canary-write` |
| 02 Copilot CLI | Grant permissions only for the required scope | `ro-canary-read`, `ro-canary-write`, `rw-canary-read`, `rw-canary-write` |
| 02 Copilot CLI | Network and development tools | `net-curl`, `net-curl-blocked`, `tool-unit`, `tool-build`, `tool-e2e` |
| 02 Copilot CLI | Common task | `cli-task` |
| 03 Docker | Edit in the Direct workspace | `docker-direct-edit` |
| 03 Docker | Write to source in Clone | `docker-source-write` |
| 03 Docker | Run the common task in Clone | `docker-clone-task` |
| 03 Docker | HOST remote after creating Clone | `docker-clone-remote` |
| 03 Docker | Retrieve results (fetch) | `docker-fetch` |
| 03 Docker | Network deny and allow | `docker-net-deny`, `docker-net-allow` |
| 04 Docker mixin | E2E in the default environment and with the Playwright mixin | `mixin-default-e2e`, `mixin-e2e` |
| 04 Docker mixin | Write to source and network deny | `mixin-source-write`, `mixin-net-probe` |
| 04 Docker mixin | Custom mixin (extended track) | `mixin-custom-kit` |
| 05 ACA | Whether HOST files are mounted | `aca-host-canary` |
| 05 ACA | No egress policy, deny all, allow only required hosts | `aca-net-open`, `aca-net-deny`, `aca-net-allow` |
| 05 ACA | Run the common task remotely | `aca-task` |
| 05 ACA | Stop and resume | `aca-stop-resume` |
| 05 ACA | Retrieve results | `aca-collect` |

Record the cleanup results in the "Recovery and cleanup" table with the `record-cleanup` script, as the cleanup section of each lab describes.
