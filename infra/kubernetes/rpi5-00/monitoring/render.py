#!/usr/bin/env python3
"""Render platform monitoring with dashboards and Beyla rules from the project config."""

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

BASE = Path(__file__).resolve().parent / "base"


def config_map(name, files, **options):
    return {"name": name, "namespace": "monitoring", "files": files, **options}


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n", encoding="utf-8")


def add_dashboards(stage, overlay, dashboards):
    settings = json.loads((BASE / "dashboards.json").read_text(encoding="utf-8"))
    volumes, mounts = [], []
    for folder_uid, dashboard in sorted(dashboards.items()):
        if not re.fullmatch(r"[a-z0-9](?:[a-z0-9-]{0,38}[a-z0-9])?", folder_uid):
            raise ValueError(f"Invalid Grafana folder UID: {folder_uid}")
        volume = f"{folder_uid}-dashboards"
        name = f"grafana-{volume}"
        path = f"/var/lib/grafana/{volume}"
        dashboard_dir = stage / "project-dashboards" / folder_uid
        dashboard_dir.mkdir(parents=True)
        files = []
        for filename, contents in sorted(dashboard["files"].items()):
            if not re.fullmatch(r"[a-zA-Z0-9_-][a-zA-Z0-9_.-]*\.json", filename):
                raise ValueError(f"Invalid Grafana dashboard filename: {filename}")
            asset = dashboard_dir / filename
            asset.write_text(contents, encoding="utf-8")
            files.append(f"{filename}={asset.relative_to(stage)}")
        overlay["configMapGenerator"].append(
            config_map(name, files, options={"disableNameSuffixHash": True})
        )
        volumes.append({"name": volume, "configMap": {"name": name}})
        mounts.append({"name": volume, "mountPath": path, "readOnly": True})
        settings["providers"].append({
            "name": folder_uid,
            "folder": dashboard["folder"],
            "folderUid": folder_uid,
            "type": "file",
            "updateIntervalSeconds": 30,
            "options": {"path": path},
        })
    write_json(stage / "dashboards.json", settings)
    overlay["configMapGenerator"].append(
        config_map("grafana-config", ["dashboards.yaml=dashboards.json"], behavior="merge")
    )
    patch = {
        "apiVersion": "apps/v1",
        "kind": "Deployment",
        "metadata": {"name": "grafana", "namespace": "monitoring"},
        "spec": {"template": {"spec": {
            "volumes": volumes,
            "containers": [{"name": "grafana", "volumeMounts": mounts}],
        }}},
    }
    overlay["patches"] = [{"patch": json.dumps(patch)}]


def add_beyla(stage, overlay, instrument):
    settings = json.loads((BASE / "beyla-config.json").read_text(encoding="utf-8"))
    settings["discovery"]["instrument"] = instrument
    write_json(stage / "beyla-config.json", settings)
    prometheus = (BASE / "prometheus.yml").read_text(encoding="utf-8")
    scrape = (BASE / "beyla-scrape.yml").read_text(encoding="utf-8")
    (stage / "prometheus.yml").write_text(f"{prometheus}\n{scrape}", encoding="utf-8")
    overlay["resources"].append("base/beyla.yaml")
    overlay["configMapGenerator"].extend([
        config_map("beyla-config", ["beyla-config.yml=beyla-config.json"]),
        config_map("prometheus-config", ["prometheus.yml"], behavior="merge"),
    ])


def main():
    config_path = os.environ.get("RPI5_PROJECT_CONFIG")
    if not config_path:
        raise SystemExit("Set RPI5_PROJECT_CONFIG to the private Pi project configuration.")
    config = json.loads(subprocess.check_output([
        "terragrunt", "render", "--json", "--config", str(Path(config_path).expanduser().resolve()),
    ]))
    monitoring = config["locals"].get("monitoring", {})
    with tempfile.TemporaryDirectory() as directory:
        stage = Path(directory)
        shutil.copytree(BASE, stage / "base")
        overlay = {
            "apiVersion": "kustomize.config.k8s.io/v1beta1",
            "kind": "Kustomization",
            "resources": ["base"],
            "configMapGenerator": [],
        }
        if monitoring.get("dashboards"):
            add_dashboards(stage, overlay, monitoring["dashboards"])
        if monitoring.get("beyla_instrument"):
            add_beyla(stage, overlay, monitoring["beyla_instrument"])
        write_json(stage / "kustomization.yaml", overlay)
        subprocess.run(["kubectl", "kustomize", str(stage)], check=True)


if __name__ == "__main__":
    try:
        main()
    except (KeyError, OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
