# Quiet web, self-hosted with Docker

This stack serves the web client and Quiet's existing self-host sync Worker from one origin. `workerd` runs the Worker, D1 and Durable Objects; Caddy serves the generated WASM client and forwards `/v1/*` and `/pair` to the sync service. The state is kept in the `quiet-selfhost-data` Docker volume.

## Start

Requirements: Docker Engine with Compose v2, and `openssl` for the first server key.

```sh
cd deploy/selfhost
cp .env.example .env
```

Set `QUIET_KEY` in `.env` to a random value of at least 16 ASCII letters or digits. For example:

```sh
openssl rand -hex 32
```

Then start the services:

```sh
docker compose up -d --build
```

Open `http://localhost:8080`. On its first visit, the browser client connects to the sync service automatically using `QUIET_KEY`; later visits reuse its saved session. Repeat this once in each browser or device. Desktop Quiet can still connect with `http://localhost:8080/pair#<QUIET_KEY>`.

For a public server, point a DNS name at the host, set `QUIET_SITE` in `.env` to that name (for example `https://notes.example.com`), then expose ports 80 and 443. Caddy obtains and renews the HTTPS certificate. Localhost uses HTTP, which browsers treat as a secure context for OPFS and service workers.

The web container serves the connection key to its browsers so first-visit pairing can happen automatically. Anyone who can access the web client can therefore connect to the server's shared owner account. Keep the site private to trusted users or protect it at the network/reverse-proxy layer.

Connect a Quiet device from **Settings › Sync › Your own server**. Use the server address with the key from `.env` as the connection link:

```text
https://notes.example.com/pair#<QUIET_KEY>
```

For localhost, use `http://localhost:8080/pair#<QUIET_KEY>`.

## Data and upgrades

The `quiet-selfhost-data` volume contains D1 and Durable Objects state, including synced libraries, history, sessions and the server key. Keep this volume when replacing or rebuilding the containers. Caddy's certificate and configuration data live in separate volumes.

Back up the sync state with the services stopped so SQLite files are consistent:

```sh
docker compose down
mkdir -p backups
docker run --rm -v quiet-selfhost-data:/data -v "$PWD/backups:/backup" alpine:3.21 \
  tar czf /backup/quiet-selfhost-data.tar.gz -C /data .
```

Restore the archive into the same named volume before starting the services again. Keep the `.env` file separately; it contains the key required to pair devices.

To update from a newer checkout:

```sh
docker compose up -d --build
```

## Runtime notes

- This is a single-host deployment. Durable Objects and D1 use SQLite on the mounted workerd data directory.
- workerd's D1 implementation is experimental. Quiet's self-host Worker applies its own database migrations; it does not rely on Wrangler's `migrations_dir` behavior.
- The web client is built from the repository's current `web/build-cloud.sh` pipeline. Its feature support follows that web build, not the desktop app; check the web roadmap before assuming every desktop feature is available in a browser.
- Do not delete `quiet-selfhost-data` to upgrade. Deleting it removes the server's libraries and sync history.
