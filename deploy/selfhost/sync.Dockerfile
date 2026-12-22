FROM node:24-bookworm-slim AS build
WORKDIR /src/cloud
COPY cloud/package.json cloud/package-lock.json ./
RUN npm ci
COPY cloud/ ./
RUN npm run build:selfhost

FROM docker.io/cloudflare/workerd:1.20261217.1
COPY deploy/selfhost/workerd.jsonc /app/wrangler.jsonc
COPY --from=build /src/cloud/selfhost/worker.js /app/worker.js
CMD ["--experimental", "--data-dir=/data"]
