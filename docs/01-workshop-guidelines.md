# 1. Workshop guidelines

This document describes the common guidelines for the lab docs that follow, 02 through 05. Before the labs, review the safety rules and execution locations, and learn the criteria that distinguish execution approval, model refusal, and policy denial. You don't create resources or change settings in this document.

## Before the labs

Use only workshop data. Don't delete real credentials, SSH keys, company `.env` files, or customer data. Instead, choose a separate workshop folder that never contained such data. Record your global settings, organization policies, and existing grants first.

## Where to run

In the labs that follow, these labels show where to run each command.

- **HOST**: your personal computer or the lab Windows VM
- **COPILOT CLI**: a session in Copilot CLI's built-in sandbox that runs on HOST, and its tools
- **DOCKER VM**: inside the local Linux microVM
- **ACA REMOTE**: the remote shell of the Azure microVM

Run `sbx` and `aca`, the control commands for Docker sandboxes and ACA, on HOST.

## Comparison by environment

| Item | Copilot CLI sandbox | Docker sandbox | ACA sandbox |
| --- | --- | --- | --- |
| Where Copilot work runs | HOST | Local Linux microVM | Azure microVM |
| Isolation and access restrictions | Per-tool OS sandbox and the CLI's internal policy checks | A VM with its own kernel, plus sharing and proxy policies | Remote VM, RBAC, and egress |
| File access | Follows the effective path grants | Direct sharing or Clone | Uses remote files; HOST isn't mounted automatically |
| Network settings | `outbound` ON by default; `local-network` OFF by default in the official documentation, but can be ON even with empty personal settings. On Windows, sandboxed commands don't start while it's OFF | A combination of presets, kits, and personal and organization policies | Outbound traffic is unrestricted without a policy |
| Work results | Stay on HOST | Direct applies changes to HOST immediately; Clone needs separate retrieval | Retrieved separately, for example with the file API |

## Approvals and policy denials

Even if you auto-approve Copilot's actions with `--yolo` or `--allow-all`, the sandbox's file and network access restrictions still apply separately.

## Failure causes and recovery

Don't conclude from an HTTP or DNS error alone that a request was blocked by policy. If no policy record is linked to the execution, leave the cause undetermined. Don't bypass policies or grant full permissions to confirm or resolve a block.

## Next labs

In the next labs, you apply these guidelines and compare the results.

1. Compare the [Copilot CLI sandbox](02-copilot-cli-sandbox.md) in three states: off, on, and with least privilege granted.
2. Explore the Direct and Clone sharing modes and the network policies of the [Docker sandbox](03-docker-workspaces-and-network.md).
3. In [Docker sandbox extensions - Mixins](04-docker-mixins.md), add tools with a mixin and check whether the access restrictions change.
4. In the [Azure Container Apps sandbox](05-aca-sandboxes.md), check remote files and the network, and explore stopping and resuming the sandbox and retrieving the results.
