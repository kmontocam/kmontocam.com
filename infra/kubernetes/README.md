# K3s on rpi5-00

One Raspberry Pi 5 runs the K3s control plane, embedded etcd, and project
workloads. Projects share the node and use separate namespaces.

The single line in `/boot/firmware/cmdline.txt` includes
`cgroup_memory=1 cgroup_enable=memory` to enable memory limits. In
`/boot/firmware/config.txt`, `kernel=kernel_2712.img` selects the Pi 5 kernel
with 16 KiB pages. The 39-bit address space in `kernel8.img` prevents Envoy
from starting.

The shared Cloudflare connector runs in the `cloudflare` namespace and reaches
the [private Istio Gateway](istio/README.md) through CoreDNS.
