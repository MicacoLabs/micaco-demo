#!/bin/bash
# Removes micaco-demo from this Mac: run `bash .micaco/uninstall.sh`. Written by micaco sync from
# @micaco/cli; micaco check reports an edit. It lists what it removes and asks: each of the
# project's sandboxes, through micaco reset, which lists unretrieved work and asks; the project's
# state folder; its Keychain item; this checkout's line in the Mac's trust record; and the launcher
# ~/.local/bin/micaco while it is the one an install.sh wrote, unchanged. It prints the other host-wide
# items other projects may share, never removing them, changes no file in the repository, and ends by
# naming the command that removes Micaco from the repository (#135). Bash 3.2.
set -euo pipefail

# Filled in by micaco sync: the project's name, which names everything this script removes.
project="micaco-demo"
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
state="$HOME/.local/state/micaco/$project"
keychain_item="micaco-$project-github"
# What install.sh and micaco setup recorded as Micaco's on this Mac, shared by every project.
host_record="$HOME/.local/state/micaco/host/owned"
# The Mac's trust record: one line per checkout, a hash, a space and the checkout's path.
trusted="$HOME/.local/state/micaco/host/trusted"
# shellcheck disable=SC2088 # shown to people, never expanded
trusted_shown="~/.local/state/micaco/host/trusted"
# The installed micaco, by its package path, never through node_modules/.bin.
micaco=.micaco/node_modules/@micaco/cli/bin/micaco
# The launcher every project's install.sh writes, with its checksum in the host record.
launcher="$HOME/.local/bin/micaco"
# shellcheck disable=SC2088 # shown to people, never expanded
launcher_shown="~/.local/bin/micaco"
versions="$root/.micaco/node_modules/@micaco/cli/lib/versions.env"

refuse() { echo "uninstall.sh: $1" >&2; echo "Nothing was changed." >&2; exit 2; }

# Another clone's project state is not this one's to remove, as the tasks refuse it.
recorded=$(cat "$state/checkout" 2>/dev/null || true)
if [ -n "$recorded" ] && [ "$recorded" != "$root" ]; then
  refuse "the project $project belongs to the checkout $recorded; this is $root, another clone. Run \
uninstall.sh there; if that checkout was moved or deleted, delete $state/checkout first"
fi

# The project's sandboxes that exist, as the pinned sbx lists them.
[ -f "$versions" ] ||
  refuse "@micaco/cli is not installed; run PATH=/opt/homebrew/bin:\$PATH npm ci --ignore-scripts in .micaco/ first"
sbx=$(sed -n 's/^MICACO_SBX_BIN=//p' "$versions")
[ -n "$sbx" ] || refuse "$versions names no sbx binary"
assistants=()
command -v "$sbx" >/dev/null 2>&1 ||
  refuse "$sbx is not installed, so the sandboxes are unknown; run bash .micaco/install.sh first"
listing=$("$sbx" ls) || refuse "$sbx ls failed, so the sandboxes are unknown"
for a in claude codex; do
  if awk -v n="micaco-$project-$a" 'NR > 1 && $1 == n {f = 1} END {exit !f}' <<< "$listing"; then
    assistants+=("$a")
  fi
done
has_state=0 has_item=0 has_launcher=0 launcher_changed=0 has_trust=0
[ ! -d "$state" ] || has_state=1
# This checkout's line: the path after the first space is the checkout's.
mine() { awk -v p="$root" '{ i = index($0, " "); if ((substr($0, i + 1) == p) == want) print }' want="$1" "$trusted"; }
[ -z "$(mine 1 2>/dev/null)" ] || has_trust=1
if security find-generic-password -s "$keychain_item" >/dev/null 2>&1; then has_item=1; fi
if [ -e "$launcher" ] || [ -L "$launcher" ]; then
  recorded=$(sed -n 's/^launcher //p' "$host_record" 2>/dev/null | tail -1 || true)
  found=$( [ -L "$launcher" ] || shasum -a 256 "$launcher" 2>/dev/null | cut -d' ' -f1 || true)
  if [ -n "$found" ] && [ "$found" = "$recorded" ]; then has_launcher=1; else launcher_changed=1; fi
fi

shared() {
  local kind name commands=() settings=""
  if [ -f "$host_record" ]; then
    while read -r kind name; do
      case "$kind" in
        brew-cask) commands+=("brew uninstall --cask $name") ;;
        sbx-setting) settings="${settings:+$settings, }$name" ;;
      esac
    done < "$host_record"
  fi
  echo
  echo "Host-wide items stay, since other projects on this Mac may use them."
  if [ "${#commands[@]}" -gt 0 ]; then
    echo "Micaco installed these; if no project needs them, remove them with:"
    for command in "${commands[@]}"; do echo "  $command"; done
  fi
  [ -z "$settings" ] || echo "Micaco changed these sbx settings, keeping no earlier value: $settings."
  [ "$launcher_changed" = 0 ] ||
    echo "$launcher_shown stays: Micaco did not write it, or it changed since."
  true
  echo "sbx's deny-all network policy stays: it is sbx's safe default."
}

# The last step, which is the repository's, not this Mac's.
repository() {
  echo "To remove Micaco from the repository too, run, from its root: $micaco remove --all"
}

if [ "${#assistants[@]}" = 0 ] && [ "$has_state" = 0 ] && [ "$has_item" = 0 ] && [ "$has_launcher" = 0 ] &&
  [ "$has_trust" = 0 ]; then
  echo "Nothing of $project to remove on this Mac."
  shared
  repository
  exit 0
fi
echo "uninstall.sh will remove $project from this Mac:"
for a in ${assistants[@]+"${assistants[@]}"}; do
  echo "  the sandbox micaco-$project-$a, through micaco reset $a, which lists unretrieved work and asks"
done
[ "$has_state" = 0 ] || echo "  the state folder $state/"
[ "$has_item" = 0 ] || echo "  the Keychain item $keychain_item"
[ "$has_trust" = 0 ] || echo "  this checkout's line in $trusted_shown"
[ "$has_launcher" = 0 ] ||
  echo "  the launcher $launcher_shown, which every project on this Mac uses; another project's install.sh writes it again"
printf 'Type yes to continue: '
read -r answer || answer=""
[ "$answer" = yes ] || { echo; echo "Nothing was removed."; exit 1; }

cd "$root"
for a in ${assistants[@]+"${assistants[@]}"}; do
  echo "+ micaco reset $a"
  status=0
  "$micaco" reset "$a" || status=$?
  if [ "$status" != 0 ]; then
    echo "uninstall.sh: micaco reset $a stopped (exit $status); the state folder, Keychain item and launcher stay." >&2
    exit "$status"
  fi
done
if [ "$has_state" = 1 ]; then
  echo "+ rm -rf $state"
  rm -rf "$state"
fi
if [ "$has_item" = 1 ]; then
  echo "+ security delete-generic-password -s $keychain_item"
  security delete-generic-password -s "$keychain_item" >/dev/null ||
    { echo "uninstall.sh: the Keychain item $keychain_item was not removed." >&2; exit 2; }
fi
if [ "$has_trust" = 1 ]; then
  echo "+ remove this checkout's line from $trusted_shown"
  { mine 0 || true; } > "$trusted.new" && mv -f "$trusted.new" "$trusted"
fi
if [ "$has_launcher" = 1 ]; then
  echo "+ rm $launcher_shown"
  rm -f "$launcher"
  { grep -v '^launcher ' "$host_record" || true; } > "$host_record.new" && mv -f "$host_record.new" "$host_record"
fi
echo "Removed $project from this Mac."
shared
repository
