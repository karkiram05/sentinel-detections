# Owner role granted in Azure

**Catches:** A role assignment that gives the built-in Owner role (`8e3af657-a8ff-443c-a75c-2fe8c4bcb635`) to anyone, at any scope, and succeeds. The alert shows who granted it, which principal got it and where.

The Activity log splits one role assignment into two events with the same `CorrelationId`. Only the Start event says which role was granted (in `Properties_d.requestbody`), and only the Success event says it worked. The rule joins the two.

**Test:** `test.sh`, run from Cloud Shell. It creates a user-assigned managed identity `id-owner-test` that nothing uses and gives it Owner on `rg-sentinel-lab`. `test.sh cleanup` removes the role assignment and the identity.

**Result, 25 December 2026:** the Owner role was granted at 11:06:13 UTC. Sentinel raised a High alert at 11:18:14, on the rule's first run after I deployed it, because the Activity log rows arrived only just before. Defender put it in one incident with rule 8's alert, since both came from the same account minutes apart. Replaying the rule over the two hours of the test found exactly this one assignment. Running the test again at 11:19 gave a second alert at 11:23:08, about 3 minutes after the change.

**Quiet period:** replaying the rule from 25 December 11:30 to 28 December 10:05 UTC found nothing. That window had real admin work in it: I created the deploy identity and gave it Microsoft Sentinel Contributor, which is not Owner, so the rule correctly ignored it, and the pipeline made eight deployments. Moved to maturity level 3.

## What could trigger it by mistake

- An admin setting up a new subscription or resource group for a colleague.
- Deployment pipelines that grant Owner to their own identity. Those should be changed to a narrower role, so the alert is useful there too.

## How an attacker could avoid it

- Grant User Access Administrator instead, which can hand out Owner later. A follow-up rule should watch that role too.
- Create a custom role with `*` actions. The role ID would then not match.
- Grant Owner on a management group, which goes to the tenant's directory Activity log, not this subscription's.
- Use Entra ID roles such as Global Administrator, which show up in `AuditLogs`, not `AzureActivity`.
