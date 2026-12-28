# Working on this repository

## Changing or adding a rule

1. Create a branch from `main`.
2. Edit `detections/<rule>/rule.yaml`. Never edit `rule.bicep` by hand.
3. Run `python3 tools/build_bicep.py` and `pytest`.
4. Run the rule's test and save the evidence: `fired.png` and the result in `notes.md`.
5. Open a pull request. The `checks` workflow must pass before it can merge.
6. After the merge, the `deploy` workflow deploys only the rules that changed. A new rule also updates the automation rule, so its incidents get tagged.

A new rule folder is numbered and named in lowercase with hyphens, such as `09-new-service-installed`.

## Maturity levels

Every rule has a `maturity` level in `rule.yaml`. A rule only moves up when the evidence is in the repository.

| Level | Name | What it takes |
| --- | --- | --- |
| 1 | Draft | The rule is written and passes `pytest`, but has not been tested against an attack |
| 2 | Tested | Its test attack ran, the rule fired, and the screenshot and result are saved |
| 3 | Tuned | It also stayed quiet during a period of normal use, and its known false alarms and evasions are written down |

The level is shown in each rule's description in Sentinel, so an analyst knows how far to trust an alert.

## Commits

Write commit messages in the imperative, such as "Tune the Run key rule". Keep code comments to what a reader cannot see from the code itself.
