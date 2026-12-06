# Shared Istio ingress

K3s runs on `rpi5-00` with a namespace per project. The core repo owns Istio
and the shared gateways. Each project owns its `HTTPRoute` and Service.

## Environments and state

The Terragrunt units for the Pi live in `infra/terragrunt/platform/rpi5-00/`.
They call OpenTofu modules under `infra/terragrunt/modules/kubernetes/`.
The platform configuration supplies the kubeconfig context and S3 backend.
The Istio unit also configures the Helm provider.

| Unit | Resources |
| --- | --- |
| [`istio-system`](../../terragrunt/platform/rpi5-00/istio-system/terragrunt.hcl) | Gateway API resources and the Istio base and control-plane Helm releases |
| [`private-gateway`](../../terragrunt/platform/rpi5-00/private-gateway/terragrunt.hcl) | Ingress namespace, private HTTPS listeners, internal DNS, and access-log policy |
| [`cloudflared`](../../terragrunt/platform/rpi5-00/cloudflared/terragrunt.hcl) | Shared connector for public and private web hostnames |

Each unit has a locked S3 state key under `tfstate/platform/rpi5-00/`.
Terragrunt orders `istio-system` before `private-gateway`.

The shared connector runs one replica in `cloudflare`. Create the
`cloudflare/cluster-ingress-token` Secret with key `token` before applying
the Deployment. The token belongs to the `rpi5-00-ingress` tunnel. Create
the namespace with the connector unit's `kubectl_manifest.namespace` resource
before adding the Secret.

Project environments live in each project's repo. Namitia's dev unit,
`infra/live/dev/cf-tunnel`, calls its `infra/modules/cf-tunnel` module and
reads the dev hostname from `infra/live/dev/env.hcl`. It has its own S3
state under `tfstate/namitia/`. The workload uses the `namitia` namespace
on the shared cluster. [Namitia dev infrastructure PR](https://github.com/kmontocam/namitia/pull/258)

Use the existing Cloudflare Zero Trust organization. Manage shared WARP
enrollment rules and device profiles in a Cloudflare account unit. Projects
own their hostname routes and can attach them to the core tunnel.
Declare public DNS with the published application route. Use private DNS
for WARP-only origins. The Cloudflare rollout can be reviewed separately
from these K3s units.

## Public service

OpenTofu declares the proxied DNS record and the published application rule.
Point that rule at the public Gateway's internal Service and preserve the request
hostname. Add the project's `HTTPRoute` to select the backend.
[Cloudflare Tunnel routing](https://developers.cloudflare.com/tunnel/concepts/routing/)

```mermaid
sequenceDiagram
    participant B as Browser
    participant E as Cloudflare edge
    box Kubernetes
        participant C as cloudflared
        participant G as Public Gateway
        participant S as Public service
    end

    C->>E: Open outbound tunnel
    Note over B,E: Proxied DNS points the public hostname to the tunnel
    B->>E: HTTPS request for the public host
    E->>C: Forward through the published application route
    C->>G: Connect to the Gateway's internal Service
    G->>S: Match the HTTPRoute and forward to the backend
    S-->>G: Response
    G-->>C: Response
    C-->>E: Response over the tunnel
    E-->>B: HTTPS response
```

## Private service

OpenTofu declares the private hostname route and the WARP policy. Private DNS
maps the hostname to the private Gateway's ClusterIP from the connector.
The Gateway serves HTTPS and uses the hostname to select the project's route.
[Cloudflare private hostname routing](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/private-net/cloudflared/connect-private-hostname/)

```mermaid
sequenceDiagram
    participant D as Enrolled WARP device
    participant E as Cloudflare Zero Trust
    box Kubernetes
        participant C as cloudflared
        participant G as Private Gateway
        participant S as Private service
    end

    C->>E: Open outbound tunnel
    D->>E: Resolve the private hostname through WARP
    E-->>D: Return a Gateway routing IP
    D->>E: Connect over WARP
    E->>E: Check the Gateway policy
    E->>C: Forward through the private hostname route
    C->>C: Resolve the hostname to the Gateway's ClusterIP
    C->>G: Forward the HTTPS connection
    G->>S: Terminate TLS and match the HTTPRoute
    S-->>G: Response
    G-->>C: Response
    C-->>E: Response over the tunnel
    E-->>D: Response over WARP
```

## Prepare the node

The [K3s setup README](../README.md) covers the Pi boot settings and disk mounts.

1. Verify that the node is Ready and record its K3s version, server options,
   datastore type, ingress classes, bound PVCs, and current workloads.
2. For data you plan to keep, back up the datastore and workload volumes.
   Keep the K3s server token with the datastore backup and test the restore
   away from the live node.
   [K3s backup and restore](https://docs.k3s.io/datastore/backup-restore)
3. Upgrade K3s one minor at a time. Patch 1.31 before upgrading to 1.32
   and then 1.33. Keep the server options. After each step, check that the node
   is Ready and that the workloads, volumes, tunnel, and ingress still work.
   [K3s upgrades](https://docs.k3s.io/upgrades)
4. On K3s 1.33 or later, verify that the Pi can pull the Istio images.
   Apply `istio-system` first. It installs Gateway API v1.7.0, followed by the
   Istio 1.32.1 base and control plane. Then apply `private-gateway`. Istio
   creates the Gateway Deployment and Service.
   [Istio support matrix](https://istio.io/latest/docs/releases/supported-releases/) ·
   [Istio Gateway API](https://istio.io/latest/docs/tasks/traffic-management/ingress/gateway-api/) ·
   [Istio Helm charts](https://istio.io/latest/docs/setup/install/helm/)

On `rpi5-00`, Envoy in Istio 1.32.1 aborts on the 39-bit
`kernel8.img` build and starts on `kernel_2712.img`, which uses a
47-bit virtual address space and 16 KiB pages. Verify the running kernel
with `uname -r`, its page size with `getconf PAGE_SIZE`, and the
Gateway pod with `kubectl -n istio-ingress rollout status deployment/private-istio`.
For a one-time trial, copy `config.txt` to `tryboot.txt`, change the
kernel in the copy, and run `sudo reboot '0 tryboot'`. A normal reboot
uses `config.txt` again. Check the existing workloads before making
the trial setting permanent.
[Raspberry Pi tryboot](https://www.raspberrypi.com/documentation/computers/raspberry-pi.html#fail-safe-os-updates-tryboot)
[Raspberry Pi kernel configuration](https://github.com/raspberrypi/linux/issues/4375) ·
[Envoy startup issue](https://github.com/envoyproxy/envoy/issues/23339)

The later PostgreSQL 18 rollout uses a PGMQ image volume. Upgrade through K3s
1.34 to 1.35 before the shared CloudNativePG upgrade. Kubernetes 1.35 enables
`ImageVolume` by default. Verify containerd 2.1 or later and confirm the
database volume's USB mount before provisioning the Cluster.
[CloudNativePG image volume requirements](https://cloudnative-pg.io/documentation/current/imagevolume_extensions/)

## Manage the shared gateway

The platform units use the same kubeconfig as `kubectl`. They read
`KUBECONFIG`, or `~/.kube/config` if it is unset, and select the
`rpi5-k3s-cluster` context. Set `KUBECONFIG_PATH` or
`KUBECONFIG_CONTEXT` only when using a different file or context name.
Keep paths absolute or relative to `~/`.

```sh
kubectl --context rpi5-k3s-cluster get --raw=/readyz
unit=infra/terragrunt/platform/rpi5-00/istio-system
terragrunt run --working-dir "$unit" -- init -lockfile=readonly
terragrunt run --working-dir "$unit" -- plan
```

After Istio is ready, use the same commands with
`unit=infra/terragrunt/platform/rpi5-00/private-gateway`.

## Attach a private route

The unit's `listeners` input holds each listener's hostname, TLS Secret name,
and one allowed project namespace. Once the unit creates `istio-ingress`,
provision the configured Secret there with a client-trusted certificate for
the hostname. Use DNS validation to keep the origin private. The project
defines its `HTTPRoute` in the allowed namespace and references its own Service.
The first listener's settings are in the
[Terragrunt unit](../../terragrunt/platform/rpi5-00/private-gateway/terragrunt.hcl).

```yaml
parentRefs:
  - name: private
    namespace: istio-ingress
    sectionName: example-private-api
hostnames:
  - api.private.example
```

The Gateway Service is `private-istio.istio-ingress.svc.cluster.local:443`.
The unit adds exact hostname rewrites in K3s's `coredns-custom` ConfigMap.
From the connector, CoreDNS resolves the private hostname through that Service.
[K3s CoreDNS custom configuration](https://docs.k3s.io/advanced#coredns-custom-configuration-imports)

The client sends the hostname as TLS SNI and HTTP Host. For a connector
outside the cluster, verify that it can reach the ClusterIP. Check the
Gateway's `Programmed` condition and the route's `Accepted` and
`ResolvedRefs` conditions. Test access with WARP connected and disconnected.

The shared personal Cloudflare OAuth client lives in
[kmontocam.com PR #1](https://github.com/kmontocam/kmontocam.com/pull/1).
Keep its client ID and S3 state key
`tfstate/cf-oauth-client/personal-infra/terraform.tfstate` when moving the
Terragrunt files. Namitia uses that client for operator sign-in.
Move `devops.kmontocam.com` to WARP after Jenkins can run an ARM64 build.
Replace the operator binding with a private hostname route. At cutover, remove
the public DNS record and confirm that the hostname only resolves on WARP.

## Fluent Bit

The Gateway Deployment uses Fluent Bit's collection label. Envoy writes
JSON access logs to stdout. Fluent Bit merges the fields into `data` and sends
the records to PostgreSQL. Check that a private API request logs its status
and duration and that ingress-nginx logs still arrive. The format omits URLs,
headers, and client addresses.

Verify the existing ingress, site, Jenkins, and shared workloads before and
after the private rollout. Stop the rollout if those checks fail.
