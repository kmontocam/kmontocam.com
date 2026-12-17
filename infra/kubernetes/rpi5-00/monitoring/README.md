# Pi monitoring

[Grafana](https://grafana.kmontocam.com/) is available through personal WARP. The
Pi and k3s dashboard tracks host resources, etcd latency, and pod health. The
Jenkins dashboard tracks release agents across projects.

## Apply on the Pi

Beyla needs `/sys/kernel/btf/vmlinux` on the Pi. The
[Raspberry Pi BTF guide](https://kmontocam.com/notes/raspberry-pi-btf/) covers the
kernel build and trial boot. Changing the Prometheus configuration restarts
Prometheus and clears its RAM-backed history.

From the repository root, set `RPI5_PROJECT_CONFIG` to the private project
configuration used by the rest of the Pi platform. Render the manifests with
Python 3, Terragrunt, and kubectl.

```sh
manifest=$(mktemp)
python3 infra/kubernetes/rpi5-00/monitoring/render.py > "$manifest"
kubectl --context rpi5-k3s-cluster diff --server-side --field-manager=pi-monitoring -f "$manifest"
kubectl --context rpi5-k3s-cluster apply --server-side --field-manager=pi-monitoring -f "$manifest"
```

If server-side apply reports a field conflict, inspect the diff with
`kubectl diff --server-side --force-conflicts`. Force the apply only when the
conflicting fields belong to the shared stack. Matching fields can remain
shared with the previous field manager after the migration.

Check the `monitoring` and `grafana` Deployments. When the project
configuration supplies discovery rules, check the `beyla` DaemonSet and query
`up{job="beyla"}` in Grafana Explore.

When removing the last discovery rule, apply the new manifests, then delete
the old Beyla resources. Kubernetes apply leaves omitted resources in place.

```sh
kubectl --context rpi5-k3s-cluster -n monitoring delete daemonset/beyla service/beyla --ignore-not-found
```

Prometheus scrapes every 30 seconds. It retains up to 24 hours with a 160 MB
retention target and a 256 MiB RAM volume. Grafana uses a separate RAM volume.

## Project inputs

Projects declare their monitoring inputs in `RPI5_PROJECT_CONFIG`.
`monitoring.dashboards` maps a folder UID to its `folder` title and a `files`
map of JSON filenames to dashboard contents. `monitoring.beyla_instrument`
contains Beyla discovery rules. Keep service selectors and route templates in
the project repository.
