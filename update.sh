#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
git pull --ff-only
exec ./install.sh "$@"
