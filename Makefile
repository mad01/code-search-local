BIN      ?= csl
PREFIX   ?= $(HOME)/code/bin
DEST     := $(PREFIX)/$(BIN)

include buildinfo.mk

# Shell tests for the recipe helpers, such as recipes/lib/provider-env-test.sh.
RECIPE_TESTS := $(wildcard recipes/*/*-test.sh)

.PHONY: build install resign clean test test-recipes tidy fmt lint llms check

# csl needs cgo: the tree-sitter grammars compile as C. cgo is on by default
# in a native build, so nothing sets it here; a cross build has to.
build:
	go build -ldflags "$(BUILDINFO_LDFLAGS)" -o $(BIN) ./cmd/csl

install: build
	mkdir -p $(PREFIX)
	cp $(BIN) $(DEST)
	$(MAKE) resign BIN=$(DEST)

# Strip com.apple.provenance xattr and re-apply adhoc signature.
# macOS 15+ taskgated kills adhoc-signed binaries whose provenance xattr
# no longer matches the on-disk signature.
resign:
	@if [ "$$(uname)" = "Darwin" ]; then \
		xattr -dr com.apple.provenance $(BIN) 2>/dev/null || true; \
		if security find-identity -v -p codesigning 2>/dev/null | grep -q "mad01 Local Signing"; then \
			codesign --force --sign "mad01 Local Signing" -i com.mad01.$(notdir $(BIN)) $(BIN); \
		else \
			codesign --force --sign - $(BIN); \
		fi; \
	fi

test: test-recipes
	go test -timeout 120s ./...

test-recipes:
	@for t in $(RECIPE_TESTS); do bash "$$t" || exit 1; done

tidy:
	go mod tidy

fmt:
	golines -m 100 --base-formatter=gofumpt --no-reformat-tags -w .

lint:
	golangci-lint run ./...

# llms.txt is the docs index: every doc has a line in it and every link resolves.
# CI runs this target in a job without Go.
llms:
	bash .github/scripts/llms-check.sh

clean:
	rm -f $(BIN)

# The gate: a change is done when this passes after the last edit.
check: build test lint llms
