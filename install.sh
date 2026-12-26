#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="${PLUGIN_ID:-thoroughbred78.health-watch}"
if [[ ! "$PLUGIN_ID" =~ ^[a-z0-9][a-z0-9._-]*$ || "$PLUGIN_ID" == *..* || "$PLUGIN_ID" == *. ]]; then
  echo "error: invalid PLUGIN_ID '${PLUGIN_ID}' (allowed: lowercase letters, digits, '.', '_', '-'; no '..' or trailing '.')" >&2
  exit 1
fi
BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.config/omarchy-health-watch"
SYSTEMD_DIR="${HOME}/.config/systemd/user"
PLUGIN_DIR="${HOME}/.config/omarchy/plugins/${PLUGIN_ID}"

echo "Installing omarchy-health-watch..."

install -d "$BIN_DIR" "$CONFIG_DIR" "$SYSTEMD_DIR"
install -m 0755 "${REPO_DIR}/bin/omarchy-health-watch" "${BIN_DIR}/omarchy-health-watch"

if [[ ! -f "${CONFIG_DIR}/config.json" ]]; then
  install -m 0644 "${REPO_DIR}/config/config.example.json" "${CONFIG_DIR}/config.json"
  echo "Created default config at ${CONFIG_DIR}/config.json"
else
  echo "Keeping existing config at ${CONFIG_DIR}/config.json"
fi

install -m 0644 "${REPO_DIR}/systemd/omarchy-health-watch.service" "${SYSTEMD_DIR}/omarchy-health-watch.service"
install -m 0644 "${REPO_DIR}/systemd/omarchy-health-watch.timer" "${SYSTEMD_DIR}/omarchy-health-watch.timer"

systemctl --user daemon-reload
"${BIN_DIR}/omarchy-health-watch" --init >/dev/null
systemctl --user enable --now omarchy-health-watch.timer
echo "Enabled omarchy-health-watch.timer"

if [[ "${SKIP_PLUGIN:-0}" != "1" ]]; then
  install -d "${PLUGIN_DIR}/i18n"
  install -m 0644 "${REPO_DIR}/plugin/manifest.json" "${PLUGIN_DIR}/manifest.json"
  install -m 0644 "${REPO_DIR}/plugin/BarWidget.qml" "${PLUGIN_DIR}/BarWidget.qml"
  install -m 0644 "${REPO_DIR}/plugin/i18n/en.json" "${PLUGIN_DIR}/i18n/en.json"
  install -m 0644 "${REPO_DIR}/plugin/i18n/zh-TW.json" "${PLUGIN_DIR}/i18n/zh-TW.json"

  if [[ "$PLUGIN_ID" != "thoroughbred78.health-watch" ]]; then
    sed -i -- "s|thoroughbred78\.health-watch|${PLUGIN_ID}|g" "${PLUGIN_DIR}/manifest.json" "${PLUGIN_DIR}/BarWidget.qml"
  fi

  if command -v omarchy >/dev/null 2>&1; then
    omarchy plugin validate "$PLUGIN_DIR"
    omarchy bar put "$PLUGIN_ID" --before omarchy.monitor || omarchy bar put "$PLUGIN_ID" --section right
    echo "Installed and placed bar widget: ${PLUGIN_ID}"
  else
    echo "Installed plugin files to ${PLUGIN_DIR} (omarchy CLI not found; skipped bar placement)"
  fi
fi

echo "Done! Try: omarchy-health-watch --status"
