#!/bin/sh
# Run from the repository root on Linux.
set -eu
export LC_ALL=C
d=$(mktemp -d ./bench/run.XXXXXX)
trap 'rm -f "$d"/z "$d"/g "$d"/measure "$d"/mixed "$d"/out? "$d"/stats; rmdir "$d"' EXIT
zig build-exe src/main.zig -O ReleaseFast -fstrip -femit-bin="$d/z"
go build -ldflags='-s -w' -o "$d/g" bench/reference.go
cc -O2 bench/measure.c -o "$d/measure"
gnu=$(command -v strings)
wc -c "$d/z" "$d/g" "$gnu"
perl -e 'print "AnyText\0кот\0Привет, мир! 🐪\xff\x00\x01\x02\x03\x04" for 1..1000000' > "$d/mixed"
for f in /usr/bin/bash "$(command -v go)" "$(command -v zig)" "$d/mixed"; do
    echo "$f"
    wc -c < "$f"
    "$d/z" "$f" > "$d/outz"
    "$d/g" "$f" > "$d/outg"
    cmp "$d/outz" "$d/outg"
    "$gnu" -a -n 4 "$f" > "$d/outs"
    wc -l "$d/outz" "$d/outs"
    for order in zgs gsz szg zgs gsz szg zgs gsz szg; do
        for p in $(echo "$order" | grep -o .); do
            case "$p" in
                s) set -- "$gnu" -a -n 4 ;;
                *) set -- "$d/$p" ;;
            esac
            stat=$("$d/measure" "$@" "$f" 2>&1 >/dev/null)
            echo "$p $stat"
        done
    done > "$d/stats"
    for p in z g s; do
        printf '%s ' "$p"
        for col in 2 3; do
            grep "^$p " "$d/stats" | sort -n -k"$col","$col" | sed -n '5p' | cut -d' ' -f"$col"
        done | paste -sd ' ' -
    done
done
