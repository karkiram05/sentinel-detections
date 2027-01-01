# Changelog

## 1 January 2027
- Rule 1 hands over the command line and the program's SHA-256, taken from the matching Sysmon event 1. Rule 9 hands over the command the service runs. Both checked by replay and by a fresh test (incidents 19 and 20), for the lookups in [incident-triage](https://github.com/karkiram05/incident-triage).
- Rule 9 still opened a second incident for one event (incident 21), so grouping does not cover every repeat yet.

## 31 December 2026
- Rule 9 (new Windows service) and rule 10 (command run on a VM through Azure Run Command), the two gaps named in the 28 December report. Both tested, maturity level 2.
- The full-chain attack run again: all four steps raised an alert, plus rule 10 for how the commands arrived. Results added to the report.
- Every rule groups repeated alerts with the same entities into one incident, after one event opened two incidents. Checked by a test.
- The scenario's service step uses rule 9's test script.

## 28 December 2026
- Full incident: a four-step attack chain, investigated only in Sentinel, with a report that names what the rules missed.
- Automation rule that tags every incident from the lab's rules, generated from the rule IDs and deployed by the pipeline.
- Rules 7 and 8 moved to maturity level 3 after a quiet period with real admin activity in it.
- README rewritten around the problem, the design, the results and the limits. Demo script added.

## 26 December 2026
- Deploy from GitHub to Sentinel on merge, signed in with OpenID Connect and no stored secret.
- Deploy identity limited to Microsoft Sentinel Contributor on the lab resource group.
- Maturity levels for every rule, shown in Sentinel and checked by the tests.
- TrustGraph scan of the workflows, security policy, contributing guide and templates.
- First automatic deploy: all eight rules updated in Sentinel by the pipeline after merging pull request #3.

## 25 December 2026
- Activity log connected. Rules 7 (Owner role granted) and 8 (firewall rule open to the internet) built and tested.
- Every rule generated as Bicep and deployed from it.
- GitHub Actions checks, actions pinned to commit SHAs, and `main` protected so a rule without an ATT&CK ID cannot merge.

## 23 December 2026
- Rule 6 (Security log cleared) built and tested. Tools moved to `tools/`, rule checks added with pytest.

## 22 December 2026
- Rules 1 to 5 tested with Atomic Red Team and tuned. First incident report.

## 17 to 20 December 2026
- Repository, KQL practice, and the Azure lab: workspace, Sentinel, VM, Sysmon and log collection.
