# Infrastructure

The [Pages build](../apps/web/README.md) only needs the website source.
The [K3s cluster](kubernetes/README.md) on `rpi5-00` runs the shared
database, private ingress, and build services.

## Private services

Cloudflare WARP carries private requests to the cluster through a tunnel.
The [Istio Gateway](kubernetes/istio/README.md) terminates HTTPS.
Each project owns the route that selects its backend Service. The [Cloudflare configuration](terragrunt/cloudflare/README.md) defines the personal WARP organization and shared tunnel.

[Grafana](https://grafana.kmontocam.com/) uses the same private WARP ingress.
On the Pi, the [Grafana socket](kubernetes/rpi5-00/grafana-private.socket) listens
on the K3s pod bridge and its [service](kubernetes/rpi5-00/grafana-private.service)
forwards requests to Grafana on loopback. Install both units in
`/etc/systemd/system`, run `systemctl daemon-reload`, and enable
`grafana-private.socket`. The Gateway's cert-manager issuer uses the
`kmontocam-cert-manager-dns` Secret in `istio-ingress`. Its `api-token` key
holds a Cloudflare token with DNS write and zone read for `kmontocam.com`.

## Builds

Jenkins uses a 1 GiB local volume for the controller in the `jenkins`
namespace. The [Jenkins dashboard](https://jenkins.kmontocam.com/) is
reachable over personal WARP. Jenkins Configuration as Code defines the
controller and Kubernetes agents. Builds run in disposable ARM64 pods with
memory-backed workspaces.

The `deployer` agent mounts a short-lived Kubernetes token for `kubectl`.
Each project grants the agent access through a RoleBinding in its namespace. The [site pipeline](jenkins/site.Jenkinsfile)
archives the Vite build.

The deployment reads project listeners, database access rules, and Jenkins
jobs from the private configuration selected by RPI5_PROJECT_CONFIG.
