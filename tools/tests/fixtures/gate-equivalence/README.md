# gate-equivalence fixture

`tools/gates/compare-gates.sh` builds temporary copies of this repository to
compare `tools/check.sh` (`gate_checks.py`) with `tools/spec.py`:

- `g1` and `g8` must agree on exit status and failure lines;
- `g4` differs only for the D-001 legacy paths listed in
  `tools/legacy-docs.txt`, and the difference is counted;
- a new non-legacy document with a dead link must fail both paths.
