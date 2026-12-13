#!/usr/bin/env bash
# Build the dev image if needed and drop into a shell inside the container.
#
# Usage:
#   ./run.sh              # build (if needed) + interactive bash in the container
#   ./run.sh <command>    # run a one-off command instead of a shell, e.g. ./run.sh make test
#   NO_BUILD=1 ./run.sh   # skip the image build entirely
#
# Mounts inside the container (/workspace):
#   /workspace                      <- the WHOLE dev-env repo (submodule, .git, cache/)
#   /workspace/build                <- ~/Builds/mistral-vibe (out-of-source build dir of the project)
#   /workspace/cache/home/.vibe     <- host ~/.vibe (skills, rules, sessions, config)
#
# Resources given to the container:
#   - all host threads
#   - half the host RAM
#   - full GPU access (--gpus all; requires nvidia-container-toolkit on the host)

set -euo pipefail
cd "$(dirname "$0")"

IMAGE=mistral-vibe-dev
DOCKERFILE=ci/cd/Dockerfile
BUILD_DIR="$HOME/Builds/mistral-vibe"

# Build the image from the Dockerfile recipe (skip with NO_BUILD=1)
if [[ -z "${NO_BUILD:-}" ]]; then
    docker build -f "$DOCKERFILE" \
        --build-arg UID="$(id -u)" \
        --build-arg GID="$(id -g)" \
        -t "$IMAGE" .
fi

# Host-side dirs for the mounted volumes (created as the host user)
mkdir -p "$BUILD_DIR" cache/home cache/cargo-registry

# Resources: half the RAM
MEM_LIMIT="$(free -b | awk '/^Mem:/{printf "%db", $2/2}')"

# Allocate a TTY only when run from an interactive terminal
TTY_FLAG=""; [[ -t 0 ]] && TTY_FLAG="-t"

exec docker run -i --rm $TTY_FLAG \
    --name mistral-vibe-dev \
    --cpus "$(nproc)" \
    --memory "$MEM_LIMIT" \
    --gpus all \
    -v "$(pwd):/workspace" \
    -v "$BUILD_DIR:/workspace/build" \
    -v "$(pwd)/cache/cargo-registry:/usr/local/cargo/registry" \
    -v "$HOME/.vibe:/workspace/cache/home/.vibe" \
    -w /workspace/mistral-vibe \
    "$IMAGE" \
    "${@:-bash}"
