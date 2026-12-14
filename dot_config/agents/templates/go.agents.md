# Repository Agent Instructions

- **Language:** Go (target the version declared in `go.mod`)
- **Purpose:** `<short description of what this module/CLI/service does>`
- **Style baselines:** Follow [Effective Go](https://go.dev/doc/effective_go), [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments), and the [Google Go Style Guide](https://google.github.io/styleguide/go/) unless overridden below.

## Architecture & Package Boundaries

- `cmd/<name>/`: CLI entrypoints and flag/config wiring only; keep business logic out of `main`.
- `internal/`: Private domain logic, transport middleware, and internal helpers.
- `<public packages>` (e.g., `client/`, `types/`, `services/`): Keep exported APIs intent-based and encapsulated; avoid leaking transport or serialization details across package boundaries.

## Build, Test & Lint Commands

Use the repository `justfile` recipes (run `just --list` for secondary tasks such as `generate`, `tidy`, or `check`):

- **Format:** `just fmt`
- **Lint:** `just lint`
- **Test (inner loop):** `go test ./path/to/pkg -run TestName`
- **Test (full suite):** `just test`
- **Race check (concurrent code / final pass):** `go test -race ./path/to/pkg`

## Project-Specific Go Conventions

- **Modern stdlib:** Prefer current standard library primitives where appropriate (`iter.Seq` / `iter.Seq2` for pagination and streaming, `slices`/`maps` helpers, and `encoding/json/v2` where adopted).
- **HTTP & interfaces:** Accept narrow consumer-defined interfaces and return concrete types. Isolate cross-cutting HTTP concerns (retries, concurrency limits, auth, body rewinding) in composable `http.RoundTripper` middleware rather than inside service methods.
- **Dependencies:** Prefer the standard library before adding third-party modules; ask before introducing a new direct dependency in `go.mod`.

## API Verification & Generated Artifacts

- **Verify locally:** Inspect unfamiliar standard library or dependency APIs via `go doc <pkg.Symbol>` or `$(go list -m -f '{{.Dir}}' <module>)` rather than guessing signatures.
- **Generated files & releases:** When changing inputs to generated code (`*_gen.go`, mocks, OpenAPI/Protobuf specs) or `.goreleaser.yaml`, run `go generate ./...` or `goreleaser check` and include the updated outputs.
