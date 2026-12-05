# K3s on rpi5-00

Manual setup for the Raspberry Pi 5. Use the
[private Istio rollout notes](istio/README.md) for changes to the running cluster.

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
The Pi notes record `kernel=kernel8.img` in `/boot/firmware/config.txt` as a
Bookworm workaround for a 16 KiB page-size issue affecting jemalloc.
[Raspberry Pi Bookworm issue #107](https://github.com/raspberrypi/bookworm-feedback/issues/107)

## Mount the USB storage

Use `lsblk --fs` to identify the ext4 filesystems. Replace the two UUID
placeholders with the values for the intended disks. Add these entries to
`/etc/fstab` alongside the existing boot and root mounts.

```fstab
UUID=<RANCHER_UUID>                        /etc/rancher  ext4  defaults,nofail  0  2
UUID=<USB_SDB1_UUID>                       /mnt/usb-sdb1 ext4  defaults,nofail  0  2
UUID=af17c543-fe84-47ea-83b7-6d728ae185b7  /mnt/usb-sdb2 ext4  defaults,nofail  0  2
UUID=ce2d0299-3d55-47c2-bf04-15511cf45224  /mnt/usb-sdb3 ext4  defaults,nofail  0  2
UUID=ec002bd8-d99c-4ca3-ad7e-2119eb163222  /mnt/usb-sdb5 ext4  defaults,nofail  0  2
UUID=8dfcdeb7-95b6-445e-b990-0ac253df196a  /mnt/usb-sdb6 ext4  defaults,nofail  0  2
```

```sh
sudo mkdir -p /etc/rancher /mnt/usb-sdb1 /mnt/usb-sdb2 /mnt/usb-sdb3 /mnt/usb-sdb5 /mnt/usb-sdb6
sudo findmnt --verify
sudo systemctl daemon-reload
sudo mount -a
findmnt --mountpoint /etc/rancher
for partition in 1 2 3 5 6; do
  findmnt --mountpoint "/mnt/usb-sdb${partition}"
done
```

Check that each path is mounted from the expected filesystem before starting
K3s or setting ownership. For a fresh mount, set the owner and mode on the
mount root.

| Mount | Workload | UID:GID | Mode |
| --- | --- | --- | --- |
| `/mnt/usb-sdb1` | CloudNativePG | `26:26` | `0770` |
| `/mnt/usb-sdb2` | Prometheus | `1000:2000` | `0770` |
| `/mnt/usb-sdb5` | Jenkins | `1000:1000` | `0770` |

For example, run `sudo chown 26:26 /mnt/usb-sdb1` and
`sudo chmod 0770 /mnt/usb-sdb1` for CloudNativePG. The
[existing PV manifests](kubectl/prod/pv.yaml) refer to the USB mount paths.

## Configure K3s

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

For a fresh install, set `K3S_VERSION` to the selected release and run:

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

Use a private management hostname such as `kube-api.kmontocam.com`. An
OpenTofu-managed private hostname route sends TCP port 6443 through a dedicated
tunnel to a `cloudflared` service on the Pi. Running the connector on the
host keeps the management path available while K3s workloads restart.

Add the management hostname to the K3s `tls-san` configuration and point the
local kubeconfig at that HTTPS hostname on port 6443. Restrict the hostname
and port to approved administrators in the existing Zero Trust organization.
Kubernetes still authenticates the kubeconfig and checks RBAC. Keep this
hostname in private DNS and verify reachability from an enrolled device.
[Cloudflare private hostname routing](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/private-net/cloudflared/connect-private-hostname/) ·
[K3s server options](https://docs.k3s.io/cli/server)

## Connect the Cloudflare tunnel

Namitia runs `cloudflared` as a Deployment in K3s. The pod can resolve
`*.svc.cluster.local` through cluster DNS and reach the private Istio
Gateway. For WARP access, private DNS must resolve `api.namitia.dev` to
the Gateway's ClusterIP from the connector. OpenTofu owns the Cloudflare
tunnel and private hostname route. The older `kmontocam.com` bindings use
the [Cloudflare Operator](cluster/base/tunnel.yaml).
[Cloudflare Kubernetes deployment](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/deployment-guides/kubernetes/) ·
[Private hostname routing](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/private-net/cloudflared/connect-private-hostname/)

In Cloudflare, open **Networking → Tunnels → namitia-dev → Overview** and copy
the **Tunnel token**. Store it as key `token` in the Kubernetes Secret
`cloudflared-token` in namespace `namitia`. The pod receives it as
`TUNNEL_TOKEN`. The separate `CLOUDFLARE_API_TOKEN` is for Cloudflare
management calls from OpenTofu.
[Cloudflare tunnel tokens](https://developers.cloudflare.com/tunnel/reference/tunnel-tokens/)

### Publish an Internet-facing hostname

For a public API, OpenTofu declares a published application route and a
proxied DNS record. For example, a future cutover for `api.kmontocam.com`
could use these values.

| Cloudflare resource | Example |
| --- | --- |
| `cloudflare_zero_trust_tunnel_cloudflared_config` | Map `api.kmontocam.com` to `http://kmontocam-backend.kmontocam.svc.cluster.local:80`. |
| `cloudflare_dns_record` | Create a proxied CNAME from `api.kmontocam.com` to `<tunnel-id>.cfargotunnel.com`. |

Cloudflare receives public HTTPS and sends it through the Pi's outbound
tunnel. The destination can also be an Istio Gateway Service inside K3s.
[Cloudflare Tunnel routing](https://developers.cloudflare.com/tunnel/concepts/routing/) ·
[Cloudflare provider reference](https://developers.cloudflare.com/api/terraform/resources/zero_trust/subresources/tunnels/subresources/cloudflared/)
