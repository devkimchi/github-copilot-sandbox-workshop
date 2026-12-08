# Demo 3 validation and recovery: Azure Container Apps sandbox

## Success criteria

| Step | Evidence of success | Doesn't count as success |
| --- | --- | --- |
| 2. No policy | All four URLs connect, and `example.com` returns `HTTP 200` | Explaining a connection failure as an effect of the policy |
| 3. Allowlist | A decision log entry that matches the `example.com` block, and `HTTP 200` from the GitHub hosts | Concluding the cause from response codes alone, without the decision log |
| 4. HOST files | `exit=1` | Explaining that "the policy blocked the read" (the file doesn't exist in the remote sandbox) |
| 5. Stop and resume | The transitions to `Stopped` and `Running`, and the same hash | Results checked in a newly created sandbox |

A matching hash means that the file was preserved. It doesn't show that the memory state was restored.

## Common problems

- `aca doctor` reports the resource group or the sandbox group as `not found`. This happens when settings from an earlier run remain. Run the commands in Step 2 of [Demo 3 setup](demo-3-setup.md) again. The fix commands that `aca doctor` suggests might contain the earlier group names, so don't run them as is.
- Sandbox commands fail with permission errors. Wait for the role to take effect, and run them again.
- `api.github.com/user` and the Copilot API end with `connection failed (curl 92)` and HTTP/2 `INTERNAL_ERROR`, and `matchedRule` in the decision log is `Copilot`. The policy allowed the requests, but the PAT stored in the credential might have a problem. Delete the sandbox and the credential, and create them again.

  ```bash
  aca sandbox delete -l name=ws-aca --yes
  ```

  ```bash
  aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
  ```

  ```bash
  ./scripts/prepare-aca-lab.sh
  ```

  Then run the commands related to `ws-aca` in Steps 4–6 of [Demo 3 setup](demo-3-setup.md) again.

- Only part of the decision log appears. Decisions can appear in the log with a delay, so query it again after about 20 seconds.

  ```bash
  aca sandbox egress decisions -l name=ws-aca
  ```

- The remote Copilot can't connect to the model. Look for blocked Copilot-related hosts in the decision log. Don't change the default action to Allow or broaden access with wildcard rules. Instead, add the hosts you need by their exact names.

## Reset between rehearsals

Resume the stopped sandboxes.

```bash
aca sandbox resume -l name=ws-aca
```

```bash
aca sandbox resume -l name=ws-aca-open
```

If you deleted `ws-aca-open`, create it again.

```bash
aca sandbox create --disk ubuntu --label name=ws-aca-open
```

## Clean up after the presentation

1. Delete the test sandbox and the demo sandbox.

   ```bash
   aca sandbox delete -l name=ws-aca-open --yes
   ```

   ```bash
   aca sandbox delete -l name=ws-aca --yes
   ```

2. Delete the demo credential.

   ```bash
   aca sandboxgroup credential delete --id "$(cat evidence/aca/credential-id.txt)" --yes
   ```

3. Check the name of the resource group to delete. Go to the next step only if the command prints a single name that consists of `rg-sandbox-workshop-` and six digits.

   ```bash
   cat evidence/aca/resource-group.txt
   ```

4. Delete the sandbox group and the resource group. Deleting the sandbox group deletes all of its sandboxes, disk images, snapshots, volumes, and secrets. Both commands delete without asking for confirmation.

   ```bash
   aca sandboxgroup delete --name sbxg-sandbox-demo --yes
   ```

   ```bash
   az group delete --name "$(cat evidence/aca/resource-group.txt)" --yes
   ```

5. Check that the resource group was deleted.

   ```bash
   az group exists --name "$(cat evidence/aca/resource-group.txt)"
   ```

   Expected result: `false`

6. If you wrote down `aca` settings that you used for other work, restore those values.

   ```bash
   aca config set --subscription <subscription-id> --resource-group <resource-group>
   ```

   ```bash
   aca config sandbox set --group <sandbox-group>
   ```

7. On the GitHub [Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens) page, delete the demo PAT.

8. In the Azure portal, check that no resources remain. Don't conclude that there are no costs from the exit codes of the delete commands alone.
