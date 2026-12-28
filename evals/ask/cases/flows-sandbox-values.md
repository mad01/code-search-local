---
id: flows-sandbox-values
title: What parseSandbox accepts
split: train
query: 'sym:parseSandbox'
anchors: [services/flows/internal/config/grant.go]
max_files: 1
max_answer_chars: 700
expected:
  - 'sandboxOn|["''`*]on["''`*]'
  - 'sandboxOff|["''`*]off["''`*]'
  - '(?i)left out|missing|absent|omitted|unset|not set|\bnil\b'
  - '\b141\b'
  - '(?i)\berror\b|refus|reject'
forbidden:
  - '(?i)\bauto\b'
  - '(?i)\bstrict\b'
oracle: |
  - parseSandbox (services/flows/internal/config/grant.go:141) accepts "on" and "off"; a key left out (nil) counts as "on".
  - Any other value returns an error: sandbox must be "on" or "off", got %q.
  - "off" beside a grant table is an error too.
notes: >-
  One large file (1101 lines) and a question with a small answer: the
  baseline shape bulk delegation exists for. The line number checks that
  the worker reads the numbers it was given instead of guessing. "on" is a
  common word, so its pattern wants the quoted value or the constant name.
---
Which values does parseSandbox accept for a workflow's sandbox key, what does it do with anything else, and on which line is it defined?
