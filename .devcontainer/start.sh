#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
state="$HOME/.yomibana-demo"
mkdir -p "$state"
if [[ ${1:-} != serve ]]; then
    if ! [[ -x "$HOME/.local/bin/yomibana" ]]; then
        sh install.sh
    fi
    if ! [[ -s "$state/password" ]]; then
        python -c 'import secrets; print(secrets.token_urlsafe(6))' > "$state/password"
    fi
    echo 'Пароль noVNC — выполни cat ~/.yomibana-demo/password'
    if curl -fsS http://127.0.0.1:6080/vnc.html >/dev/null 2>&1; then exit 0; fi
    nohup bash .devcontainer/start.sh serve >"$state/log" 2>&1 </dev/null &
    server=$!
    for _ in {1..60}; do
        if curl -fsS http://127.0.0.1:6080/vnc.html >/dev/null 2>&1; then exit 0; fi
        kill -0 "$server" 2>/dev/null || break
        sleep 1
    done
    tail -30 "$state/log"
    exit 1
fi
exec 9>"$state/lock"
flock -n 9 || exit 1
export XDG_RUNTIME_DIR="$state/runtime" DISPLAY=:97 LIBGL_ALWAYS_SOFTWARE=1
unset WAYLAND_DISPLAY NIRI_SOCKET DBUS_SESSION_BUS_ADDRESS
mkdir -p "$XDG_RUNTIME_DIR"
trap 'jobs -pr | xargs -r kill 2>/dev/null || true' EXIT
Xvfb "$DISPLAY" -screen 0 1280x800x24 -nolisten tcp &
xpid=$!
for _ in {1..80}; do
    kill -0 "$xpid"
    if xdpyinfo >/dev/null 2>&1; then break; fi
    sleep .2
done
xdpyinfo >/dev/null
x11vnc -display "$DISPLAY" -forever -shared -localhost -rfbport 5901 -passwdfile "$state/password" -noxdamage &
"$HOME/.local/bin/yomibana" preview &
/opt/web/bin/websockify --web /opt/novnc 127.0.0.1:6080 127.0.0.1:5901 &
wait -n
