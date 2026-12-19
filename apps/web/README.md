# Personal website

A SvelteKit site prerendered to static files. Run `pnpm build` here to write it to `dist/`, and
`pnpm check` to type-check it.

English pages live at the root (`/`, `/live/`) and Spanish pages under `/es/`. All copy is in
`src/lib/i18n.js`, and the build fails if the two languages have different keys. Pages ship no
JavaScript except the small `static/menu.js` that closes the mobile menu, and the `/mazatlan/`
graph. Cloudflare Pages serves the nearest `404.html` for unknown URLs, so `/es/...` gets the
Spanish one.

## Cloudflare Pages

| Setting | Value |
| --- | --- |
| Root directory | `apps/web` |
| Build command | `pnpm install --frozen-lockfile && pnpm build` |
| Build output directory | `dist` |
| Build watch paths | `apps/web/**` |
| Environment | `NODE_VERSION=22.23.3`, `PNPM_VERSION=12.9.0`, `SKIP_DEPENDENCY_INSTALL=1` |

Test deployment on the Pages hostname before attaching the site's custom domains.
