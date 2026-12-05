# Private Istio ingress

The shared K3s cluster on `rpi5-00` uses a namespace per project. The core
repo owns the Istio installation and Gateway. Namitia owns the `HTTPRoute`,
its API Service, and its private Cloudflare tunnel configuration.

## Prepare the node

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
   Install the Gateway API v1.6.1 standard CRDs, then the Istio 1.32.1 base and
   istiod Helm charts. Pass `istiod-values.yaml` to the istiod chart. The Gateway API controller
   creates the gateway Deployment and Service. Keep workload injection off
   for this rollout. Verify the Pi can pull the pinned Istio images before
   scheduling the gateway.
   [Istio support matrix](https://istio.io/latest/docs/releases/supported-releases/) ·
   [Istio Gateway API](https://istio.io/latest/docs/tasks/traffic-management/ingress/gateway-api/) ·
   [Istio Helm charts](https://istio.io/latest/docs/setup/install/helm/)

## Namitia route

Provision the `istio-ingress` namespace and the Kubernetes TLS Secret
`istio-ingress/api-namitia-dev-tls` with a client-trusted certificate for
`api.namitia.dev`. Use DNS validation so the API can stay private. Define the
`HTTPRoute` in `namitia` with this parent and a backend ref to the API Service
in the same namespace.

```yaml
parentRefs:
  - name: private
    namespace: istio-ingress
    sectionName: namitia-api
hostnames:
  - api.namitia.dev
```

The generated `private-istio.istio-ingress.svc.cluster.local:443` Service is
ClusterIP. For an in-cluster connector, verify private DNS reaches the gateway
IP and carries `api.namitia.dev` as TLS SNI and HTTP Host. A connector outside
the cluster needs a separately verified private path to that Service. Check the
Gateway's `Programmed` condition and the route's `Accepted` and `ResolvedRefs`
conditions. Test TLS and API health from WARP and verify that off-WARP access
cannot reach the origin.

The shared personal Cloudflare OAuth client lives in
[kmontocam.com PR #1](https://github.com/kmontocam/kmontocam.com/pull/1).
Keep its client ID and S3 state key
`tfstate/cf-oauth-client/personal-infra/terraform.tfstate` when moving the
Terragrunt files. Namitia uses that client for operator sign-in.
`devops.kmontocam.com` can get its own private WARP listener after Namitia.
Recover Jenkins and verify a local ARM64 build separately.

## Fluent Bit

The Gateway Deployment sets the existing Fluent Bit collection label.
Gateway Telemetry writes JSON to stdout. The existing Kubernetes filter merges
the fields into `data` and the PostgreSQL output stores the records. Check that
a Namitia health request produces a record with the expected status and duration
and that ingress-nginx logs still arrive. The JSON format omits request URLs,
headers, and client addresses. The site's live feed is a separate change.

Preview the Gateway resources locally with
`kubectl kustomize infra/kubernetes/istio/private`. This directory is outside
the existing cluster overlays. Review manifests against the upgraded cluster
before applying the private Gateway. If validation fails, stop the Namitia
rollout and leave the existing ingress, site, Jenkins, and shared workloads
on their current paths.
