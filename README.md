# kmontocam.com

Vite builds the [website](apps/web/README.md) as static files for Cloudflare Pages.
It chooses English or Spanish from the visitor's saved preference or browser
settings. The site works without the API.

The [API](services/backend/README.md) uses Axum and PostgreSQL.
The [infrastructure overview](infra/README.md) describes how private
services share the Raspberry Pi.

## Git hooks

The [Git hooks](.githooks/) reject the middle dot `U+00B7` in staged text
and commit messages. They run in clones where `core.hooksPath` points to
`.githooks`.
