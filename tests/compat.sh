#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/compat.sh
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export PATH="$temp:$PATH"
cat >"$temp/qs" <<'MOCK'
#!/usr/bin/env bash
case "$*" in
    'ipc -c caelestia show') printf '%s\n' "$API" ;;
    'ipc -c caelestia call drawers isOpen dashboard') echo "$STATE" ;;
    *) exit 1 ;;
esac
MOCK
chmod +x "$temp/qs"
export API=$'target drawers\n  function toggle(drawer: string): void\n  function isOpen(drawer: string): string'
export STATE=0
check_caelestia
STATE=1 check_caelestia
if STATE=unknown check_caelestia; then exit 1; fi
if API="${API/target drawers/target renamed}" check_caelestia; then exit 1; fi
if API="${API/toggle/show}" check_caelestia; then exit 1; fi
if API="${API/isOpen/visible}" check_caelestia; then exit 1; fi
echo "Compatibility checks passed"
