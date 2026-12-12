#!/usr/bin/env bash
# Build the dev image if needed and drop into a shell inside the container.
#
# Usage:
#   ./run.sh              # build (if missing/outdated) + interactive bash in the container
#   ./run.sh <command>    # run a one-off command instead of a shell, e.g. ./run.sh make test
#   NO_BUILD=1 ./run.sh   # skip the image build entirely
#
# Layout inside the container (/workspace):
#   mistral-vibe/  <- source (this submodule, mounted read-write)
#   build/         <- out-of-source build artifacts, survives container rebuilds
#   cache/         <- uv / cargo / rustup caches, survives container rebuilds

set -euo pipefail
cd "$(dirname "$0")"

IMAGE=mistral-vibe-dev
DOCKERFILE=ci/cd/Dockerfile

# Build the image from the Dockerfile recipe (skip with NO_BUILD=1)
if [[ -z "${NO_BUILD:-}" ]]; then
    docker build -f "$DOCKERFILE" \
        --build-arg UID="$(id -u)" \
        --build-arg GID="$(id -g)" \
        -t "$IMAGE" .
fi

mkdir -p build cache

exec docker run -it --rm \
    --name mistral-vibe-dev \
    -v "$(pwd)/mistral-vibe:/workspace/mistral-vibe" \
    -v "$(pwd)/build:/workspace/build" \
    -v "$(pwd)/cache:/workspace/cache" \
    -w /workspace/mistral-vibe \
    "$IMAGE" \
    "${@:-bash}"
