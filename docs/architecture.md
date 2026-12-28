# How the lab fits together

```mermaid
flowchart LR
    subgraph Azure["Azure: rg-sentinel-lab"]
        VM["vm-win-lab<br/>Windows Server, Sysmon"] -->|Azure Monitor Agent| LAW["law-sentinel-lab<br/>Log Analytics"]
        ACT["Subscription Activity log"] -->|diagnostic setting| LAW
        LAW --> SEN["Microsoft Sentinel<br/>8 scheduled rules"]
        SEN --> INC["Incidents<br/>Defender portal"]
        AUTO["Automation rule<br/>tags lab incidents"] --> INC
        MI["id-github-deploy<br/>Sentinel Contributor on this group"]
    end
    subgraph GitHub["GitHub: sentinel-detections"]
        PR["Pull request"] --> CHK["checks: pytest, Bicep build, secrets scan"]
        CHK -->|required to merge| MAIN["main"]
        MAIN --> DEP["deploy: changed rules only"]
    end
    DEP -->|OpenID Connect, no stored secret| MI
    MI -->|Bicep deployment| SEN
    MI -->|Bicep deployment| AUTO
    ART["Atomic Red Team tests"] --> VM
    CS["Cloud Shell tests"] --> ACT
```

## How a rule goes live

1. A rule lives in `detections/<rule>/rule.yaml`. `tools/build_bicep.py` turns it into `rule.bicep`.
2. A pull request runs `checks`. A rule with missing metadata, an out-of-date `rule.bicep`, a Bicep error or a secret anywhere in the history cannot merge.
3. On merge, `deploy` signs in to Azure as `id-github-deploy`. GitHub hands Azure a short-lived token, and Azure only accepts it from `main` of this repository.
4. `tools/deploy.py` deploys each changed `rule.bicep` as a resource group deployment. Unchanged rules are left alone, because redeploying a rule resets its suppression.
5. `automation/tag-lab-incidents.bicep` is generated from the same rule IDs, so a new rule is tagged as soon as it is deployed. Every incident that comes from one of the lab's rules gets the tag `detection-lab`.

## How a rule is proven

1. The rule's test runs: Atomic Red Team on the VM for rules 1 to 6, Azure changes from Cloud Shell for rules 7 and 8.
2. The rule fires, and the incident is saved as `fired.png`.
3. `tools/check.py` replays the rule over a quiet period of normal use. Zero matches moves it to maturity level 3.

## What is outside the lab on purpose

- No production systems and no other people's machines.
- Remote desktop is open to one IP address only. Azure Bastion would remove the public port but costs more than this lab's budget.
- The lab is one workspace in one subscription. A company would split development and production workspaces and deploy to both.
