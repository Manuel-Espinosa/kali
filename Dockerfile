FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive \
    VNC_PASSWORD=kali \
    RESOLUTION=1920x1080 \
    DISPLAY=:1

# ── Desktop + VNC stack ────────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y \
    kali-desktop-xfce \
    xfce4-terminal \
    tigervnc-standalone-server \
    novnc \
    websockify \
    dbus-x11 \
    x11-xserver-utils \
    papirus-icon-theme \
    sudo curl wget git \
  && apt-get clean && rm -rf /var/lib/apt/lists/*

# ── Tool suite ─────────────────────────────────────────────────────────────────
# Options:
#   kali-tools-top10        ~  the 10 most-used tools
#   kali-linux-default      ~  standard Kali installation  ← recommended
#   kali-linux-large        ~  extended suite
#   kali-linux-everything   ~  everything (very large image, >20 GB)
RUN apt-get update && apt-get install -y \
    kali-linux-default \
  && apt-get clean && rm -rf /var/lib/apt/lists/*

# ── Xsession for TigerVNC >= 1.11 (~/.config/tigervnc, not ~/.vnc) ───────────
RUN mkdir -p /root/.config/tigervnc && \
    printf '#!/bin/bash\nunset SESSION_MANAGER\nunset DBUS_SESSION_BUS_ADDRESS\nexport XDG_RUNTIME_DIR=/tmp/runtime-root\nmkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"\nexec startxfce4\n' \
    > /root/.config/tigervnc/Xsession && \
    chmod +x /root/.config/tigervnc/Xsession

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 5901 6080

# Persists only the home directory (configs, projects, manually installed tools in ~/bin).
# System binaries live in the image, not in the volume.
VOLUME ["/root"]

ENTRYPOINT ["/entrypoint.sh"]
