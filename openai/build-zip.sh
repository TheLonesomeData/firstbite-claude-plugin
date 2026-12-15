#!/bin/sh
# Builds the ZIP uploaded to the OpenAI plugin directory from plugins/firstbite.
# The Claude directory refuses OpenAI sign-in settings anywhere in the plugin
# folder, so they live here in openai/mcp.json and replace .mcp.json in the ZIP.
# Usage: openai/build-zip.sh [output.zip]
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['version'])" "$root/plugins/firstbite/.codex-plugin/plugin.json")
out=${1:-"$root/firstbite-openai-$version.zip"}
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -R "$root/plugins/firstbite" "$stage/firstbite"
rm -rf "$stage/firstbite/.claude-plugin"
cp "$root/openai/mcp.json" "$stage/firstbite/.mcp.json"
rm -f "$out"
(cd "$stage" && zip -qrX "$out" firstbite -x '*.DS_Store')
echo "$out"
