# Global Agent Instructions

## Tool Concurrency Rules

- Never invoke more than 8 `semcode-mcp` tools in parallel within a single turn;
batch larger symbol or call-graph queries sequentially across turns.
- Prefer `find_callchain` over firing multiple separate
`find_calls` / `find_callers` / `find_callees` requests when tracing multi-hop
call paths.

## Filesystem Scope Rules

- Default to operating within the current working directory and its subdirectories.
- Access parent (`../`) or external directories only when explicitly requested
or clearly needed for the task, letting the permission prompt confirm access.
