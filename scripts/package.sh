#!/usr/bin/env bash
set -euo pipefail

out=${1:-dist}
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
archives=()
for target in x86_64-linux-musl aarch64-linux-musl x86_64-windows x86_64-macos aarch64-macos; do
    name=zstrings-${target%-musl}
    exe=zstrings
    if [[ $target == *windows ]]; then exe=zstrings.exe; fi
    zig build-exe src/main.zig -target "$target" -O ReleaseFast -fstrip -femit-bin="$tmp/$exe"
    if [[ $target == *windows ]]; then
        rm -f "$out/$name.zip"
        zip -jq "$out/$name.zip" "$tmp/$exe"
        archives+=("$name.zip")
    else
        tar -czf "$out/$name.tar.gz" -C "$tmp" "$exe"
        archives+=("$name.tar.gz")
    fi
done
(cd "$out" && sha256sum "${archives[@]}" > SHA256SUMS)
