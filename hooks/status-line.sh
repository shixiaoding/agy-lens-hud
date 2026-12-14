#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
PLUGIN_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)
ENTRY="$PLUGIN_ROOT/scripts/statusline.mjs"
CLI_DIR="${ANTIGRAVITY_CLI_DATA_DIR:-${HOME:+$HOME/.gemini/antigravity-cli}}"
CACHE_DIR="${CLI_DIR:+$CLI_DIR/agy-lens-hud/.cache}"
NODE_CACHE="${CACHE_DIR:+$CACHE_DIR/node-path-v1}"

is_safe_cache_dir() {
  [ -n "$CACHE_DIR" ] && [ -d "$CACHE_DIR" ] && [ ! -L "$CACHE_DIR" ] && [ -O "$CACHE_DIR" ]
}

read_node_cache() {
  is_safe_cache_dir || return 1
  [ -n "$NODE_CACHE" ] && [ -f "$NODE_CACHE" ] && [ ! -L "$NODE_CACHE" ] && [ -O "$NODE_CACHE" ] || return 1
  cached=$(cat "$NODE_CACHE" 2>/dev/null || true)
  case "$cached" in
    /*) [ -x "$cached" ] || return 1 ;;
    *) return 1 ;;
  esac
  printf '%s' "$cached"
}

write_node_cache() {
  [ -n "$CACHE_DIR" ] && [ -n "$NODE_CACHE" ] || return 0
  (
    umask 077
    [ ! -L "$CACHE_DIR" ] || exit 0
    mkdir -p "$CACHE_DIR" 2>/dev/null || exit 0
    is_safe_cache_dir || exit 0
    chmod 700 "$CACHE_DIR" 2>/dev/null || true
    tmp_cache="$NODE_CACHE.$$.tmp"
    rm -f "$tmp_cache" 2>/dev/null || true
    set -C
    printf '%s' "$1" > "$tmp_cache" 2>/dev/null || exit 0
    chmod 600 "$tmp_cache" 2>/dev/null || true
    mv -f "$tmp_cache" "$NODE_CACHE" 2>/dev/null || rm -f "$tmp_cache" 2>/dev/null || true
  ) 2>/dev/null || true
}

check_node() {
  candidate="$1"
  [ -n "$candidate" ] && [ -x "$candidate" ] || return 1
  ver=$("$candidate" -v 2>/dev/null || true)
  major=${ver#v}
  major=${major%%.*}
  case "$major" in
    ''|*[!0-9]*) return 1 ;;
    *) [ "$major" -ge 18 ] ;;
  esac
}

find_node() {
  override="${AGY_LENS_HUD_NODE:-${AGY_LENS_NODE:-}}"
  if [ -n "$override" ] && [ -x "$override" ]; then
    printf '%s' "$override"
    return 0
  fi

  if cached=$(read_node_cache); then
    printf '%s' "$cached"
    return 0
  fi

  if command -v node >/dev/null 2>&1; then
    p=$(command -v node)
    if check_node "$p"; then
      write_node_cache "$p"
      printf '%s' "$p"
      return 0
    fi
  fi

  for candidate in \
    "$HOME/.local/share/fnm/aliases/default/bin/node" \
    "$HOME/Library/Application Support/fnm/aliases/default/bin/node" \
    "$HOME/.volta/bin/node" \
    "$HOME/.local/share/mise/shims/node" \
    "$HOME/.asdf/shims/node" \
    "$HOME/.nodenv/shims/node" \
    "/opt/homebrew/bin/node" \
    "/usr/local/bin/node" \
    "$HOME/.local/bin/node" \
    "/usr/bin/node"; do
    if check_node "$candidate"; then
      write_node_cache "$candidate"
      printf '%s' "$candidate"
      return 0
    fi
  done

  if [ -d "$HOME/.nvm/versions/node" ]; then
    for candidate in $(ls -1d "$HOME/.nvm/versions/node"/*/bin/node 2>/dev/null | sort -Vr); do
      if check_node "$candidate"; then
        write_node_cache "$candidate"
        printf '%s' "$candidate"
        return 0
      fi
    done
  fi

  case "$(uname -s)" in
    Darwin) agy_node="${ANTIGRAVITY_USER_DATA_DIR:-$HOME/Library/Application Support/Antigravity}/bin/agy-node" ;;
    *) agy_node="${ANTIGRAVITY_USER_DATA_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/Antigravity}/bin/agy-node" ;;
  esac
  if check_node "$agy_node"; then
    write_node_cache "$agy_node"
    printf '%s' "$agy_node"
    return 0
  fi

  return 1
}

NODE_BIN=$(find_node || true)
if [ -z "$NODE_BIN" ]; then
  if [ $# -gt 0 ]; then
    printf '%s\n' 'agy-lens-hud: Node.js 18+ not found. Install Node.js or set AGY_LENS_HUD_NODE.' >&2
    exit 127
  fi
  printf '\n'
  exit 0
fi

exec "$NODE_BIN" "$ENTRY" "$@"
