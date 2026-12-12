#!/usr/bin/env bash
set -euo pipefail

die() { printf '%s\n' "$*" >&2; exit 1; }

[[ $# == 1 ]] || die "Usage: $0 /path/to/Zen/profile"
[[ -f "$1/prefs.js" ]] || die "Expected a Zen profile directory: $1"
command -v jq >/dev/null || die "This installer requires jq."

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd -- "$1"

# Zen uses a POSIX record lock. Linux's default flock uses a separate lock.
exec 9>>.parentlock
case $(uname -s) in
    Darwin)
        lockf -s -t 0 9 || {
            status=$?
            [[ $status == 75 ]] && die "Quit Zen before installing the mod."
            die "lockf failed to lock the profile (status $status)."
        }
        ;;
    Linux)
        flock --help | grep -q -- '--fcntl' || die "Install util-linux flock with --fcntl support."
        flock --fcntl -n 9 || die "Quit Zen before installing the mod."
        ;;
    *) die "The installer supports macOS and Linux." ;;
esac

manifest="$source_dir/theme.json"
mod_id=$(jq -er '.id | strings | select(length > 0)' "$manifest")
folder="chrome/zen-themes/$mod_id"
files=(chrome.css preferences.json)
for name in "${files[@]}"; do
    target="$folder/$name"
    [[ -f "$source_dir/$name" ]] || die "Missing mod file: $source_dir/$name"
    if [[ -e "$target" ]] && ! [[ -L "$target" && "$target" -ef "$source_dir/$name" ]]; then
        die "File already in use: $target. Remove this mod in Settings > Zen Mods, quit Zen, then retry."
    fi
done

# A new profile starts with an empty registry. Merge before changing any links.
registry=zen-themes.json
input=-
if [[ -e "$registry" || -L "$registry" ]]; then input=$registry; fi
staged=$(mktemp .zen-themes.XXXXXX)
trap 'rm -f -- "$staged"' EXIT
jq -es --slurpfile manifest "$manifest" '
    if length == 1 and (.[0] | type) == "object" then .[0]
    else error("Invalid Zen Mods registry") end
    | $manifest[0] as $mod
    | .[$mod.id] = ($mod + {enabled: (.[$mod.id].enabled // false)})
' "$input" <<< '{}' > "$staged"

mkdir -p -- "$folder"
for name in "${files[@]}"; do
    if [[ ! -e "$folder/$name" ]]; then
        ln -sfn -- "$source_dir/$name" "$folder/$name"
    fi
done
mv -f -- "$staged" "$registry"
printf '%s\n' 'Mod registered. Open Settings > Zen Mods to toggle it.'
