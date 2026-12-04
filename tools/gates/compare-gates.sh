#!/usr/bin/env bash
# Compare the legacy gate_checks path with spec.py for g1/g4/g8.
set -u
root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
status=0

run() { # label command...
    local label="$1"; shift
    "$@" >"$tmp/$label.out" 2>&1
    echo $? >"$tmp/$label.rc"
}
check_equal() {
    local gate="$1"
    run "$gate-gate" python3 "$root/tools/gate_checks.py" "$gate" --root "$root"
    run "$gate-spec" python3 "$root/tools/spec.py" "$gate" --root "$root"
    local a b
    a="$(cat "$tmp/$gate-gate.rc")"; b="$(cat "$tmp/$gate-spec.rc")"
    if [ "$a" != "$b" ]; then
        echo "FAIL $gate: gate_checks rc=$a, spec rc=$b"
        status=1
    else
        echo "ok   $gate: rc=$a both paths"
    fi
}

check_equal g1
check_equal g8

# g4: the local path skips D-001 legacy docs; spec.py reports them. The
# difference is expected and must be only legacy paths.
run g4-gate python3 "$root/tools/gate_checks.py" g4 --root "$root"
run g4-spec python3 "$root/tools/spec.py" g4 --root "$root"
if [ "$(cat "$tmp/g4-gate.rc")" -ne 0 ]; then
    echo "FAIL g4: gate_checks unexpectedly red"
    status=1
elif [ "$(cat "$tmp/g4-spec.rc")" -eq 0 ]; then
    echo "FAIL g4: spec.py unexpectedly green (legacy difference missing)"
    status=1
else
    n="$(grep -o '另有 [0-9]* 条未列出' "$tmp/g4-spec.out" | grep -o '[0-9]*' | head -1)"
    echo "ok   g4: gate=0 spec=1; legacy-only difference (${n:-?} hidden errors)"
fi

# Non-legacy fixture: a dead link must fail both paths.
cp -a "$root/." "$tmp/repo"
rm -rf "$tmp/repo/.git" "$tmp/repo/.ctbuild" "$tmp/repo/.temp"
: > "$tmp/repo/tools/legacy-docs.txt"
printf 'applies-to: v0.24.0\n\n# regression\n\n[x](missing.md)\n' > "$tmp/repo/docs/test-nonlegacy.md"
run g4-new-gate python3 "$tmp/repo/tools/gate_checks.py" g4 --root "$tmp/repo"
run g4-new-spec python3 "$tmp/repo/tools/spec.py" g4 --root "$tmp/repo"
if [ "$(cat "$tmp/g4-new-gate.rc")" -eq 0 ] || [ "$(cat "$tmp/g4-new-spec.rc")" -eq 0 ]; then
    echo "FAIL g4 fixture: non-legacy dead link not red on both paths"
    status=1
elif ! grep -q 'test-nonlegacy.md' "$tmp/g4-new-gate.out"; then
    echo "FAIL g4 fixture: gate_checks did not name the fixture"
    status=1
else
    echo "ok   g4 fixture: non-legacy dead link red on both paths"
fi

exit "$status"
