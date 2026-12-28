# Tools

Run these from Azure Cloud Shell, at the root of the repo. Each one takes rule numbers or folder names, such as `06`, and works on every rule when given none.

| Command | What it does |
| --- | --- |
| `python3 tools/build_bicep.py [rules]` | Writes each `rule.bicep` from its `rule.yaml`, and `automation/tag-lab-incidents.bicep` from the rule IDs. `--check` only reports files that are out of date |
| `python3 tools/deploy.py [rules]` | Deploys each `rule.bicep` to Sentinel as a resource group deployment. Refuses a `rule.bicep` that is out of date |
| `python3 tools/deploy.py --automation` | Deploys the automation rule that tags lab incidents |
| `tools/run-tests.sh run [rules]` | Runs each rule's `test.ps1` on the lab VM, one a minute |
| `tools/run-tests.sh cleanup [rules]` | Undoes what the tests left behind |
| `python3 tools/check.py [rules] --timespan <start>/<end> --show` | Replays rules over a past window and lists what they would have caught |
| `python3 tools/hunt.py <file.kql> --start <UTC> --end <UTC>` | Runs every query in a hunting file over one window, such as `scenarios/01-full-chain/investigate.kql` |

`lab.py` holds the resource names, the shared helpers and the code that turns `rule.yaml` into the Sentinel rule.

After a merge, the `deploy` workflow runs `deploy.py` for the rules that changed. Running it by hand is for the lab only.

Redeploying a rule resets its suppression, so it reports events it already reported. Deploy only the rules you changed.

A fresh Cloud Shell asks before installing the `log-analytics` extension, and `check.py` hides that question and waits forever. Run this once per session first:

```bash
az config set extension.use_dynamic_install=yes_without_prompt
az config set extension.dynamic_install_allow_preview=true
```
