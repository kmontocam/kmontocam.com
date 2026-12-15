# Personal website

Run `pnpm build` here to write the static site to `dist/`.

## Cloudflare Pages

| Setting | Value |
| --- | --- |
| Root directory | `apps/web` |
| Build command | `pnpm install --frozen-lockfile && pnpm build` |
| Build output directory | `dist` |
| Build watch paths | `apps/web/**` |
| Environment | `NODE_VERSION=22.23.3`, `PNPM_VERSION=12.9.0`, `SKIP_DEPENDENCY_INSTALL=1` |

Test deployment on the Pages hostname before attaching the site's custom domains.
