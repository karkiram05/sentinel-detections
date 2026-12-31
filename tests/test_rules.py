import re
import sys
import uuid
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
from build_bicep import AUTOMATION, render, render_automation  # noqa: E402
from lab import body, iso, load_rule, rule_dirs  # noqa: E402

RULES = rule_dirs()
REQUIRED = {"id", "name", "description", "severity", "maturity", "requiredDataConnectors", "queryFrequency",
            "queryPeriod", "triggerOperator", "triggerThreshold", "tactics", "relevantTechniques", "query"}
SEVERITIES = {"Informational", "Low", "Medium", "High"}
TACTICS = {"Reconnaissance", "ResourceDevelopment", "InitialAccess", "Execution", "Persistence",
           "PrivilegeEscalation", "DefenseEvasion", "CredentialAccess", "Discovery", "LateralMovement",
           "Collection", "CommandAndControl", "Exfiltration", "Impact"}


def minutes(duration):
    value, unit = int(duration[:-1]), duration[-1]
    return value * {"m": 1, "h": 60, "d": 1440}[unit]


@pytest.fixture(params=RULES, ids=[d.name for d in RULES])
def rule_dir(request):
    return request.param


def test_folder_has_every_file(rule_dir):
    for name in ("rule.yaml", "rule.bicep", "notes.md", "fired.png"):
        assert (rule_dir / name).is_file(), f"{rule_dir.name} is missing {name}"
    assert (rule_dir / "test.ps1").is_file() or (rule_dir / "test.sh").is_file(), f"{rule_dir.name} has no test"


def test_bicep_matches_yaml(rule_dir):
    assert (rule_dir / "rule.bicep").read_text() == render(rule_dir), "run tools/build_bicep.py"


def test_folder_name_is_numbered(rule_dir):
    assert re.fullmatch(r"\d{2}-[a-z0-9-]+", rule_dir.name)


def test_metadata(rule_dir):
    rule = load_rule(rule_dir)
    assert REQUIRED <= rule.keys(), f"missing {REQUIRED - rule.keys()}"
    uuid.UUID(rule["id"])
    assert rule["severity"] in SEVERITIES
    assert rule["tactics"] and set(rule["tactics"]) <= TACTICS
    assert rule["relevantTechniques"]
    for technique in rule["relevantTechniques"] + rule.get("sentinelTechniques", []):
        assert re.fullmatch(r"T\d{4}(\.\d{3})?", technique)


def test_maturity_matches_evidence(rule_dir):
    level = load_rule(rule_dir)["maturity"]
    assert level in (1, 2, 3)
    notes = (rule_dir / "notes.md").read_text()
    if level >= 2:
        assert (rule_dir / "fired.png").is_file(), "level 2 needs a screenshot of the rule firing"
        assert "**Result" in notes or "**Test:**" in notes, "level 2 needs the test written down"
    if level >= 3:
        assert "## What could trigger it by mistake" in notes, "level 3 needs known false alarms"
        assert "## How an attacker could avoid it" in notes, "level 3 needs known evasions"


def test_schedule(rule_dir):
    rule = load_rule(rule_dir)
    frequency, period = minutes(rule["queryFrequency"]), minutes(rule["queryPeriod"])
    assert 5 <= frequency <= period <= 14 * 1440
    if "ingestion_time()" in rule["query"]:
        assert period > frequency, "late events need a look-back longer than the schedule"
    iso(rule["queryFrequency"])


def test_query_reads_its_declared_table(rule_dir):
    rule = load_rule(rule_dir)
    tables = {t for c in rule["requiredDataConnectors"] for t in c["dataTypes"]}
    used = set(re.findall(r"^\s*(?:let \w+ = )?(\w+)\s*$", rule["query"], re.M)) | {rule["query"].split()[0]}
    assert used & tables, f"query reads none of {tables}"
    assert all(t in tables for t in used if t[0].isupper()), f"query reads a table not declared: {used - tables}"


def test_entity_columns_are_projected(rule_dir):
    rule = load_rule(rule_dir)
    projected = rule["query"].strip().splitlines()[-1]
    assert projected.lstrip("| ").startswith("project ")
    for entity in rule.get("entityMappings", []):
        for field in entity["fieldMappings"]:
            assert re.search(rf"\b{field['columnName']}\b", projected), field["columnName"]


def test_alert_time_comes_from_the_event(rule_dir):
    projected = load_rule(rule_dir)["query"].strip().splitlines()[-1]
    assert re.search(r"\bTimeGenerated\b", projected), "without TimeGenerated, Sentinel dates the alert at the start of the query window"


def test_deploy_body_builds(rule_dir):
    props = body(load_rule(rule_dir))["properties"]
    assert props["queryFrequency"].startswith("PT")
    assert props["incidentConfiguration"]["createIncident"] is True


def test_repeated_alerts_join_one_incident(rule_dir):
    grouping = body(load_rule(rule_dir))["properties"]["incidentConfiguration"]["groupingConfiguration"]
    assert grouping["enabled"], "set groupAlerts, or one event can open two incidents (docs/what-broke.md)"


def test_ids_are_unique():
    ids = [load_rule(d)["id"] for d in RULES]
    assert len(ids) == len(set(ids))


def test_automation_covers_every_rule():
    assert AUTOMATION.is_file() and AUTOMATION.read_text() == render_automation(), "run tools/build_bicep.py"
    text = AUTOMATION.read_text()
    for d in RULES:
        assert load_rule(d)["id"] in text
