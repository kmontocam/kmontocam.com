# Pi monitoring

Open [Grafana](https://grafana.kmontocam.com/) over personal WARP. The Pi and k3s dashboard shows node resources, etcd latency, and pod health. The Jenkins dashboard shows release agents.

## Deploy

Set `overlay` to the project overlay for app metrics or to `infra/kubernetes/rpi5-00/monitoring/base` for host monitoring alone. The project overlay adds its dashboards and discovery rules.

App overlays require Kustomize 5.8 or newer. Check `kubectl version --client` for the bundled version.

Before deploying Beyla, check for `/sys/kernel/btf/vmlinux` on the Pi. [Raspberry Pi BTF guide](https://kmontocam.com/notes/raspberry-pi-btf/)

```sh
kubectl --context rpi5-k3s-cluster diff --server-side --field-manager=pi-monitoring -k "$overlay"
kubectl --context rpi5-k3s-cluster apply --server-side --field-manager=pi-monitoring -k "$overlay"
```

During migration, review field conflicts with `kubectl diff --server-side --force-conflicts` before letting the platform take ownership of those fields. A Prometheus restart clears its in-memory history.

In Grafana Explore, `up{job="beyla"}` should return `1` for each Beyla target. If the last project removes Beyla, apply the base and delete the remaining Beyla DaemonSet and Service.
