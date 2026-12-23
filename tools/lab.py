import pathlib
import subprocess

import yaml

RG = "rg-sentinel-lab"
WORKSPACE = "law-sentinel-lab"
DETECTIONS = pathlib.Path(__file__).resolve().parent.parent / "detections"


def az(*args):
    return subprocess.run(["az", *args], check=True, capture_output=True, text=True).stdout.strip()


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
