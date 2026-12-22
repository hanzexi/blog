#!/usr/bin/env bash
# 在虚拟机上手动拉取 main 并做一次完整构建校验。
# hugo-preview.service 会自动重建；通常无需重启该服务。

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$REPO_DIR"

echo "[1/3] 拉取最新 main（仅快进）"
git -c http.version=HTTP/1.1 -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=15 pull --ff-only

echo "[2/3] 构建校验"
/usr/local/bin/hugo --gc --minify

echo "[3/3] 预览服务状态"
if systemctl is-active --quiet hugo-preview.service; then
  echo "hugo-preview.service: active"
  echo "预览地址：http://192.168.18.101:1313/"
else
  echo "hugo-preview.service 未运行；请在虚拟机上执行：sudo bash scripts/install-preview-service.sh" >&2
  exit 1
fi
