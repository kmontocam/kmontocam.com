# Cloudflare

The personal account already has a Zero Trust organization. The account and
zone IDs in `personal/account.hcl` come from the existing OAuth and DNS state.
Each unit uses the same locked S3 backend as the K3s platform, with a key under
`tfstate/cloudflare/personal/<unit>/terraform.tfstate`.

| Unit | Resources |
| --- | --- |
| `personal/zero-trust` | Existing Zero Trust organization, default WARP profile, and Gateway settings |
| `personal/warp-enrollment` | Device enrollment for one approved email address |
| `personal/tunnel` | Existing tunnel and CNAMEs during cutover |
| `personal/cluster-ingress` | Remotely managed tunnel for the projects on rpi5-00 |
| `personal/certificate-dns/namitia.dev` | Account-owned DNS token for certificate validation in the Namitia zone |
| `personal/private-hostnames` | WARP-only hostname routes for the shared platform. Starts with an empty route map. |

## Credentials

The `kmontocam Infra` OAuth client supports optional read scopes for the
organization, Access, DNS, and Zero Trust. Request them during inventory
sign-in. Namitia's tunnel-only login can continue using its existing scopes.
[Cloudflare OAuth scopes](https://developers.cloudflare.com/fundamentals/oauth/create-an-oauth-client/)

For an API token, use `CLOUDFLARE_API_TOKEN`. For a plan, grant
**Access: Organizations, Identity Providers, and Groups Read**,
**Cloudflare Tunnel Read**, and **Zero Trust Read** on the personal account,
and **DNS Read** on `kmontocam.com`. For subsequent changes, grant the
matching write permissions for the unit being changed. **Cloudflare One
Networks Write** can manage private hostname routes. The connector's tunnel
token goes in its runtime secret.
[Cloudflare API token permissions](https://developers.cloudflare.com/fundamentals/api/reference/permissions/)

## Certificate DNS token

The certificate unit uses the same account-token pattern as Matla and
Tamachips. Pass the authorized OAuth access token to OpenTofu through
`CLOUDFLARE_API_TOKEN`. The provisioner needs **Account API Tokens Write**
and permission to read the active zone. For OAuth, grant the canonical
scopes `account_api_tokens:create`, `dns.write`, and `zone.read`. Cloudflare
checks the grant against each permission in the new token. The unit creates
an account token with **DNS Write** and **Zone Read** on `namitia.dev`.
OpenTofu keeps the scoped token in the unit's encrypted S3 state. Pass it
directly to the DNS validation process and keep the leaf certificate's
private key in its Kubernetes Secret.
[Cloudflare account API tokens](https://developers.cloudflare.com/fundamentals/api/get-started/account-owned-tokens/)

## Plan account changes

The organization, default WARP profile, and Gateway settings use the personal
account state. Namitia owns the private `api.namitia.dev` route.

Run `init` and `plan` from the repository root. Review changes against the
existing state before applying.

```sh
cloudflare_units=infra/terragrunt/cloudflare/personal
terragrunt run --working-dir "$cloudflare_units/zero-trust" -- init -lockfile=readonly
terragrunt run --working-dir "$cloudflare_units/zero-trust" -- plan -input=false
terragrunt run --working-dir "$cloudflare_units/tunnel" -- init -lockfile=readonly
terragrunt run --working-dir "$cloudflare_units/tunnel" -- plan -input=false
```

The service token inactivity policy is disabled. Cloudflare returns null
action and threshold values in that state. The provider requires both
fields if the block is declared, so the module ignores this attribute.

The operator still writes the legacy connector's local ingress and reconciles
the two proxied CNAMEs. It can delete records during binding finalization.
Check the installed version's cleanup behavior and stop reconciliation
before moving the records or cleaning up bindings. Keep the legacy connector
available until the public route has been verified through its replacement.
[Cloudflare operator binding controller](https://github.com/adyanth/cloudflare-operator/blob/82772f50b7cc98106d62d8d42cbcf6113bc1ab48/internal/controller/tunnelbinding_controller.go)

## Enroll a WARP device

Set `TF_VAR_enrollment_email` to the email address you use to sign in.
Apply `personal/warp-enrollment` with a Cloudflare credential that can
manage Access apps, policies, and identity providers. Start a fresh login in
Cloudflare One using the team name `kmontocam` and choose passkey sign-in.
[Cloudflare device enrollment](https://developers.cloudflare.com/cloudflare-one/team-and-resources/devices/cloudflare-one-client/deployment/device-enrollment/)

## Public and private routes

Core owns `rpi5-00-ingress` and runs one `cloudflared` Deployment for it.
The tunnel carries public and WARP-only web hostnames for both projects.
Projects keep their hostname routes in their own state and use Core's
`tunnel_id` to attach them. Namitia owns the route for `api.namitia.dev`.

Verify the shared connector through Istio before moving the existing
public CNAMEs and WARP routes. After the routes pass their checks, retire
the old project connectors, bindings, and operator.

For a public Kubernetes hostname, declare a proxied CNAME to the remotely
managed tunnel and publish that hostname in the tunnel's ingress
configuration. The tunnel module accepts `public_ingress` with the hostnames
and one Istio Gateway Service origin. Istio uses the original hostname to select the HTTPRoute.
[Cloudflare Tunnel with Terraform](https://developers.cloudflare.com/tunnel/guides/terraform/)

For a WARP-only hostname, declare the hostname route in
`personal/private-hostnames` after the target connector is healthy and can
resolve the hostname to the private origin. The account needs Gateway DNS
and proxy enabled, a WARP profile that includes the allocated synthetic IP
ranges, and enrollment restricted to approved identities.
[Cloudflare private hostname routing](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/private-net/cloudflared/connect-private-hostname/)

- `devops.kmontocam.com` will resolve to the private Istio Gateway from its
  in-cluster connector. Remove the public CNAME at cutover, after validating
  the private route over WARP.
- `kube-api.kmontocam.com` will resolve to the Pi from a host-level connector
  and reach K3s directly over TCP 6443. The API certificate needs that hostname
  as a SAN, and kubeconfig still uses Kubernetes authentication and RBAC.

After those prerequisites are in place, the private hostname unit accepts:

```hcl
routes = {
  "devops.kmontocam.com"   = { tunnel_id = "<in-cluster connector tunnel UUID>" }
  "kube-api.kmontocam.com" = { tunnel_id = "<host connector tunnel UUID>" }
}
```

See the [Istio migration](../../kubernetes/istio/README.md) for diagrams and
connector paths.
