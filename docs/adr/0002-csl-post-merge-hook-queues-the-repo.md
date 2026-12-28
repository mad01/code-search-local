# ADR-0002: the csl post-merge hook queues the repo and does not index it

Moved from thismoon [ADR-0036](https://github.com/mad01/thismoon/blob/main/docs/adr/0036-csl-post-merge-hook-queues-the-repo.md) when csl left that repo.

**Date:** 2026-07-07
**Status:** Accepted, amended 2026-08-29

**Scope:** `internal/cli/hooks.go`, the git post-merge hook
that `csl hooks install` writes. Recorded from the code on 2026-12-06;
the decision is older.

## Context

A pull in one repo should bring that repo's search index up to date.
Indexing inside the hook means one csl process per pull, and two pulls
at once write `state.json` at the same time.

The alternatives were not recorded.

## Decision

- The hook only appends the repo path to a queue file.
- `csl index --drain` or `csl sync` indexes every queued repo in one
  process.

## Amendment (2026-08-29)

The queue path is written into the hook when it is installed. The hook
runs in a bare git environment where csl may not be on PATH, so it
cannot ask csl where the queue is.

## Consequences

- A pulled repo stays on its old index until the next drain or sync.
- No two hook runs write `state.json` at the same time.
- A change of the queue path needs `csl hooks install` again. The hook
  marker carries a version so the install can replace an older hook.
- What would make the decision worth revisiting was not recorded.
