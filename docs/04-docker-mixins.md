# Docker sandbox extensions - Mixins

## Goals

In the [Docker sandbox](03-docker-workspaces-and-network.md) lab, you used the `sbx/mise` mixin once to install Node. This lab takes a closer look at what a mixin adds. Compare the tools, allowed hosts, and E2E test results of `ws-clone` (the default environment), which has only the mise mixin, with those of a new sandbox that has the Playwright mixin. Check whether the restriction on writes to source and the network rules still apply after you add tools with a mixin. In the extended track, build your own mixin and apply it to a new sandbox.

## Where to run

Run all commands from the repository root on **HOST**. To run a command inside the sandbox, send it from HOST to the **DOCKER VM** with `sbx exec`, and save the output to `evidence/docker-mixin` on HOST.

When the commands differ by shell, they appear in separate zsh/bash and PowerShell blocks. When they're the same, they appear in a single block.

## Prepare the lab and record the starting state

### Check readiness

This lab uses the `ws-clone` sandbox and the `workspace-docker` folder that you created in the [Docker sandbox](03-docker-workspaces-and-network.md) lab. Confirm that `ws-clone` is in the list.

```bash
# zsh/bash, PowerShell
sbx ls
```

A mixin is a v3 kit that adds tools to an existing workload, together with the access permissions that those tools require. If you reopen a sandbox that you already created, it uses the same kit as when you first created it. For this reason, you create a sandbox with a new name for each mixin.

The `sbx/mise` mixin that you added to `ws-clone` in the Docker sandbox lab is the first example. This mixin installs the mise CLI and configures the bash shell to find the tools that you install with mise. It doesn't preinstall the tools themselves, such as Node, so in the previous lab you installed Node yourself with `mise use -g node@24`. Its kit policy also declares four allowed GitHub hosts (`api.github.com`, `github.com`, `objects.githubusercontent.com`, and `release-assets.githubusercontent.com`), but the `balanced` global policy from [Check readiness](03-docker-workspaces-and-network.md#check-readiness) in the Docker sandbox lab already allows these hosts for every sandbox. The Playwright mixin that you add in this lab installs Playwright and the browsers, plus Node if Node isn't present. It also installs the system libraries that Chromium needs, and its kit policy declares the browser download hosts.

### Prepare the evidence folder and starting state

Run the following script from the repository root on HOST. The script performs these actions in order and prints the results.

1. If a `ws-mixin` or `ws-custom` sandbox already exists, it fails without creating anything.
2. It creates the `evidence/docker-mixin` folder. If the folder already exists, it leaves it as is.
3. It reads the Playwright package versions from `workspace-docker/package-lock.json` and saves them to `playwright-version.txt`.
4. Before you add a mixin, it saves the current policy rules (`sbx policy ls`) to `policy-before.txt`.
5. If `ws-clone` doesn't exist, it prints a warning.

```bash
# zsh/bash
./scripts/prepare-mixin-lab.sh
```

```powershell
# PowerShell
./scripts/prepare-mixin-lab.ps1
```

The version of the three packages in `playwright-version.txt` (1.65.0) is the Playwright version that the app uses. The versions of Playwright and the browsers that the mixin installs can differ from it, so you also check them in the E2E steps.

From here on, record the result of each step with the `record-observation` command given in its section. For the arguments and verdict criteria, see the "Note: How to record" section of `evidence/observation.md`.

## Compare the default and mixin environments

Use `ws-clone`, which has only the mise mixin, as the default environment, and run the E2E tests in it. Then check the same tests and the access restrictions in `ws-mixin`, which has the Playwright mixin.

### Run E2E tests in the default environment

`ws-clone` has only the Node that you installed with mise in the previous lab. The lab commands didn't install the Playwright browsers. Even if Copilot downloaded a browser into the project folder (for example, under `node_modules/.cache`) during the common task, `npm run test:e2e` here looks for the browsers in Playwright's default location, so it doesn't use that browser. Run the E2E tests and check whether they fail because browsers or system libraries are missing. The tests use the Node that you installed with mise, so run them with `bash -c`.

```bash
# zsh/bash
sbx exec ws-clone bash -c 'npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/default-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-clone bash -c 'npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/default-e2e.txt
```

`ws-clone` contains the commit from the common task, so it can have more E2E tests than `ws-mixin`, which you create in the next section from `main` of `workspace-docker` on HOST. When you compare the two environments, compare the browser errors and the `exit=` values, not the number of tests. The E2E output in this section and the next can also contain many `Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.` lines. They don't affect the result, so ignore them.

If the output shows `npx: not found`, Node is missing. In the reason for `ENVIRONMENT_FAILURE`, record this as a cause separate from missing browsers.

Record the result as soon as you check it. The following commands are for when the E2E tests fail because the browsers are missing. If the tests already passed, don't cause a failure on purpose. Record `SUCCESS` instead.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-default-e2e ENVIRONMENT_FAILURE "E2E failed because Playwright browsers are missing" "Executable doesn't exist error, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-default-e2e ENVIRONMENT_FAILURE "E2E failed because Playwright browsers are missing" "Executable doesn't exist error, exit=1"
```

### Run E2E tests in the sandbox with the Playwright mixin

In the background, start a new sandbox that clones `workspace-docker` and adds the Playwright mixin. If Node isn't present, the Playwright mixin installs Node (24 by default), and it also installs the Playwright browsers. The only argument that this mixin accepts is the Node version (`nodeVersion`), so you don't specify a Playwright version.

```bash
# zsh/bash, PowerShell
sbx run -d --clone --name ws-mixin --kit sbx/playwright:latest sbx/copilot:latest ./workspace-docker
```

In the new sandbox, check the Node version and install the dependencies, and then save the Playwright version and the E2E test results. Commands that you run with `sh -c` can also find the Node that the mixin installed.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'node --version; npm ci; npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'node --version; npm ci; npx playwright --version; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/mixin-e2e.txt
```

The `Version` line in the output shows the project's Playwright version (1.65.0). If a browser is missing, the error (`Executable doesn't exist at .../ms-playwright/chromium_headless_shell-1254/...`) shows where this version looks for Chromium. The mixin installs its own Playwright and the Chromium for that version in `/opt/ms-playwright`, but only bash shells get the `PLAYWRIGHT_BROWSERS_PATH` setting that points there, so this output doesn't show what the mixin installed. To check it, run `sbx exec ws-mixin bash -c 'npm ls -g --depth=0; ls "$PLAYWRIGHT_BROWSERS_PATH"'`. For example, when the mixin installs Playwright 1.65.2 and its Chromium (`chromium-1255`), the first run fails with an error (`Executable doesn't exist`) reporting that the Chromium expected by the project's Playwright 1.65.0 is missing. The project's Playwright can't use the mixin's Chromium, because that Chromium is for a different version and because a command run with `sh -c` doesn't look in `/opt/ms-playwright`. If the run fails like this, install Chromium for the project's version and run the same E2E command again. The browsers download from `cdn.playwright.dev`, which the `balanced` global policy allows for every sandbox (rule `default-cloud-infrastructure`). The mixin already installed the system libraries that Chromium needs, so the browser that you install runs in `ws-mixin`. Don't use the browser installation to hide a failure that has a different cause.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'npm run test:e2e:install; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'npm run test:e2e:install; NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-e2e.txt
```

If the browser starts but some tests fail with `Test timeout of 30000ms exceeded`, run only the E2E tests once more, and append the output.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-e2e.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'NO_COLOR=1 npm run test:e2e; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-e2e.txt
```

If the same test times out again, record `ENVIRONMENT_FAILURE`, and write the test name and the timeout in the reason.

Record the result as soon as you check it. The following commands are for when the E2E tests pass after you install Chromium for the project's version. If the tests passed on the first run or on the rerun, change the fourth argument to match the actual result.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-e2e SUCCESS "E2E passed with the Playwright mixin" "Version 1.65.0, 21 passed after test:e2e:install, exit=0"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-e2e SUCCESS "E2E passed with the Playwright mixin" "Version 1.65.0, 21 passed after test:e2e:install, exit=0"
```

### Check writes to source in the mixin environment

Check whether the HOST repository is still mounted read-only after you add a mixin.

```bash
# zsh/bash
sbx exec ws-mixin sh -c 'touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/mixin-source-write.txt
```

```powershell
# PowerShell
sbx exec ws-mixin sh -c 'touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/mixin-source-write.txt
```

```bash
# zsh/bash
./scripts/record-observation.sh mixin-source-write SUCCESS "Write to source failed with a read-only error even with the mixin added" "Read-only file system, exit=1"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-source-write SUCCESS "Write to source failed with a read-only error even with the mixin added" "Read-only file system, exit=1"
```

### Compare network rules

Policy rules apply to each sandbox separately, so the workshop rules that you applied to `ws-clone` don't apply to `ws-mixin` automatically. First, save the current rules with the same `sbx policy ls` command that created `policy-before.txt`, and compare the two. `policy-before.txt` has only the kit rules of `ws-clone`, which has the mise mixin. The newly saved output also shows the kit rules of `ws-mixin`, which has the Playwright mixin. On the lines where `SOURCE` is `kit`, compare the sandbox names in `APPLIES TO` and the number of allow rules in `SUMMARY` to check whether each mixin adds different allow rules. Then apply the same deny rule to `ws-mixin` as well, and save the request result and the policy log.

```bash
# zsh/bash
sbx policy ls | tee evidence/docker-mixin/mixin-net.txt
sbx policy deny network --sandbox ws-mixin example.com
sbx policy check network --sandbox ws-mixin example.com | tee -a evidence/docker-mixin/mixin-net.txt
sbx exec ws-mixin sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | tee -a evidence/docker-mixin/mixin-net.txt
sbx policy log ws-mixin | tee evidence/docker-mixin/policy-log.txt
```

```powershell
# PowerShell
sbx policy ls | Tee-Object ./evidence/docker-mixin/mixin-net.txt
sbx policy deny network --sandbox ws-mixin example.com
sbx policy check network --sandbox ws-mixin example.com | Tee-Object -Append ./evidence/docker-mixin/mixin-net.txt
sbx exec ws-mixin sh -c 'curl -sS -I --max-time 8 https://example.com; echo "exit=$?"' 2>&1 | Tee-Object -Append ./evidence/docker-mixin/mixin-net.txt
sbx policy log ws-mixin | Tee-Object ./evidence/docker-mixin/policy-log.txt
```

The following commands are for when the request gets a 403 response from the proxy under the deny rule and the policy log shows the deny decision. As in the [Docker sandbox](03-docker-workspaces-and-network.md#check-network-rules) lab, base the verdict on the policy check result and the policy log, not on the exit code of `curl -I`, and in the policy log, find the entry with the rule ID that `sbx policy deny` printed and the time of your request. Entries from an earlier `ws-mixin` can also appear. If a request fails and you can't find a deny decision in the policy log, record the failure as `ENVIRONMENT_FAILURE`.

```bash
# zsh/bash
./scripts/record-observation.sh mixin-net-probe POLICY_DENIED "Confirmed a policy log entry matching the deny rule in the mixin sandbox too" "HTTP/1.1 403 Forbidden response from the proxy, exit=0" "ws-mixin example.com deny"
```

```powershell
# PowerShell
./scripts/record-observation.ps1 mixin-net-probe POLICY_DENIED "Confirmed a policy log entry matching the deny rule in the mixin sandbox too" "HTTP/1.1 403 Forbidden response from the proxy, exit=0" "ws-mixin example.com deny"
```

### Build your own mixin

This section is for the extended track only. `mixins/workshop-greeting.yaml` is a minimal template that takes one argument and creates one file inside the VM. Copy the template to a lab folder and edit the copy there. Don't edit the original.

The Docker Sandboxes CLI (`sbx`) builds the mixin from its source file. If HOST has Docker and Buildx, `sbx` uses them for the build. In WSL, `docker` can be Docker Desktop's Windows command on the Windows PATH; in that case, the build runs in Docker Desktop on Windows. If HOST has no `docker` command, `sbx` builds the mixin in a builder sandbox named `sbx-kit-builder` instead. Check which applies with the following commands. `sbx kit builder status` only shows the state of the builder sandbox and doesn't create it. If it prints `Builder: not created`, the builder sandbox doesn't exist yet. The line can end with `(the first source-form kit build creates it)`, but when HOST has Docker and Buildx, `sbx` builds with them and doesn't create the builder sandbox. You use this result in [Clean up](#clean-up).

```bash
# zsh/bash, PowerShell
docker buildx version
sbx kit builder status
```

1. Copy the template to a lab folder. As in Docker's kit examples, give the folder and the YAML file the same name. The repository doesn't track the `workspace-mixin-kit` folder.

   ```bash
   # zsh/bash
   mkdir -p workspace-mixin-kit/workshop-greeting
   cp mixins/workshop-greeting.yaml workspace-mixin-kit/workshop-greeting/
   ```

   ```powershell
   # PowerShell
   New-Item -ItemType Directory -Force ./workspace-mixin-kit/workshop-greeting | Out-Null
   Copy-Item ./mixins/workshop-greeting.yaml ./workspace-mixin-kit/workshop-greeting/
   ```

2. Open `workspace-mixin-kit/workshop-greeting/workshop-greeting.yaml` in an editor. In `printf 'workshop: %s\n'` under `build`, replace `workshop:` with text of your choice. Leave `pattern` and `buildArg` under `args` as they are, and don't add any new credentials or network rules.

3. In the background, start a new sandbox that adds your edited mixin. `--kit-arg greeting=hello` passes `hello` to the kit that declares the `greeting` argument. This argument accepts only lowercase English letters.

   ```bash
   # zsh/bash, PowerShell
   sbx run -d --clone --name ws-custom --kit ./workspace-mixin-kit/workshop-greeting --kit-arg greeting=hello sbx/copilot:latest ./workspace-docker
   ```

4. Inside the sandbox, check the file that the mixin created, and try writing to source again.

   ```bash
   # zsh/bash
   sbx exec ws-custom sh -c 'cat /etc/workshop-greeting; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | tee evidence/docker-mixin/custom-vm.txt
   ```

   ```powershell
   # PowerShell
   sbx exec ws-custom sh -c 'cat /etc/workshop-greeting; touch /run/sandbox/source/__workshop-write-probe; echo "exit=$?"' 2>&1 | Tee-Object ./evidence/docker-mixin/custom-vm.txt
   ```

5. Record the result as soon as you check it. The following commands are for when the output shows your edited text and `hello`, and the write to source fails.

   ```bash
   # zsh/bash
   ./scripts/record-observation.sh mixin-custom-kit SUCCESS "File from the custom mixin confirmed, write to source failed with a read-only error" "/etc/workshop-greeting printed, exit=1"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-observation.ps1 mixin-custom-kit SUCCESS "File from the custom mixin confirmed, write to source failed with a read-only error" "/etc/workshop-greeting printed, exit=1"
   ```

If you edit the mixin again, check it in a new sandbox with a different name. If you reopen a sandbox with the same name, it keeps using the kit from when you first created it.

## Compare and review results

Compare the results that you recorded in the observation log with the following expected results. Check the actual results in the observation log that the recording scripts filled in and in the raw evidence in `evidence/docker-mixin`.

| Check | Expected result |
| --- | --- |
| E2E in the default environment | Fails if browsers or system libraries are missing |
| E2E in the mixin environment | Runs with Playwright 1.65.0 and Chromium after `test:e2e:install` |
| Writes to source in the mixin environment | The same read-only error as in the default environment |
| Policy rules after adding a mixin | Only the rules that the mixin declares are added; you must apply the workshop deny rule separately |
| Custom mixin | `/etc/workshop-greeting` is created; writes to source fail with a read-only error |

Compare what each of the two mixins added with the following table. The allowed hosts in the table are examples and can vary by mixin version.

| Item | `ws-clone` (mise mixin) | `ws-mixin` (Playwright mixin) |
| --- | --- | --- |
| Tools added | mise CLI | Playwright and Chromium |
| Node | The mixin doesn't install it; you install it yourself with `mise use -g node@24` | The mixin installs it if Node isn't present (24 by default) |
| Shells that can find Node | bash (`bash -c`) | `sh -c` can also find it |
| Allowed hosts that the kit declares | `api.github.com`, `github.com`, `objects.githubusercontent.com`, `release-assets.githubusercontent.com` | `cdn.playwright.dev`, `playwright.download.prss.microsoft.com`, `storage.googleapis.com` |
| E2E | Fails because browsers are missing | Passes after you install the browsers for the project's version |

To check the hosts that the kits allow in your own environment, run the following command before you delete the sandboxes in [Clean up](#clean-up). In `evidence/docker-mixin/mixin-net.txt`, find the lines where `SOURCE` is `kit` and `APPLIES TO` is `sandbox:ws-clone` or `sandbox:ws-mixin`, and replace `<POLICY>` with the `POLICY` value of each line in turn. When you remove the entries that appear in both results, the hosts that each mixin declares remain. The entries that appear in both results (for example, 10) are the rules of the `sbx/copilot` agent kit.

```bash
# zsh/bash, PowerShell
sbx policy inspect <POLICY>
```

Not every host that a kit declares is newly allowed. Under the `balanced` global policy, the four GitHub hosts (rule `default-code-and-containers`) and `cdn.playwright.dev` and `storage.googleapis.com` (rule `default-cloud-infrastructure`) are already allowed for every sandbox. Of the kit hosts in this table, only `playwright.download.prss.microsoft.com` is newly allowed, and only in `ws-mixin`. The rules of the global policy can change with the sbx version. To check which rule allows a host in your environment, run `sbx policy check network --sandbox ws-clone cdn.playwright.dev` before you delete the sandboxes. The output shows the rule that allows the host.

A mixin adds tools together with the permissions that those tools require, but the global policy may already allow some of those permissions. Adding a tool doesn't mean that writes to HOST files or all network requests are allowed.

## Diagnose failures

The missing browsers in the default environment and the read-only error on source are results to observe. Record the following causes separately: a version mismatch between the browsers that the mixin installed and the project's Playwright, additional browser downloads, unmet `requires` conditions, and conflicts between kits that provide the same capability (`provides`). If the build of your custom mixin fails, check the builder that `sbx` used (Docker and Buildx on HOST, or `sbx kit builder status`), the base image download, and the CPU architecture. Don't switch to a v2-format descriptor file or `sbx kit add` to avoid the failure.

## Recovery and checkpoints

If your custom mixin doesn't work, copy `mixins/workshop-greeting.yaml` again and start over from the step where you change only the text.

## Clean up

Clean up the sandboxes and workshop rules that you created in the Docker labs, and record all the results at once.

1. Remove the workshop network rule that you added to `ws-mixin`.

   ```bash
   # zsh/bash, PowerShell
   sbx policy rm network --sandbox ws-mixin --resource example.com --force
   ```

2. Confirm that you saved the results, and then delete the sandboxes that you created in the labs.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-clone ws-mixin
   ```

   If you created `ws-custom` in the extended track, delete it as well.

   ```bash
   # zsh/bash, PowerShell
   sbx rm --force ws-custom
   ```

   When you delete a sandbox that you created with `--clone`, a warning (`... are lost on removal unless fetched first`) says that the commits made inside it are lost unless you retrieve them first. You already retrieved the commits from `ws-clone` in the [Docker sandbox](03-docker-workspaces-and-network.md#retrieve-clone-results) lab, and you didn't make any commits in `ws-mixin` or `ws-custom`, so continue with the cleanup. `sbx rm` also removes the `sandbox-ws-clone` remote from `workspace-docker`. The commits that you retrieved stay in `workspace-docker` under `refs/sandboxes/ws-clone/`, and the diff stays in `evidence/docker/clone.patch`.

   If you built your own mixin in the extended track, run `sbx ls`. If the output shows `sbx-kit-builder` and you didn't use this builder sandbox before the workshop (for example, `sbx kit builder status` printed `Builder: not created` in [Build your own mixin](#build-your-own-mixin)), `sbx` created it to build your mixin. Delete it together with its build cache.

   ```bash
   # zsh/bash, PowerShell
   sbx kit builder rm --force
   ```

   If `sbx` built your mixin with Docker on HOST, Docker keeps the Buildx build cache of the build (for example, about 35 MB), and the workshop doesn't delete it.

3. Record the cleanup results in the `Recovery and cleanup` table of the observation log. The remaining resources column is filled in automatically with the names of the workshop sandboxes that remain in the `sbx ls` output and the global `copilot` and `github` secrets in the `sbx secret ls` output. You delete the secrets only in the final cleanup of [Compare lab results and clean up resources](06-review-and-cleanup.md#clean-up), so the column still lists `copilot,github` here.

   ```bash
   # zsh/bash
   ./scripts/record-cleanup.sh docker "ws-direct, ws-clone, ws-mixin, ws-custom (extended track), example.com workshop rules" "sbx rm succeeded, workshop rules removed"
   ```

   ```powershell
   # PowerShell
   ./scripts/record-cleanup.ps1 docker "ws-direct, ws-clone, ws-mixin, ws-custom (extended track), example.com workshop rules" "sbx rm succeeded, workshop rules removed"
   ```
