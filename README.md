# CloudPhone（GitHub Codespaces 云手机）

- 规格：2 核 / 8GB / 32GB（basicLinux32gb）
- 打开后自动启动 432×960 竖屏虚拟桌面（noVNC 端口 6080）+ Chrome 手机 UA 并打开 https://www.tiktok.com/
- 想换默认网址：改仓库根目录下的 `.cloudphone-url`（不存在则默认 TikTok）
- 手动启动/重启： `bash .devcontainer/start.sh`
- 日志： `/tmp/cloudphone.log`、`/tmp/chrome.log`（chrome stderr）
