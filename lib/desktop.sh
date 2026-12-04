#!/usr/bin/env bash

install_desktop_entry() {
  local icon="$ICON_HOME/line-linux-helper.png"
  local icon_source="$ROOT_DIR/assets/line-linux-helper.png"
  run mkdir -p "$DESKTOP_HOME" "$ICON_HOME"
  run cp -f "$icon_source" "$icon"

  local desktop="$DESKTOP_HOME/line-linux-helper.desktop"
  if [[ ${DRY_RUN:-0} == 1 ]]; then
    info "Would write desktop entry: $desktop"
    return 0
  fi

  cat > "$desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=LINE
GenericName=Instant Messenger
Comment=LINE Desktop via line-linux-helper
Exec=env SteamAppId=line_linux "$BIN_HOME/line-linux" launch
Icon=${icon_source:+$icon}
Terminal=false
Categories=Network;InstantMessaging;Chat;
StartupNotify=true
StartupWMClass=steam_app_line_linux
X-GNOME-UsesNotifications=true
DESKTOP
  if [[ -z "$icon_source" ]]; then
    sed -i 's|^Icon=$|Icon=internet-chat|' "$desktop"
  fi
  chmod 0644 "$desktop"

  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_HOME" >/dev/null 2>&1 || true
  fi
  if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 >/dev/null 2>&1 || true
  fi
  log "Desktop launcher installed"
}
