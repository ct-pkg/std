#!/usr/bin/env bash
#
# tools/check.sh - the project gate entry point (G0-G9).
#
#   bash tools/check.sh all
#   bash tools/check.sh g0|g1|...|g9
#
# G0/G3/G9 are implemented by PH-8 T2. The remaining gates are scheduled by
# PH-8 T3-T7 and currently exit 2 (not implemented), which is intentional: the
# phase cannot close until they are real checks.

set -u

root="${STD_CHECK_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$root" || exit 1

SPEC_PY="$root/tools/spec.py"
pass=0
fail=0
ok()  { pass=$((pass + 1)); printf '  ok    %s\n' "$1"; }
bad() { fail=$((fail + 1)); printf '  FAIL  %s: %s\n' "$1" "$2"; }

need_file() {
    if [ -f "$1" ]; then ok "$2"; else bad "$2" "$1 missing"; fi
}

g0() {
    echo "== g0: spec landing =="
    if python3 "$SPEC_PY" g0 --root "$root" >/tmp/std-g0-sync.log 2>&1; then
        ok "spec.py g0: 正文 + 受控块 + 版本落点"
    else
        bad "spec.py g0" "$(tail -2 /tmp/std-g0-sync.log | tr '\n' ' ')"
    fi
    need_file docs/session-map.md "session map exists"
    if grep -q '^### 0\.2 话术路由' AGENTS.md && grep -q '^| .*开个新 phase' AGENTS.md; then
        ok "0.2 话术路由 has rows"
    else
        bad "0.2 话术路由" "missing route table outside the generated block"
    fi
    if grep -q 'deviation:' AGENTS.md; then ok "0.3 偏离项 registered"; else bad "0.3 偏离项" "no deviation"; fi
    v="$(sed -n 's/^version = //p' ct.pkg | head -1)"
    if [ -n "$v" ] && grep -q "当前版本 | \`$v\`" docs/planning/roadmap.md; then
        ok "version landing points agree ($v)"
    else
        bad "version landing points" "ct.pkg=$v roadmap mismatch"
    fi
}

g1() { echo "== g1: phase card =="; python3 "$root/tools/gate_checks.py" g1 --root "$root"; }
g2() {
    echo "== g2: acceptance =="
    if python3 "$SPEC_PY" g2 --root "$root" >/tmp/std-g2.log 2>&1; then
        ok "spec.py g2: 验收映射字段完整"
    else
        bad "spec.py g2" "$(tail -2 /tmp/std-g2.log | tr '\n' ' ')"
    fi
}

g3() {
    echo "== g3: build and unit tests =="
    if python3 "$SPEC_PY" g3 --root "$root" >/tmp/std-g3.log 2>&1; then
        ok "spec.py g3: 构建测试命令"
    else
        bad "spec.py g3" "$(tail -3 /tmp/std-g3.log | tr '\n' ' ')"
    fi
}

g4() { echo "== g4: docs =="; python3 "$root/tools/gate_checks.py" g4 --root "$root"; }
g5() {
    echo "== g5: self-proof =="
    if python3 "$SPEC_PY" g5 --root "$root" >/tmp/std-g5.log 2>&1; then
        ok "spec.py g5: 测试自证字段"
    else
        bad "spec.py g5" "$(tail -2 /tmp/std-g5.log | tr '\n' ' ')"
    fi
    if bash "$root/tools/tests/selftest.sh" >/tmp/std-g5-selftest.log 2>&1; then
        ok "tools/tests/selftest.sh"
    else
        bad "tools/tests/selftest.sh" "$(tail -1 /tmp/std-g5-selftest.log)"
    fi
}
g6() {
    echo "== g6: ledger =="
    if python3 "$SPEC_PY" g6 --root "$root" >/tmp/std-g6.log 2>&1; then
        ok "spec.py g6: 台账字段与状态归一"
    else
        bad "spec.py g6" "$(tail -3 /tmp/std-g6.log | tr '\n' ' ')"
    fi
    if python3 "$root/tools/gate_checks.py" g6 --root "$root" >/tmp/std-g6-local.log 2>&1; then
        ok "gate_checks g6: 本仓台账口径"
    else
        bad "gate_checks g6" "$(tail -2 /tmp/std-g6-local.log | tr '\n' ' ')"
    fi
}
g7() { echo "== g7: security =="; python3 "$root/tools/gate_checks.py" g7 --root "$root" || return 1; bash "$root/tools/sanitizer.sh"; }
g8() { echo "== g8: release =="; python3 "$root/tools/gate_checks.py" g8 --root "$root"; }

g9() {
    echo "== g9: spec pin =="
    if python3 "$SPEC_PY" g9 --root "$root" >/tmp/std-g9.log 2>&1; then
        ok "spec-version, 双正文指纹与节号引用"
    else
        bad "spec pin" "$(tail -2 /tmp/std-g9.log | tr '\n' ' ')"
    fi
}

run_one() {
    local gate="$1"
    pass=0
    fail=0
    "$gate"
    local rc=$?
    if [ "$rc" -eq 2 ]; then
        echo "  BLOCKED  $gate not implemented (PH-8)"
        return 1
    fi
    [ "$fail" -eq 0 ] && [ "$rc" -eq 0 ]
}

case "${1:-all}" in
    g0) g0 ;;
    g1) g1 ;;
    g2) g2 ;;
    g3) g3 ;;
    g4) g4 ;;
    g5) g5 ;;
    g6) g6 ;;
    g7) g7 ;;
    g8) g8 ;;
    g9) g9 ;;
    all)
        total_bad=0
        for gate in g0 g1 g2 g3 g4 g5 g6 g7 g8 g9; do
            if run_one "$gate"; then :; else total_bad=$((total_bad + 1)); fi
            echo
        done
        echo "== spec.py selftest =="
        spec_bad=0
        if python3 "$SPEC_PY" selftest --root "$root" >/tmp/std-spec-selftest.log 2>&1; then
            ok "spec.py selftest"
        else
            bad "spec.py selftest" "$(tail -2 /tmp/std-spec-selftest.log | tr '\n' ' ')"
            spec_bad=1
        fi
        echo
        echo "gates: $((10 - total_bad)) ok, $total_bad failed/blocked; spec.py selftest $([ "$spec_bad" -eq 0 ] && echo ok || echo FAIL)"
        [ "$total_bad" -eq 0 ] && [ "$spec_bad" -eq 0 ]
        ;;
    *) echo "usage: $0 [all|g0..g9]" >&2; exit 2 ;;
esac
