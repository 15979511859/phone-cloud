#!/usr/bin/env bash
# 一次性安装：Xvfb + x11vnc + noVNC + openbox + Chrome(Chrome for Testing) + 中文字体
set -euo pipefail
echo "==== setup $(date) ===="

sudo apt-get update -y
sudo apt-get install -y --no-install-recommends \
  xvfb x11vnc novnc websockify openbox x11-utils xdg-utils \
  fonts-noto-cjk fonts-noto-color-emoji ca-certificates curl unzip jq \
  libnss3 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 libgbm1 \
  libasound2 libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
  libpango-1.0-0 libcairo2 libgtk-3-0 libxshmfence1 libx11-xcb1 libxext6 \
  libxshmfence1 libgbm1 libsecret-1-0 libxtst6 libxss1 libxi6 libxcursor1 libxrender1 libdbus-1-3 libfontconfig1 libpangocairo-1.0-0

mkdir -p "$HOME/.local/opt/chrome" "$HOME/.config/chrome-tiktok"
CHROME_DIR="$HOME/.local/opt/chrome/chrome-linux64"

if [ ! -x "$CHROME_DIR/chrome" ]; then
  echo "---- downloading Chrome for Testing"
  URL=""
  URL="$(curl -fsSL --max-time 60 https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json \
    | python3 -c 'import json,sys; d=json.load(sys.stdin); print([x["url"] for x in d["channels"]["Stable"]["downloads"]["chrome"] if x["platform"]=="linux64"][0])' || true)"
  echo "CFT url: ${URL:-none}"
  if [ -n "$URL" ]; then
    curl -fsSL --max-time 300 -o /tmp/chrome.zip "$URL"
    rm -rf "$HOME/.local/opt/chrome/chrome-linux64"
    unzip -q -o /tmp/chrome.zip -d "$HOME/.local/opt/chrome"
    rm -f /tmp/chrome.zip
  fi
fi

if [ ! -x "$CHROME_DIR/chrome" ]; then
  echo "---- CFT failed, fallback to playwright chromium"
  sudo apt-get install -y --no-install-recommends nodejs npm
  cd /tmp && npx --yes playwright@1.49.1 install chromium
  CHROMEDIR="$(find "$HOME/.cache/ms-playwright" -maxdepth 3 -name chrome -type f | head -1)"
  mkdir -p "$HOME/.local/opt/chrome"
  ln -sfn "$(dirname "$CHROMEDIR")" "$HOME/.local/opt/chrome/chrome-linux64"
fi

ls -la "$HOME/.local/opt/chrome/chrome-linux64/chrome"
"$HOME/.local/opt/chrome/chrome-linux64/chrome" --version || true
echo "==== setup done ===="