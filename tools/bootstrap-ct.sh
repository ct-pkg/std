#!/usr/bin/env bash
#
# bootstrap-ct.sh - build the ct compiler from a ct-lang checkout, without
# installing it.
#
#   bash tools/bootstrap-ct.sh <ct-lang-src> <out-dir>
#
# ct-lang v1.0.0 replaced the L0 -> L1 -> L2 -> ct-ast walk (ct-lang D-022)
# with one frozen seed: `bootstrap/ct-ast` is the C that ct-ast emits for
# itself, so a single compile yields the compiler. Checkouts older than
# v1.0.0 still carry the old chain and must be built by their own install.sh;
# this script only covers v1.0.0 and later.
#
# Leaves the compiler at <out-dir>/ct and the built-in layer at <out-dir>/core;
# callers export CT_CORE_DIR=<out-dir>/core. Flags match ct-lang's install.sh,
# which is the authority for how the seed is compiled.

set -eu

if [ "$#" -ne 2 ]; then
    echo "usage: $0 <ct-lang-src> <out-dir>" >&2
    exit 2
fi

src="$1"
out="$2"
cc="${CC:-cc}"

seed="$src/bootstrap/ct-ast"
[ -d "$seed" ] || { echo "not a ct-lang v1.0.0+ checkout (no bootstrap/ct-ast): $src" >&2; exit 1; }
[ -d "$src/lib/core" ] || { echo "ct-lang checkout has no lib/core built-in layer: $src" >&2; exit 1; }

mkdir -p "$out"

tmp="$(mktemp -d "${TMPDIR:-/tmp}/ct-bootstrap.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

cflags="-Wall -Wextra -std=c99 -D_DEFAULT_SOURCE"
# The seed calls POSIX `lstat`; glibc hides it under strict -std=c99, so the
# Ubuntu/GCC job fails with "implicit declaration of function 'lstat'". ct-lang's
# install.sh carries the same -D_DEFAULT_SOURCE for this reason (SEC-10).
printf 'int main(void) { return 0; }\n' > "$tmp/probe.c"
# GCC >= 8 reports snprintf truncation in the frozen seed; install.sh silences
# that one class when the compiler accepts the flag.
# shellcheck disable=SC2086
if "$cc" $cflags -Wno-format-truncation -c "$tmp/probe.c" -o "$tmp/probe.o" 2>/dev/null; then
    cflags="$cflags -Wno-format-truncation"
fi

# shellcheck disable=SC2086
"$cc" $cflags -I "$seed" "$seed"/*.c -o "$out/ct"

# The binary does not carry the built-in layer: the compiler reads the .h.ct
# units at build time. Copy the tree next to the binary so callers set one
# variable (CT_CORE_DIR=<out-dir>/core) instead of a path into the checkout.
rm -rf "$out/core"
cp -R "$src/lib/core" "$out/core"

echo "built $out/ct (built-in layer: $out/core)"
