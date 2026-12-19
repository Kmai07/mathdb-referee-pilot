#!/bin/bash
# usage: run.sh <model> <paper...>   -> results/<model>_<paper>.json
cd "$(dirname "$0")"; m=$1; mid=${MID:-$1}; shift
for p in "$@"; do
  out="results/${m}_${p}.json"; [ -s "$out" ] && continue
  { echo "Submitted paper (extracted text):"; echo "<paper>"; cat "papers/$p.txt"; echo "</paper>"; } |
  claude -p --model "$mid" --tools "" --setting-sources "" --settings '{"disableAllHooks":true}' \
    --system-prompt-file system.txt --no-session-persistence --output-format json > "$out.tmp" 2> "results/${m}_${p}.err" && mv "$out.tmp" "$out"
done
