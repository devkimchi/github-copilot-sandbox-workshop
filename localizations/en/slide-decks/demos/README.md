# Demo runbooks

These documents describe how to prepare and run the three demos in the [presentation](../../../../slide-decks/presentation.en.pptx) (AI coding agents: Three ways to limit the blast radius with sandboxes). Every command is a single line. Copy one code block at a time, and paste it as is.

## Documents

| Demo | Stage time | Setup | Runbook | Validation and recovery |
| --- | --- | --- | --- | --- |
| 1. GitHub Copilot local sandbox | 08:15–13:00 | [Setup](demo-1-setup.md) | [Runbook](demo-1-runbook.md) | [Validation and recovery](demo-1-validation-and-recovery.md) |
| 2. Docker Sandboxes | 16:45–22:00 | [Setup](demo-2-setup.md) | [Runbook](demo-2-runbook.md) | [Validation and recovery](demo-2-validation-and-recovery.md) |
| 3. Azure Container Apps sandbox | 25:45–31:00 | [Setup](demo-3-setup.md) | [Runbook](demo-3-runbook.md) | [Validation and recovery](demo-3-validation-and-recovery.md) |

## Conventions

- Each code block contains only one command line. The blocks have no comments, so you can paste them into zsh as is.
- Paste `bash` blocks into a terminal and `text` blocks into the Copilot input box.
- [A] and [B] in step titles indicate the terminal where you run the commands.
  - [A] HOST terminal: Run the hash, git, `sbx`, and `aca` commands from the demo repository root.
  - [B] Copilot terminal: Run Copilot CLI from the demo repository root. You use this terminal only in Demo 1.
- Replace `<...>` with the actual value before you paste a command. The commands you use on stage have no placeholders.
- These documents include no commands that print token values on screen.
- The expected results are based on the 2026-12-07 rehearsal records in this repository's [instructor guide](../../docs/instructor-guide.md). After the presentation rehearsal, replace the values marked "Confirm ... in the rehearsal" with the actual output.

## Common setup

Run these steps once, no later than the day before the presentation. The workshop rehearsal environment is macOS 27.2.1 arm64 with zsh.

What you need:

- Tools: git, gh, Node.js 24, Copilot CLI (rehearsed with 1.0.121), sbx (rehearsed with v0.55.0), Azure CLI (rehearsed with 2.94.0), and aca (rehearsed with 1.0.0-preview.4)
- Accounts: a GitHub account that can use Copilot, a Docker account, and an Azure subscription that can cover the costs
- Demo-only fine-grained PAT: the `Copilot Requests` permission and a short expiration

1. [A] Create a private demo repository from the workshop template and clone it.

   ```bash
   gh repo create sandbox-demo --template devkimchi/github-copilot-sandbox-workshop --private --clone
   ```

2. [A] Go to the demo repository root. Run all later commands from this location.

   ```bash
   cd sandbox-demo
   ```

3. [A] Extract the Tailspin Toys app at the pinned commit to `workspace`.

   ```bash
   ./scripts/download-sample.sh workspace
   ```

4. [A] Create the evidence folders and a dummy `.env`. The preparation scripts for Demos 2 and 3 check for them.

   ```bash
   ./scripts/prepare-lab-files.sh
   ```

5. Work through the setup document for each demo in order: [Demo 1](demo-1-setup.md), [Demo 2](demo-2-setup.md), and [Demo 3](demo-3-setup.md).

6. (Optional) Shorten the shell prompt in the [A] and [B] terminals. The change applies only to the current terminal.

   ```bash
   PROMPT='%1~ %# '
   ```

## Final check before the presentation

Run these checks from the demo repository root 10 minutes before the presentation.

- [A] Check that the canary file contains `before`.

  ```bash
  cat ~/sandbox-canary/write.txt
  ```

- [A] Check that `ws-clone` is running.

  ```bash
  sbx ls
  ```

- [A] Check that both ACA sandboxes are `Running`. If they're stopped, run the resume commands in [Demo 3 validation and recovery](demo-3-validation-and-recovery.md#reset-between-rehearsals).

  ```bash
  aca sandbox get -l name=ws-aca
  ```

  ```bash
  aca sandbox get -l name=ws-aca-open
  ```

- Check the backup network (tethering), power, muted notifications, terminal font size, and the location of the backup videos.

## Cue sheet

| Time | Slide | Action |
| --- | --- | --- |
| 08:00 | 13. Demo 1 intro | Get ready to switch to the [B] terminal |
| 08:15 | 14. Demo 1 commands | [Demo 1 runbook](demo-1-runbook.md), Step 1 |
| 09:30 | 14 | Step 2, `--sandbox` |
| 11:00 | 14 | Step 3, read-only access |
| 12:30 | 14 | Wrap-up (Step 4 if you're ahead of schedule) |
| 13:00 | 15. Demo 1 wrap-up | Return to the slides |
| 16:30 | 19. Demo 2 intro | Get ready to switch to the [A] terminal |
| 16:45 | 20. Demo 2 commands | [Demo 2 runbook](demo-2-runbook.md), Step 1 |
| 18:00 | 20 | Step 3, network |
| 20:15 | 20 | Step 5, retrieve results |
| 22:00 | 21. Demo 2 wrap-up | Return to the slides |
| 25:30 | 25. Demo 3 intro | Get ready to switch to the [A] terminal |
| 25:45 | 26. Demo 3 commands | [Demo 3 runbook](demo-3-runbook.md), Step 1 |
| 27:15 | 26 | Step 3, allowlist |
| 29:05 | 26 | Step 5, stop and resume |
| 31:00 | 27. Demo 3 wrap-up | Return to the slides |

## Backup videos

- During the rehearsal, record the screen for each demo. Example file names: `demo-1.mp4`, `demo-2.mp4`, `demo-3.mp4`
- If a situation listed under "Fallback points" in a runbook occurs, skip to the same step in the video.
- Check that no tokens, subscription IDs, or personal information appear in the videos.
