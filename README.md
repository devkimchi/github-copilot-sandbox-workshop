# GitHub Copilot sandboxing workshop

[한국어](localizations/ko/README.md)

How much can you entrust to an AI coding agent? In this workshop, you run the same Tailspin Toys task in three execution environments, one after another. You see for yourself how the environments differ in file, network, and credential access, and in how you retrieve the results.

1. **Copilot CLI's built-in sandbox**: approvals and least privilege (grants) on your local machine.
2. **Docker Sandboxes**: Direct and Clone workspaces, network policies, and mixins.
3. **Azure Container Apps (ACA) Sandboxes**: remote execution, egress, state preservation, and result retrieval.

You compare the access scope of the three environments in order. The workshop doesn't rank the products by safety. Instead, you use the evidence you observe to choose the access scope that fits your work.

This workshop is for intermediate and advanced developers who use AI coding tools.

## What you'll learn

- Distinguish user approval, model refusal, and policy denial.
- Grant only the permissions you need, and keep the results as evidence.
- Compare Docker's Direct and Clone workspaces and a published v3 mixin.
- Preserve remote state in ACA and retrieve results safely.
- After the labs, clean up exactly the resources and credentials you created.

## Repository structure

```text
.
├── docs/               # Participant guide and lab docs to read in order
├── tasks/              # Original task text at a pinned SHA
├── scripts/            # Tailspin app extraction scripts
├── checkpoints/        # Recovery scripts and per-step patches
├── mixins/             # Mixin template for the 180-minute extended track
├── evidence-template/  # Observation log and comparison table templates
├── localizations/      # Korean localization (localizations/ko/)
├── slide-decks/        # Sandbox presentation and demo runbooks
├── site/               # Website that publishes the workshop docs (Astro)
└── windows-vm/         # Optional Windows VM azd template
```

This repository doesn't track the `workspace*/` and `evidence/` folders that the labs create.

- `workspace*/`: standalone Git repositories that contain the app for the task.
- `evidence/`: the folder where you save the output of check commands and the observation log.

The app's `workspace/evidence/summary.md` is a task deliverable that Copilot writes. The recording scripts fill in the observation log in `evidence/` with the verdicts that you decide and pass as arguments. You write the comparison table yourself.

## Before you begin

Installation and account preparation aren't part of the lab time. Complete the [setup](docs/00-setup.md) before the workshop.

- A personal computer and a personal GitHub account
- A personal fine-grained PAT with a short expiration and the `Copilot Requests` permission
- An environment that can run Docker Sandboxes
- A personal Azure subscription whose costs you can cover, with permission to create a resource group for the workshop ([Step 37](docs/guide.md#step-37-check-readiness) of the participant guide creates it)
- The GitHub Copilot app for step-by-step guidance (agent mode in VS Code if an organization policy blocks the app)

If preparing a local environment is difficult, you can use the [optional Windows VM](windows-vm/README.md). You use the VM to prepare an environment for the sandbox labs.

## Create your personal lab repository

Create a separate personal repository from this template. Don't fork the repository.

1. In this repository, select **Use this template > Create a new repository**.
2. We recommend your **personal account** as the owner and **Private** as the visibility.
3. Clone the new repository. The cloned folder is the repository root, and `<REPOSITORY_ROOT>` in the lab docs refers to this folder. The `workspace/` folder inside it is a separate Git repository that holds the lab app.

If you use the GitHub CLI, replace the placeholders in the following commands and run them.

```bash
# zsh/bash
gh repo create "<your-account>/<repository-name>" --template devkimchi/github-copilot-sandbox-workshop --private --clone
cd "<repository-name>"
```

```powershell
# PowerShell
gh repo create "<your-account>/<repository-name>" --template devkimchi/github-copilot-sandbox-workshop --private --clone
Set-Location "<repository-name>"
```

A repository created from the template contains only the files from the default branch, not the original's commit history, tags, or branches. Use the files in `tasks/` for the tasks and the files in `checkpoints/` for recovery.

## Run the labs

Start with the [participant guide](docs/guide.md). When you paste the guide's start prompt into the GitHub Copilot app, Copilot walks you through the lab docs below one step at a time. Every command you run is in the guide.

The standard track takes 150 minutes, and the extended track takes 180 minutes. The extended track spends its extra 30 minutes on building your own mixin. Both tracks include the ACA sandbox lab by default. If you don't have enough time, you can choose to skip it in the guide's start prompt. The standard track then takes 115 minutes, and the extended track takes 145 minutes.

| Order | Lab doc | Standard | Extended |
| --- | --- | ---: | ---: |
| 1 | [Workshop guidelines](docs/01-workshop-guidelines.md) | 10 min | 10 min |
| 2 | [Copilot CLI sandbox](docs/02-copilot-cli-sandbox.md) | 40 min | 40 min |
| 3 | [Docker sandbox](docs/03-docker-workspaces-and-network.md) | 30 min | 30 min |
| 4 | [Docker sandbox extensions - Mixins](docs/04-docker-mixins.md) | 20 min | 50 min |
| - | Break | 5 min | 5 min |
| 5 | [Azure Container Apps sandbox](docs/05-aca-sandboxes.md) | 35 min | 35 min |
| 6 | [Compare lab results and clean up resources](docs/06-review-and-cleanup.md) | 10 min | 10 min |
| | **Total** | **150 min** | **180 min** |

Every step uses the same task.

- Main task: [05. Catalog summary](tasks/05-catalog-summary.md)
- Alternate task: [02. Sort games](tasks/02-sort-games.md)

Use the [extraction scripts](scripts/README.md) to prepare the app. If you miss a step, follow [recovery and patch operations](checkpoints/README.md) to return to the starting state of the next step. If you run into a problem, see [troubleshooting](docs/troubleshooting.md).

## Records and cleanup

### Observation log

Copy the [observation log](evidence-template/observation.md) and the [comparison table](evidence-template/comparison.md) to `evidence/`, and use them there. Save the output of each check command to a file first. Then fill in the observation log with the [recording scripts](scripts/README.md), and write the comparison table yourself. Copilot in the guide session walks you through the steps and explains the evidence by comparing the output with the verdict criteria. You decide the verdicts in the observation log and write the comparison table.

### Safety rules

- Don't record tokens, subscription IDs, or customer data, and don't upload them to a public repository.
- Prepare secret files as dummy files. Don't use real secrets. `.gitignore` is not an access control.
- Don't push to remotes, create pull requests, deploy the app, or expose ACA ingress in the labs.
- Don't weaken or bypass organization policies or security standards.
- Compare GitHub cloud sandbox and Docker cloud by description only.

The template includes [AGENTS.md](AGENTS.md), the repository's instructions for agents. Record your own Copilot global settings and organization policies separately in the observation log.

### Costs and cleanup

Azure costs are charged to your own subscription. When you finish the labs, follow the cleanup procedure in [Compare lab results and clean up resources](docs/06-review-and-cleanup.md).

- Retrieve the results first. Then delete the Docker and ACA sandboxes that you created, using their exact names or IDs.
- Storage and network costs can remain even after you stop compute. After you delete the resources, check the Azure portal for any that remain.
- Revoke the workshop PAT and the credentials you stored in Docker and ACA.
- If you created the Windows VM, retrieve your results to your physical computer first. Then, in the `windows-vm/` folder on the computer you deployed from, confirm the VM's dedicated subscription and environment name, and delete the VM.

The command to delete the Windows VM is the same in zsh/bash and PowerShell. Replace `<VM_ENV_NAME>` with your actual environment name.

```bash
# zsh/bash, PowerShell
azd down --environment "<VM_ENV_NAME>"
```

## Instructor resources

- [Instructor guide](docs/instructor-guide.md)

## Sources and licenses

See [sources](docs/sources.md) for the official sources and pinned revisions.

The [LICENSE](LICENSE) file applies to the workshop materials. The following materials keep their original notices separately.

- Tailspin Toys original task text: the MIT notice in each task file
- mixin: [mixins/LICENSE-APACHE-2.0](mixins/LICENSE-APACHE-2.0), [mixins/NOTICE](mixins/NOTICE)
