# Infrastructure

| Directory | Contents |
| --- | --- |
| `terragrunt/` | AWS and Cloudflare Terragrunt units. The units use the shared `terraform-aws` and `terraform-cf` modules. |
| `kubernetes/helm/` | Production Helm values for cluster services |
| `kubernetes/kubectl/` | Standalone Kubernetes manifests |
| `kubernetes/cluster/` | Cluster Kustomize bases and production overlay |
| `kubernetes/backend/` | API Kustomize bases and production overlay |
| `jenkins/` | Job DSL and pipeline definitions from the previous Jenkins setup |

Terragrunt generates the S3 state key relative to the production include file.
The move to `infra/terragrunt` preserves those paths. For example, the site
bucket still uses `tfstate/s3b/kmontocam.com/terraform.tfstate`.

The Kubernetes production overlays depend on local environment files listed
in their `secretGenerator` entries. The cluster overlay depends on the
`kmontocam` namespace declared in the API base.

The Jenkins definitions and the seed job entries in the operator Helm values
describe the previous checkout and deployment paths. They are here for the
cluster migration. The frontend pipeline predates the Vite build.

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
