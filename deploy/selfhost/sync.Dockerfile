FROM node:24-bookworm-slim AS build
WORKDIR /src/cloud
COPY cloud/package.json cloud/package-lock.json ./
RUN npm ci
COPY cloud/ ./
RUN npm run build:selfhost

FROM docker.io/cloudflare/workerd:1.20261217.1
COPY --chmod=644 deploy/selfhost/workerd.jsonc /app/wrangler.jsonc
COPY --from=build --chmod=644 /src/cloud/selfhost/worker.js /app/worker.js
ENTRYPOINT ["/usr/local/bin/workerd", "serve", "/app/wrangler.jsonc", "--socket-addr=http=*:8787"]
CMD ["--experimental", "--data-dir=/data"]
