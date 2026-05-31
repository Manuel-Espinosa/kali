#!/bin/bash
set -e

VNC_DISPLAY=:1
VNC_PORT=5901
NOVNC_PORT=6080
XSTARTUP=/root/.vnc/xstartup

mkdir -p /root/.vnc
mkdir -p /root/.config/tigervnc
mkdir -p /root/.config/xfce4/xfconf/xfce-perchannel-xml

# ── PNG icon theme (Flat-Remix uses SVG → glycin → bwrap → crashes in Docker) ─
cat > /root/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
    <property name="ThemeName"     type="string" value="Kali-Dark"/>
  </property>
</channel>
EOF

# ── Compositor disabled (no GPU in the container) ─────────────────────────────
cat > /root/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
EOF

# ── Session script ─────────────────────────────────────────────────────────────
cat > "$XSTARTUP" << 'XEOF'
#!/bin/bash
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export XDG_RUNTIME_DIR=/tmp/runtime-root
mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
exec dbus-launch --exit-with-session startxfce4
XEOF
chmod +x "$XSTARTUP"
cp "$XSTARTUP" /root/.config/tigervnc/Xsession

# ── VNC password ───────────────────────────────────────────────────────────────
echo "${VNC_PASSWORD:-kali}" | vncpasswd -f > /root/.vnc/passwd
cp /root/.vnc/passwd /root/.config/tigervnc/passwd
chmod 600 /root/.vnc/passwd /root/.config/tigervnc/passwd

# ── System dbus ────────────────────────────────────────────────────────────────
mkdir -p /run/dbus
dbus-daemon --system --fork 2>/dev/null || true

# ── Clean up stale locks ───────────────────────────────────────────────────────
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null || true

# ── VNC server ────────────────────────────────────────────────────────────────
vncserver "$VNC_DISPLAY" \
  -geometry "${RESOLUTION:-1920x1080}" \
  -depth 24 \
  -localhost no \
  -SecurityTypes VncAuth \
  -xstartup "$XSTARTUP"

# ── noVNC ──────────────────────────────────────────────────────────────────────
websockify \
  --web=/usr/share/novnc \
  --daemon \
  --log-file=/var/log/novnc.log \
  "$NOVNC_PORT" "localhost:${VNC_PORT}"

echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo "║  Kali Desktop running                             ║"
echo "║  noVNC  →  http://<host>:${NOVNC_PORT}/vnc.html   ║"
echo "║  VNC    →  vnc://<host>:${VNC_PORT}               ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""

VNC_LOG=$(ls /root/.config/tigervnc/*.log 2>/dev/null | head -1 || \
          ls /root/.vnc/*.log 2>/dev/null | head -1 || \
          echo /var/log/novnc.log)
tail -f "$VNC_LOG"
