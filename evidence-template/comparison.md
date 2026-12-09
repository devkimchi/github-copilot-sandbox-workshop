# Access scope comparison

In the "Prepare the comparison table" step of [Compare lab results and clean up resources](../docs/06-review-and-cleanup.md), copy this file to `evidence/comparison.md` and fill it in **yourself**. In each cell, write what you observed, and cite a step name from `evidence/observation.md` or a raw evidence file in `evidence/` as the evidence. You can ask Copilot to summarize the raw evidence, but verify the verdicts and their links to the evidence yourself. If no lab step checks a cell (for example, network or model authentication in Docker Direct), write `Not covered by the labs` instead of leaving it empty. Don't record the comparison as a GitHub issue.

| Comparison item | Copilot built-in sandbox | Docker Direct | Docker Clone/mixin | ACA |
| --- | --- | --- | --- | --- |
| Where the CLI and the shell run | Fill in | Fill in | Fill in | Fill in |
| Reads and writes inside the workspace | Fill in | Fill in | Fill in | Fill in |
| Access to HOST canary files or source | Fill in | Fill in | Fill in | Fill in |
| Difference between actual approvals and policy enforcement | Fill in | Fill in | Fill in | Fill in |
| Model authentication and Git/gh authentication | Fill in | Fill in | Fill in | Fill in |
| Network requests/decisions and limitations | Fill in | Fill in | Fill in | Fill in |
| npm/unit/build/E2E and tool requirements | Fill in | Fill in | Fill in | Fill in |
| HOST changes and result retrieval | Fill in | Fill in | Fill in | Fill in |
| State preservation and resources left after deletion | Fill in | Fill in | Fill in | Fill in |
| Evidence files | Fill in | Fill in | Fill in | Fill in |

## Sentences to complete with evidence

| Sentence | Your explanation | Command output/state/policy evidence |
| --- | --- | --- |
| The approval was granted, but access restrictions blocked the operation. | Fill in | Fill in |
| Some files are readable even when the sandbox is on. | Fill in | Fill in |
| Docker Direct changes HOST files. | Fill in | Fill in |
| You retrieve Docker Clone results explicitly. | Fill in | Fill in |
| A mixin adds tools together with the permissions they require. | Fill in | Fill in |
| ACA's remote isolation and state preservation are separate features. | Fill in | Fill in |

## Limitations and next choices

Write down the items you didn't run yourself, the limitations of each OS, and what your observations can't prove. Don't rank the environments by safety. Instead, explain the access scope that fits your work and the least privilege it needs.
