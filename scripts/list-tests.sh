#!/usr/bin/env bash
# Usage: list-tests.sh [dir] - tree of folders containing .ndt files
root="${1:-.}"
[ -d "$root" ] || { echo "Not a directory: $root" >&2; exit 1; }
cd "$root" || exit 1
out=$(find . \( -name node_modules -o -name .git \) -prune -o -type f -name '*.ndt' -print | sed 's|^\./||' | LC_ALL=C sort)
[ -n "$out" ] || { echo "No .ndt files found in $root"; exit 0; }
echo "$root"
printf '%s\n' "$out" | awk -F/ '{
  path=""
  for (i=1;i<=NF;i++) {
    path=path "/" $i
    if (!(path in seen)) {
      seen[path]=1
      pad=""; for (j=1;j<i;j++) pad=pad "  "
      print "  " pad $i (i<NF ? "/" : "")
    }
  }
}'
