# Cloudflare OAuth client

`kmontocam Infra` is the private Cloudflare OAuth client for local sign-in.
It uses [authorization code with PKCE] and supports tunnel management and
optional read access to account configuration. The Namitia dashboard session
can also manage Workers and WARP Access.

Managing the registration requires OAuth Client Read and Write on the
Cloudflare account. OpenTofu takes the credential through the ephemeral
`TF_VAR_cloudflare_api_token` variable.

[authorization code with PKCE]: https://developers.cloudflare.com/fundamentals/oauth/create-an-oauth-client/#supported-oauth-flows
