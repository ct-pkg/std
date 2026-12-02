#!/usr/bin/env bash
#
# tools/gates/build-test.sh - the declared "构建测试命令" for spec.py g3.
#
# Runs the ct unit fixtures and the package check. When no ct is on PATH and
# CT is unset, bootstraps from CT_SRC (default .ct-src) first, so the command
# works on a bare checkout as well as in CI.

set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root" || exit 1

ct_bin="${CT:-}"
if [ -z "$ct_bin" ] || [ ! -x "$ct_bin" ]; then
    ct_bin="$(command -v ct || true)"
fi
if [ -z "$ct_bin" ]; then
    src="${CT_SRC:-$root/.ct-src}"
    if [ ! -d "$src/bootstrap" ]; then
        echo "FAIL build-test: no ct on PATH and no ct source at $src" >&2
        exit 1
    fi
    out="$(mktemp -d)/ct"
    if ! bash "$root/tools/bootstrap-ct.sh" "$src" "$out" >/dev/null; then
        echo "FAIL build-test: bootstrap failed" >&2
        exit 1
    fi
    ct_bin="$out/ct"
    CT_CORE_DIR="$out/core"
    export CT_CORE_DIR
fi

CT="$ct_bin"
export CT

bash "$root/tests/run.sh" || exit 1
"$ct_bin" pkg check "$root" || exit 1
