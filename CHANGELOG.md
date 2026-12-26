# Changelog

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
