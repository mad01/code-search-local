---
id: flows-repeat-cross
title: A cap and its check, two files, one answer
split: train
query: 'MaxRounds|parseRepeat lang:go f:^services/flows/ -f:_test\.go'
anchors: [services/flows/internal/config/config.go, services/flows/internal/config/parse.go]
max_files: 3
max_answer_chars: 1000
expected:
  - '\b1,?000\b'
  - '\buntil\b'
  - '\bevery\b'
  - '\brounds\b'
  - '(?i)at_cap|AtCap'
  - '(?i)\bfail\b|AtCapFail'
  - '(?i)\bcontinue\b|AtCapContinue'
  - '(?i)without (an? |the )?\W*until|\bno \W*until|until\W* (is |was )?(missing|absent|nil|unset|omitted|left out|not set)|belong'
  - '\b49\b'
  - '\b406\b'
forbidden:
  - '\b100\b'
  - '\b500\b'
oracle: |
  - MaxRounds = 1000 (services/flows/internal/config/config.go:49) is the highest cap a repeat may set.
  - parseRepeat (services/flows/internal/config/parse.go:406) refuses every, rounds or at_cap on a step without until.
  - With until, it refuses a missing or unparsable every, a missing rounds, rounds outside 1 to 1000, and an at_cap other than "fail" or "continue".
notes: >-
  The cross-file case. The query is an OR over two symbols in two files,
  which is the corpus shape csl can build and a path list cannot. The
  services/flows path filter keeps out kit/evalbatch, which has a MaxRounds
  of its own. Two line numbers in two files check that the worker keeps
  them apart. The forbidden caps are round numbers a worker guesses.
---
What is the highest number of rounds a repeating step may ask for, and which mistakes in a step's repeat keys does parseRepeat refuse? Cite the constant and the function with their lines.
