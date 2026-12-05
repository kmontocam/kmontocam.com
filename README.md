# kmontocam.com

Personal site, API, and infrastructure for `kmontocam.com` and its subdomains.

| Directory | Contents |
| --- | --- |
| [`apps/web`](apps/web) | Vite site and public assets |
| [`services/backend`](services/backend) | Axum API, PostgreSQL migrations, and local Compose stack |
| [`infra`](infra) | Terragrunt units, Kubernetes manifests, and Jenkins configuration |

Run the site from the repository root with Node.js 22 and pnpm 12.

```sh
pnpm --dir apps/web install --frozen-lockfile
pnpm --dir apps/web dev
```

Vite proxies development API requests to the backend on port 3000. See the
[backend README](services/backend/README.md) to start the local stack and the
[infrastructure README](infra/README.md) for validation and migration details.
