#!/usr/bin/env bash
# Debian 12 (Bookworm): Install XFCE + TigerVNC and enable VNC on :1
# After this script finishes, connect from another machine to:
#   vncviewer <server-ip>:5901
set -euo pipefail

# --- Config (tweak if you like) ---
DISPLAY_NUM="1"                   # :1 -> TCP 5901
GEOMETRY="1920x1080"             # VNC desktop size
USERNAME="${SUDO_USER:-$USER}"   # target desktop user
START_ON_BOOT="yes"              # enable systemd service at boot
# ----------------------------------

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo $0"
  exit 1
fi

if ! id -u "$USERNAME" >/dev/null 2>&1; then
  echo "Error: target user '$USERNAME' does not exist."
  exit 1
fi

echo ">>> Installing packages (XFCE + TigerVNC)..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y \
  xfce4 xfce4-goodies \
  tigervnc-standalone-server \
  xinit # optional if you want startx locally

echo ">>> Creating TigerVNC config..."
mkdir -p /etc/tigervnc
# Map display :N -> user
echo ":${DISPLAY_NUM}=${USERNAME}" > /etc/tigervnc/vncserver.users

# Server defaults — ***Perl syntax with semicolons***
cat >/etc/tigervnc/vncserver-config-defaults <<EOF
# TigerVNC defaults (Perl syntax)
\$session = "xfce";
\$geometry = "${GEOMETRY}";
\$localhost = "no";       # "yes" = bind to localhost only (SSH tunnel); "no" = LAN access
\$securitytypes = "VncAuth";
EOF

# Per-user VNC directory
USER_HOME="$(getent passwd "$USERNAME" | cut -d: -f6)"
VNC_DIR="${USER_HOME}/.vnc"
install -d -m 700 -o "$USERNAME" -g "$USERNAME" "$VNC_DIR"

# Create xstartup to launch XFCE
cat > "${VNC_DIR}/xstartup" <<'EOS'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec startxfce4
EOS
chown "$USERNAME:$USERNAME" "${VNC_DIR}/xstartup"
chmod +x "${VNC_DIR}/xstartup"

# Prompt for a VNC password and store it (not view-only)
echo ">>> Set a VNC password for user '$USERNAME' (8 chars max). It will not echo."
while true; do
  read -rs -p "New VNC password: " VNC_PASS_1; echo
  read -rs -p "Confirm VNC password: " VNC_PASS_2; echo
  [[ "$VNC_PASS_1" == "$VNC_PASS_2" ]] && [[ -n "$VNC_PASS_1" ]] && break
  echo "Passwords did not match or were empty. Try again."
done

# Generate the hashed password file using vncpasswd -f
su - "$USERNAME" -c "printf '%s' '$VNC_PASS_1' | vncpasswd -f > '${VNC_DIR}/passwd'"
unset VNC_PASS_1 VNC_PASS_2
chown "$USERNAME:$USERNAME" "${VNC_DIR}/passwd"
chmod 600 "${VNC_DIR}/passwd"

# Clean up any stale VNC processes on the target display
echo ">>> Stopping any stale VNC sessions on :${DISPLAY_NUM} (ignore errors if none)..."
pkill -u "$USERNAME" -f "Xtigervnc.*:${DISPLAY_NUM}" 2>/dev/null || true

# Enable and start the systemd service
UNIT="tigervncserver@:${DISPLAY_NUM}.service"
echo ">>> Enabling and starting ${UNIT}..."
systemctl daemon-reload
if [[ "${START_ON_BOOT}" == "yes" ]]; then
  systemctl enable "${UNIT}"
fi
systemctl restart "${UNIT}"

sleep 1
systemctl --no-pager -l status "${UNIT}" || true

# Show connection info
IP_LIST="$(hostname -I 2>/dev/null || true)"
echo
echo "==============================================================="
echo " VNC is set up for user: ${USERNAME}"
echo " Display :${DISPLAY_NUM}  -> TCP port $((5900 + DISPLAY_NUM))"
echo " Connect from another machine with a VNC viewer to:"
echo "   ${IP_LIST:-<this-machine-ip>} : $((5900 + DISPLAY_NUM))"
echo " Example: vncviewer $(hostname -I | awk '{print $1}'):$(($((5900 + DISPLAY_NUM))))"
echo
echo " Logs if something fails:"
echo "  journalctl -u ${UNIT} -b --no-pager | tail -n 100"
echo "  sudo -u ${USERNAME} tail -n 100 ${VNC_DIR}/*:${DISPLAY_NUM}.log 2>/dev/null"
echo "==============================================================="
