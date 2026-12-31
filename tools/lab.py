import pathlib
import subprocess

import yaml

RG = "rg-sentinel-lab"
WORKSPACE = "law-sentinel-lab"
DETECTIONS = pathlib.Path(__file__).resolve().parent.parent / "detections"


def az(*args):
    result = subprocess.run(["az", *args], capture_output=True, text=True)
    if result.returncode:
        raise SystemExit(f"az {args[0]} failed:\n{result.stderr.strip()}")
    return result.stdout.strip()


def rule_dirs(names=None):
    dirs = sorted(p.parent for p in DETECTIONS.glob("*/rule.yaml"))
    if not names:
        return dirs
    picked = [d for d in dirs if any(d.name == n or d.name.startswith(f"{n}-") for n in names)]
    missing = [n for n in names if not any(d.name == n or d.name.startswith(f"{n}-") for d in picked)]
    if missing:
        raise SystemExit(f"no rule folder for: {', '.join(missing)}")
    return picked


def load_rule(rule_dir):
    return yaml.safe_load((rule_dir / "rule.yaml").read_text())


MATURITY = {1: "draft", 2: "tested", 3: "tuned"}
TRIGGER = {"gt": "GreaterThan", "lt": "LessThan", "eq": "Equal", "ne": "NotEqual"}


def iso(duration):
    value, unit = int(duration[:-1]), duration[-1]
    return f"P{value}D" if unit == "d" else f"PT{value}{unit.upper()}"


def body(rule):
    props = {
        "displayName": rule["name"],
        "description": f'{rule["description"].strip()}\nMaturity: level {rule["maturity"]}, {MATURITY[rule["maturity"]]}.',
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
                "enabled": "groupAlerts" in rule,
                "reopenClosedIncident": False,
                "lookbackDuration": iso(rule.get("groupAlerts", "5h")),
                "matchingMethod": "AllEntities",
            },
        },
    }
    return {"kind": "Scheduled", "properties": props}
