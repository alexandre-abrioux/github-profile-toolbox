FROM lukemathwalker/cargo-chef:0.1.78-rust-1.100.1-alpine3.25 AS base
WORKDIR /app
COPY rust-toolchain.toml ./
RUN rustup toolchain install

FROM base AS src
COPY Cargo.toml Cargo.lock ./
COPY src/ ./src/
COPY tests/ ./tests/

FROM src AS test
RUN rustup component add rustfmt \
  && cargo fmt --check \
  && cargo check \
  && cargo test

FROM src AS planner
RUN cargo chef prepare --recipe-path recipe.json

FROM base AS builder
COPY --from=planner /app/recipe.json recipe.json
RUN cargo chef cook --release --recipe-path recipe.json
COPY Cargo.toml Cargo.lock ./
COPY src/ ./src/
RUN cargo build --release

FROM alpine:3.25.1
COPY --from=builder /app/target/release/github-profile-toolbox /usr/local/bin/
ENTRYPOINT ["github-profile-toolbox"]
