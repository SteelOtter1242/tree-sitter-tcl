# PR #54: literal punctuation

Independent parser fix on the [runtime-suite prerequisite](runtime-coverage.md).
[Assertions](../test/runtime/word_delimiters.cases.tcl) execute the original
[corpus snippets](../test/corpus/), not rewritten examples.

| Tcl use case | Runtime proof |
| --- | --- |
| Literal `]` inside quotes | Exact stdout; real command substitution still works |
| Midword quote, including after an array read | Exact argument values and following procedure |
| Leading/internal/standalone `!` | Exact three-argument list |
| `$dir:sub`, `($path)`, `${arr}($key)` | Correct literal punctuation around substitutions |
| `"${name}($\|\ )"` | Positive/negative regexp controls |
| Commands named `"` and `helper arg` | Both commands actually execute |
| Regexp switches and `{2}` quantifiers | Original calls return 0, 0, 1; one/three As fail |
| Quoted array-index whitespace | Existing array case prints the added value |
| Command following `regexp` | Executes separately and returns its result |
| Parentheses/midword braces around spaces/newlines/semicolons | Separate arguments and commands; exact stdout |
| Semicolons/braces/parentheses/dollars in array indices | Literal index characters; the first `)` ends the index |

The new literal forms fail upstream `90e87ed` parsing and pass this PR.
Array whitespace and the command following `regexp` are preservation guards.
All **80/80** corpus cases have native checks: **70** runtime-asserted,
**10** exact expected errors, **0** unmapped.
Parser **80/80**; highlighting **123/123**; Node **4/4**; Python **2/2**;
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
