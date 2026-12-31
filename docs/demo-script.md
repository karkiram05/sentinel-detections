# Three-minute demo

What to show and say when recording the screen demo. Practise it twice before recording. Say it in your own words, not read out.

| Time | Screen | What to say |
| --- | --- | --- |
| 0:00 to 0:20 | The README on GitHub | "This is a detection lab in Microsoft Sentinel. I attack my own Windows machine in Azure, write rules that catch it, and every rule goes live through a pipeline with no stored secrets." |
| 0:20 to 0:50 | `detections/02-password-guessing-then-success`: `rule.yaml`, then `fired.png` | "Each rule is one folder: the query, the test attack, notes and proof it fired. This one catches several failed logins followed by a success, which is what a guessed password looks like." |
| 0:50 to 1:30 | Sentinel, Incidents, the full-chain incident with the `detection-lab` tag | "I ran four attack steps in a row. The first time, only two raised alerts. I investigated using only Sentinel, found the other two by hunting, wrote two new rules and fixed two bugs. The second run caught all four." |
| 1:30 to 2:00 | `reports/2026-12-28-full-chain.md`, the "What the rules missed" part | "The first run missed a new service and the way the commands reached the machine, Azure Run Command. The report shows how I found both, and the retest at the end shows the new rules catching them." |
| 2:00 to 2:40 | A pull request with its checks, then the Actions tab with `deploy` | "Every change goes through a pull request. Tests check the ATT&CK mapping and the Bicep, and a secrets scan runs. After a merge, GitHub signs in to Azure with OpenID Connect and deploys only the rules that changed." |
| 2:40 to 3:00 | `docs/what-broke.md` | "I kept a log of everything that broke, from a password leaking into the logs to Azure running out of capacity. That log is where most of the learning happened." |

Before recording: start the VM if you want live data, close other tabs, hide your email in the Azure portal's top bar by zooming in on the page content, and never show IP addresses.
