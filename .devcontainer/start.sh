#!/usr/bin/env bash
# 每次 Codespace 启动时运行：拉起 Xvfb(手机竖屏) + openbox + x11vnc + noVNC + Chrome 打开 TikTok
export DISPLAY=:1
LOG=/tmp/cloudphone.log
exec >>"$LOG" 2>&1
echo "==== start $(date) ===="

W=${CP_W:-432}
H=${CP_H:-960}
URL_FILE="$HOME/.cloudphone-url"
[ -f "$URL_FILE" ] && URL="$(cat "$URL_FILE")" || URL="https://www.tiktok.com/"
CHROME="$HOME/.local/opt/chrome/chrome-linux64/chrome"
UA="Mozilla/5.0 (Linux; Android 12; Pixel 6) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36"

start_bg() { setsid nohup "$@" >/dev/null 2>&1 < /dev/null & }

# 1) 虚拟屏（手机竖屏比例）
if ! pgrep -f "Xvfb :1 " >/dev/null; then
  start_bg Xvfb :1 -screen 0 ${W}x${H}x24 -nolisten tcp
  sleep 2
fi

# 2) 轻量窗口管理器
if ! pgrep -x openbox >/dev/null; then
  start_bg openbox
  sleep 1
fi

# 3) VNC 服务端（只监听本机）
if ! pgrep -x x11vnc >/dev/null; then
  start_bg x11vnc -display :1 -forever -shared -nopw -rfbport 5900 -localhost -noxdamage
  sleep 1
fi

# 4) noVNC 网页端（端口 6080）
if ! pgrep -f "websockify" >/dev/null; then
  start_bg websockify --web=/usr/share/novnc 6080 127.0.0.1:5900
  sleep 1
fi

# 5) 开机自动进 TikTok（--app 无地址栏、全屏、手机 UA）
if ! pgrep -f "user-data-dir=$HOME/.config/chrome-tiktok" >/dev/null; then
  if [ -x "$CHROME" ]; then
    start_bg "$CHROME" \
      --no-sandbox --disable-dev-shm-usage --disable-gpu --disable-software-rasterizer \
      --start-fullscreen --app="$URL" \
      --user-agent="$UA" \
      --user-data-dir="$HOME/.config/chrome-tiktok" \
      --no-first-run --no-default-browser-check --disable-infobars \
      --disable-features=Translate,MediaRouter \
      --autoplay-policy=no-user-gesture-required \
      --window-size=${W},${H}
  else
    echo "chrome not installed, skip"
  fi
fi
echo "==== start done ===="