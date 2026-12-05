# Infrastructure

See the [Raspberry Pi K3s setup](kubernetes/README.md) for host configuration,
USB mounts, and Cloudflare tunnel credentials. The
[Cloudflare Terragrunt guide](terragrunt/cloudflare/README.md) covers adoption
of the existing Zero Trust organization and tunnel.

| Directory | Contents |
| --- | --- |
| `terragrunt/` | AWS and Cloudflare Terragrunt units. The units use the shared `terraform-aws` and `terraform-cf` modules. |
| `kubernetes/helm/` | Production Helm values for cluster services |
| `kubernetes/kubectl/` | Standalone Kubernetes manifests |
| `kubernetes/cluster/` | Cluster Kustomize bases and production overlay |
| `kubernetes/backend/` | API Kustomize bases and production overlay |
| `jenkins/` | Job DSL and pipeline definitions from the previous Jenkins setup |

Terragrunt builds S3 state keys from each unit's path relative to the production
include file. The site bucket uses `tfstate/s3b/kmontocam.com/terraform.tfstate`.

The production overlays read local environment files through `secretGenerator`.
The API base declares the `kmontocam` namespace that the cluster overlay uses.

The Jenkins job definitions and Helm seed jobs use the old checkout and
deployment paths. The frontend pipeline predates Vite.

## Validate locally

```sh
terragrunt hcl validate --working-dir infra/terragrunt/prod
kubectl kustomize infra/kubernetes/cluster/base
kubectl kustomize infra/kubernetes/backend/base
```

## Import sources

The site came from `kmontocam.com-frontend` at `9ee9079`, including the
local `develop` commits. The API came from `kmontocam.com-backend` at
`e2207c6`. The API manifests and Jenkins job came from
`kmontocam.com-backend-infra` at `c6d1273`, with the local Jenkins job edits.
