#!/bin/sh
# Run from the repository root. Only the long fixture requires Perl.
set -eu
tmp=$(mktemp -d)
trap 'rm -f "$tmp/app" "$tmp/in" "$tmp/out" "$tmp/expected" "$tmp/err"; rmdir "$tmp"' EXIT
zig build-exe src/main.zig -femit-bin="$tmp/app"

check() {
    "$tmp/app" "$@" < "$tmp/in" > "$tmp/out" 2> "$tmp/err"
    test ! -s "$tmp/err"
    cmp "$tmp/expected" "$tmp/out"
}

reject() {
    if "$tmp/app" "$@" </dev/null > "$tmp/out" 2> "$tmp/err"; then
        echo "Unexpected success: $*" >&2
        exit 1
    fi
    test ! -s "$tmp/out"
    test -s "$tmp/err"
}

: > "$tmp/in"
: > "$tmp/expected"
check
printf '$30\00030 scientific discoveries' > "$tmp/in"
printf '30 scientific discoveries\n' > "$tmp/expected"
check
check -
check "$tmp/in"
printf '$30\n30 scientific discoveries\n' > "$tmp/expected"
check -n 3
printf 'кот\000кофе\377  OK\000' > "$tmp/in"
printf 'кофе\n  OK\n' > "$tmp/expected"
check
reject -n
reject -n 0
reject -n -1
reject -n 18446744073709551615
reject --bad
reject "$tmp/missing"
reject "$tmp/in" "$tmp/in"

# The first byte of the camel is the last byte of a 16 KiB input block.
perl -e 'print "a"x16383, "🐪", "b"x1000000' > "$tmp/in"
cat "$tmp/in" > "$tmp/expected"
printf '\n' >> "$tmp/expected"
check
echo "CLI checks passed."
