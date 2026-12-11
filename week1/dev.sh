#!/usr/bin/env bash
set -e

npx @devcontainers/cli up --workspace-folder .

cleanup() {
    echo "Stopping and removing development container..."
    docker rm -f "$(docker ps -q --filter "label=devcontainer.local_folder=$(pwd)")" 2>/dev/null || true
}

trap cleanup EXIT

npx @devcontainers/cli exec --workspace-folder . bash
