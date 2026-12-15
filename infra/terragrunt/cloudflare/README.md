# Cloudflare

The `kmontocam` Zero Trust organization uses passkeys for WARP enrollment.
Gateway DNS and proxying carry private hostname traffic from enrolled devices
to the shared `rpi5-00-ingress` tunnel.

The connector runs inside K3s and forwards requests to the
[private Istio Gateway](../../kubernetes/istio/README.md). This repository owns
the tunnel. Each project owns its hostname route.
