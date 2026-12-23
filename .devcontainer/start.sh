#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
state="$HOME/.yomibana-demo"
mkdir -p "$state"
if [[ ${1:-} != serve ]]; then
    if ! [[ -x "$HOME/.local/bin/yomibana" ]]; then
        sh install.sh
    elif [[ ! -f "$HOME/.local/share/yomibana-pixel/.config/quickshell/angelos/.yomi-version" ]]; then
        sh install.sh --upgrade
        if [[ -d "$state/runtime/yomi-pixel" ]]; then
            HOME="$HOME/.local/share/yomibana-pixel" XDG_RUNTIME_DIR="$state/runtime/yomi-pixel" qs -c angelos ipc call angelos reload || true
        fi
    fi
    echo 'Пароль noVNC — выполни cat ~/.yomibana-demo/password'
    if curl --noproxy '*' -fsS http://127.0.0.1:6080/vnc.html >/dev/null 2>&1; then exit 0; fi
    # Codespaces closes its lifecycle terminal after postStartCommand.
    # Drop the controlling terminal, process group and inherited descriptors.
    server=$(python - "$state/log" <<'PYTHON'
import subprocess
import sys

with open(sys.argv[1], "ab") as log:
    worker = subprocess.Popen(
        ["bash", ".devcontainer/start.sh", "serve"],
        stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT,
        close_fds=True, start_new_session=True,
    )
print(worker.pid)
PYTHON
    )
    for _ in {1..60}; do
        if curl --noproxy '*' -fsS http://127.0.0.1:6080/vnc.html >/dev/null 2>&1; then exit 0; fi
        kill -0 "$server" 2>/dev/null || break
        sleep 1
    done
    tail -30 "$state/log"
    exit 1
fi
exec 9>"$state/lock"
flock -n 9 || { echo "Already starting" >&2; exit 1; }
# Rotate the password only after acquiring the exclusive session lock.
python -c 'import secrets; print(secrets.token_urlsafe(6))' > "$state/password"
export XDG_RUNTIME_DIR="$state/runtime" DISPLAY=:97 LIBGL_ALWAYS_SOFTWARE=1
unset WAYLAND_DISPLAY NIRI_SOCKET DBUS_SESSION_BUS_ADDRESS
mkdir -p "$XDG_RUNTIME_DIR"
trap 'jobs -pr | xargs -r kill 2>/dev/null || true' EXIT
Xvfb "$DISPLAY" -screen 0 1280x800x24 -nolisten tcp 9>&- &
xpid=$!
for _ in {1..80}; do
    kill -0 "$xpid"
    if xdpyinfo >/dev/null 2>&1; then break; fi
    sleep .2
done
xdpyinfo >/dev/null
x11vnc -display "$DISPLAY" -forever -shared -localhost -rfbport 5901 -passwdfile "$state/password" -noxdamage 9>&- &
vnc=$!
/opt/web/bin/websockify --web /opt/novnc 0.0.0.0:6080 127.0.0.1:5901 9>&- &
web=$!
# Leave the browser endpoint available during compositor restarts.
for attempt in 1 2 3; do
    "$HOME/.local/bin/yomibana" preview 9>&- &
    desktop=$!
    wait -n -p finished "$desktop" "$web" "$vnc" "$xpid" || true
    [[ ${finished:-} == "$desktop" ]] || exit 1
    echo "Desktop exited (attempt $attempt)" >&2
    sleep 2
done
echo "Desktop startup failed. See ~/.yomibana-demo/log" >&2
exit 1
