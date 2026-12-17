# K3s on rpi5-00

One Raspberry Pi 5 runs the K3s control plane, embedded etcd and project
workloads. Each project has its own namespace. All projects share the node
and its microSD card.

## Boot settings

The single line in `/boot/firmware/cmdline.txt` includes
`cgroup_memory=1 cgroup_enable=memory`. These flags enable the memory
controller that K3s uses to enforce container memory limits.

In `/boot/firmware/config.txt`, `kernel=kernel_2712.img` selects the Pi 5
kernel with 16 KiB pages. The previous `kernel8.img` worked around a jemalloc
page size issue, but its 39-bit address space prevented Envoy from starting.

## Leader election

K3s and its controllers use a 60-second renewal deadline and a 90-second
lease. This gives them time to renew during microSD write stalls.

The [systemd drop-in](rpi5-00/30-leader-election.conf) lives under
`/etc/systemd/system/k3s.service.d/`. The
[K3s config drop-in](rpi5-00/30-leader-election.yaml) lives under
`/etc/rancher/k3s/config.yaml.d/`.

## DNS

K3s uses the [router’s IPv4 resolver](rpi5-00/resolv.conf) through the
[node configuration](rpi5-00/20-resolver.yaml). CoreDNS handles cluster
names and forwards external lookups to the router.

## Private ingress

The shared Cloudflare connector runs in the `cloudflare` namespace.
CoreDNS resolves private service hostnames to the [Istio Gateway](istio/README.md).

## PostgreSQL

CloudNativePG runs one shared PostgreSQL cluster in `cnpg-system`.
Projects use separate databases on `cnpg-rw.cnpg-system.svc.cluster.local:5432`.
The cluster limits network logins by database. The projects own their schemas
and migrations.

## Storage

K3s stores the cluster state, container images and `local-path` volumes
on the same filesystem. The [provisioner](https://github.com/rancher/local-path-provisioner#cons)
doesn't enforce volume sizes. A growing volume can exhaust space for etcd.

| Workload | Storage budget |
| --- | ---: |
| PostgreSQL data and WAL | 2 GiB |
| Garage | 8 GiB |
| Jenkins | 1 GiB |

Prometheus stores its short-lived history in RAM. [Pi monitoring](rpi5-00/monitoring)

The [kubelet](rpi5-00/kubelet.conf) removes unused images and rotates
container logs. [Journald](rpi5-00/journald.conf) limits how much space
the system journal can use.
