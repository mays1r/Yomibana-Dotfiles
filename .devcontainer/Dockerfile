FROM archlinux:base
RUN pacman -Syu --needed --noconfirm git openssh tar gzip unzip curl python python-pip \
    niri quickshell kitty mesa dbus xdg-utils qt6-5compat qt6-imageformats qt6-multimedia-ffmpeg \
    libjpeg-turbo jq noto-fonts ttf-dejavu xorg-server-xvfb xorg-xdpyinfo x11vnc \
    procps-ng which less wl-clipboard playerctl && pacman -Scc --noconfirm
RUN python -m venv /opt/web && /opt/web/bin/pip install --no-cache-dir websockify==0.13.0
RUN curl -fsSL https://codeload.github.com/novnc/noVNC/tar.gz/refs/tags/v1.6.0 -o /tmp/nv.tgz && \
    echo '5066103959ef4e9b10f37e5a148627360dd8414e4cf8a7db92bdbd022e728aaa  /tmp/nv.tgz' | sha256sum -c - && \
    mkdir /opt/novnc && tar -xzf /tmp/nv.tgz --strip-components=1 -C /opt/novnc && rm /tmp/nv.tgz && \
    echo '<meta http-equiv="refresh" content="0;url=vnc.html?autoconnect=true&amp;resize=scale">' > /opt/novnc/index.html
RUN useradd -m -s /bin/bash pixel
USER pixel
ENV LANG=C.UTF-8
