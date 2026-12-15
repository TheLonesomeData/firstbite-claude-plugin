#!/bin/sh
# Builds the ZIP uploaded to the OpenAI plugin directory from plugins/firstbite.
# The Claude directory refuses OpenAI sign-in settings and extra images anywhere
# in the plugin folder, so the OpenAI manifest, MCP file and images live here in
# openai/ and are put in place only in the ZIP.
# Usage: openai/build-zip.sh [output.zip]
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
version_of() { python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['version'])" "$1"; }
version=$(version_of "$root/openai/plugin.json")
plugin_version=$(version_of "$root/plugins/firstbite/.claude-plugin/plugin.json")
if [ "$version" != "$plugin_version" ]; then
  echo "openai/plugin.json is $version but the plugin is $plugin_version" >&2
  exit 1
fi
out=${1:-"$root/firstbite-openai-$version.zip"}
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -R "$root/plugins/firstbite" "$stage/firstbite"
rm -rf "$stage/firstbite/.claude-plugin" "$stage/firstbite/assets"
cp "$root/openai/plugin.json" "$stage/firstbite/.codex-plugin/plugin.json"
cp "$root/openai/mcp.json" "$stage/firstbite/.mcp.json"
cp -R "$root/openai/assets" "$stage/firstbite/assets"
rm -f "$out"
(cd "$stage" && zip -qrX "$out" firstbite -x '*.DS_Store')
echo "$out"
