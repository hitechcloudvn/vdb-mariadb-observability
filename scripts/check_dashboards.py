#!/usr/bin/env python3
"""Sanity checks for Grafana dashboards and the metrics they and the alert rules use.

usage: check_dashboards.py [--scrape FILE]
  Without --scrape: structural checks of grafana/dashboards/*.json.
  With --scrape (output of the exporter's /metrics): also check that every metric used by
  dashboards and prometheus/alerts.yml exists, except replica-only metrics.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
METRIC = re.compile(r"\b(mysql_[a-z0-9_]+)")
REPLICA_ONLY = ("mysql_slave_status_",)


def check_dashboard(path: Path, errors: list[str]) -> set[str]:
    def err(msg: str) -> None:
        errors.append(f"{path.name}: {msg}")

    try:
        dash = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        err(f"invalid JSON: {exc}")
        return set()
    for key in ("uid", "title", "panels", "schemaVersion"):
        if key not in dash:
            err(f"missing '{key}'")
    if not re.fullmatch(r"[a-zA-Z0-9_-]{1,40}", str(dash.get("uid", ""))):
        err("uid must be 1-40 characters [a-zA-Z0-9_-]")
    if "__inputs" in dash or "${DS_" in path.read_text(encoding="utf-8"):
        err(
            "export 'for sharing externally' is not supported; use the $datasource variable"
        )
    variables = {v.get("name") for v in dash.get("templating", {}).get("list", [])}
    if "datasource" not in variables:
        err("needs a 'datasource' template variable")

    metrics: set[str] = set()
    ids: set[int] = set()
    for panel in dash.get("panels", []):
        pid = panel.get("id")
        title = panel.get("title", "?")
        if not isinstance(pid, int) or pid in ids:
            err(f"panel '{title}': missing or duplicate id {pid}")
        ids.add(pid if isinstance(pid, int) else -1)
        grid = panel.get("gridPos", {})
        if not all(isinstance(grid.get(k), int) for k in ("x", "y", "w", "h")):
            err(f"panel '{title}': incomplete gridPos")
        elif grid["x"] + grid["w"] > 24:
            err(f"panel '{title}': wider than the 24-column grid")
        if panel.get("type") == "row":
            continue
        targets = panel.get("targets", [])
        if not targets:
            err(f"panel '{title}': no targets")
        for t in targets:
            expr = t.get("expr", "")
            if not expr:
                err(f"panel '{title}': target {t.get('refId')} has no expr")
            if t.get("datasource", {}).get("uid") != "${datasource}":
                err(f"panel '{title}': target must use the ${{datasource}} variable")
            if "mysql_" in expr and "$instance" not in expr:
                err(f"panel '{title}': expression ignores the $instance filter")
            if expr.count("(") != expr.count(")") or expr.count("{") != expr.count("}"):
                err(f"panel '{title}': unbalanced brackets in {expr!r}")
            metrics |= set(METRIC.findall(expr))
    return metrics


def scraped_names(path: Path) -> set[str]:
    names = set()
    for line in path.read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            names.add(re.split(r"[{ ]", line, maxsplit=1)[0])
    return names


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--scrape", type=Path)
    args = parser.parse_args()

    errors: list[str] = []
    dashboards = sorted((ROOT / "grafana" / "dashboards").glob("*.json"))
    if not dashboards:
        errors.append("no dashboards found")
    used: set[str] = set()
    for path in dashboards:
        used |= check_dashboard(path, errors)
    used |= set(
        METRIC.findall((ROOT / "prometheus" / "alerts.yml").read_text(encoding="utf-8"))
    )

    if args.scrape:
        available = scraped_names(args.scrape)
        for name in sorted(used):
            if name.startswith(REPLICA_ONLY):
                continue
            if name not in available:
                errors.append(f"metric {name} is used but not exported")
        print(
            f"checked {len(used)} metrics against {len(available)} exported series names"
        )

    for e in errors:
        print(f"ERROR {e}")
    print(f"{len(dashboards)} dashboard(s), {len(errors)} error(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
