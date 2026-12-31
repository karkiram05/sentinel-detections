# Command run on a VM through Azure

**Catches:** A Run Command call on a virtual machine, from the Azure Activity log. Both kinds count: the older `runCommand/action` and the newer managed `runCommands/write`. Calls by the same person on the same VM inside one five-minute check become one alert, with the number of calls.

Run Command needs no network path to the VM, no password for it and no remote desktop. It runs the script as SYSTEM. Anyone with `Virtual Machine Contributor` or more on the VM can do it, which makes it a quiet way from a stolen Azure account to full control of a machine (ATT&CK T1651, Cloud Administration Command).

**Allowed callers:** the query starts with an empty `allowed_callers` list. At work it would hold the automation accounts that use Run Command on purpose, each with a reason. In this lab every test runs through Run Command from my own account, so the list stays empty on purpose and the rule fires on every test. That is a known false alarm, not a bug.

**Test:** `test.sh`, run from Cloud Shell. It runs `hostname` on `vm-win-lab` through Run Command. Nothing needs cleaning up.

**Found in the full-chain incident first.** All four steps of the 28 December incident arrived through Run Command, and no rule looked at it. Replaying this rule over the seven days before it was written found the calls from that day and nothing else.

**Result, 31 December 2026:** the four Run Command calls of the full-chain scenario started at 09:36:55 UTC. The Activity log arrives within minutes, so Sentinel raised the first alert at 09:46:01, before any Windows log from the same attack had arrived. Four alerts covered two batches of calls, each batch alerted twice; Sentinel put all four into incident 12, with the caller, the caller's IP address and the VM as entities.

## What could trigger it by mistake

- Admins and automation that use Run Command for routine fixes. Put those accounts in `allowed_callers` with a reason, rather than turning the rule off.
- Every `test.ps1` in this repo, because `tools/run-tests.sh` uses Run Command to reach the VM.

## How an attacker could avoid it

- Use another way in that does not go through Run Command, such as the Custom Script extension (`extensions/write`), serial console or a normal login. A follow-up rule on VM extension writes would cover the first.
- Steal or use an account that is already in `allowed_callers`.
