# Repository Agent Instructions

- **Language:** Go (target the version declared in `go.mod`)
- **Purpose:** `<short description of what this module/CLI/service does>`
- **Style baselines:** Follow [Effective Go](https://go.dev/doc/effective_go), [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments), and the [Google Go Style Guide](https://google.github.io/styleguide/go/) unless overridden below.

## Packages

- `cmd/<name>/`: `<purpose, e.g., CLI entrypoint and configuration wiring>`
- `internal/<pkg>/`: `<purpose>`
- `<pkg>/`: `<purpose>`

## Build, Test & Lint Commands

Use the repository `justfile` recipes (run `just --list` for secondary tasks such as `generate`, `tidy`, or `check`):

- **Format:** `just fmt`
- **Lint:** `just lint`
- **Test (inner loop):** `go test ./path/to/pkg -run TestName`
- **Test (full suite):** `just test`
- **Race check (concurrent code / final pass):** `go test -race ./path/to/pkg`

## Project-Specific Go Conventions

- **Modern stdlib:** Prefer current standard library primitives where appropriate (`iter.Seq` / `iter.Seq2` for pagination and streaming, `slices`/`maps` helpers, and `encoding/json/v2` where adopted).
- **HTTP middleware:** Isolate cross-cutting HTTP concerns (retries, concurrency limits, auth, body rewinding) in composable `http.RoundTripper` wrappers rather than inside service methods.
- **Dependencies:** Prefer the standard library before adding third-party modules; ask before introducing a new direct dependency in `go.mod`.

## Testing Conventions

- **Type-grouped hierarchy:** Group tests for a type under a single `Test<Type>` function, nesting `t.Run("<Method>", ...)` sub-tests for each method or behavior and an inner `t.Run(tc.name, ...)` for individual cases.
- **Table-driven by default:** Structure cases as tables (`[]struct{ name string; ... }` or `map[string]struct{ ... }`) rather than duplicating setup across separate functions.
- **Parallelism & helpers:** When parallelising tests call `t.Parallel()` at every nesting level (`Test<Type>`, method sub-test, and case sub-test) so parent `t.Cleanup()` handlers wait for all nested sub-tests to finish. Mark helpers with `t.Helper()`.
- **Coverage:** Aim for full unit test coverage of new and modified code—covering happy paths, boundary conditions, and error branches—and verify with `go test -cover ./path/to/pkg`.

## API Verification & Generated Artifacts

- **Verify locally:** Inspect unfamiliar standard library or dependency APIs via `go doc <pkg.Symbol>` or `$(go list -m -f '{{.Dir}}' <module>)` rather than guessing signatures.
- **Generated files & releases:** When changing inputs to generated code (`*_gen.go`, mocks, OpenAPI/Protobuf specs) or `.goreleaser.yaml`, run `go generate ./...` or `goreleaser check` and include the updated outputs.
