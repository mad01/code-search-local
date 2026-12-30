# Build metadata, injected into the github.com/mad01/moon-kit/buildinfo
# package at link time. That package comes in as a module dependency; -X sets
# it by import path, so it works from the module cache too.
#
# Copied from the moon-kit root. Include it from the Makefile, then link with
# the flags:
#
#     include buildinfo.mk
#
#     build:
#     	go build -ldflags "$(BUILDINFO_LDFLAGS)" -o $(BIN) ./cmd/csl
#
# Release tags are plain vX.Y.Z. Every git command falls back to an empty value
# outside a checkout, so a build from `git archive` output still links.

BUILDINFO_PKG := github.com/mad01/moon-kit/buildinfo

GIT_COMMIT := $(shell git rev-parse --short HEAD 2>/dev/null || echo "dev")
GIT_SHA    := $(shell git rev-parse HEAD 2>/dev/null)
GIT_TAG    := $(shell git describe --tags --match 'v*' --abbrev=0 2>/dev/null)
BUILD_TIME := $(shell date -u +%Y-%m-%dT%H:%M:%SZ)

BUILDINFO_LDFLAGS := -X $(BUILDINFO_PKG).Version=$(GIT_COMMIT) \
                     -X $(BUILDINFO_PKG).Commit=$(GIT_SHA) \
                     -X $(BUILDINFO_PKG).Tag=$(GIT_TAG) \
                     -X $(BUILDINFO_PKG).BuildTime=$(BUILD_TIME)
