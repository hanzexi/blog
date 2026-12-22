#!/usr/bin/env bash
# 在 ubuntu-vm101 上安装/更新 systemd 预览单元。
# 用法：sudo bash scripts/install-preview-service.sh

set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "请使用 sudo 运行：sudo bash $0" >&2
  exit 1
fi

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$REPO_DIR" != "/home/ubuntu/blog" ]]; then
  echo "服务单元按仓库路径 /home/ubuntu/blog 编写，当前为 $REPO_DIR；请先同步修改 deploy/*.service。" >&2
  exit 1
fi

if [[ ! -x /usr/local/bin/hugo ]]; then
  echo "未找到 /usr/local/bin/hugo，请先安装 Hugo extended 0.161.1。" >&2
  exit 1
fi

# 清理早期版本安装过的自动拉取单元（当前由 Win11 的 scripts/sync-to-vm.ps1 同步）。
for old_unit in hugo-preview-sync.timer hugo-preview-sync.service; do
  systemctl disable --now "$old_unit" >/dev/null 2>&1 || true
  rm -f "/etc/systemd/system/$old_unit"
done

install -m 0644 "$REPO_DIR/deploy/hugo-preview.service" /etc/systemd/system/hugo-preview.service

systemctl daemon-reload
systemctl enable hugo-preview.service
systemctl restart hugo-preview.service

systemctl --no-pager --full --lines=0 status hugo-preview.service || true
