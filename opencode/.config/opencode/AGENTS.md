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
symbol definitions/references in C/C++ or Linux kernel codebases, ALWAYS
follow this strict order:

1. **First — `semcode-mcp`:** Use `semcode-mcp` tools (`find_function`, `find_type`,
   `find_callers`, `find_callees`, `find_callchain`, `grep_functions`, `vgrep_functions`,
   `lore_search`, `dig`, `vlore_similar_emails`) as your primary tool for symbol
   lookup, call-graph traversal, git history, and mailing list context.
2. **Second — `gtags`:** If `semcode-mcp` does not return a result (e.g.,
   preprocessor macros, `#ifdef`-guarded symbols, or assembly symbols), query
   the `gtags` MCP server next.
3. **Last Resort — `grep` / `rg`:** Only use built-in `grep` or shell `rg`
   for raw string literals, error log messages, comments, Kconfig options, or
   if both `semcode-mcp` and `gtags` fail to find the symbol.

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

### `qmd` (Arm64 Architecture & System Register Reference — `qmd://arm-spec/`)

When analyzing `arch/arm64/` or `arch/arm64/kvm/` code involving system registers
(`HCR_EL2`, `ESR_EL2`, `VTCR_EL2`, `SCTLR_EL1`, `ID_AA64*`, etc.), `sys_reg(...)`
encodings, exception syndromes, stage-2 translation faults, or A64 instructions:

1. Query `qmd` (targeting the `arm-spec` collection) first to look up the
   register or instruction specification, bitfield offsets, reset values, trap
   conditions, and ASL pseudocode.
2. Only read raw files in `~/projects/docs/arm-spec-md/` directly if `qmd`
   returns a specific document path that needs full-page inspection.
3. Cross-check kernel bitfield macros (e.g., `ESR_ELx_*`, `HCR_*`, `VTCR_EL2_*`
   in `arch/arm64/include/asm/`) against the spec before explaining hardware behavior.
