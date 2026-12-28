#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

FAIL=0

echo "[layer-wall] Checking forbidden commercial/bloodspine imports in packages/ and registry/..."
FORBIDDEN='(bloodspine|getzeny|eddy|unstucky|stucky|yappy|yaptocash|scaly|findy|decidy)'
if grep -rnwiE "$FORBIDDEN" packages/ registry/ 2>/dev/null; then
    echo "ERROR: Forbidden commercial/bloodspine reference found in packages/ or registry/." >&2
    FAIL=1
fi

echo "[layer-wall] Checking zero std.sys. or .Live in library packages (core, themes, site)..."
for pkg in core themes site; do
    if grep -rnE '(std\.sys\.|\.Live\b)' "packages/${pkg}/src/" 2>/dev/null; then
        echo "ERROR: Forbidden std.sys. or .Live usage found in packages/${pkg}/src/." >&2
        FAIL=1
    fi
done

echo "[layer-wall] Checking caps: [] in library package.blood manifests..."
for pkg in core themes site; do
    manifest="packages/${pkg}/package.blood"
    if ! grep -qE '^[[:space:]]*caps:[[:space:]]*\[\][[:space:]]*$' "$manifest"; then
        echo "ERROR: ${manifest} must declare caps: []." >&2
        FAIL=1
    fi
    if ! grep -qE '^[[:space:]]*test_caps:[[:space:]]*\[\][[:space:]]*$' "$manifest"; then
        echo "ERROR: ${manifest} must declare test_caps: []." >&2
        FAIL=1
    fi
done

if [ "$FAIL" -ne 0 ]; then
    echo "[layer-wall] FAILED." >&2
    exit 1
fi

echo "[layer-wall] OK: strict layer wall, zero std.sys./.Live in libraries, and caps: [] verified."
