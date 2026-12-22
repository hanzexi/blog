#!/usr/bin/env bash
# 构建校验脚本（在虚拟机或任何已安装 Hugo 的环境运行）。
# 真正的发布由 GitHub Actions 在 push main 后完成，本脚本不会提交或推送。

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HUGO_BIN="${HUGO_BIN:-hugo}"

cd "$REPO_DIR"

if ! command -v "$HUGO_BIN" >/dev/null 2>&1; then
  echo "错误：未找到 Hugo（$HUGO_BIN）。请先安装与 .github/workflows/deploy.yml 一致的版本。" >&2
  exit 1
fi

echo "[1/3] Hugo 版本"
"$HUGO_BIN" version

echo "[2/3] 构建站点"
"$HUGO_BIN" --gc --minify "$@"

if [[ ! -s "$REPO_DIR/public/index.html" ]]; then
  echo "错误：构建失败，public/index.html 不存在。" >&2
  exit 1
fi

echo "[3/3] 构建完成：$(find public -type f | wc -l) 个文件，$(du -sh public | cut -f1)"
echo "发布方式：git push origin main → GitHub Actions → GitHub Pages"
