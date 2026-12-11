# Instructor guide

This guide sets the standards for running the workshop, preparing for it, and distributing the materials.

## Running the workshop

Installation and Azure preparation are pre-workshop assignments. The 150-minute schedule allocates 10 minutes to approvals and access scope, 10 to the baseline, 30 to Copilot, 30 to Docker, 20 to mixins, 5 to a break, 35 to ACA, and 10 to comparison and cleanup. The 180-minute schedule adds only 30 minutes for building a custom mixin. If time is short, you can tell participants to choose in the start prompt to skip the ACA lab (35 minutes). In that case, the standard track takes 115 minutes and the extended track takes 145 minutes. In Chapter 6, participants skip the ACA checks and cleanup, and they note in the comparison table that they didn't run the ACA lab.

| Segment | Time limits and moving on |
| --- | --- |
| baseline | Classify general environment failures within 10 min. If something is unsupported, use an approved alternative environment or records from an actual rehearsal |
| Copilot | OFF 5, ON 8, least-privilege grant 6, network and tools 6, explanation and recovery 5 min. Prioritize comparing the same probes over finishing the feature implementation |
| Docker | Preparation 5, Direct 5, Clone task and result retrieval 12, network 8 min. Don't delete the sandbox before retrieving the results |
| mixin | 20 min in the standard track; only the extended track adds 30 min. Keep version mismatches separate from browser downloads |
| ACA | Preparation 5, creation 6, three egress stages 7, task 6, stop and resume 7, retrieval 4 min. Wait until state transitions finish |
| Comparison and cleanup | Finish running the observation log recording scripts, write the comparison table by hand, delete exactly the right resources, and check for remaining costs |

Use task 05 as the main task. If you choose the alternate task 02, use it in all three environments. The workshop doesn't include task 01 (search), a full app modernization run, PRs or app deployment, or in-depth ACA ingress and memory restoration.

If a segment runs over time, follow [checkpoint operations](../checkpoints/README.md). If there's no patch for that point, move to the clean workspace of the next module and record the step as not run. Don't present results of work that wasn't actually done as evidence of success.

## Records and feedback

Participants save command output to files. They fill in the [observation log](../evidence-template/observation.md) with the recording scripts and fill in the [comparison table](../evidence-template/comparison.md) by hand. Participants decide the verdicts and reasons in the observation log and pass them as script arguments. They don't create GitHub issues or use Copilot to decide the verdicts in the tables automatically. Participants open a guide session in the GitHub Copilot app with the start prompt in the [participant guide](guide.md). The guide session walks participants through the steps without running commands, and it explains the evidence by comparing the output that participants paste with the verdict criteria. In the comparison step, participants ask for summaries only of raw evidence with secrets removed.

Keep model refusals, pending approvals, policy denials, unsupported cases, general errors, and successes separate. Don't teach `.env` files or ignore rules as a means of access control. If results differ, first check the execution location, the actual tool, the effective policy, and the command output.

## Before the workshop

- Confirm separate approval for resources, permissions, costs, and model calls.
- The workshop was last run from start to finish on macOS on 2026-12-09, and on Windows and in WSL Ubuntu (as a regular user with sudo) on 2026-12-10. Native Linux and the optional Windows VM path weren't run, so check them before you offer them to participants.
- Shortly before the workshop, check Steps 13–15, 31, and 44 again with the latest Copilot CLI. These steps depend on the Copilot CLI screens, the `latest` Playwright mixin, the `sbx/copilot:latest` agent image of Docker Sandboxes, and the `copilot` image in ACA, which can change without notice.
- Run the workshop from start to finish on the actual venue network. When `sbx/copilot:latest` changes, each computer downloads about 1.3 GB again.

## Distributing materials

Participants create their own repositories from the template. Don't require a fork, and don't ask participants to push to the template remote.

Create checkpoint patches only from verified app results, following the [checkpoint procedure](../checkpoints/README.md), and distribute them as files in the template's `checkpoints/`.

The Astro site in `site/` builds the website from `README.md`, `docs/guide.md`, the lab docs (`docs/00-setup.md` through `docs/06-review-and-cleanup.md`), `docs/troubleshooting.md`, and this guide on the default branch. The website is published to GitHub Pages. The English documents at the repository root are published at the root URL, and the Korean translations in `localizations/ko/` are published under `/ko/`. When changes are merged into the default branch, `.github/workflows/site.yml` runs the build and deployment, so a merge into the default branch is a public release. In repositories created from the template, this workflow skips its jobs.
