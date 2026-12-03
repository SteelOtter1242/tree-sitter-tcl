# PR #52: procedure arguments

Independent parser fix on the [runtime-suite prerequisite](runtime-coverage.md).
[Assertions](../test/runtime/procedure_arguments.cases.tcl) execute the original
[corpus snippets](../test/corpus/procedures.txt), not rewritten examples.

| Previously failing Tcl | Runtime proof |
| --- | --- |
| `proc f "x y" { helper }` followed by `proc g {} { other }` | Two parameters bind correctly; `g` remains callable |
| `proc f $args { helper }` and `proc g [list x y] { other }` | Both lists define `x y`; calls preserve a `two words` argument |

These two snippets fail upstream `90e87ed` parsing and pass this PR.
Continuation guards also check that LF/CRLF after `args` separate the body;
the original corpus case calls that procedure with a multiword argument.
All **72/72** corpus cases have native checks: **62** runtime-asserted,
**10** exact expected errors, **0** unmapped.
Parser **72/72**; highlighting **120/120**; Node **2/2**; Python **2/2**;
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
