# Kali Linux Desktop in Docker

A fully containerized Kali Linux desktop environment accessible from any browser via noVNC, or through any native VNC client. Ships with the `kali-linux-default` tool suite and an XFCE4 desktop session.

## Features

- **Browser access** — noVNC on port `6080`, no client software required
- **Native VNC** — TigerVNC on port `5901` for lower-latency clients
- **Persistent home** — a named Docker volume keeps `/root` across restarts
- **Shared folder** — `./shared` on the host mounts at `/root/shared` inside the container
- **Full tool suite** — `kali-linux-default` pre-installed (top 10 tools + standard set)
- **Stable theming** — Papirus-Dark icons and Kali-Dark GTK theme, compositor disabled for GPU-less containers

## Requirements

- Docker >= 20.10
- Docker Compose v2

## Quick start

1. **Copy the environment file and edit if needed:**

   ```bash
   cp .env.example .env
   ```

2. **Build and start the container:**

   ```bash
   docker compose up -d --build
   ```

3. **Open the desktop in your browser:**

   ```
   http://localhost:6080/vnc.html
   ```

   Enter the VNC password (default: `kali`) when prompted.

## Configuration

All runtime options live in `.env`:

| Variable       | Default        | Description                          |
|----------------|----------------|--------------------------------------|
| `VNC_PASSWORD` | `kali`         | Password for VNC and noVNC           |
| `RESOLUTION`   | `1920x1080`    | Desktop resolution (`WxH`)           |

## Ports

| Port   | Protocol | Purpose                        |
|--------|----------|--------------------------------|
| `6080` | HTTP     | noVNC web client               |
| `5901` | TCP      | Native VNC                     |
| `2222` | TCP      | SSH (requires manual setup — see below) |

## Connecting with a native VNC client

Point any VNC viewer at `vnc://localhost:5901` and authenticate with your `VNC_PASSWORD`.

## SSH access (optional)

SSH is not started by default. To enable it for a running container:

```bash
docker exec -it kali-desktop bash
apt install -y openssh-server
service ssh start
```

Then connect on port `2222`:

```bash
ssh -p 2222 root@localhost
```

## Shared folder

Files placed in `./shared` on the host are immediately available at `/root/shared` inside the container, and vice versa. Use it to transfer tools, payloads, or output files without copying in/out of the container.

## Persistence

The named volume `kali-home` persists `/root` across `docker compose down / up` cycles. Binaries installed via `apt` during a session are **not** persisted (they live in the image layer); install them in the `Dockerfile` to make them permanent.

## Rebuilding the image

After editing the `Dockerfile`:

```bash
docker compose up -d --build
```

## Stopping

```bash
docker compose down          # stop, keep volumes
docker compose down -v       # stop and delete all volumes (destroys home)
```

## Tool suite options

The `Dockerfile` uses `kali-linux-default`. Swap the package name to change the installed suite:

| Package                  | Size      | Contents                       |
|--------------------------|-----------|--------------------------------|
| `kali-tools-top10`       | smallest  | The 10 most-used tools         |
| `kali-linux-default`     | medium    | Standard Kali installation     |
| `kali-linux-large`       | large     | Extended suite                 |
| `kali-linux-everything`  | >20 GB    | Every tool in the repos        |

## Security notes

- The container runs as `root` with `privileged: true` and `seccomp:unconfined`. This is intentional — many security tools require elevated kernel capabilities. **Do not expose ports to untrusted networks.**
- Change `VNC_PASSWORD` before deploying anywhere beyond `localhost`.
