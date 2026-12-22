# hanzexi/blog

基于 [Hugo](https://gohugo.io/) + [PaperMod](https://github.com/adityatelange/hugo-PaperMod) 的个人技术博客。源码由 Git 管理，推送到 GitHub 后由 GitHub Actions 构建并部署到 GitHub Pages。

| 用途 | 地址 |
| --- | --- |
| 线上站点 | <https://blog.986520.xyz/> |
| Win11 局域网实时预览 | <http://192.168.18.101:1313/> |
| GitHub 仓库 | <https://github.com/hanzexi/blog> |
| Proxmox 虚拟机 | `ubuntu-vm101`（VMID 101，`192.168.18.101`） |

## 当前环境

- **虚拟机**：Ubuntu 24.04.5 LTS，2 vCPU / 4 GB 内存 / 40 GB 磁盘，时区 `Asia/Shanghai`。
- **Hugo**：`v0.161.1 extended`，安装在 `/usr/local/bin/hugo`，与 GitHub Actions 使用的版本一致。
- **VM 仓库**：`/home/ubuntu/blog`，`origin` 为公开 HTTPS 地址，供预览服务拉取。
- **实时预览**：`hugo-preview.service` 监听 `0.0.0.0:1313`，并用 `--baseURL http://192.168.18.101:1313/` 覆盖生产地址。
- **自动同步**：`hugo-preview-sync.timer` 每约 15 秒在 VM 上执行 `git pull --ff-only`；拉取后 Hugo 自动重建预览。
- **Win11 工作副本**：`D:\Download\moxingshujumulu\Hugo`，`origin` 为 `git@github.com:hanzexi/blog.git`。
- **Win11 工具**：VSCode 1.151.1、Git 2.56.1、Remote - SSH 扩展、YAML 扩展；SSH 别名 `hugo-vm` 指向该虚拟机。

## 数据流

```text
Win11 VSCode 编辑
  → git add / commit / push
  → GitHub main
       ├─ GitHub Actions → GitHub Pages → https://blog.986520.xyz/
       └─ VM 定时 git pull → hugo-preview.service → http://192.168.18.101:1313/
```

## 在 Win11 开始写作

1. 在 VSCode 中打开本仓库文件夹。若刚安装 Git/VSCode，请重新打开 VSCode，让新终端继承更新后的 `PATH`。
2. 先同步：在终端执行 `git pull --ff-only`。
3. 在 `content/posts/` 新建 Markdown 文章，例如 `content/posts/my-new-post.md`，参考 `archetypes/default.md` 写 front matter：

   ```yaml
   ---
   title: "文章标题"
   date: 2026-12-23 09:00:00
   summary: "文章摘要"
   categories:
     - 随笔
   tags:
     - Hugo
   draft: false
   ---
   ```

4. 提交并推送：

   ```powershell
   git add -A
   git commit -m "post: 添加文章"
   git push origin main
   ```

5. 等约 15 秒刷新 <http://192.168.18.101:1313/> 查看局域网预览；GitHub Actions 完成后刷新 <https://blog.986520.xyz/> 查看线上效果。也可按 `Ctrl+Shift+P` → `Tasks: Run Task` 运行内置任务。

> 本仓库的本地提交身份已设为 `hanzexi <hanzexi@users.noreply.github.com>`，无需修改全局 Git 配置。

## 常用命令（Win11）

```powershell
# 更新本地仓库
git pull --ff-only

# 立即让 VM 拉取并做构建校验（不等 15 秒定时器）
ssh hugo-vm "/home/ubuntu/blog/scripts/update-preview.sh"

# 查看预览服务 / 自动同步日志
ssh hugo-vm "systemctl status hugo-preview.service --no-pager"
ssh hugo-vm "journalctl -u hugo-preview-sync.service -n 20 --no-pager"

# 登录虚拟机
ssh hugo-vm
```

## 关键参数与修改入口

| 参数 | 当前值 | 位置 / 说明 |
| --- | --- | --- |
| 线上 `baseURL` | `https://blog.986520.xyz/` | `hugo.yaml`。必须与 `CNAME`、GitHub Pages 自定义域名一致 |
| 本地预览地址 | `http://192.168.18.101:1313/` | `deploy/hugo-preview.service`、`scripts/update-preview.sh`、`.vscode/tasks.json` |
| 自定义域名 | `blog.986520.xyz` | `CNAME`；DNS 中 `blog` 的 CNAME 指向 `hanzexi.github.io` |
| 站点时区 | `Asia/Shanghai` | `hugo.yaml` 的 `timeZone`；VM 时区也已设为上海 |
| Hugo 版本 | `0.161.1` extended | `.github/workflows/deploy.yml` 与 VM 的 `/usr/local/bin/hugo` 保持一致 |
| 自动同步间隔 | 15 秒 | `deploy/hugo-preview-sync.timer` 的 `OnUnitActiveSec` |
| VM 路径 | `/home/ubuntu/blog` | systemd 单元、安装脚本按此路径编写 |
| SSH 别名 | `hugo-vm` → `ubuntu@192.168.18.101` | Win11 的 `C:\Users\r9123\.ssh\config`（不在 Git 仓库内） |

**不要**把 `hugo.yaml` 的 `baseURL` 改成局域网 IP 来预览；预览服务通过命令行 `--baseURL` 临时覆盖。若 VM 的 IP 或端口变化，需要同时修改 `deploy/hugo-preview.service`、相关脚本/任务和 Win11 的 SSH 配置，然后在 VM 上重新运行 `sudo bash scripts/install-preview-service.sh`。

## VM 预览服务管理

```bash
# 在虚拟机上安装/更新并启动服务（单元文件来自本仓库 deploy/）
sudo bash /home/ubuntu/blog/scripts/install-preview-service.sh

# 查看状态
systemctl status hugo-preview.service hugo-preview-sync.timer --no-pager

# 查看预览日志
journalctl -u hugo-preview.service -n 50 --no-pager

# 手动构建校验（不会提交或推送）
cd /home/ubuntu/blog && ./deploy.sh
```

预览端口只适合局域网使用，未配置登录认证；不要把 1313 端口直接暴露到公网。

## GitHub 端设置

上线前请按 [docs/GITHUB_SETTINGS.md](docs/GITHUB_SETTINGS.md) 核对 GitHub Pages 的 Source、自定义域名、HTTPS 强制、Actions 权限和环境设置。仓库已经配置了 `main` 推送自动部署的工作流 `.github/workflows/deploy.yml`，不需要额外的 PAT 或 Secrets。

## 故障排查

- **预览没更新**：`ssh hugo-vm "cd /home/ubuntu/blog && git status --short --branch"`。若 VM 仓库有未提交改动，`git pull --ff-only` 会失败；确认 VM 上没有需要保留的改动后，才可在 VM 上执行 `git reset --hard origin/main`，再等下一次同步或手动运行 `update-preview.sh`。
- **构建报错**：在 VM 上运行 `cd /home/ubuntu/blog && ./deploy.sh` 查看完整输出；主题的少量 Hugo 弃用警告目前不影响构建。
- **线上没更新**：打开 <https://github.com/hanzexi/blog/actions> 查看最近一次 `Deploy Hugo site to Pages` 是否成功，并核对 Pages 的 Source 仍为 GitHub Actions。
- **端口无法访问**：`ssh hugo-vm "ss -ltnp | grep 1313"` 和 `journalctl -u hugo-preview.service -n 50 --no-pager`。
