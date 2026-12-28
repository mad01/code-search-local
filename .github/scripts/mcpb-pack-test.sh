#!/bin/bash
# Exercises mcpb-pack.sh on the repo's server.json, with a stand-in binary,
# so nothing is built and nothing reaches the registry. Checks the bundle's
# files, the manifest derived from server.json, and the release values filled
# into the published copy. Also holds the committed server.json to the
# registry limits a publish would fail on. Needs jq, zip, unzip and shasum on
# PATH. Bash 3.2 compatible.
#
#   bash .github/scripts/mcpb-pack-test.sh
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
SCRIPT="$here/mcpb-pack.sh"
MAX_DESCRIPTION=100
REPO_URL=https://github.com/mad01/code-search-local
server_json="$root/server.json"
bin=csl

scratch=$(mktemp -d "${TMPDIR:-/tmp}/mcpb-pack-test.XXXXXX")
trap 'rm -r "$scratch"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$server_json" ] || fail "no server.json at the repo root"
[ -d "$root/cmd/$bin" ] || fail "no cmd/$bin: the binary name no longer matches"

# The published name is what MCP clients match on: it never changes.
[ "$(jq -r .name "$server_json")" = "io.github.mad01/$bin" ] \
  || fail "name is not io.github.mad01/$bin"
[ "$(jq -r .repository.url "$server_json")" = "$REPO_URL" ] \
  || fail "repository.url is not $REPO_URL"
# The server sits at the repo root, so it has no subfolder.
jq -e '.repository | has("subfolder") | not' "$server_json" > /dev/null \
  || fail "repository.subfolder is set, but the server sits at the repo root"
[ "$(jq -r '.description | length' "$server_json")" -le "$MAX_DESCRIPTION" ] \
  || fail "description is over $MAX_DESCRIPTION characters"
[ "$(jq -r '.packages[0].registryType' "$server_json")" = mcpb ] \
  || fail "packages[0].registryType is not mcpb"

out="$scratch/$bin"
mkdir -p "$out/bin"
printf '#!/bin/sh\necho stand-in\n' > "$out/bin/$bin"

bash "$SCRIPT" "$server_json" "$out/bin/$bin" "v1.2.3" "$out/dist"

bundle="$out/dist/${bin}_v1.2.3_darwin_arm64.mcpb"
[ -f "$bundle" ] || fail "no bundle at $bundle"
mkdir "$out/unzipped"
unzip -q "$bundle" -d "$out/unzipped"
[ -x "$out/unzipped/server/$bin" ] || fail "server/$bin is not executable in the bundle"
jq -e --arg bin "$bin" '
  .manifest_version == "0.3" and .name == $bin and .version == "1.2.3"
  and .author.name == "mad01" and .server.type == "binary"
  and .server.entry_point == ("server/" + $bin)
  and (.server.mcp_config.command | endswith("/server/" + $bin))
  and (.server.mcp_config.args | length) > 0
  and .compatibility.platforms == ["darwin"]
' "$out/unzipped/manifest.json" > /dev/null || fail "manifest.json is not as expected"
[ "$(jq -r .description "$out/unzipped/manifest.json")" = "$(jq -r .description "$server_json")" ] \
  || fail "manifest description differs from server.json"

sha=$(shasum -a 256 "$bundle" | cut -d' ' -f1)
jq -e --arg sha "$sha" --arg bin "$bin" --arg repo "$REPO_URL" '
  .version == "1.2.3" and .packages[0].version == "1.2.3"
  and .packages[0].fileSha256 == $sha
  and .packages[0].identifier ==
    ($repo + "/releases/download/mcpb-" + $bin + "-1.2.3/" + $bin + "_v1.2.3_darwin_arm64.mcpb")
' "$out/dist/server.json" > /dev/null || fail "published server.json is not filled"
# The registry refuses a bundle URL with more path parts than these, which
# is what a slash in the tag adds.
jq -e '.packages[0].identifier
  | test("^https://github\\.com/[^/]+/[^/]+/releases/download/[^/]+/[^/]+$")' \
  "$out/dist/server.json" > /dev/null \
  || fail "the bundle URL is not owner/repo/releases/download/tag/file"
[ "$(cat "$out/dist/bundle-tag")" = "mcpb-$bin-1.2.3" ] || fail "bundle-tag is not mcpb-$bin-1.2.3"
printf 'PASS: server.json\n'
