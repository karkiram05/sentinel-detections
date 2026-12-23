import argparse
import json

from lab import RG, WORKSPACE, az, load_rule, rule_dirs

API = "2024-03-01"
TRIGGER = {"gt": "GreaterThan", "lt": "LessThan", "eq": "Equal", "ne": "NotEqual"}


def iso(duration):
    value, unit = int(duration[:-1]), duration[-1]
    return f"P{value}D" if unit == "d" else f"PT{value}{unit.upper()}"


def body(rule):
    props = {
        "displayName": rule["name"],
        "description": rule["description"].strip(),
        "severity": rule["severity"],
        "enabled": True,
        "query": rule["query"],
        "queryFrequency": iso(rule["queryFrequency"]),
        "queryPeriod": iso(rule["queryPeriod"]),
        "triggerOperator": TRIGGER[rule["triggerOperator"]],
        "triggerThreshold": rule["triggerThreshold"],
        "suppressionEnabled": "suppressionDuration" in rule,
        "suppressionDuration": iso(rule.get("suppressionDuration", "1h")),
        "tactics": rule["tactics"],
        "techniques": sorted({t.split(".")[0] for t in rule.get("sentinelTechniques", rule["relevantTechniques"])}),
        "entityMappings": rule.get("entityMappings", []),
        "incidentConfiguration": {
            "createIncident": True,
            "groupingConfiguration": {
                "enabled": False,
                "reopenClosedIncident": False,
                "lookbackDuration": "PT5H",
                "matchingMethod": "AllEntities",
            },
        },
    }
    return {"kind": "Scheduled", "properties": props}


def main():
    parser = argparse.ArgumentParser(description="Create or update Sentinel rules from their rule.yaml. Redeploying resets a rule's suppression, so name only the rules you changed.")
    parser.add_argument("rules", nargs="*", help="rule folders or numbers, such as 06; all rules if left out")
    args = parser.parse_args()

    workspace_id = az("monitor", "log-analytics", "workspace", "show", "-g", RG, "-n", WORKSPACE, "--query", "id", "-o", "tsv")
    for rule_dir in rule_dirs(args.rules):
        rule = load_rule(rule_dir)
        url = f"https://management.azure.com{workspace_id}/providers/Microsoft.SecurityInsights/alertRules/{rule['id']}?api-version={API}"
        az("rest", "--method", "put", "--url", url, "--body", json.dumps(body(rule)), "-o", "none")
        print(f"deployed  {rule_dir.name}")


if __name__ == "__main__":
    main()
