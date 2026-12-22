FROM rust:1.100.1-bookworm AS build
RUN apt-get update && apt-get install -y --no-install-recommends brotli binaryen clang cmake pkg-config python3 zsh && rm -rf /var/lib/apt/lists/*
WORKDIR /src
ENV WASM_BINDGEN=/usr/local/cargo/bin/wasm-bindgen
RUN rustup target add wasm32-unknown-unknown
COPY Cargo.lock ./Cargo.lock
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/target \
    wasm_ver=$(awk '/^name = "wasm-bindgen"$/{getline; sub(/^version = "/, ""); sub(/"$/, ""); print; exit}' Cargo.lock) \
    && CARGO_TARGET_DIR=/src/target cargo install wasm-bindgen-cli --version "$wasm_ver" --locked
COPY . .
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/target \
    CARGO_TARGET_DIR=/src/target web/build-cloud.sh /web \
    && python3 deploy/selfhost/inject-config.py /web/index.html \
    && cp site/public/icon.png /web/icon.png

FROM caddy:2-alpine
COPY --from=build /web /srv
COPY deploy/selfhost/Caddyfile /etc/caddy/Caddyfile
COPY deploy/selfhost/web-entrypoint.sh /usr/local/bin/quiet-web-entrypoint
RUN chmod +x /usr/local/bin/quiet-web-entrypoint
ENTRYPOINT ["/usr/local/bin/quiet-web-entrypoint"]
