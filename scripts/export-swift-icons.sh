#!/usr/bin/env bash
# Syncs spectra-core's icon sources into app/:
#
#   <spectra-core>/icons/appicon/AppIcon.icon → AppIcon.icon (copied whole)
#   <spectra-core>/icons/crypto/ → Assets.xcassets/crypto/ (SVG imageset, no namespace)
#   <spectra-core>/icons/chain/  → Assets.xcassets/chain/  (SVG imageset, namespace `chain/`)
#
# All are core's, in the spectra-core checkout SPECTRA names (absolute or relative
# to this repository's root), where the crypto and chain libraries are
# normalized and checked against the catalog's artwork names.
#
# Rules (all):
#   - Refuses a source with no SVGs: that is a wrong SPECTRA, not an empty
#     library, and syncing it would remove every icon.
#
# Rules (crypto and chain):
#   - Creates a new .imageset for every SVG not yet in the catalog.
#   - Updates the SVG inside an existing .imageset when the source has changed.
#   - Removes .imageset folders that no longer have a matching source SVG.
#
# Rules (appicon):
#   - Copies the Icon Composer document as it is: Xcode draws every size and
#     appearance from its layers, on an iPhone and on a Mac.
#
# --check writes nothing: it fails, naming each icon, when the app icon or the
# crypto or chain group is not an exact copy of core's (`make lint` runs it).
set -euo pipefail

CHECK=0
case "${1:-}" in
  "") ;;
  --check) CHECK=1 ;;
  *) echo "usage: SPECTRA=<spectra-core checkout> $0 [--check]" >&2; exit 2 ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ -z "${SPECTRA:-}" ]]; then
  echo "error: the icons are core's: set SPECTRA to a spectra-core checkout" >&2
  exit 2
fi
SPECTRA_ROOT="$(cd "$REPO_ROOT" && cd "$SPECTRA" && pwd)"
APPICON_SRC="$SPECTRA_ROOT/icons/appicon/AppIcon.icon"
CRYPTO_SRC="$SPECTRA_ROOT/icons/crypto"
CHAIN_SRC="$SPECTRA_ROOT/icons/chain"
for src in "$APPICON_SRC/Assets" "$CRYPTO_SRC" "$CHAIN_SRC"; do
  if ! compgen -G "$src/*.svg" >/dev/null; then
    echo "error: no icons in $src: SPECTRA must name a spectra-core checkout" >&2
    exit 2
  fi
done

APPICON_DEST="$REPO_ROOT/app/AppIcon.icon"
CRYPTO_DEST="$REPO_ROOT/app/Assets.xcassets/crypto"
CHAIN_DEST="$REPO_ROOT/app/Assets.xcassets/chain"

# ── helpers ────────────────────────────────────────────────────────────────────

# A group folder's Contents.json. A namespaced group's images are named
# `<group>/<name>`, so its file names may repeat another group's.
ensure_group_contents() {
  local dir="$1" namespace="$2"
  mkdir -p "$dir"
  local contents
  if ((namespace)); then
    contents='{
  "info" : {
    "author" : "xcode",
    "version" : 1
  },
  "properties" : {
    "provides-namespace" : true
  }
}'
  else
    contents='{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}'
  fi
  if [[ ! -f "$dir/Contents.json" ]] || [[ "$(cat "$dir/Contents.json")" != "$contents" ]]; then
    printf '%s\n' "$contents" > "$dir/Contents.json"
  fi
}

write_imageset_contents() {
  local imageset="$1" filename="$2"
  cat > "$imageset/Contents.json" <<JSON
{
  "images": [
    {
      "filename": "${filename}",
      "idiom": "universal"
    }
  ],
  "info": {
    "author": "xcode",
    "version": 1
  },
  "properties": {
    "preserves-vector-representation": true
  }
}
JSON
}

# Sync a flat directory of SVGs into an xcassets group folder.
sync_svg_group() {
  local src="$1" dest="$2" label="$3" namespace="$4"
  local added=0 updated=0 removed=0

  ensure_group_contents "$dest" "$namespace"

  for svg_path in "$src"/*.svg; do
    [[ -e "$svg_path" ]] || continue
    local filename name imageset dest_svg
    filename="$(basename "$svg_path")"
    name="${filename%.svg}"
    imageset="$dest/${name}.imageset"
    dest_svg="$imageset/$filename"

    mkdir -p "$imageset"
    [[ -f "$imageset/Contents.json" ]] || write_imageset_contents "$imageset" "$filename"

    if [[ ! -f "$dest_svg" ]]; then
      cp "$svg_path" "$dest_svg"
      echo "  [$label] added   $name"
      ((added += 1))
    elif ! cmp -s "$svg_path" "$dest_svg"; then
      cp "$svg_path" "$dest_svg"
      echo "  [$label] updated $name"
      ((updated += 1))
    fi
  done

  for imageset in "$dest"/*.imageset; do
    [[ -d "$imageset" ]] || continue
    local name
    name="$(basename "$imageset" .imageset)"
    if [[ ! -f "$src/${name}.svg" ]]; then
      rm -rf "$imageset"
      echo "  [$label] removed $name"
      ((removed += 1))
    fi
  done

  echo "  [$label] done: $added added, $updated updated, $removed removed."
}

# Fail, naming each one, when a group's icons are not exact copies of src's.
check_svg_group() {
  local src="$1" dest="$2" label="$3"
  local stale=0

  for svg_path in "$src"/*.svg; do
    [[ -e "$svg_path" ]] || continue
    local filename name imageset
    filename="$(basename "$svg_path")"
    name="${filename%.svg}"
    imageset="$dest/${name}.imageset"
    if [[ ! -f "$imageset/Contents.json" || ! -f "$imageset/$filename" ]]; then
      echo "  [$label] missing $name"
      ((stale += 1))
    elif ! cmp -s "$svg_path" "$imageset/$filename"; then
      echo "  [$label] differs $name"
      ((stale += 1))
    fi
  done

  for imageset in "$dest"/*.imageset; do
    [[ -d "$imageset" ]] || continue
    local name
    name="$(basename "$imageset" .imageset)"
    if [[ ! -f "$src/${name}.svg" ]]; then
      echo "  [$label] extra   $name"
      ((stale += 1))
    fi
  done

  if ((stale > 0)); then
    echo "error: $stale $label icons differ from core's: run SPECTRA=<spectra-core checkout> scripts/export-swift-icons.sh" >&2
    return 1
  fi
  echo "  [$label] matches core's library."
}

# Copy core's app icon document over the app's.
sync_appicon() {
  if diff -rq "$APPICON_SRC" "$APPICON_DEST" >/dev/null 2>&1; then
    echo "  [appicon] unchanged."
    return
  fi
  rm -rf "${APPICON_DEST:?}"
  cp -R "$APPICON_SRC" "$APPICON_DEST"
  echo "  [appicon] copied AppIcon.icon."
}

check_appicon() {
  if ! diff -rq "$APPICON_SRC" "$APPICON_DEST"; then
    echo "error: the app icon differs from core's: run SPECTRA=<spectra-core checkout> scripts/export-swift-icons.sh" >&2
    return 1
  fi
  echo "  [appicon] matches core's."
}

# ── main ───────────────────────────────────────────────────────────────────────

if ((CHECK)); then
  echo "checking appicon..."
  appicon=0
  check_appicon || appicon=$?
  echo "checking crypto..."
  crypto=0
  check_svg_group "$CRYPTO_SRC" "$CRYPTO_DEST" "crypto" || crypto=$?
  echo "checking chain..."
  chain=0
  check_svg_group "$CHAIN_SRC" "$CHAIN_DEST" "chain" || chain=$?
  ((appicon == 0 && crypto == 0 && chain == 0))
  exit
fi

echo "syncing appicon..."
sync_appicon

echo "syncing crypto..."
sync_svg_group "$CRYPTO_SRC" "$CRYPTO_DEST" "crypto" 0

echo "syncing chain..."
sync_svg_group "$CHAIN_SRC" "$CHAIN_DEST" "chain" 1
