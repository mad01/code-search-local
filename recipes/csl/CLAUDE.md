# `csl` recipe

Builds and installs the `csl` binary, registers the `csl-web` t-man agent on
port 7424, links the csl rules fragment, and defines two shell functions:
`repo-sync` (`csl sync`) and `repo` (cd to a repo via `csl repo`). Source
lives in this repo, at the root (see the root `CLAUDE.md`).

This recipe is consumed remotely: a machine's ralph config declares a
`[[recipe_sources]]` stanza pointing at this repo (source name
`code-search-local`), and ralph merges the recipe with the identity
`code-search-local/csl`. The package `working_dir` therefore names the source
cache (`~/.config/ralph/sources/code-search-local`), not a dev checkout.

## Prerequisites

- The `t-man` recipe source, [mad01/t-man](https://github.com/mad01/t-man):
  `hooks.builds.csl_web_service` depends on its `packages.t_man`, and ralph
  validation fails without it.
- Go, a C compiler (the tree-sitter grammars build through cgo) and `make`.

## What this recipe does

- `wave = 0`: builds `~/code/bin/csl` before the consuming repo's MCP
  registration recipe (wave 1) points the MCP host at it.
- **`dotfiles.csl_claude_md`**: links the repo-root `claude-md.md` to
  `~/.claude/CLAUDE.csl.md`. A global CLAUDE.md imports that path, so the
  target must not move.
- **`csl-env.sh`**, kept executable by `hooks.builds.csl_chmod_scripts`: the
  launcher the consuming repo's MCP registration names instead of the bare
  binary, at
  `~/.config/ralph/sources/code-search-local/recipes/csl/csl-env.sh`. It pulls
  the provider variables csl_ask's worker reads from the secrets file through
  `recipes/lib/provider-env.sh` and execs csl.
- **`recipes/lib/provider-env.sh`** is a copy of thismoon's helper, so the
  launcher needs no thismoon checkout. `recipes/lib/provider-env-test.sh`
  exercises it (`make test-recipes`).

The item keys (`packages.code_search_local`, `hooks.builds.csl_web_service`,
`hooks.builds.csl_chmod_scripts`, `dotfiles.csl_claude_md`,
`shell.functions.repo`, `shell.functions.repo-sync`) are the ones the thismoon
recipe used, so the package build state carries across the move. Do not rename
them. The recipe identity does change, from `thismoon/csl` to
`code-search-local/csl`: an enable or hosts override keyed by the old identity
no longer matches. Keys are global across sources, so a machine must not load
both recipes.

## What stays in the consuming repo

Machine wiring, per
[thismoon ADR-0006](https://github.com/mad01/thismoon/blob/main/docs/adr/0006-recipe-layering-and-platform-deps.md):

- The `~/.config/csl/config.yaml` symlink. Which directories a machine indexes
  is per-machine, as is the semantic embedding model override
  (`semantic.embed_model` / `semantic.dim`).
- MCP registration: `csl-env.sh mcp`, by its sources-cache path, in the
  consuming repo's agent-sync `servers.json`. Worked example:
  [examples/dotfiles/recipes/agent-config](https://github.com/mad01/thismoon/tree/main/examples/dotfiles/recipes/agent-config)
  in thismoon.
- Ollama and the embedding model pull
  (`ollama pull unclemusclez/jina-embeddings-v2-base-code:f16`). Semantic
  search needs a running Ollama; lexical search works without it.

Release artifacts exist (`vX.Y.Z` tarballs, built with cgo on a macOS arm64
runner in `.github/workflows/release.yml`) and serve the mise install path.
This recipe ignores them and builds from the sources cache.

The `repo` and `repo-sync` functions are written to
`~/.config/ralph/generated/generated_functions.sh` and reach a shell only
where ralph's rc-file integration sources that script. So a machine with the
binary but no ralph-managed rc file has neither helper. The standalone
equivalent is `eval "$(csl shell-init zsh)"`; a test in `internal/cli` keeps
the bodies here and the command's output identical, so a change to one must
land in the other.
