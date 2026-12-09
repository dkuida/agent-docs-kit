#!/usr/bin/env bash
# Copies the agent docs kit into a folder: the general kit, or the general kit plus one
# domain overlay. Does steps 1-2 of "How to use" in README.md. Files that already exist
# in the target are kept, never overwritten.
#
# Usage: init.sh [kit] [path]
#   kit   'general', or the name of a folder under domains/ (general is copied first,
#         the overlay on top)
#   path  folder to initialize; created when missing
# Whatever is not passed is asked for.
set -euo pipefail

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
general_dir=$kit_root/general
domains_dir=$kit_root/domains

fail() {
  echo "init: $*" >&2
  exit 1
}

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# 'general' plus every folder under domains/ - a new overlay needs no change here.
kits=(general)
for dir in "$domains_dir"/*/; do
  [ -d "$dir" ] && kits+=("$(basename "$dir")")
done

kit_title() {
  if [ "$1" = general ]; then
    echo 'the kit for any software project'
    return
  fi
  local readme=$domains_dir/$1/README.md
  if [ ! -f "$readme" ]; then
    echo 'general + overlay'
    return
  fi
  # First line is "# Domain overlay <dash> <title>"; keep the title.
  head -n 1 "$readme" | tr -d '\r' |
    sed -E 's/^#[[:space:]]*(Domain overlay[[:space:]]+[^[:space:]]+[[:space:]]+)?/general + /'
}

show_kits() {
  local i
  for i in "${!kits[@]}"; do
    printf '  %d) %-8s %s\n' "$((i + 1))" "${kits[$i]}" "$(kit_title "${kits[$i]}")"
  done
}

case ${1:-} in
  -h | --help | -Help)
    echo 'Usage: init [kit] [path]'
    echo
    echo 'Kits:'
    show_kits
    exit 0
    ;;
esac

kit=${1:-}
path=${2:-}

if [ -z "$kit" ]; then
  echo 'Which kit?'
  show_kits
  read -r -p 'Number or name: ' kit || true
  if [[ $kit =~ ^[0-9]{1,3}$ ]] && ((10#$kit >= 1 && 10#$kit <= ${#kits[@]})); then
    kit=${kits[$((10#$kit - 1))]}
  fi
fi
chosen=
for name in "${kits[@]}"; do
  if [ "$(lower "$name")" = "$(lower "$kit")" ]; then chosen=$name; fi   # the folder's own casing
done
available=$(printf '%s, ' "${kits[@]}")
[ -n "$chosen" ] || fail "unknown kit '$kit'. Available: ${available%, }"
kit=$chosen

if [ -z "$path" ]; then
  read -r -p "Target folder [$PWD]: " path || true
  path=${path:-$PWD}
fi
case $path in
  [A-Za-z]:[\\/]*)
    # A Windows path typed under WSL or Git Bash.
    if command -v wslpath >/dev/null 2>&1; then
      path=$(wslpath -u "$path")
    elif command -v cygpath >/dev/null 2>&1; then
      path=$(cygpath -u "$path")
    fi
    ;;
  '~' | '~/'*) path=$HOME${path#\~} ;;   # read does not expand it
esac
case $path in
  /*) ;;
  *) path=$PWD/$path ;;
esac
if [ -d "$path" ]; then path=$(cd "$path" && pwd); fi
target=$path

case $target/ in
  "$kit_root"/*) fail "the target is inside the kit itself: $target" ;;
esac
if [ -e "$target" ] && [ ! -d "$target" ]; then fail "the target is a file: $target"; fi

echo "Initializing '$kit' in $target"
mkdir -p "$target"

copied=0
kept=0

copy_tree() { # copy_tree <source dir> [relative path to leave out]
  local source=$1 exclude=${2:-} file relative destination
  while IFS= read -r -d '' file; do
    relative=${file#"$source"/}
    if [ "$relative" = "$exclude" ]; then continue; fi
    destination=$target/$relative
    if [ -e "$destination" ]; then
      echo "  = $relative (exists, kept)"
      kept=$((kept + 1))
      continue
    fi
    mkdir -p "$(dirname "$destination")"
    # Not cp: a kit on a Windows drive under WSL reports every file as executable.
    install -m 644 "$file" "$destination"
    echo "  + $relative"
    copied=$((copied + 1))
  done < <(find "$source" -type f -print0 | LC_ALL=C sort -z)
}

copy_tree "$general_dir"
overlay_dir=
if [ "$kit" != general ]; then
  # Everything in the overlay except its README, which describes the overlay itself.
  overlay_dir=$domains_dir/$kit
  copy_tree "$overlay_dir" README.md
fi

echo
echo "$copied copied, $kept kept."
if [ "$kept" -gt 0 ]; then
  echo 'Existing files were not overwritten; the bootstrap prompt merges into them.'
fi
echo
echo 'Next:'
echo "  1. Open an agent session at $target"
if [ -n "$overlay_dir" ]; then
  echo '  2. Paste BOOTSTRAP-PROMPT.md, followed by BOOTSTRAP-ADDENDUM.md'
  echo "Overlay notes: $overlay_dir/README.md"
else
  echo '  2. Paste BOOTSTRAP-PROMPT.md'
fi
