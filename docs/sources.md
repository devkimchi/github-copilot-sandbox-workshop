# Sources

This document lists the pinned sources and the official product documentation that the lab materials are based on.

## Pinned sources

| Source | Revision and purpose |
| --- | --- |
| [Tailspin Toys](https://github.com/github-samples/tailspin-toys/tree/9cd9a450f923c7a084bd47d661877d82ff710826) | `9cd9a450f923c7a084bd47d661877d82ff710826`, app files, tasks 05 and 02, and the MIT notice |
| [appmod-box](https://github.com/justinyoo/agent-box/tree/18bd8c0ec534c02f83827a7d3917b590cb992ae0/appmod-box) | `18bd8c0ec534c02f83827a7d3917b590cb992ae0`, reference for the Windows VM, Bastion, NAT, and the per-user installation approach |
| [MOTD v3 example](https://github.com/docker/sandbox-kit-spec/blob/f852d816048374eb0fae706836e236ff3416c23f/examples/motd/motd.yaml) | `f852d816048374eb0fae706836e236ff3416c23f`, reference for the v3 mixin structure |

## Official product documentation

- Copilot: [usage](https://docs.github.com/en/copilot/how-tos/cloud-and-local-sandboxes/using-local-sandboxing), [settings](https://docs.github.com/en/copilot/how-tos/cloud-and-local-sandboxes/configuring-local-sandbox-settings), [policy enforcement and limitations](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/understanding-local-sandboxing), [CLI and authentication](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference), [session sharing](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/chronicle), [allowlist](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference).
- GitHub Copilot app and IDE: [app overview](https://docs.github.com/en/copilot/concepts/copilot-surfaces/github-copilot-app), [getting started with the app](https://docs.github.com/en/copilot/get-started/quickstart-copilot-app), [app sessions](https://docs.github.com/en/copilot/how-tos/github-copilot-app/agent-sessions), [IDE agent mode](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/use-copilot-agents/use-agent-mode).
- Docker: [installation](https://docs.docker.com/ai/sandboxes/install/), [security](https://docs.docker.com/ai/sandboxes/security/), [defaults](https://docs.docker.com/ai/sandboxes/security/defaults/), [usage](https://docs.docker.com/ai/sandboxes/usage/), [Git](https://docs.docker.com/ai/sandboxes/workflows/git/), [Copilot agent](https://docs.docker.com/ai/sandboxes/agents/copilot/), [using v3 kits](https://docs.docker.com/ai/sandboxes/customize/use-kits/), [authoring mixins](https://docs.docker.com/ai/sandboxes/customize/author/tool-mixins/), [network](https://docs.docker.com/ai/governance/local/network-rules/), [Copilot workload](https://hub.docker.com/r/sbx/copilot), [Playwright mixin](https://hub.docker.com/r/sbx/playwright), [mise mixin](https://hub.docker.com/r/sbx/mise).
- ACA: [overview](https://learn.microsoft.com/azure/container-apps/sandboxes-overview), [CLI installation](https://sandboxes.azure.com/docs/sandboxes/quickstart/setup-cli), [groups and RBAC](https://sandboxes.azure.com/docs/sandboxes/sandbox-groups), [egress](https://sandboxes.azure.com/docs/sandboxes/sandbox/egress), [lifecycle](https://sandboxes.azure.com/docs/sandboxes/sandbox/lifecycle), [credential](https://sandboxes.azure.com/docs/sandboxes/credentials), [files](https://sandboxes.azure.com/docs/sandboxes/sandbox/files), [identity](https://sandboxes.azure.com/docs/sandboxes/identity), [quota](https://sandboxes.azure.com/docs/sandboxes/limits), [regions](https://sandboxes.azure.com/docs/sandboxes/regions), [images](https://sandboxes.azure.com/docs/sandboxes/disk-images), [ingress](https://sandboxes.azure.com/docs/sandboxes/sandbox/ports).
- Azure Developer CLI: [`--no-prompt` and `AZD_NON_INTERACTIVE`](https://learn.microsoft.com/azure/developer/azure-developer-cli/reference).
- Windows VM: [nested virtualization](https://learn.microsoft.com/windows-server/virtualization/hyper-v/enable-nested-virtualization).
