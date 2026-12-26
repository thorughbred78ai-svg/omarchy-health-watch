#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ID="${PLUGIN_ID:-thoroughbred78.health-watch}"
if [[ ! "$PLUGIN_ID" =~ ^[a-z0-9][a-z0-9._-]*$ || "$PLUGIN_ID" == *..* || "$PLUGIN_ID" == *. ]]; then
  echo "error: invalid PLUGIN_ID '${PLUGIN_ID}' (allowed: lowercase letters, digits, '.', '_', '-'; no '..' or trailing '.')" >&2
  exit 1
fi

systemctl --user disable --now omarchy-health-watch.timer 2>/dev/null || true
rm -f -- "${HOME}/.config/systemd/user/omarchy-health-watch.service"
rm -f -- "${HOME}/.config/systemd/user/omarchy-health-watch.timer"
systemctl --user daemon-reload

rm -f -- "${HOME}/.local/bin/omarchy-health-watch"
rm -rf -- "${HOME}/.config/omarchy/plugins/${PLUGIN_ID}"
rm -rf -- "${HOME}/.local/state/omarchy-health-watch"

echo "Removed omarchy-health-watch service, timer, state, and plugin files."
echo "User config kept at ${HOME}/.config/omarchy-health-watch/config.json (remove manually if desired)."
echo "If the widget is still referenced in ~/.config/omarchy/shell.json, remove '${PLUGIN_ID}' from bar.layout."
