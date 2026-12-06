#!/usr/bin/env bash
# Negative fixtures for the gate assertions. Each case mutates a throwaway copy
# and expects gate_checks.py to fail. Baseline before PH-8 T3-T7: cf53009.
set -u
cd "$(dirname "$0")/../.."
repo="$(pwd)"
base="$(mktemp -d)"
trap 'rm -rf "$base"' EXIT
case_no=0
copy() {
    # Fixtures are based on the current tree; remove the next open phase so
    # version assertions target PH-24 deterministically.
    # (The rm runs after rsync below.)
    # Reusing the directory after `git init` can leave a transient .git
    # subtree on macOS; move the old tree aside instead of failing the run.
    if [ -e "$base/r" ]; then
        local old="$base/old.$case_no"
        mv "$base/r" "$old"
        rm -rf "$old" >/dev/null 2>&1 || true
    fi
    mkdir -p "$base/r"
    rsync -a --exclude .git --exclude .ctbuild --exclude .temp "$repo/" "$base/r/"
    rm -rf "$base/r/docs/phases/v0-PH-25"
}
expect_fail() {
    local gate="$1" label="$2"
    if python3 "$base/r/tools/gate_checks.py" "$gate" --root "$base/r" >/tmp/std-selftest.out 2>&1; then
        echo "FAIL: $label: gate $gate unexpectedly passed"; exit 1
    fi
    case_no=$((case_no + 1))
}
expect_pass() {
    local gate="$1" label="$2"
    if ! python3 "$base/r/tools/gate_checks.py" "$gate" --root "$base/r" >/tmp/std-selftest.out 2>&1; then
        echo "FAIL: $label: gate $gate unexpectedly failed"; cat /tmp/std-selftest.out; exit 1
    fi
    case_no=$((case_no + 1))
}
set_version() {
    python3 - "$base/r" "$1" <<'PY'
import sys, re
r, target = sys.argv[1], sys.argv[2]
p = r + '/ct.pkg'
s = open(p).read()
m = re.search(r'^version\s*=\s*(\S+)', s, re.M)
cur = m.group(1)
s = s.replace('version = ' + cur, 'version = ' + target)
open(p, 'w').write(s)
for rel in ('README.md', 'docs/planning/roadmap.md'):
    p = r + '/' + rel
    s = open(p).read().replace('version = ' + cur, 'version = ' + target)
    if '`' + target + '`' not in s:
        s += '\n`' + target + '`\n'
    open(p, 'w').write(s)
PY
}
tag_base() {
    set_version 0.20.0
    ( cd "$base/r" && git init -q && git config user.email t@example.invalid && git config user.name t \
      && git add -A && git commit -qm base && git tag -a v0.20.0 -m base )
}
mut() { # mut file python snippet
    python3 - "$base/r/$1" "$2" <<'PY'
import sys
p, mode = sys.argv[1], sys.argv[2]
s=open(p).read()
if mode=='version-minor': s=s.replace('| version-minor | 8','| version-minor | 9')
elif mode=='drop-acc': s=s.replace('| `ACC-REG-1` | REQ-REG-1 | `tools/check.sh all` 退出 0 | `bash tools/check.sh all` |\n','')
elif mode=='secret': s='AKIAABCDEFGHIJKLMNOP\n'
elif mode=='bad-issue': s='---\nstatus: done\n---\n# bad\n'
elif mode=='bad-version': s=s.replace('version = 0.11.0','version = 0.11.1')
open(p,'w').write(s)
PY
}
# PN-12: a draft card may carry phase-id / status as head keys, as table rows,
# or both; only a value conflict is a failure.
copy
mkdir -p "$base/r/docs/phases/draft-head"
printf 'applies-to: v0.21.0\nphase-id: draft-head\nstatus: draft\n\n# draft-head\n' > "$base/r/docs/phases/draft-head/card.md"
expect_pass g1 "draft head keys"

copy
mkdir -p "$base/r/docs/phases/draft-rows"
printf 'applies-to: v0.21.0\n\n# draft-rows\n\n| phase-id | `draft-rows` |\n| status | draft |\n' > "$base/r/docs/phases/draft-rows/card.md"
expect_pass g1 "draft table rows"

copy
mkdir -p "$base/r/docs/phases/draft-conflict"
printf 'applies-to: v0.21.0\nphase-id: draft-other\nstatus: draft\n\n| phase-id | `draft-conflict` |\n' > "$base/r/docs/phases/draft-conflict/card.md"
expect_fail g1 "draft field conflict"

copy; mut docs/phases/v0-PH-8/card.md version-minor; expect_fail g1 "card version-minor"
copy; mut docs/acceptance.md drop-acc; expect_fail g2 "missing ACC"
copy; printf 'applies-to: v0.11.0\n\n# big\n' > "$base/r/docs/big.md"; for i in $(seq 1 305); do echo "line $i" >> "$base/r/docs/big.md"; done; expect_fail g4 "doc over 300 lines"
copy; printf -- '---\nstatus: done\n---\n# bad\n' > "$base/r/issues/9999-new.md"; expect_fail g6 "invalid issue status"
copy; printf 'applies-to: v0.11.0\n\n# secret\n' > "$base/r/docs/secret.md"; echo 'AKIAABCDEFGHIJKLMNOP' >> "$base/r/docs/secret.md"; expect_fail g7 "secret-like string"
copy; mut ct.pkg bad-version; expect_fail g8 "version mismatch"

# D-005: historical cards use n+4; v0-PH-21 onward use n; 17-20 are empty.
copy; mkdir -p "$base/r/docs/phases/v0-PH-21"; touch "$base/r/docs/phases/v0-PH-21/card.md"
set_version 0.21.0
expect_pass g6 "D-005 PH-21 uses minor 21"

copy; mkdir -p "$base/r/docs/phases/v0-PH-21"; touch "$base/r/docs/phases/v0-PH-21/card.md"
rm -rf "$base/r/docs/phases/v0-PH-25"
set_version 0.25.0
expect_fail g6 "D-005 PH-21 rejects old offset"

copy; mkdir -p "$base/r/docs/phases/v0-PH-17"; touch "$base/r/docs/phases/v0-PH-17/card.md"
expect_fail g6 "D-005 reserved PH-17"

copy
find "$base/r/docs/phases" -mindepth 1 -maxdepth 1 -type d ! -name 'v0-PH-16' -exec rm -rf {} +
set_version 0.16.0
expect_fail g6 "historical PH-16 rejects converged offset"

# A release tag may trail docs-only bookkeeping, but not code changes.
copy; tag_base
printf '\nbookkeeping\n' >> "$base/r/docs/backlog.md"
( cd "$base/r" && git add docs/backlog.md && git commit -qm docs )
expect_pass g8 "docs-only commit after release tag"

copy; tag_base
printf '\n/* post-release code */\n' >> "$base/r/std/io/Stdout.m.ct"
( cd "$base/r" && git add std/io/Stdout.m.ct && git commit -qm code )
expect_fail g8 "code change after release tag"

# A fix release has no tag of its own (V-7); the last phase tag must still
# be an ancestor and the current version must be its PATCH bump.
copy; tag_base
set_version 0.20.1
( cd "$base/r" && git add ct.pkg README.md docs/planning/roadmap.md && git commit -qm patch )
expect_pass g8 "untagged patch after phase tag"

# B1: spec.py owns the controlled block. Tampering inside it, deleting one body,
# or an unusable version landing must each turn g0 red.
spec_expect_fail() {
    local gate="$1" label="$2"
    if ( cd "$base/r" && python3 tools/spec.py "$gate" --root . ) >/tmp/std-selftest-spec.out 2>&1; then
        echo "FAIL: $label: spec $gate unexpectedly passed"; exit 1
    fi
    case_no=$((case_no + 1))
}
tag_landing() {
    ( cd "$base/r" && git init -q && git config user.email t@example.invalid \
      && git config user.name t && git add -A && git commit -qm base \
      && git tag -a v0.21.0 -m base )
}

copy; tag_landing
python3 - "$base/r/AGENTS.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("| 采用版本 | `2.0.0` |", "| 采用版本 | `2.0.1` |", 1)
open(p, "w", encoding="utf-8").write(s)
PY
spec_expect_fail g0 "controlled block tampered"

copy; tag_landing
rm -f "$base/r/methodology/ai-engineering.md"
spec_expect_fail g0 "AI body deleted"

copy; tag_landing
python3 - "$base/r/AGENTS.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("| 版本落点 | `v0.21.0` |", "| 版本落点 | `0.21.0` |", 1)
open(p, "w", encoding="utf-8").write(s)
PY
spec_expect_fail g0 "invalid version landing"

copy; tag_landing
python3 - "$base/r/AGENTS.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("<!-- spec:end -->", "<!-- spec:end --> 行内残留", 1)
open(p, "w", encoding="utf-8").write(s)
PY
spec_expect_fail g0 "inline spec:end"

copy; tag_landing
printf '\n<!-- spec:end -->\n' >> "$base/r/AGENTS.md"
spec_expect_fail g0 "second spec:end"

# g8 six checks (D-010): a fix commit without an issue baseline and a
# commit with an empty body must both turn spec.py g8 red.
copy
( cd "$base/r" && git init -q && git config user.email t@example.invalid \
  && git config user.name t && git add -A && git commit -qm "fix(foo): no issue" )
spec_expect_fail g8 "g8-red-proof missing issue"

copy
( cd "$base/r" && git init -q && git config user.email t@example.invalid \
  && git config user.name t && git add -A && git commit -q --allow-empty-message -m "" )
spec_expect_fail g8 "g8-commit empty body"

# g8-version and the remaining g8 checks. baseline: 6da045a (D-010)
copy
printf '0.25.0\n' > "$base/r/docs/version.txt"
printf '0.23.1\n' > "$base/r/docs/version-prev.txt"
printf 'v0-PH-24 0.25.0\n' > "$base/r/docs/version-log.txt"
spec_expect_fail g8 "g8-version wrong MINOR"  # baseline: 6da045a

copy
printf '0.24.1\n' > "$base/r/docs/version.txt"
printf '0.23.1\n' > "$base/r/docs/version-prev.txt"
printf 'v0-PH-24 0.24.1\n' > "$base/r/docs/version-log.txt"
spec_expect_fail g8 "g8-version nonzero PATCH"  # baseline: 6da045a

copy
printf '0.24.0\n' > "$base/r/docs/version.txt"
printf '0.23.1\n' > "$base/r/docs/version-prev.txt"
printf 'v0-PH-24 0.24.0\n' > "$base/r/docs/version-log.txt"
python3 - "$base/r/docs/phases/v0-PH-24/card.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read().replace("| 状态 | 已开卡（待实施） |", "| 状态 | 已收口 |")
open(p, "w").write(s)
PY
( cd "$base/r" && git init -q && git config user.email t@example.invalid \
  && git config user.name t && git add -A && git commit -qm base )
spec_expect_fail g8 "g8-tag missing"  # baseline: 6da045a

copy
( cd "$base/r" && git init -q && git config user.email t@example.invalid \
  && git config user.name t && git add -A && git commit -qm base )
printf '\nclaim\n' >> "$base/r/docs/acceptance.md"
( cd "$base/r" && git add docs/acceptance.md && git commit -qm "docs(claim): change" )
spec_expect_fail g8 "g8-claim-cr missing"  # baseline: 6da045a

copy
( cd "$base/r" && git init -q && git config user.email t@example.invalid \
  && git config user.name t && git add -A && git commit -qm base )
printf '\n# gate change\n' >> "$base/r/tools/check.sh"
( cd "$base/r" && git add tools/check.sh && git commit -qm "chore(gate): change" )
spec_expect_fail g8 "g8-negative missing"  # baseline: 6da045a

# g8-phase-freeze: changing the task list after a closed card's baseline.
copy
printf '0.24.0\n' > "$base/r/docs/version.txt"
printf '0.23.1\n' > "$base/r/docs/version-prev.txt"
printf 'v0-PH-24 0.24.0\n' > "$base/r/docs/version-log.txt"
python3 - "$base/r/docs/phases/v0-PH-24/card.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read().replace("| 状态 | 已开卡（待实施） |", "| 状态 | 已收口 |")
open(p, "w").write(s)
PY
( cd "$base/r" && git init -q && git config user.email t@example.invalid \
  && git config user.name t && git add -A && git commit -qm base )
printf '\n/* implementation */\n' >> "$base/r/std/io/Stdout.m.ct"
( cd "$base/r" && git add std/io/Stdout.m.ct && git commit -qm "feat: implementation" )
python3 - "$base/r/docs/phases/v0-PH-24/card.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read().replace("| T1 |", "| T1x |", 1)
open(p, "w").write(s)
PY
( cd "$base/r" && git add docs/phases/v0-PH-24/card.md && git commit -qm "docs: change task" )
spec_expect_fail g8 "g8-phase-freeze changed tasks"  # baseline: 6da045a

echo "selftest: $case_no negative gates ok"