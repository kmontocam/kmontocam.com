# Pi monitoring

Open [Grafana](https://grafana.kmontocam.com/) over personal WARP. The Pi and k3s dashboard shows node resources, etcd latency, and pod health. The Jenkins dashboard shows release agents.

## Deploy

Set `overlay` to the overlay with all dashboards and discovery rules for this cluster. For host monitoring alone, use `infra/kubernetes/rpi5-00/monitoring/base`.

App overlays require Kustomize 5.8 or newer. Check `kubectl version --client` for the bundled version.

Before deploying Beyla, check for `/sys/kernel/btf/vmlinux` on the Pi. [Raspberry Pi BTF guide](https://kmontocam.com/notes/raspberry-pi-btf/)

A Prometheus restart clears its in-memory history.

```sh
kubectl --context rpi5-k3s-cluster diff --server-side --field-manager=pi-monitoring -k "$overlay"
kubectl --context rpi5-k3s-cluster apply --server-side --field-manager=pi-monitoring -k "$overlay"
```

If the diff reports a field ownership conflict, review the override with `--force-conflicts` on the diff command. Add the flag to the apply command only after reviewing the override.

In Grafana Explore, `up{job="beyla"}` should return `1` for each Beyla target. If the last project removes Beyla, apply the base and delete the remaining Beyla DaemonSet and Service.

## Traces

Send OTLP HTTP traces to `http://tempo.monitoring.svc.cluster.local:4318/v1/traces`. Add the `observability.kmontocam.com/otlp-client: "true"` label to the sending pod template. Tempo is reachable only inside the cluster. Its query port accepts traffic from Grafana.

Select **Tempo** in Grafana Explore to search for traces. Tempo stores traces on the Pi's local volume and retains blocks for 72 hours.

## Kiali

Open [Kiali](https://kiali.kmontocam.com/) over personal WARP.

Reconcile the monitoring overlay, then apply the
[Pi Kiali unit](../../../terragrunt/platform/rpi5-00/kiali) with Terragrunt.
The unit installs Kiali and issues its Prometheus client certificate.
Create the namespaces listed in the unit before applying it.

```sh
terragrunt apply --working-dir infra/terragrunt/platform/rpi5-00/private-gateway
terragrunt apply --working-dir infra/terragrunt/platform/rpi5-00/kiali
terragrunt apply --working-dir infra/terragrunt/platform/rpi5-00/kiali-cloudflare
```
