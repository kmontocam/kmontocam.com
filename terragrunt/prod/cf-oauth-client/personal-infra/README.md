# Personal Cloudflare OAuth client

`kmontocam Infra` is the private client for local browser sign-in to the personal
Cloudflare account. It uses PKCE and requests Cloudflare Tunnel Read and Write.
The refresh grant uses `offline_access`. Cloudflare inventory sign-ins can also
request optional read scopes for the Zero Trust organization, Access apps and
policies, DNS records, and Zero Trust settings. Namitia's default login requests
the tunnel scopes. Its dashboard login requests optional scopes for Workers,
routes, zone lookup, Access policies, and WARP posture.
[Cloudflare OAuth client settings](https://developers.cloudflare.com/api/resources/iam/subresources/oauth_clients/methods/create/)

This unit uses the Cloudflare API through the REST provider. Cloudflare provider
v5.29.0 and v5.30.0 set an unplanned client ID after creation, which OpenTofu
rejects when saving the resource. [Cloudflare provider source](https://github.com/cloudflare/terraform-provider-cloudflare/blob/v5.30.0/internal/services/oauth_client/resource.go)

## Plan changes

Sign in to AWS for the existing S3 state backend. Set `CLOUDFLARE_ACCOUNT_ID` to the
personal account ID. Supply a temporary account-scoped
token with **OAuth Client Read** and **OAuth Client Write** through the
`TF_VAR_cloudflare_api_token` environment variable. OpenTofu treats the token as
ephemeral. [Cloudflare client creation](https://developers.cloudflare.com/api/resources/iam/subresources/oauth_clients/methods/create/) ·
[Cloudflare client lookup](https://developers.cloudflare.com/api/resources/iam/subresources/oauth_clients/methods/get/)

Run from the repository root.

```sh
unit=terragrunt/prod/cf-oauth-client/personal-infra
terragrunt run --working-dir "$unit" -- init -lockfile=readonly
terragrunt run --working-dir "$unit" -- plan
terragrunt run --working-dir "$unit" -- apply
terragrunt run --working-dir "$unit" -- output -raw client_id
terragrunt run --working-dir "$unit" -- output -raw account_id
```

Pass the two IDs to `cloudflare-auth login --client-id ... --account-id ...` in
Namitia. Select only the personal Cloudflare account when approving access.
The unit calls the shared OAuth client module and keeps its existing S3
state key. OpenTofu moves the existing client to `restful_resource.this`.
