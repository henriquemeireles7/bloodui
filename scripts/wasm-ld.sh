#!/usr/bin/env bash
set -euo pipefail

ZIG="${BLOODUI_ZIG:-${ZIG_BIN:-}}"
if [ -z "$ZIG" ]; then
    if command -v zig >/dev/null 2>&1; then
        ZIG="$(command -v zig)"
    elif [ -n "${HOME:-}" ] && [ -x "$HOME/.local/toolchains/zigenv/lib/python3.12/site-packages/ziglang/zig" ]; then
        ZIG="$HOME/.local/toolchains/zigenv/lib/python3.12/site-packages/ziglang/zig"
    elif command -v python3 >/dev/null 2>&1; then
        ZIG="$(python3 -c 'import importlib.util, os; s=importlib.util.find_spec("ziglang"); p=os.path.join(os.path.dirname(s.origin), "zig") if s and s.origin else ""; print(p if os.path.isfile(p) and os.access(p, os.X_OK) else "")' 2>/dev/null || true)"
    fi
fi

if [ -n "$ZIG" ]; then
    exec "$ZIG" wasm-ld "$@"
fi

exec wasm-ld "$@"
