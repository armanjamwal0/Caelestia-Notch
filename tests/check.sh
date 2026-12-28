#!/usr/bin/env bash
# Build in the checkout and test with isolated XDG directories.
set -euo pipefail
cd "$(dirname "$0")/.."
for script in ./*.sh scripts/*.sh tests/*.sh; do bash -n "$script"; done
python3 -m json.tool config/config.json >/dev/null
python3 -B tests/transfers.py
./tests/compat.sh
./tests/install.sh
for test in HostTest Offscreen MediaTest Controls PanelTest HomeTest DevicesTest VisualiserTest DownloadsTest TransferTest WorkspaceTest; do
    echo "Testing $test"
    ./tests/offscreen.sh "$test"
done
echo "Local checks passed. See docs/TESTING.md for optional Wayland tests."
