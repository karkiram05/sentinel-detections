# Full attack chain

Four attack steps in a row on the lab VM, two minutes apart, to test the rules together the way a real intrusion would hit them.

| Step | What it does | ATT&CK | Expected rule |
| --- | --- | --- | --- |
| 1 | Guesses the password of `svc-report` 8 times, then logs in | T1110.001 | 2 |
| 2 | Runs discovery commands (`whoami /groups`, `net user`, `net localgroup administrators`, listening ports) inside encoded PowerShell | T1059.001, T1087.001, T1069.001 | 1 |
| 3 | Creates `T1136.001_Admin` and adds it to Administrators | T1136.001, T1098.007 | 3 |
| 4 | Installs the service `LabUpdater`, set to start with Windows | T1543.003 | 9 (added after the first run) |
| All | Every step arrives through Azure Run Command | T1651 | 10 (added after the first run) |

```bash
scenarios/01-full-chain/run.sh run
scenarios/01-full-chain/run.sh cleanup
```

`investigate.kql` holds the eight queries used to investigate it. Run them with `python3 tools/hunt.py scenarios/01-full-chain/investigate.kql --start <UTC> --end <UTC>`. The first run (28 December) and the retest after the fixes (31 December) are in [the report](../../reports/2026-12-28-full-chain.md).
