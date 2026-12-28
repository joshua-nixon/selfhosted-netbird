#!/usr/bin/env bash

set -Eeuo pipefail

HOST="0.0.0.0"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
DIST_DIR="${PROJECT_DIR}/dist"
TARGET="root@${HOST}"
SSH_KEY="${PROJECT_DIR}/.ssh/id_hetzer_ed25519"

if (( $# > 2 )); then
  printf 'Usage: %s [user@host] [ssh-key]\n' "$0" >&2
  exit 1
fi

if [[ ! -d "${DIST_DIR}" ]]; then
  printf 'Build output not found: %s\nRun tools/build.sh first.\n' "${DIST_DIR}" >&2
  exit 1
fi

if [[ ! -f "${SSH_KEY}" || ! -r "${SSH_KEY}" ]]; then
  printf 'SSH key not found or unreadable: %s\n' "${SSH_KEY}" >&2
  exit 1
fi

ssh -i "${SSH_KEY}" -- "${TARGET}" 'mkdir -p -- "$HOME/netbird"'
scp -r -i "${SSH_KEY}" -- "${DIST_DIR}/." "${TARGET}:netbird/"
ssh -i "${SSH_KEY}" -- "${TARGET}" 'cd ~/netbird && docker compose up -d'

printf 'Copied %s to %s:~/netbird/\n' "${DIST_DIR}" "${TARGET}"