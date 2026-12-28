# Security

csl is a CLI, a background search daemon, a web UI and an MCP server. It runs
on one machine and indexes the git checkouts you point it at. The index stays
on that machine. The daemon listens on a Unix socket. The web UI binds to
`127.0.0.1` and refuses a foreign `Host` header or a POST from another origin.

These parts of csl make network calls:

- `csl sync`, `csl_repo_pull` and the background refresh of `csl web` pull
  your checkouts from the remotes they already have.
- `csl ask` and `csl_ask` send your question and the files a query selects to
  a model backend: a LiteLLM proxy, the `claude` CLI or OpenRouter.
- Semantic search and the docs index are optional. They send text from your
  checkouts and your queries to the Ollama server in `semantic.ollama_url`,
  by default the one on `localhost`.
- Sync and reindex runs post an activity record to the events service in
  `EVENTS_BASE_URL`, by default on `127.0.0.1`.

A bug that lets csl read, change, or run more than its docs say it should
counts as a security issue. Examples are a checkout whose content or git
config makes csl run a command, and a web page that gets answers from the web
UI's API. So does anything that sends code somewhere the docs don't name.

## Reporting a vulnerability

Use GitHub's private vulnerability reporting: open the Security tab of this
repository and choose "Report a vulnerability". That keeps the details out of
the public issue list until a fix has shipped.

Include the output of `csl version -o json` and steps to reproduce.

## What to expect

This is a one-person project. Reports get an acknowledgement within a week.
Fixes ship as a normal release, with a line in the CHANGELOG.

## Supported versions

Only the latest release gets fixes. Releases are tagged `vX.Y.Z`.
