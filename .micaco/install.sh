#!/bin/bash
# Sets up this clone of micaco-demo on a Mac: run `bash .micaco/install.sh`. Written by micaco sync
# from @micaco/cli; micaco check reports an edit. It checks the Mac, Homebrew, Homebrew's uv and
# Node.js and an installed sbx first, and changes nothing when one is refused. It lists its steps, every
# package npm will install with its version and download URL, any it would install unchecked, and
# .micaco/.npmrc's settings, and asks once. Then it installs what is missing, the pinned sbx included,
# runs npm ci, records this checkout's lockfile and .npmrc as trusted on this Mac, and installs the
# launcher ~/.local/bin/micaco, so people type `micaco claude`. No mise runs on the Mac (#135). Bash 3.2.
set -euo pipefail

# Filled in by micaco sync: the project's name, and the minimum macOS version, the tested uv, Node.js and
# Python, and the pinned sbx from the installed @micaco/cli's lib/versions.env.
project="micaco-demo"
# shellcheck disable=SC1083 # micaco sync fills in this line's placeholder
macos_min=14
uv_tested="0.14.0"
node_tested="26.13.0"
python_version="3.14.10"
sbx_version="0.53.0"
sbx_cask="docker/tap/sbx@0.53.0"
sbx_bin="sbx-0.53.0"
# Micaco's uv, Node.js and npm, from Homebrew's prefix on Apple silicon, never the project's PATH.
# MICACO_TEST_TOOL_PREFIX is for Micaco's own tests only; nothing in a consumer sets it.
tools=${MICACO_TEST_TOOL_PREFIX:-/opt/homebrew}/bin
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
# The installed micaco, by its package path, never through node_modules/.bin.
micaco=.micaco/node_modules/@micaco/cli/bin/micaco
lock=.micaco/package-lock.json
# The launcher, the same for every project, and the Mac's record of what Micaco installed, which holds
# its checksum: install.sh replaces only the launcher it wrote, unchanged, and uninstall.sh removes only
# that one.
launcher="$HOME/.local/bin/micaco"
# shellcheck disable=SC2088 # shown to people, never expanded
launcher_shown="~/.local/bin/micaco"
owned="$HOME/.local/state/micaco/host/owned"

refuse() { echo "install.sh: $1" >&2; echo "Nothing was changed." >&2; exit 2; }
first_version() { grep -Eo '[0-9]+(\.[0-9]+)+' | head -1; }

# uv without the variables that choose its Python or replace the catalog it checks downloads against.
tools_uv() {
  (
    unset UV_PYTHON UV_PYTHON_PREFERENCE UV_MANAGED_PYTHON UV_NO_MANAGED_PYTHON UV_SYSTEM_PYTHON \
      UV_PYTHON_DOWNLOADS_JSON_URL
    exec "$tools/uv" "$@"
  )
}

# Homebrew's npm without npm's settings from the environment, in any letter case, or NODE_OPTIONS, which
# a project's mise.toml could set without a prompt: npm reads its project settings only from
# .micaco/.npmrc, which the trust record covers (#135). env -u takes any name, even one bash cannot unset.
tools_npm() {
  local drop=(-u NODE_OPTIONS) name
  for name in $(env | sed -n 's/^\([Nn][Pp][Mm]_[Cc][Oo][Nn][Ff][Ii][Gg]_[^=]*\)=.*/\1/p'); do
    drop+=(-u "$name")
  done
  env "${drop[@]}" PATH="$tools:$PATH" "$tools/npm" "$@"
}

# The installed package's lib/tools.sh rule, which this script cannot source before the package is
# installed: an older uv or Node.js than tested is refused, a newer one in the tested series (uv's
# major and minor, Node.js's major: SERIES fields) accepted, and a newer series warned about.
# Usage: compare <formula> <installed version> <tested version> <series fields>
compare() {
  local found=$2. tested=$3. field=0 a b
  [[ $2 =~ ^[0-9]+(\.[0-9]+)*$ ]] || refuse "$1 in $tools reports no version it can read; run brew upgrade $1"
  while [ -n "$found$tested" ]; do
    field=$((field + 1))
    a=${found%%.*} b=${tested%%.*}
    found=${found#*.} tested=${tested#*.}
    if [ "${a:-0}" -lt "${b:-0}" ]; then
      refuse "$1 $2 in $tools is older than $3, the version this Micaco release was tested with; run brew upgrade $1"
    elif [ "${a:-0}" -gt "${b:-0}" ]; then
      [ "$field" -gt "$4" ] ||
        echo "install.sh: warning: $1 $2 in $tools is a newer series than $3, the version this Micaco release was tested with" >&2
      return 0
    fi
  done
}

# Each package of the lockfile, as npm writes it: its name, version, download URL and integrity, which npm
# checks the download against, each "-" when missing. One line each.
packages() {
  awk '
    /^    "node_modules\/[^"]*": \{$/ {
      name = $1; gsub(/^"|":$/, "", name); sub(/.*node_modules\//, "", name)
      version = "-"; url = "-"; integrity = "-"; inside = 1; next
    }
    inside && /^      "version": / { version = $2; gsub(/[",]/, "", version) }
    inside && /^      "resolved": / { url = $2; gsub(/[",]/, "", url) }
    inside && /^      "integrity": / { integrity = $2; gsub(/[",]/, "", integrity) }
    inside && /^    \}/ { print name, version, url, integrity; inside = 0 }
  ' "$lock"
}

# The Mac and Homebrew, before any change.
if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
  refuse "Micaco needs macOS on Apple silicon"
fi
found=$(sw_vers -productVersion)
[ "${found%%.*}" -ge "$macos_min" ] 2>/dev/null || refuse "macOS $macos_min or later is required, found $found"
[ "$(sysctl -n kern.hv_support 2>/dev/null)" = 1 ] || refuse "hardware virtualization is not available"
command -v brew >/dev/null 2>&1 ||
  refuse "Homebrew is not installed; install it as https://brew.sh says, then run this again"
# A ~/.local/bin/micaco that is not the launcher an install.sh wrote, unchanged, is someone else's.
if [ -e "$launcher" ] || [ -L "$launcher" ]; then
  recorded=$(sed -n 's/^launcher //p' "$owned" 2>/dev/null | tail -1 || true)
  found=$( [ -L "$launcher" ] || shasum -a 256 "$launcher" 2>/dev/null | cut -d' ' -f1 || true)
  [ -n "$found" ] && [ "$found" = "$recorded" ] ||
    refuse "$launcher_shown exists and Micaco did not write it, or it changed since; move it away, then run this again"
fi

steps=()
# Homebrew's uv and Node.js: installed when missing, compared with the tested versions otherwise.
if [ -x "$tools/uv" ]; then
  compare uv "$(tools_uv --version 2>/dev/null | sed -n '1s/^uv \([^ ]*\).*/\1/p')" "$uv_tested" 2
else
  steps+=("brew install uv")
fi
if [ -x "$tools/node" ]; then
  compare node "$("$tools/node" --version 2>/dev/null | sed -n '1s/^v//p')" "$node_tested" 1
else
  steps+=("brew install node")
fi
# uv's own install of the exact Python, unless uv has it; uv checks the download against its catalog.
if [ ! -x "$tools/uv" ] ||
  ! tools_uv python find --no-config --managed-python --system "$python_version" >/dev/null 2>&1; then
  steps+=("uv python install --no-config --no-bin $python_version")
fi
# The pinned sbx, installed when missing. Another installed version is refused: sbx enforces the
# sandboxes, and a new version is a reviewed change.
if command -v "$sbx_bin" >/dev/null 2>&1; then
  found=$("$sbx_bin" version 2>/dev/null) || refuse "$sbx_bin version failed; check the sbx install"
  found=$(first_version <<< "$found" || true)
  [ "$found" = "$sbx_version" ] ||
    refuse "sbx ${found:-of no readable version} is installed as $sbx_bin, not the supported $sbx_version, and is not replaced"
else
  steps+=("brew trust --tap docker/tap" "brew install --cask $sbx_cask")
fi
# The packages npm installs, then this checkout's trust record, then the launcher.
cd "$root"
[ -f "$lock" ] || refuse "$lock is missing; pull it with the rest of the repository"
steps+=("npm ci --ignore-scripts in .micaco/"
  "trust this checkout's .micaco/package-lock.json and .micaco/.npmrc on this Mac"
  "install the launcher $launcher_shown" "micaco check")
listed=$(packages)
# A lockfile in another form would show fewer packages than npm installs: refused, never a blind yes. The
# count takes every "node_modules/..." key wherever it is, whatever the spacing or line breaks, and an empty
# list is refused too, since the layer always installs @micaco/cli.
shown=$(printf '%s\n' "$listed" | grep -c . || true)
[ "$shown" -gt 0 ] && [ "$shown" = "$(grep -o '"node_modules/[^"]*"[[:space:]]*:' "$lock" | wc -l | tr -d ' ')" ] ||
  refuse "$lock is not in the form npm writes, so its packages cannot be shown; run npm install in .micaco/ to rewrite it"

echo "install.sh will set up $project in this checkout, $root, running:"
for step in "${steps[@]}"; do echo "  $step"; done
echo "npm will install these packages, each from its URL:"
printf '%s\n' "$listed" | awk 'NF { print "  " $1 " " $2 " " $3 }'
unchecked=$(printf '%s\n' "$listed" | awk 'NF && $4 == "-" { print "  " $1 }')
if [ -n "$unchecked" ]; then
  echo "npm will install these with no integrity to check them against:"
  echo "$unchecked"
fi
if [ -f .micaco/.npmrc ]; then
  echo "npm reads these settings from .micaco/.npmrc:"
  sed -n '/^[[:space:]]*[^[:space:];#]/s/^/  /p' .micaco/.npmrc
else
  echo "There is no .micaco/.npmrc."
fi
printf 'Type yes to continue: '
read -r answer || answer=""
[ "$answer" = yes ] || { echo; echo "Nothing was changed."; exit 1; }

# The pinned sbx cask, recorded for uninstall.sh, then checked: it must report the pinned version.
install_sbx() {
  local found
  brew install --cask "$sbx_cask" || return
  mkdir -p "$(dirname "$owned")"
  grep -qxF "brew-cask $sbx_cask" "$owned" 2>/dev/null || echo "brew-cask $sbx_cask" >> "$owned"
  found=$("$sbx_bin" version 2>/dev/null | first_version || true)
  if [ "$found" != "$sbx_version" ]; then
    echo "install.sh: $sbx_bin reports ${found:-no version}, not $sbx_version" >&2
    return 2
  fi
}

# The installed package's launcher at ~/.local/bin/micaco, with its checksum in the Mac's record.
install_launcher() {
  local sum
  mkdir -p "$(dirname "$launcher")" "$(dirname "$owned")"
  install -m 755 .micaco/node_modules/@micaco/cli/lib/launcher.sh "$launcher.new" &&
    mv -f "$launcher.new" "$launcher" || return 1
  sum=$(shasum -a 256 "$launcher" | cut -d' ' -f1)
  { grep -v '^launcher ' "$owned" 2>/dev/null || true; echo "launcher $sum"; } > "$owned.new" &&
    mv -f "$owned.new" "$owned"
}

# Each step, stopping at the first that fails with its name and exit status.
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_UPGRADE=1 \
  HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1 HOMEBREW_NO_INSTALL_CLEANUP=1
for step in "${steps[@]}"; do
  echo "+ $step"
  status=0
  case "$step" in
    "brew install --cask "*) install_sbx || status=$? ;;
    "brew install "*) brew install "${step#brew install }" || status=$? ;;
    "brew trust "*) brew trust --tap docker/tap || status=$? ;;
    "uv python install "*) tools_uv python install --no-config --no-bin "$python_version" || status=$? ;;
    "trust "*) "$micaco" trust || status=$? ;;
    "install the launcher "*) install_launcher || status=$? ;;
    "npm ci "*) tools_npm ci --ignore-scripts --prefix .micaco || status=$? ;;
    "micaco check") "$micaco" check || status=$? ;;
  esac
  if [ "$status" != 0 ]; then
    echo "install.sh: $step failed (exit $status); the steps after it did not run." >&2
    exit "$status"
  fi
done
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "Add ~/.local/bin to PATH, so your shell finds micaco: add this line to ~/.zprofile, then open a new terminal:"
     echo '  export PATH="$HOME/.local/bin:$PATH"' ;;
esac
echo "Next: micaco setup --login"
