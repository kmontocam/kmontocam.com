# Shared Istio ingress

The K3s cluster on `rpi5-00` uses a namespace per project. The core repo owns
Istio and the shared gateways. Each project owns its `HTTPRoute` and Service.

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
2. Take the backup for the detected datastore and store the K3s server token
   alongside it securely. Verify restoration away from the live node. Back up
   the Jenkins volume and CNPG data separately and verify those backups too.
   [K3s backup and restore](https://docs.k3s.io/datastore/backup-restore)
3. Upgrade the observed K3s 1.31.5 installation one minor version at a time.
   Bring 1.31 to its latest patch, then take 1.32 and 1.33 in separate steps.
   Preserve the existing server options. After each step, check node readiness,
   deployments, PVCs, the existing tunnel, and ingress-nginx traffic. Check
   Jenkins against its pre-upgrade state and preserve its PVC.
   [K3s upgrades](https://docs.k3s.io/upgrades)
4. Once K3s is at least 1.33, review the exact K3s and Istio patch versions.
   Review and apply the OpenTofu `istio-system` unit before the private gateway
   unit. It installs the Gateway API v1.6.1 standard resources, then the Istio
   1.32.1 base and control plane. The Gateway API controller creates the
   gateway Deployment and Service. Verify that the Pi can pull the Istio images.
   [Istio support matrix](https://istio.io/latest/docs/releases/supported-releases/) ·
   [Istio Gateway API](https://istio.io/latest/docs/tasks/traffic-management/ingress/gateway-api/) ·
   [Istio Helm charts](https://istio.io/latest/docs/setup/install/helm/)

## Manage the shared gateway

The OpenTofu unit at `infra/terragrunt/platform/rpi5-00/private-gateway`
owns the namespace, Gateway, infrastructure ConfigMap, and Telemetry policy.
It stores state in the shared S3 bucket at
`tfstate/platform/rpi5-00/private-gateway/terraform.tfstate`.

The `infra/terragrunt/platform/rpi5-00/istio-system` unit owns the Gateway API
resources and Istio Helm releases. Review and apply it first. For both units,
use the same kubeconfig and context for `rpi5-00`. Review the plan from the
repository root.

```sh
unit=infra/terragrunt/platform/rpi5-00/istio-system
terragrunt run --working-dir "$unit" -- init -lockfile=readonly
terragrunt run --working-dir "$unit" -- plan \
  -var="kubeconfig_path=$KUBECONFIG_PATH" \
  -var="kubeconfig_context=$KUBECONFIG_CONTEXT"
```

Set `KUBECONFIG_PATH` to an absolute path and `KUBECONFIG_CONTEXT` to the Pi's
context name. After Istio is ready, use the same commands with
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

The generated `private-istio.istio-ingress.svc.cluster.local:443` Service is
ClusterIP. For an in-cluster connector, verify private DNS reaches the gateway
IP and carries the private hostname as TLS SNI and HTTP Host. A connector outside
the cluster needs a separately verified private path to that Service. Check the
Gateway's `Programmed` condition and the route's `Accepted` and `ResolvedRefs`
conditions. Test TLS and API health from WARP and verify that off-WARP access
cannot reach the origin.

The shared personal Cloudflare OAuth client lives in
[kmontocam.com PR #1](https://github.com/kmontocam/kmontocam.com/pull/1).
Keep its client ID and S3 state key
`tfstate/cf-oauth-client/personal-infra/terraform.tfstate` when moving the
Terragrunt files. Namitia uses that client for operator sign-in.
`devops.kmontocam.com` is a WARP-only hostname. When Jenkins is ready, move
the hostname from the existing operator binding to a private hostname route.
Retire the old public DNS record during that cutover and verify that public
DNS no longer resolves it. Recover Jenkins and verify an ARM64 build separately.

## Fluent Bit

The Gateway Deployment sets the existing Fluent Bit collection label.
Gateway Telemetry writes JSON to stdout. The existing Kubernetes filter merges
the fields into `data` and the PostgreSQL output stores the records. Check that
a private API health request produces a record with the expected status and duration
and that ingress-nginx logs still arrive. The JSON format omits request URLs,
headers, and client addresses. The site's live feed is a separate change.

Verify the existing ingress, site, Jenkins, and shared workloads before and
after the private rollout. Stop the rollout if those checks fail.
