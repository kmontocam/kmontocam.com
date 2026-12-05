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

## Mount the USB storage

Find the ext4 filesystem UUIDs with `lsblk --fs`. Fill in the two
placeholders and add the entries to `/etc/fstab` alongside the boot and root
mounts.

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

Check each mount before starting K3s. With `nofail`, a missing USB drive can
leave an empty mount directory on the SD card. Confirm that `findmnt
--mountpoint` reports the intended USB filesystem before using a local PV.
Set these permissions on the root of each new filesystem.

| Mount | Workload | UID:GID | Mode |
| --- | --- | --- | --- |
| `/mnt/usb-sdb1` | CloudNativePG | `26:26` | `0770` |
| `/mnt/usb-sdb2` | Prometheus | `1000:2000` | `0770` |
| `/mnt/usb-sdb5` | Jenkins | `1000:1000` | `0770` |

For CloudNativePG, run `sudo chown 26:26 /mnt/usb-sdb1` and
`sudo chmod 0770 /mnt/usb-sdb1`. The
[PersistentVolume manifests](kubectl/prod/pv.yaml) use these mount paths.

### Namitia database volume

The `local-storage` Terragrunt unit declares the `usb-local` StorageClass
and reserves a 2 GiB volume for `namitia/namitia-db-1`. Verify that
`findmnt --mountpoint /mnt/usb-sdb1` shows the expected USB UUID before
creating `/mnt/usb-sdb1/namitia-db` with owner `26:26` and mode `0700`.
Leave the existing PostgreSQL data directory in place.

The `cnpg` unit manages the existing `cnpg-system/cnpg-operator` Helm
release. Use CloudNativePG 1.30.2 on K3s 1.35 with containerd 2.1 or later
for Namitia's PostgreSQL 18 and PGMQ image volume.
[CloudNativePG image volume requirements](https://cloudnative-pg.io/documentation/current/imagevolume_extensions/)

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
