# Lab setup

The Azure lab the detections run against, built with Azure CLI scripts from Azure Cloud Shell.

| Part | Name | Notes |
| --- | --- | --- |
| Resource group | `rg-sentinel-lab` | Sweden Central, the region my subscription allows |
| Log Analytics workspace | `law-sentinel-lab` | Daily cap of 0.5 GB so a mistake cannot run up a bill |
| Microsoft Sentinel | on the workspace | First 31 days use the free trial |
| VM | `vm-win-lab` | Windows Server 2022, `Standard_B2ls_v2` (created as `Standard_B2als_v2`, see Known limits), shuts down at 21:00 UTC every day |
| Remote desktop | port 3389 | Allowed from one IP address only, mine |
| Log agent | Azure Monitor Agent | The VM's managed identity has no Azure roles |
| Data collection rule | `dcr-windows-lab` | All Security events to `SecurityEvent`, all Sysmon events to `Event` |
| Sysmon | v15.31 | [SwiftOnSecurity config](https://github.com/SwiftOnSecurity/sysmon-config), pinned to one commit |
| Deploy identity | `id-github-deploy` | Used by GitHub Actions through OpenID Connect. Microsoft Sentinel Contributor on this resource group only |
| Activity log | `activity-to-sentinel` | The subscription's Administrative, Security, Policy and Alert events go to `AzureActivity`, free of charge |
| Audit policy | on the VM | Process creation with command line (4688), scheduled tasks (4698), account and group changes (4720, 4732) |

## Run order

Run these from Azure Cloud Shell, inside this folder.

1. `./01-workspace.sh` registers the Azure providers, then creates the resource group, the workspace and Sentinel.
2. `MYIP=<your public IP> ./02-vm.sh` creates the VM and asks for its admin password.
3. `./03-collect-logs.sh` installs the agent and links the data collection rule.
4. Install Sysmon and the audit policy on the VM:
   ```bash
   az vm run-command invoke -g rg-sentinel-lab -n vm-win-lab --command-id RunPowerShellScript --scripts @04-sysmon-and-audit.ps1
   ```
5. Start and stop Notepad on the VM as a test:
   ```bash
   az vm run-command invoke -g rg-sentinel-lab -n vm-win-lab --command-id RunPowerShellScript --scripts @05-test-event.ps1
   ```
6. Wait 10 to 15 minutes after step 3, then run `./06-verify.sh`.
7. Install Invoke-AtomicRedTeam for the detection tests:
   ```bash
   az vm run-command invoke -g rg-sentinel-lab -n vm-win-lab --command-id RunPowerShellScript --scripts @07-install-atomic.ps1
   ```
   It installs the module and downloads only the atomics the tests use, pinned to one commit, then prints the account lockout settings.
8. `./08-activity-log.sh` sends the subscription's Activity log to the workspace, for the Azure rules 7 and 8. The first events arrive after about 5 minutes.
9. `./09-github-oidc.sh` creates `id-github-deploy`, the identity the deploy workflow signs in as. It trusts only GitHub runs from `main` of this repository and gets Microsoft Sentinel Contributor on `rg-sentinel-lab`. It prints three IDs to add as GitHub repository variables: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID`.

When my IP address changes, update the rule:

```bash
az network nsg rule update -g rg-sentinel-lab --nsg-name vm-win-labNSG -n allow-rdp-from-my-ip --source-address-prefixes <new IP>/32
```

## Known limits

- Sweden Central often has no free capacity for one small size, and the VM then fails to start with `AllocationFailed`. On 23 December I resized it from `Standard_B2als_v2` to `Standard_B2ls_v2`, which has the same 2 vCPUs and 4 GB and costs about the same.

- The Windows Server 2022 Azure Edition image will be blocked for new VMs after 1 February 2027. The next rebuild should use Windows Server 2025.
- This Sysmon config does not log process access (Sysmon event 10). Rules that need it will need a config change.
- `az vm run-command invoke` reports success even when the PowerShell inside it fails. Read the output, not the exit code.
- Remote desktop is open to the internet from one IP address. Azure Bastion would remove the public port but costs more than this lab's budget.

## Verified on 20 December 2026

`06-verify.sh` after the Notepad test in `05-test-event.ps1`:

| Check | Result |
| --- | --- |
| Security events, first hour | 4688 (10), 4662 (6), 4702 (4), 4673 (2), 4701 (1), 4798 (1) |
| Sysmon events, first hour | 13 (34), 1 (24), 22 (3), 11 (1) |
| Notepad as event 4688 | `C:\Windows\System32\notepad.exe`, parent `powershell.exe`, 19:27:40 UTC |
| Notepad as Sysmon event 1 | Same process, 19:27:40 UTC |

## Remote desktop login, 22 December 2026

My own remote desktop login reached Sentinel as event 4624 for `labadmin`:

| Logon type | Time (UTC) | Meaning |
| --- | --- | --- |
| 3 | 19:39:22 | Network Level Authentication checks the password before the session opens |
| 10 | 19:39:24 | The remote desktop session itself |
| 7 | 19:55:46 | Reconnecting to the same session |

All three came from my own IP address, the only one the firewall allows.
