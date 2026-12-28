---
id: flows-never-read-above
title: The directories neverReadAbove lists
split: train
query: 'neverReadAbove lang:go -f:_test\.go'
anchors: [services/flows/internal/config/grant.go]
max_files: 2
max_answer_chars: 800
expected:
  - '~/\.config'
  - '~/\.local'
  - '~/Library'
  - '\b58\b'
  - '(?i)refus|reject|\berror\b'
  - '(?i)\babove\b'
oracle: |
  - neverReadAbove (services/flows/internal/config/grant.go:58) lists ~/.config, ~/.local and ~/Library.
  - A reads or writes path at or above an entry is refused, since it would hand a step all that every tool keeps there; a directory inside one stays open to a grant.
notes: >-
  Same file as flows-sandbox-values, a different region. The answer is a
  short list plus the rule written in the comment above it. No forbidden
  patterns: the lists beside it hold other paths, so a correct answer may
  mention them.
---
Which directories does neverReadAbove list, on which line is it defined, and what happens to a grant that names one of them or a directory that holds one?
