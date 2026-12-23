FROM rust:trixie AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends pkg-config libssl-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build
COPY rust-toolchain.toml ./
RUN curl -L --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh | bash \
    && cargo binstall dioxus-cli@0.7.10 --no-confirm
RUN rustup show active-toolchain

COPY Cargo.toml Cargo.lock ./
COPY crates/ crates/

RUN dx bundle --web --release --locked --out-dir /site \
    && cp crates/pdf/assets/FONT-LICENSE.txt /site/public/

FROM nginx:stable-alpine

COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /site/public/ /usr/share/nginx/html/

EXPOSE 80
