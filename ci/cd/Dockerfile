# Dev environment image for mistral-vibe
#
# Toolchain (derived from the project's Makefile, pyproject.toml and CI):
#   - Python 3.12 managed by uv (the project pins .python-version = 3.12 and uses uv.lock)
#   - Rust stable via rustup + cargo-nextest (vibe/cli-rust, `make test_rust` uses nextest)
#   - git, make, build-essential, pkg-config
#   - pre-commit (repo has .pre-commit-config.yaml)
#
# Rebuild after any change here:  docker compose build  (or docker build ci/cd -t mistral-vibe-dev)

FROM ubuntu:24.04

ARG USERNAME=dev
ARG UID=1000
ARG GID=1000

ENV DEBIAN_FRONTEND=noninteractive
# Persisted caches live outside the source tree (mounted as volumes, see docker-compose.yml)
ENV CARGO_HOME=/workspace/cache/cargo \
    RUSTUP_HOME=/workspace/cache/rustup \
    UV_CACHE_DIR=/workspace/cache/uv \
    UV_PYTHON_INSTALL_DIR=/workspace/cache/uv-python \
    CARGO_TARGET_DIR=/workspace/build/cargo-target

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        make \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Rust toolchain (matches vibe/cli-rust build requirements)
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable --profile minimal \
    && . "$CARGO_HOME/env" \
    && cargo install cargo-nextest --locked \
    && rm -rf "$CARGO_HOME/registry"

# uv for Python project + dependency management (respects uv.lock)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && mv /root/.local/bin/uv /usr/local/bin/uv \
    && mv /root/.local/bin/uvx /usr/local/bin/uvx \
    && uv python install 3.12

# Non-root user matching the host user (avoids root-owned files in the mounted volumes)
RUN groupadd --gid $GID $USERNAME \
    && useradd --uid $UID --gid $GID -m -s /bin/bash $USERNAME

ENV PATH="/usr/local/cargo/bin:${PATH}"

WORKDIR /workspace
USER $USERNAME
CMD ["sleep", "infinity"]
