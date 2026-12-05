# kmontocam.com API

Run from this directory to start the API and its local dependencies.

```sh
cp -n .env.example .env
docker compose up --build
```

Nginx exposes the API on port 3000. The API applies the database migrations at
startup. To check the Rust build without a database, use the checked-in SQLx metadata.

```sh
SQLX_OFFLINE=true cargo check --locked
```
