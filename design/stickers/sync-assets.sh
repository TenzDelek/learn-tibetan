#!/bin/sh
# Copies every built sticker SVG in this folder into the app's asset catalog as
# "sticker-<id>". Run it after rebuilding a sticker with build_sticker.mjs.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
catalog="$here/../../LearnTibetan/Resources/Assets.xcassets"
for svg in "$here"/*.svg; do
  id=$(basename "$svg" .svg)
  set_dir="$catalog/sticker-$id.imageset"
  mkdir -p "$set_dir"
  cp "$svg" "$set_dir/$id.svg"
  cat > "$set_dir/Contents.json" <<JSON
{
  "images" : [
    {
      "filename" : "$id.svg",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  },
  "properties" : {
    "preserves-vector-representation" : true
  }
}
JSON
done
