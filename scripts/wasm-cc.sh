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

if [ -z "$ZIG" ]; then
    exec clang "$@"
fi

out=()
for a in "$@"; do
    case "$a" in
        --) ;;
        -fuse-ld=*) ;;
        -Wl,-z,pack-relative-relocs|-Wl,--push-state|-Wl,--pop-state|-Wl,--as-needed) ;;
        --target=wasm32-unknown-unknown) out+=("-target" "wasm32-freestanding") ;;
        --target=wasm32-wasip1) out+=("-target" "wasm32-wasi") ;;
        --target=x86_64-unknown-linux-gnu) out+=("-target" "x86_64-linux-gnu.2.28") ;;
        -march=x86-64-v3) out+=("-mcpu=x86_64_v3") ;;
        -march=x86-64-v2) out+=("-mcpu=x86_64_v2") ;;
        -march=x86-64) out+=("-mcpu=x86_64") ;;
        *) out+=("$a") ;;
    esac
done

exec "$ZIG" cc "${out[@]}"
