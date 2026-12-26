# TrustGraph scan

[TrustGraph](https://github.com/karkiram05/trustgraph) is my own tool for finding attack paths in GitHub Actions: OIDC tokens next to broad permissions, unpinned actions and loose trust conditions. I ran it against this repository on 26 December 2026, after adding the deploy workflow.

```
$ trustgraph scan . --repo-name karkiram05/sentinel-detections
Scanned 2 workflow(s), 0 trust policies.

No findings. ✓
```

A clean result only means something if the tool would have caught a problem, so I also scanned a copy of the workflows with the deploy job set to `permissions: write-all` and `azure/login` pinned to the tag `v3` instead of a commit:

```
[HIGH] TG-001  Overpowered GitHub Actions token
[HIGH] TG-002  Unpinned third-party action: azure/login
```

Both were caught, and both are fixed in the real workflow: the deploy job asks only for `contents: read` and `id-token: write`, and every action is pinned to a commit SHA.

## What TrustGraph cannot check here

TrustGraph reads AWS IAM trust policies, not Azure federated credentials, so the Azure side was checked by hand:

| Check | Result |
| --- | --- |
| Issuer | `https://token.actions.githubusercontent.com` |
| Subject | `repo:karkiram05@215150449/sentinel-detections@1500411524:ref:refs/heads/main`. Only runs from `main` can sign in, not pull requests, other branches or forks. The IDs mean a new repository with the same name would not be trusted either |
| Audience | `api://AzureADTokenExchange` |
| Roles | Microsoft Sentinel Contributor on `rg-sentinel-lab`, nothing at subscription level |

Adding Azure federated credentials to TrustGraph is on its roadmap.
