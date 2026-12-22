import json
import pathlib
import subprocess

import yaml

RG = "rg-sentinel-lab"
WORKSPACE = "law-sentinel-lab"
API = "2024-03-01"
TRIGGER = {"gt": "GreaterThan", "lt": "LessThan", "eq": "Equal", "ne": "NotEqual"}


def az(*args):
    return subprocess.run(["az", *args], check=True, capture_output=True, text=True).stdout.strip()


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
        "techniques": sorted({t.split(".")[0] for t in rule["relevantTechniques"]}),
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
    workspace_id = az("monitor", "log-analytics", "workspace", "show", "-g", RG, "-n", WORKSPACE, "--query", "id", "-o", "tsv")
    for path in sorted(pathlib.Path(__file__).parent.glob("*/rule.yaml")):
        rule = yaml.safe_load(path.read_text())
        url = f"https://management.azure.com{workspace_id}/providers/Microsoft.SecurityInsights/alertRules/{rule['id']}?api-version={API}"
        az("rest", "--method", "put", "--url", url, "--body", json.dumps(body(rule)), "-o", "none")
        print(f"deployed  {path.parent.name}")


if __name__ == "__main__":
    main()
