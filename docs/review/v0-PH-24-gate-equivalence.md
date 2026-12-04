applies-to: v0.24.0

# v0-PH-24 gate equivalence

Date: 2026-12-04  
Script: `bash tools/gates/compare-gates.sh`  
Fixture: `tools/tests/fixtures/gate-equivalence/`

## Result

```text
ok   g1: rc=0 both paths
ok   g8: rc=0 both paths
ok   g4: gate=0 spec=1; legacy-only difference (142 hidden errors)
ok   g4 fixture: non-legacy dead link red on both paths
```

## Detail

- `g1`: `gate_checks.py g1` and `spec.py g1` both exit 0.
- `g8`: both paths exit 0 after the D-010 six-check implementation and the
  three version state files.
- `g4`: `gate_checks.py g4` exits 0; `spec.py g4` exits 1 only for the D-001
  legacy documents (`README.md` and the files listed in
  `tools/legacy-docs.txt`), as signed in PH-24 B4. The temporary copy with an
  empty legacy list proves that a new non-legacy dead link is red on both
  paths; `gate_checks.py` names `docs/test-nonlegacy.md`.

## Not claimed

The 142 hidden `g4-anchors` plus 4 `g4-size` entries are the D-001 legacy
backlog; this phase does not split the 658-line README or rewrite those
anchors. The B4 deviation covers the adapter difference.
