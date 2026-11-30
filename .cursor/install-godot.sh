#!/usr/bin/env bash
set -euo pipefail

GODOT_VERSION="${GODOT_VERSION:-4.7.2-stable}"
GODOT_BIN="/usr/local/bin/godot"
# Export templates unpack into a folder named like 4.7.2.stable (see version.txt).
TEMPLATE_VERSION="${GODOT_VERSION/-stable/.stable}"
TEMPLATE_DIR="${HOME}/.local/share/godot/export_templates/${TEMPLATE_VERSION}"

godot_version_ok() {
  [[ -x "$GODOT_BIN" ]] || return 1
  local installed wanted
  installed="$("$GODOT_BIN" --version 2>/dev/null | head -n1 || true)"
  wanted="${GODOT_VERSION%-stable}"
  [[ -n "$installed" && "$installed" == *"$wanted"* ]]
}

export_templates_ok() {
  [[ -f "${TEMPLATE_DIR}/linux_release.x86_64" ]]
}

install_system_deps() {
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl unzip \
    libfontconfig1 libgl1 libxcursor1 libxinerama1 libxrandr2 libxi6 libxss1 libasound2t64
}

install_editor() {
  local tmpdir zip_name url
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  zip_name="Godot_v${GODOT_VERSION}_linux.x86_64.zip"
  url="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${zip_name}"

  curl -fsSL -o "$tmpdir/godot.zip" "$url"
  unzip -qo "$tmpdir/godot.zip" -d "$tmpdir"
  sudo install -m 0755 "$tmpdir/Godot_v${GODOT_VERSION}_linux.x86_64" "$GODOT_BIN"
}

install_export_templates() {
  local tmpdir tpz_name url
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  tpz_name="Godot_v${GODOT_VERSION}_export_templates.tpz"
  url="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${tpz_name}"

  curl -fsSL -o "$tmpdir/templates.tpz" "$url"
  unzip -qo "$tmpdir/templates.tpz" -d "$tmpdir"
  mkdir -p "${HOME}/.local/share/godot/export_templates"
  rm -rf "${TEMPLATE_DIR}"
  # tpz contains versioned directory (e.g. templates/4.7.2.stable/).
  if [[ -d "$tmpdir/templates/${TEMPLATE_VERSION}" ]]; then
    mv "$tmpdir/templates/${TEMPLATE_VERSION}" "${TEMPLATE_DIR}"
  elif [[ -d "$tmpdir/templates" ]] && [[ -f "$tmpdir/templates/version.txt" ]]; then
    mv "$tmpdir/templates" "${TEMPLATE_DIR}"
  else
    echo "Could not locate export templates in archive" >&2
    exit 1
  fi
}

if godot_version_ok && export_templates_ok; then
  echo "Godot ready: $("$GODOT_BIN" --version | head -n1)"
  echo "Export templates: ${TEMPLATE_VERSION}"
  exit 0
fi

install_system_deps

if ! godot_version_ok; then
  install_editor
  echo "Installed editor: $("$GODOT_BIN" --version)"
fi

if ! export_templates_ok; then
  install_export_templates
  echo "Installed export templates at ${TEMPLATE_DIR}"
fi

echo "Godot ready: $("$GODOT_BIN" --version | head -n1)"