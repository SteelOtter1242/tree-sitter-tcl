# PR #53: script boundaries

Independent parser fix on the [runtime-suite prerequisite](runtime-coverage.md).
[Assertions](../test/runtime/script_boundaries.cases.tcl) execute the original
[corpus snippets](../test/corpus/), preserving whitespace.

| Tcl use case | Runtime proof |
| --- | --- |
| `[setup; compute $v]`, `[]`, leading `;` in a body | Command order, last result, empty value and body execution |
| Backslash-newline between words/before `]` | Separate arguments; following procedure remains callable |
| Newlines inside an array index, including literal braces | Lookups print both stored values |
| Multiline procedure defaults | Parameter names/defaults and no-argument calls work |
| Multiline braced arithmetic/math, including indented continuations | Conditions execute; results are 3 and `sin(1)` |
| Mixed ordinary/continued blank lines in a braced condition | Results for 0, 5 and 20 are false, true and true |
| `if $v` or `if sin(` crossing a newline | Exact native Tcl arity/expression errors |

Upstream `90e87ed` rejects the valid multi-command, empty-substitution and
leading-separator forms; this PR accepts them. Multiline checks preserve
existing valid behavior. The two invalid newline forms were previously accepted;
this PR rejects them, matching Tcl.

All **78/78** corpus cases have native checks: **66** runtime-asserted,
**12** exact expected errors, **0** unmapped.
Parser **78/78**; highlighting **120/120**; Node **4/4**; Python **2/2**;
ESLint, Tcl runtime and fixture `tclint` pass.

```sh
npm ci
npm run test:tcl
npx tree-sitter test --rebuild
npm test && npm run lint
uv run --no-project --isolated --with '.[core]' \
  python -m unittest discover -s bindings/python/tests -v
uvx --from tclint==0.9.0 tclint test/runtime
```

Tcl 8.6.14, Tree-sitter CLI 0.27.2, Linux. `tclint` checks the harness/fixtures;
native Tcl evaluates the corpus bytes. Other platforms/toolchains are not
claimed as locally tested. No dependency on either other parser fix.
