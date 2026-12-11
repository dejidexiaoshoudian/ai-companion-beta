#!/bin/bash
# 把本地模型压缩包塞进 app，做成「首次打开就带着模型」的发行包。
#
# 用法：
#   ./tools/embed_archives.sh "/Applications/AI Companion 本地版.app"
#   ./tools/embed_archives.sh dist/AI\ Companion\ 本地版.app ~/Desktop/我的包
#
# 压缩包需要提前准备好（默认从 ~/AICompanion All/Models/_pkg 找）：
#   model.zip  —— 解出来是 Qwen2.5-7B-Instruct-4bit/ 这一层
#   llm.zip    —— 解出来是 venv/ 这一层
# 生成方法见 README「打包发行版」。
set -euo pipefail

APP="${1:-}"
SRC="${2:-$HOME/AICompanion All/Models/_pkg}"

if [ -z "$APP" ] || [ ! -d "$APP" ]; then
  echo "用法: $0 <目标 .app 路径> [压缩包目录]" >&2
  exit 1
fi

for name in model.zip llm.zip; do
  if [ ! -f "$SRC/$name" ]; then
    echo "缺少 $SRC/$name" >&2
    exit 1
  fi
done

DEST="$APP/Contents/Resources/LocalModel"
mkdir -p "$DEST"
echo "复制压缩包到 $DEST …"
cp -R "$SRC/model.zip" "$DEST/model.zip"
cp -R "$SRC/llm.zip" "$DEST/llm.zip"

echo "重新签名（ad-hoc）…"
codesign --force --deep --sign - "$APP" 2>/dev/null || echo "签名失败，可手动 codesign --force --deep -s - \"$APP\""

echo "完成。大小："
du -sh "$APP"
