# Dev environment image for mistral-vibe
#
# Toolchain (derived from the project's Makefile, pyproject.toml and CI):
#   - Python 3.12 managed by uv (the project pins .python-version = 3.12 and uses uv.lock)
#   - Rust stable via rustup + cargo-nextest (vibe/cli-rust, `make test_rust` uses nextest)
#   - git, make, build-essential, pkg-config
#   - the mistral-vibe CLI itself (dev tool used inside the container)
#
# The toolchain lives in the IMAGE (never shadowed by mounted volumes);
# only caches and build artifacts live in the mounted volumes (see run.sh):
#   /workspace/cache     <- uv cache, cargo registry, HOME (persists across rebuilds)
#   /workspace/build     <- out-of-source build dir: cargo target, uv venv
#
# Rebuild after any change here: ./run.sh (or docker build ci/cd -t mistral-vibe-dev)

FROM ubuntu:24.04

ARG UID=1000
ARG GID=1000

ENV DEBIAN_FRONTEND=noninteractive
ENV CARGO_HOME=/usr/local/cargo \
    RUSTUP_HOME=/usr/local/rustup \
    UV_CACHE_DIR=/workspace/cache/uv \
    UV_PYTHON_INSTALL_DIR=/usr/local/uv-python \
    UV_PROJECT_ENVIRONMENT=/workspace/build/venv \
    CARGO_TARGET_DIR=/workspace/build/cargo-target \
    HOME=/workspace/cache/home \
    PATH="/usr/local/cargo/bin:${PATH}"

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
    && cargo install cargo-nextest --locked \
    && rm -rf /usr/local/cargo/registry

# uv for Python project + dependency management (respects uv.lock)
RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh \
    && uv python install 3.12 \
    && chown -R "$UID:$GID" /usr/local/cargo /usr/local/rustup /usr/local/uv-python

# The mistral-vibe CLI itself, used as a dev tool inside the container.
# Installed image-local (not under HOME, which is a mounted volume at runtime)
# so it survives container starts. The checkout in the submodule is for hacking
# on the source; this is the released CLI.
RUN HOME=/root UV_CACHE_DIR=/tmp/uv-build-cache \
    UV_TOOL_DIR=/usr/local/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin \
    uv tool install mistral-vibe \
    && rm -rf /tmp/uv-build-cache

# Run as the host user (numeric UID/GID, no passwd entry needed) so files
# created in the mounted volumes belong to the host user, not root.
USER $UID:$GID

WORKDIR /workspace
CMD ["sleep", "infinity"]
