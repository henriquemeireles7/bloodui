#!/usr/bin/env bash
# Test the installed generator with a minimal manifest and isolated source tree.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
tmp=$(cd "$tmp" && pwd)
trap 'rm -rf -- "$tmp"' EXIT
out=packages/cli/src
mkdir -p "$tmp/scripts" "$tmp/$out" "$tmp/registry/themes"
cp scripts/embed-registry.sh "$tmp/scripts/"
cd "$tmp"
printf '%s\n' '{"schema_version":1,"items":[{"name":"tokens","files":["registry/themes/tokens.blood"]}]}' >registry.json
template=registry/themes/tokens.blood
printf 'namespace {{NAMESPACE}}\n// "$"\t\\\n' >"$template"

generate() { bash scripts/embed-registry.sh "$@"; }
reject() {
    if generate "$@" >log 2>&1; then
        echo "Expected failure at line ${BASH_LINENO[0]}" >&2
        exit 1
    fi
}
reject --other
reject --check
generate
cp -R "$out" golden
file=$out/registry_embedded_themes.blood
grep -Fq 'namespace {{NAMESPACE}}\n// \"$$\"\t\\\n' "$file"
ln "$file" original
generate --check
generate
test original -ef "$file"

cp "$template" saved
printf '\000' >>"$template"
reject
reject --check
diff -r golden "$out"
mv "$template" bad
reject
ln -s ../../saved "$template"
reject
unlink "$template"
cp saved "$template"
cp saved registry/themes/tokens.dat
reject
grep -q 'duplicate constant' log
unlink registry/themes/tokens.dat
mv registry.json manifest
reject
printf '{' >registry.json
reject
mv manifest registry.json
diff -r golden "$out"

mv "$file" copy
reject --check
test ! -e "$file"
ln -s "$PWD/saved" "$file"
reject
reject --check
unlink "$file"
mv copy "$file"
extra=$out/registry_embedded_extra.blood
printf 'local source' >"$extra"
reject
test "$(cat "$extra")" = 'local source'
cp "$file" "$extra"
reject --check
test -e "$extra"
generate
diff -r golden "$out"
printf 'drift' >"$file"
reject --check
test "$(cat "$file")" = drift
generate
diff -r golden "$out"
test "$(cat original)" = drift
generate --check
