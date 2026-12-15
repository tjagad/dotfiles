# Global Agent Instructions

## Tool Concurrency Rules

- Never invoke more than 8 `semcode-mcp` tools in parallel within a single turn;
  batch larger symbol or call-graph queries sequentially across turns.
- Prefer `find_callchain` over firing multiple separate
  `find_calls` / `find_callers` / `find_callees` requests when tracing multi-hop
  call paths.
- When calling `vgrep_functions`, always pass a small `limit` (e.g.,
  `limit=10` to `15`) and issue 1–2 focused plain-English queries rather than
  4 broad queries in parallel.
- Prefer `find_function` over reading whole `.c` files with `Read` unless
  surrounding file-level context is strictly needed.
- When calling `vgrep_functions` or `lore_search`, always pass a small `limit`
  (e.g., `limit=10` to `20`) and prefer `vlore_similar_emails` for conceptual
  mailing list searches.

## Filesystem Scope Rules

- Default to operating within the current working directory and its subdirectories.
- Access parent (`../`) or external directories only when explicitly requested
  or clearly needed for the task, letting the permission prompt confirm access.

## Code Navigation & Symbol Search Priority

When searching for functions, structs, types, macros, callers, callees, or
symbol definitions/references across Linux, TF-A, OP-TEE OS, or U-Boot, ALWAYS
follow this order:

1. **First — `semcode-mcp`:** Use `semcode-mcp` tools (`find_function`, `find_type`,
   `find_callers`, `find_callees`, `find_callchain`, `grep_functions`, `vgrep_functions`)
   as your primary code and call-graph tool. Use `dig`, `lore_search`, and
   `vlore_similar_emails` for Linux kernel git/mailing-list history (not TF-A,
   OP-TEE, or U-Boot).
2. **Second — `gtags`:** If `semcode-mcp` returns nothing—or for preprocessor
   macros, `#ifdef`-guarded code, `.S` assembly symbols, linker scripts, or
   Device Tree symbols—query `gtags` / `global` from the target repository root.
   If `GTAGS` is missing in that repo, build it there (`gtags --quiet`) using
   `~/.globalrc`.
3. **Last Resort — `grep` / `rg`:** Use `grep` or `rg` only for string
   literals, log/panic messages, comments, Kconfig/build options, or when both
   `semcode-mcp` and `gtags` fail.

Never start a symbol or function lookup with `grep` or `rg`.

## Available MCP Tools (via `execute`)

### `semcode-mcp` (Primary semantic, call-graph & lore index)

#### Code & Call Graph

- `find_function(name)` — jump to C/Rust function or macro definition
- `find_type(name)` — inspect struct, union, enum, or typedef definitions
- `find_callers(name)` — list all functions calling `name`
- `find_callees(name)` — list all functions called by `name`
- `find_callchain(from, to)` — trace execution paths between two functions
- `grep_functions(pattern)` — regex search scoped strictly to function bodies
  (use for exact patterns/calls)
- `vgrep_functions(query_text)` — semantic vector search over functions; pass
  plain English descriptions of behavior/concepts (no regexes) and verify hits
  with `find_function` and `find_callers`

#### Git History & `lore.kernel.org` Archives

- `dig(commit)` — find `lore.kernel.org` patch discussions and review threads
  linked to a git commit SHA/ref
- `lore_search(...)` — search indexed `lore.kernel.org` emails by subject,
  sender, Message-ID, or keywords
- `vlore_similar_emails(query_text)` — semantic vector search across indexed
  `lore.kernel.org` mailing list discussions (use to find design rationale,
  prior patch series, or upstream debates)

### `gtags` (Secondary GNU Global symbol index)

- Query `gtags` via `execute` for preprocessor macros, `#ifdef`-guarded
  symbols, or assembly symbols missed by Tree-sitter.

### `qmd` (Architecture & Firmware Documentation)

Use `qmd` for specifications and design/boot documentation rather than guessing
protocol or register details:

- **`qmd://arm-spec/`:** System registers (`HCR_EL2`, `ESR_EL2`, `VTCR_EL2`,
  `SCTLR_EL1`, `ID_AA64*`, etc.), `sys_reg(...)` encodings, exception
  syndromes, stage-1/stage-2 translation, and A64 instructions. Cross-check
  code macros against the spec before explaining hardware behavior.
- **`qmd://tfa-docs/`:** TF-A boot stages, PSCI power/CPU state transitions,
  SMCCC, and FF-A.
- **`qmd://uboot-docs/`:** U-Boot Arm64 execution, FIT images, FDT/overlays,
  and boot handoff behavior.
- **`qmd://optee-docs/`:** OP-TEE OS architecture, secure/normal world
  SMC/FF-A interactions, TAs, and boot flows.

Only read raw documentation files directly if `qmd` points to a specific file
that needs full-page inspection.

#### Discovery & Retrieval Order

1. **Discover tools & paths first:** Before calling `qmd_get`, call `search`
   (if needed) to check exact exposed `qmd` tool names and parameter schemas,
   and run `qmd.query` / `qmd.status` to obtain exact indexed URIs
   (`qmd://<collection>/<file>`). Never invent tool names (such as
   `qmd.search`) or guess relative paths (such as `registers/HCR_EL2.md`).
2. **Fetch only verified identifiers:** Pass an exact `qmd://...` URI or path
   returned by `qmd` into `qmd_get`'s `file` argument.
3. **Report misses cleanly:** If `qmd` returns no matching document, say so
   instead of guessing unverified paths.
