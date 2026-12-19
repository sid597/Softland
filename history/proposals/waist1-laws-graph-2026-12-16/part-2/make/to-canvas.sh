#!/usr/bin/env bash
# Put the laws graph into a local checkout of dg-tldraw-web-view, as files that git ignores there,
# so the laws are seen locally and never committed to that repository.
#
#   part-2/make/to-canvas.sh [canvas checkout]
#
# The checkout defaults to /mnt/data/projects/dg-tldraw-web-view-waist1 and must be on a branch whose
# converter reads a graph's view block (feat/waist1-laws-graph). It writes there:
#   data/waist1.jsonld               the converter's output
#   web/public/graphs/waist1.json    the canvas's store, served at /?graph=waist1
#   web/public/graphs/index.json     the list of graphs beside the default one
# and adds those three paths to the clone's own ignore list (.git/info/exclude, never committed).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
part2="$(dirname "$here")"
canvas="${1:-/mnt/data/projects/dg-tldraw-web-view-waist1}"
view="$part2/waist1.canvas.mira.jsonld"

python3 -I "$here/view.py"
title="$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["view"]["title"])' "$view")"

cd "$canvas"
exclude="$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
mkdir -p "$(dirname "$exclude")"
for p in /data/waist1.jsonld /web/public/graphs/waist1.json /web/public/graphs/index.json; do
  grep -qxF "$p" "$exclude" 2>/dev/null || echo "$p" >> "$exclude"
done

node tools/mira-to-dg-jsonld.mjs "$view" --out data/waist1.jsonld
node tools/import-jsonld.mjs data/waist1.jsonld --graph waist1 --title "$title"

if [ -n "$(git status --porcelain -- data web/public/graphs)" ]; then
  echo "warning: git in $canvas still sees these files:" >&2
  git status --short -- data web/public/graphs >&2
  exit 1
fi
echo "done: git ignores the three files in $canvas; open /?graph=waist1 on its dev server"
