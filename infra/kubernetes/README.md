# K3s on rpi5-00

Set up K3s by hand on the Raspberry Pi 5. For changes to the running cluster,
see the [Istio rollout notes](istio/README.md).

## Prepare the Pi

Append `cgroup_memory=1 cgroup_enable=memory` to the existing line in
`/boot/firmware/cmdline.txt` and reboot. On Ubuntu, install the networking
tools and load VXLAN. [K3s Raspberry Pi requirements](https://docs.k3s.io/installation/requirements#raspberry-pi)

```sh
sudo apt install -y iproute2 bridge-utils
sudo modprobe vxlan
printf 'vxlan\n' | sudo tee /etc/modules-load.d/vxlan.conf
```

Ubuntu 21.10 through 23.10 may also need `linux-modules-extra-raspi` for VXLAN.
On `rpi5-00`, set `kernel=kernel_2712.img` in
`/boot/firmware/config.txt` for Istio. The previous `kernel8.img` setting
worked around a 16 KiB page-size problem affecting jemalloc. That kernel
uses a 39-bit virtual address space, which prevents the stock Envoy
binary from starting. See the [Istio kernel check](istio/README.md#prepare-the-node).
[Raspberry Pi Bookworm issue #107](https://github.com/raspberrypi/bookworm-feedback/issues/107)

## Prepare and mount the USB drive

Use one healthy USB drive, a GPT partition table, and one ext4 filesystem per
mount. On a 57.74 GiB drive, create the partitions in this order and leave the
remaining space unallocated. Use the filesystem labels to identify the volumes
during setup and their UUIDs for persistent mounts.

| Label | Size | Mount | Contents |
| --- | ---: | --- | --- |
| `rancher-config` | 2 GiB | `/etc/rancher` | K3s configuration and kubeconfig |
| `postgres` | 24 GiB | `/mnt/postgres` | PostgreSQL data and WAL in `pgdata/` |
| `garage` | 14 GiB | `/mnt/garage` | Object data in `data/` and metadata in `metadata/` |
| `prometheus` | 8 GiB | `/mnt/prometheus` | Time-series data in `data/` |
| Unallocated | About 9.7 GiB | | Future Jenkins storage or volume growth |

Use `lsblk -o PATH,TRAN,SIZE,MODEL,SERIAL,FSTYPE,UUID,MOUNTPOINTS` to identify
the target USB by model, serial, and full capacity before partitioning it.
The Pi boots from microSD. After creating and formatting the four partitions,
get their UUIDs with `lsblk --fs`. Add these entries to `/etc/fstab` and replace
any previous entry for `/etc/rancher`. Leave the boot and root entries in place.

```fstab
UUID=<RANCHER_UUID>    /etc/rancher    ext4  defaults,nofail  0  2
UUID=<POSTGRES_UUID>   /mnt/postgres   ext4  defaults,nofail  0  2
UUID=<GARAGE_UUID>     /mnt/garage     ext4  defaults,nofail  0  2
UUID=<PROMETHEUS_UUID> /mnt/prometheus ext4  defaults,nofail  0  2
```

```sh
sudo mkdir -p /etc/rancher /mnt/postgres /mnt/garage /mnt/prometheus
sudo systemctl daemon-reload
for target in /etc/rancher /mnt/postgres /mnt/garage /mnt/prometheus; do
  mountpoint -q "$target" || sudo mount "$target" || break
  findmnt --mountpoint "$target" --output TARGET,SOURCE,UUID
done
```

Check every mounted UUID against `/etc/fstab` before creating data directories.
Create workload directories only on the mounted filesystems. This keeps the
local PV paths absent from the microSD when the USB is missing. Set ownership
on the workload directories according to the container security context.

| Directory | UID:GID | Mode |
| --- | --- | --- |
| `/mnt/postgres/pgdata` | `26:26` | `0700` |
| `/mnt/garage/data`, `/mnt/garage/metadata` | Garage runtime user and group | `0700` |
| `/mnt/prometheus/data` | `1000:2000` in the existing deployment | `0770` |

Before deploying Prometheus on the new volume, set its claim size to fit
the 8 GiB partition and set a 6 GB size retention limit to leave room for
WAL and compaction. [Prometheus storage](https://prometheus.io/docs/prometheus/latest/storage/)

The [legacy PV manifests](kubectl/prod/pv.yaml) still refer to `/mnt/usb-sdb*`.
Move each claim to a volume configured for the new layout before retiring its
old mount. A partition by itself does not migrate a workload.

### Namitia database volume

The [local-storage Terragrunt unit](../terragrunt/platform/rpi5-00/local-storage)
declares the `usb-local` StorageClass and reserves the `namitia-db` PV for
`namitia/namitia-db-1`. Once the new Postgres filesystem is mounted, create
`/mnt/postgres/pgdata` with owner `26:26` and mode `0700`. Point the PV at that
directory before deploying the database. The existing local PV path is
immutable. Verify the old reservation is `Available` and the PVC is absent
before replacing it through OpenTofu.

CloudNativePG stores WAL with the data on this volume. Leave
`spec.walStorage` unset. The PVC request and the partition capacity are
independent. [CloudNativePG storage](https://cloudnative-pg.io/docs/1.30/storage/#volume-for-wal)

The `cnpg` unit manages the existing `cnpg-system/cnpg-operator` Helm
release. Use CloudNativePG 1.30.2 on K3s 1.35 with containerd 2.1 or later
for Namitia's PostgreSQL 18 and PGMQ image volume.
[CloudNativePG image volume requirements](https://cloudnative-pg.io/documentation/current/imagevolume_extensions/)

## Configure K3s

On an existing Pi, stop K3s before replacing the `/etc/rancher` mount and
restore its node-specific configuration on the new filesystem before starting
the service again. Check API readiness with `sudo k3s kubectl get --raw=/readyz`.

Create `/etc/rancher/k3s` on the mounted filesystem and put this configuration
in `/etc/rancher/k3s/config.yaml`.

```yaml
disable:
  - traefik
cluster-init: true
node-label:
  - "nodeId=00"
```

`cluster-init` starts the server with embedded etcd. K3s stores its default
data directory separately at `/var/lib/rancher/k3s`. Include that datastore
and the workload volumes in backups. [K3s server options](https://docs.k3s.io/cli/server) ·
[K3s backup and restore](https://docs.k3s.io/datastore/backup-restore)

On a network that also assigns IPv6, pin the existing IPv4 address in
`/etc/rancher/k3s/config.yaml.d/10-node-ip.yaml`. Use the node's stable LAN
address. On an existing etcd cluster, confirm the IPv4 address already
recorded for the member before setting it.

```yaml
node-ip: "<PI_LAN_IPV4>"
```

Set `K3S_VERSION` to the release you want to install on a fresh node.

```sh
: "${K3S_VERSION:?Set K3S_VERSION to the selected K3s release}"
curl -fsSL https://get.k3s.io | sudo env INSTALL_K3S_VERSION="$K3S_VERSION" sh -
sudo systemctl status k3s
sudo k3s kubectl get nodes -L nodeId
```

For remote access, copy `/etc/rancher/k3s/k3s.yaml` to a private local
kubeconfig and set its server URL to the Pi's reachable HTTPS address.
[K3s cluster access](https://docs.k3s.io/cluster-access)

### Reach the Kubernetes API over WARP

Give the API a private hostname such as `kube-api.kmontocam.com`. Declare
a private hostname route in OpenTofu and run `cloudflared` on the Pi. The
connector forwards TCP port 6443 to K3s and can keep running through a K3s
restart.

Add the hostname to the K3s `tls-san` setting and use its HTTPS URL on port
6443 in your kubeconfig. Keep the hostname in private DNS and limit access
to approved administrators in the existing Zero Trust organization.
Kubernetes authenticates the client and enforces RBAC. Test from an enrolled
device.
[Cloudflare private hostname routing](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/private-net/cloudflared/connect-private-hostname/) ·
[K3s server options](https://docs.k3s.io/cli/server)

## Connect the Cloudflare tunnel

The current Namitia pilot runs `cloudflared` in its project namespace.
The shared connector runs in `cloudflare` and can carry multiple project
hostnames on its tunnel. A connector pod can resolve
`*.svc.cluster.local` through cluster DNS and reach the private Istio
Gateway. For WARP access, private DNS must resolve `api.namitia.dev` to
the Gateway's ClusterIP from the connector. OpenTofu owns the Cloudflare
tunnel and private hostname route. The older `kmontocam.com` bindings use
the [Cloudflare Operator](cluster/base/tunnel.yaml).
[Cloudflare Kubernetes deployment](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/deployment-guides/kubernetes/) ·
[Private hostname routing](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/private-net/cloudflared/connect-private-hostname/)

Use the **Tunnel token** for the remotely managed `rpi5-00-ingress` tunnel.
Store it as key `token` in the Kubernetes Secret
`cloudflare/cluster-ingress-token`. The shared pod reads it as
`TUNNEL_TOKEN`. OpenTofu uses a separate Cloudflare management credential
through `CLOUDFLARE_API_TOKEN`.
[Cloudflare tunnel tokens](https://developers.cloudflare.com/tunnel/reference/tunnel-tokens/)

### Publish an Internet-facing hostname

Use a published application route and a proxied DNS record for a public
API. A future `api.kmontocam.com` cutover could use these OpenTofu resources.

| Cloudflare resource | Example |
| --- | --- |
| `cloudflare_zero_trust_tunnel_cloudflared_config` | Map `api.kmontocam.com` to `http://kmontocam-backend.kmontocam.svc.cluster.local:80`. |
| `cloudflare_dns_record` | Create a proxied CNAME from `api.kmontocam.com` to `<tunnel-id>.cfargotunnel.com`. |

Cloudflare receives public HTTPS and sends it through the Pi's outbound
tunnel. The destination can also be an Istio Gateway Service inside K3s.
[Cloudflare Tunnel routing](https://developers.cloudflare.com/tunnel/concepts/routing/) ·
[Cloudflare provider reference](https://developers.cloudflare.com/api/terraform/resources/zero_trust/subresources/tunnels/subresources/cloudflared/)
