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
- **主题**：PaperMod，上游 `master` 快照 `2ede2cd`（2026-12-20），要求 Hugo `>= 0.158.0`；本站 Hugo 满足要求。详见 [主题版本记录](docs/THEME_UPDATE.md)。
- **VM 仓库**：`/home/ubuntu/blog`，由 Win11 通过 SSH 同步 GitHub `main` 的 Git 提交。
- **实时预览**：`hugo-preview.service` 监听 `0.0.0.0:1313`，并用 `--baseURL http://192.168.18.101:1313/` 覆盖生产地址。
- **Win11 工作副本**：`D:\Download\moxingshujumulu\Hugo`，`origin` 为 `git@github.com:hanzexi/blog.git`。
- **Win11 工具**：VSCode 1.151.1、Git 2.56.1、Remote - SSH 扩展、YAML 扩展；SSH 别名 `hugo-vm` 指向该虚拟机。

> 虚拟机直连 `github.com` 的网络不稳定，因此 VM 预览改由 Win11 同步：Win11 先从 GitHub 拉取 `origin/main`，再把 Git bundle 经 SSH 发给 VM 并快进合并。这样 VM 仍保留真实的 Git 提交历史，不依赖第三方镜像，也不在 VM 上保存 GitHub 凭据。

## 数据流

```text
Win11 VSCode 编辑
  → git add / commit
  → VSCode 任务「发布: 推送 GitHub 并同步 VM 预览」
       ├─ git push origin main → GitHub Actions → GitHub Pages → https://blog.986520.xyz/
       └─ scripts/sync-to-vm.ps1
            → 拉取 origin/main → Git bundle → SSH → VM 快进合并
            → hugo-preview.service → http://192.168.18.101:1313/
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

4. 提交更改：

   ```powershell
   git add -A
   git commit -m "post: 添加文章"
   ```

5. 发布并更新预览：按 `Ctrl+Shift+P` → `Tasks: Run Task` → **发布: 推送 GitHub 并同步 VM 预览**。也可以手动执行：

   ```powershell
   git push origin main
   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-to-vm.ps1
   ```

6. 几秒后刷新 <http://192.168.18.101:1313/> 查看局域网预览；GitHub Actions 完成后刷新 <https://blog.986520.xyz/> 查看线上效果。也可单独运行 `Hugo: 同步到 VM 预览`、`Git: 拉取 main`、`Hugo: 打开 VM 预览` 等任务。

> 本仓库的本地提交身份已设为 `hanzexi <hanzexi@users.noreply.github.com>`，无需修改全局 Git 配置。预览同步跟随 GitHub 的 `origin/main`，所以要先 `git push`；只提交不推送的改动不会出现在 VM 预览里。

### 仅同步到虚拟机预览（不上传）

如果只想在 VM 预览尚未公开的本地提交，不要使用上面的发布任务。先在本地提交（**不要执行 `git push`**），再运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-preview-only.ps1
```

脚本只读取本地 `HEAD`，经 SSH 发送 Git bundle，在 VM 上快进并重启 `hugo-preview.service`；它不访问 GitHub、不执行推送，也不会修改本地分支的上游。VM 工作区必须干净，且 VM 当前 `HEAD` 是本地 `HEAD` 的祖先。VSCode 任务名为 **Hugo: 仅同步本地提交到 VM 预览（不推送）**。

## 常用命令（Win11）

```powershell
# 更新本地仓库
git pull --ff-only

# 让 VM 快进到最新的 GitHub origin/main 并刷新预览
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-to-vm.ps1

# 查看 VM 仓库 / 预览服务
ssh hugo-vm "git -C /home/ubuntu/blog log -1 --oneline"
ssh hugo-vm "systemctl status hugo-preview.service --no-pager"

# 登录虚拟机
ssh hugo-vm
```

## 关键参数与修改入口

| 参数 | 当前值 | 位置 / 说明 |
| --- | --- | --- |
| 线上 `baseURL` | `https://blog.986520.xyz/` | `hugo.yaml`。必须与 `CNAME`、GitHub Pages 自定义域名一致 |
| 本地预览地址 | `http://192.168.18.101:1313/` | `deploy/hugo-preview.service`、`.vscode/tasks.json`、`README.md` |
| 自定义域名 | `blog.986520.xyz` | `CNAME`；DNS 中 `blog` 的 CNAME 指向 `hanzexi.github.io` |
| 站点时区 | `Asia/Shanghai` | `hugo.yaml` 的 `timeZone`；VM 时区也已设为上海 |
| Hugo 版本 | `0.161.1` extended | `.github/workflows/deploy.yml` 与 VM 的 `/usr/local/bin/hugo` 保持一致 |
| PaperMod 版本 | 上游 `master` @ `2ede2cd` | `themes/PaperMod/` 为完整上游快照；升级前核对 `min_version`，步骤见 [主题版本记录](docs/THEME_UPDATE.md) |
| VM 预览同步 | `scripts/sync-to-vm.ps1` | Win11 通过 SSH 把 Git bundle 发给 VM；无后台定时任务 |
| VM 路径 | `/home/ubuntu/blog` | systemd 单元、安装脚本按此路径编写 |
| SSH 别名 | `hugo-vm` → `ubuntu@192.168.18.101` | Win11 的 `C:\Users\r9123\.ssh\config`（不在 Git 仓库内） |

**不要**把 `hugo.yaml` 的 `baseURL` 改成局域网 IP 来预览；预览服务通过命令行 `--baseURL` 临时覆盖。若 VM 的 IP 或端口变化，需要同时修改 `deploy/hugo-preview.service`、`.vscode/tasks.json`、`README.md` 和 Win11 的 SSH 配置，然后在 VM 上重新运行 `sudo bash scripts/install-preview-service.sh`。

## VM 预览服务管理

```bash
# 在虚拟机上安装/更新并启动服务（单元文件来自本仓库 deploy/）
sudo bash /home/ubuntu/blog/scripts/install-preview-service.sh

# 查看状态
systemctl status hugo-preview.service --no-pager

# 查看预览日志
journalctl -u hugo-preview.service -n 50 --no-pager

# 手动构建校验（不会提交或推送）
cd /home/ubuntu/blog && ./deploy.sh
```

预览端口只适合局域网使用，未配置登录认证；不要把 1313 端口直接暴露到公网。

## GitHub 端设置

上线前请按 [docs/GITHUB_SETTINGS.md](docs/GITHUB_SETTINGS.md) 核对 GitHub Pages 的 Source、自定义域名、HTTPS 强制、Actions 权限和环境设置。仓库已经配置了 `main` 推送自动部署的工作流 `.github/workflows/deploy.yml`，不需要额外的 PAT 或 Secrets。

## 故障排查

- **预览没更新**：先确认 `git push origin main` 成功，再运行 `Hugo: 同步到 VM 预览`。若提示本地有未推送提交，先推送；若提示 VM 有未提交改动，用 `ssh hugo-vm "cd /home/ubuntu/blog && git status --short --branch"` 检查。确认 VM 上没有需要保留的改动后，才可在 VM 上执行 `git reset --hard origin/main`，再重新同步。
- **同步脚本连不上 VM**：确认 `ssh hugo-vm hostname` 返回 `ubuntu-vm101`，且 Win11 与 `192.168.18.101` 在同一局域网。
- **构建报错**：在 VM 上运行 `cd /home/ubuntu/blog && ./deploy.sh` 查看完整输出。当前主题已移除 Hugo 0.158 的弃用调用；本地可用 `hugo --gc --minify --panicOnWarning` 把警告当作错误来排查。
- **线上没更新**：打开 <https://github.com/hanzexi/blog/actions> 查看最近一次 `Deploy Hugo site to Pages` 是否成功，并核对 Pages 的 Source 仍为 GitHub Actions。
- **端口无法访问**：`ssh hugo-vm "ss -ltnp | grep 1313"` 和 `journalctl -u hugo-preview.service -n 50 --no-pager`。
