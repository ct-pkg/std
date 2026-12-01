#!/usr/bin/env bash
#
# T5 negative check: passing a comparator with two `int` parameters to
# std::search::Search.sort must fail to build under the functor signature
# `(const void *, const void *) => int`.
#
# Exit 0 means the build was rejected (expected); exit 1 means it was accepted.
# This script is deliberately not part of tests/run.sh; the phase card records
# its raw output as the T-7 red/green evidence.

set -u

root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root" || exit 1

CT="${CT:-ct}"
work="$(mktemp -d "${TMPDIR:-/tmp}/ct-std-t5.XXXXXX")" || exit 1
trap 'rm -rf "$work"' EXIT

if "$CT" build -I . --cflags "-Wall -Wextra" \
        tests/search/compile-fail/two_int_params.ct \
        -o "$work/two_int_params" >"$work/build.log" 2>&1; then
    echo "FAIL: a two-int comparator was accepted by Search.sort"
    cat "$work/build.log"
    exit 1
fi

echo "ok: a two-int comparator is rejected by Search.sort"
cat "$work/build.log"
