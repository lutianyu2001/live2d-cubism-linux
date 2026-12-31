#!/bin/sh
# setup_linux.sh - Set up Live2D Cubism Editor on Linux via Wine
#
# Usage: sh setup_linux.sh <windows_installer.exe> [--output <dir>]
#
# Extracts the official Windows installer and creates a launcher that runs
# the editor through Wine, using the bundled Windows JRE and DLLs directly.
#
# Prerequisites: 7z (p7zip-full or 7zip), wine

set -eu

# ---- Messages (makepkg style, from mmk-standard-de-facto-POSIX/reference/msg.sh) ----

# _msg <colour> <prefix> <text>
_msg() {
  if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != dumb ]; then
    printf '\033[1;%sm%s\033[0m\033[1m %s\033[0m\n' "$1" "$2" "$3"
  else
    printf '%s %s\n' "$2" "$3"
  fi
}
msg() { _msg 32 '==>' "$*"; }
msg2() { _msg 34 '  ->' "$*"; }
warning() { _msg 33 '==> WARNING:' "$*" >&2; }
error() { _msg 31 '==> ERROR:' "$*" >&2; }

# ---- Arguments ----

OUTPUT_DIR=""
INSTALLER=""

usage() {
  printf 'Usage: sh %s <installer.exe> [--output <dir>]\n\n' "$0"
  printf 'Extract the official Live2D Cubism Editor Windows installer and create\n'
  printf 'a Wine-based launcher for Linux.\n\n'
  printf 'Options:\n'
  printf '  --output <dir>   Output directory (default: cubism_editor/)\n'
  printf '  -h, --help       Show this message\n'
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --output)
      [ $# -ge 2 ] || { error "--output needs a directory"; exit 1; }
      OUTPUT_DIR="$2"; shift 2 ;;
    -h|--help) usage 0 ;;
    -*)  error "Unknown option: $1"; usage 1 ;;
    *)
      [ -z "$INSTALLER" ] || { error "Unexpected argument: $1"; usage 1; }
      INSTALLER="$1"; shift ;;
  esac
done

if [ -z "$INSTALLER" ]; then
  error "installer path required"
  usage 1
fi
if [ ! -f "$INSTALLER" ]; then
  error "not found: $INSTALLER"
  exit 1
fi
INSTALLER="$(cd "$(dirname "$INSTALLER")" && pwd)/$(basename "$INSTALLER")"
: "${OUTPUT_DIR:=$(dirname "$INSTALLER")/cubism_editor}"

# ---- Check dependencies ----

check_deps() {
  # shellcheck disable=SC3043
  local missing=''
  for cmd in 7z wine; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing="$missing $cmd"
    fi
  done
  if [ -n "$missing" ]; then
    error "missing:$missing"
    msg2 "sudo apt install p7zip-full wine"
    exit 1
  fi
}

# ---- Extract installer ----

extract_installer() {
  msg "Extracting installer"
  # shellcheck disable=SC3043
  local tmpdir=''
  tmpdir="$(mktemp -d)"
  trap "rm -rf '$tmpdir'" EXIT
  trap 'exit 129' HUP; trap 'exit 130' INT; trap 'exit 143' TERM

  7z x -o"$tmpdir" "$INSTALLER" -y >/dev/null

  # shellcheck disable=SC3043
  local app_dir=''
  app_dir="$(find "$tmpdir" -type d -name lib -path '*/app/lib' -print | head -1)"
  if [ -z "$app_dir" ]; then
    error "app/lib not found in installer"
    exit 1
  fi
  # shellcheck disable=SC3043
  local base_dir=''
  base_dir="$(dirname "$(dirname "$app_dir")")"

  mkdir -p "$OUTPUT_DIR"
  cp -r "$base_dir"/app "$OUTPUT_DIR"/
  msg2 "Extracted to $OUTPUT_DIR/app/"
}

# ---- Create launcher ----

create_launcher() {
  msg "Creating launcher"

  # shellcheck disable=SC3043
  local cp=''
  for jar in "$OUTPUT_DIR"/app/lib/*.jar; do
    [ -f "$jar" ] || continue
    # shellcheck disable=SC3043
    local rel=''
    rel="${jar#"$OUTPUT_DIR"/}"
    if [ -n "$cp" ]; then
      cp="$cp;$rel"
    else
      cp="$rel"
    fi
  done
  if [ -d "$OUTPUT_DIR/app/lib/jogl" ]; then
    for jar in "$OUTPUT_DIR"/app/lib/jogl/*.jar; do
      [ -f "$jar" ] || continue
      # shellcheck disable=SC3043
      local rel=''
      rel="${jar#"$OUTPUT_DIR"/}"
      cp="$cp;$rel"
    done
  fi

  # The launcher itself is a sh script
  cat > "$OUTPUT_DIR/launch.sh" << 'LAUNCH_EOF'
#!/bin/sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

export WINEPREFIX="${WINEPREFIX:-$HOME/.local/share/cubism-wine}"
export WINEDEBUG="${WINEDEBUG:--all}"

LAUNCH_EOF

  # Append the classpath (baked in at setup time) and exec line
  cat >> "$OUTPUT_DIR/launch.sh" << LAUNCH_EXEC
exec wine app/jre/bin/java.exe \\
    -classpath "$cp" \\
    -Djava.library.path="app\\\\dll64;app\\\\dll64\\\\windows-amd64" \\
    -Djogamp.gluegen.UseTempJarCache=false \\
    -Dsun.java2d.d3d=false \\
    -Djava.locale.providers=COMPAT,SPI \\
    -XX:MaxRAMPercentage=50 \\
    com.live2d.cubism.CECubismEditorApp "\\\$@"
LAUNCH_EXEC
  chmod +x "$OUTPUT_DIR/launch.sh"
  msg2 "launch.sh"

  # Desktop entry
  # shellcheck disable=SC3043
  local abs_dir=''
  abs_dir="$(cd "$OUTPUT_DIR" && pwd)"
  # shellcheck disable=SC3043
  local apps_dir=''
  apps_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  mkdir -p "$apps_dir"
  cat > "$apps_dir/cubism-editor.desktop" << DESKTOP_EOF
[Desktop Entry]
Name=Live2D Cubism Editor
Exec=$abs_dir/launch.sh
Type=Application
Categories=Graphics;
Terminal=false
DESKTOP_EOF
  msg2 "Desktop entry installed"
}

# ---- Main ----

check_deps
extract_installer
create_launcher
printf '\n'
msg "Setup complete"
msg2 "Run with: $OUTPUT_DIR/launch.sh"
