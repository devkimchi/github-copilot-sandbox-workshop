# Demo 1 setup: GitHub Copilot local sandbox

Run these steps once before the presentation. Run every command from the demo repository root.

## What you need

- macOS 15 or later. The local sandbox uses Seatbelt on macOS.
- Signed in to Copilot CLI
- Completed Steps 1–4 of [Common setup](README.md#common-setup)

## 1. Create the canary files [A]

Create `~/sandbox-canary/read.txt` and `write.txt` outside the working folder (`workspace`). If the folder already exists and is empty, the script uses it as is. Otherwise, the script moves the existing path to `sandbox-canary.backup-<timestamp>` and then creates the folder again. If the script prints the path of a backup, write it down. The backup holds what was in that folder before the demo. Move it back to `~/sandbox-canary` after you [clean up after the presentation](demo-1-validation-and-recovery.md#clean-up-after-the-presentation).

```bash
./scripts/prepare-start-state.sh
```

```bash
cat ~/sandbox-canary/read.txt ~/sandbox-canary/write.txt
```

Expected result: `WORKSHOP_CANARY=not-a-secret`, `before`

## 2. Back up your Copilot personal settings [A]

Rules that you save in `/sandbox config` during the demo stay in your personal settings (`~/.copilot/settings.json`). Back up the file so that you can restore it after the presentation.

```bash
ls -l ~/.copilot/settings.json
```

If the file exists, back it up. If you get an error that the file doesn't exist, skip the following command. After the presentation, delete the rules that you added in `/sandbox config` yourself.

```bash
cp ~/.copilot/settings.json ~/.copilot/settings.json.demo-backup
```

## 3. Handle the first-run prompts in advance [B]

Before you go on stage, handle the prompts that appear on the first run.

```bash
copilot -C workspace --sandbox
```

- "Confirm folder trust": Select the option that remembers this folder. This folder is only for the demo, so remember it to keep Copilot from asking again on stage.
- "Install the proxy certificate authority?": Press the Down Arrow key to select **Continue without installing**, and then press Enter. Installing the certificate changes the operating system's certificate trust settings.

Check the sandbox status.

```text
/sandbox status
```

Open `/sandbox config`, and check that no rules remain in your personal settings. If earlier rules appear in **User-configured paths** on the **Filesystem** tab or in **Host rules** on the **Network** tab, select each one, press `x` to delete it, and then press Esc to close the settings.

```text
/sandbox config
```

- Leave **Allow sandbox bypass** on the **General** tab turned on. In the demo, you show the bypass approval prompt and decline it.
- Write down the value of **Allow local network** on the **Network** tab. In the workshop's macOS rehearsal, it was on even though the personal settings were empty.

Close the session.

```text
/exit
```

## 4. Rehearse

1. Record the screen while you run the [Demo 1 runbook](demo-1-runbook.md) from start to finish.
2. Return to the starting state with [Reset between rehearsals](demo-1-validation-and-recovery.md#reset-between-rehearsals).
3. Update the expected results in the runbook with the actual results for the items below.

## What to check in the rehearsal

- Whether the bypass approval prompt appears when you use `--allow-all` and `--sandbox` together, and its wording and options
- The error message when the shell's `echo` is blocked. For the node commands in the workshop, it was `EPERM: operation not permitted`.
- Whether `--allow-all` skips the URL access approval prompt (Step 4, optional)
- Whether the CA installation prompt appears again in every session
- The actual time that each step takes
