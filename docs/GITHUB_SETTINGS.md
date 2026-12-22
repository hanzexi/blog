# GitHub 设置与参数修改提醒

核查时间：2026-12-23（Asia/Shanghai）

仓库：<https://github.com/hanzexi/blog>

线上地址：<https://blog.986520.xyz/>

## 一、本次已核实

- 仓库为公开仓库，默认分支 `main`，GitHub Pages 已启用（`has_pages = true`）。
- 工作流 `Deploy Hugo site to Pages`（`.github/workflows/deploy.yml`）处于 active 状态。
- 本次搭建期间的推送均成功触发 `Deploy Hugo site to Pages`（例如 #13、#14；最新结果以 Actions 页面为准）；线上站点返回 HTTP 200。
- DNS 中 `blog.986520.xyz` 的 CNAME 指向 `hanzexi.github.io`；HTTPS 可正常访问，证书有效。
- `http://blog.986520.xyz/` 当前直接返回 HTTP 200，**没有**跳转到 HTTPS，说明 Pages 的 **Enforce HTTPS** 很可能尚未开启。建议你在 GitHub 网页确认并开启。

> 公开 API 无法读取 Pages 的 Source 开关和 Enforce HTTPS 开关；这两项请以 GitHub 网页显示为准。

## 二、请你到 GitHub 网页确认 / 操作

### 1. Settings → Pages（最重要）

- **Build and deployment → Source**：应为 **GitHub Actions**。不要切换为 “Deploy from a branch”，否则当前使用 `actions/deploy-pages` 的工作流无法完成发布。
- **Custom domain**：应为 `blog.986520.xyz`。仓库根目录的 `CNAME` 已经是该值，两者必须一致。
- **Enforce HTTPS**：建议勾选并保存。当前测试 `http://blog.986520.xyz/` 没有跳转到 HTTPS；开启后 `http://` 应自动跳转到 `https://`。如果复选框不可用，先确认自定义域名旁显示 DNS check successful，等待证书签发后再勾选。

### 2. DNS（在域名服务商处，不在 GitHub）

- 记录类型 `CNAME`，主机记录 `blog`，记录值 `hanzexi.github.io`。当前解析正确，无需修改；只有换域名时才需要同步改 DNS。

### 3. Settings → Actions → General

- 保持 Actions 启用，允许运行当前工作流。
- Workflow permissions 可以保持默认的只读；工作流已经显式声明 `pages: write` 与 `id-token: write`，不需要把默认权限改成 “Read and write”，也不需要 PAT 或 Actions Secrets。
- 如果组织/账号策略限制了第三方 Action，需要允许 `peaceiris/actions-hugo@v3` 以及 GitHub 官方的 `actions/checkout`、`actions/upload-pages-artifact`、`actions/deploy-pages`。

### 4. Settings → Environments

- 工作流使用 `github-pages` 环境。请确认其部署分支允许 `main`，且没有会阻塞自动部署的 Required reviewers（除非你希望每次手动批准）。

### 5. 分支保护（可选）

- 如果给 `main` 开启分支保护，请允许仓库所有者和管理员推送，并允许 GitHub Actions 正常部署；不要限制 Pages 环境。

### 6. 账号与提交归属

- 本仓库的本地 Git 身份已设为 `hanzexi <hanzexi@users.noreply.github.com>`（仅仓库级配置）。GitHub 账号的主邮箱或已验证的 noreply 邮箱可让提交正确关联到你的头像与贡献记录。
- 不需要也不应该把 GitHub 密码、PAT、SSH 私钥写入仓库或文档。

## 三、参数修改对照表

| 想改什么 | 当前值 | 改哪里 | 注意事项 |
| --- | --- | --- | --- |
| 线上域名 | `https://blog.986520.xyz/` | `hugo.yaml` 的 `baseURL` | 必须与 `CNAME`、Pages 自定义域名、DNS 同时一致 |
| Pages 自定义域名 | `blog.986520.xyz` | 仓库根目录 `CNAME` + GitHub Pages 设置 | 改域名后等待 DNS 生效并重新勾选 HTTPS |
| 本地预览地址 | `http://192.168.18.101:1313/` | `deploy/hugo-preview.service`、`.vscode/tasks.json`、`README.md`、Win11 的 `~/.ssh/config` | 不要改生产 `baseURL` 为局域网 IP；预览通过命令行 `--baseURL` 覆盖 |
| VM IP / 端口 | `192.168.18.101` / `1313` | `deploy/hugo-preview.service`、相关脚本/任务、Win11 SSH 别名；然后在 VM 上重跑 `sudo bash scripts/install-preview-service.sh` | 防火墙需允许对应端口；当前 UFW 未启用 |
| 站点时区 | `Asia/Shanghai` | `hugo.yaml` 的 `timeZone` | VM 已用 `timedatectl` 设为上海时区 |
| Hugo 版本 | `0.161.1` extended | `.github/workflows/deploy.yml` 的 `hugo-version`，以及 VM 的 `/usr/local/bin/hugo` | 两处保持一致；升级后先在 VM 跑 `./deploy.sh` 验证主题兼容性 |
| VM 预览同步 | Win11 的 `scripts/sync-to-vm.ps1`（Git bundle over SSH） | VSCode 任务「发布: 推送 GitHub 并同步 VM 预览」或手动运行脚本 | 无后台定时任务；必须先 `git push`，脚本同步的是 GitHub `origin/main` |
| 社交图标 | 仅 GitHub → `https://github.com/hanzexi` | `hugo.yaml` 的 `languages.zh-CN.params.socialIcons` | 原先的 Twitter/LinkedIn 是占位链接，已移除 |
| 本地仓库远程 | `git@github.com:hanzexi/blog.git` | Win11 的 `.git/config`（不随仓库分发） | SSH 密钥已验证为 GitHub 账号 `hanzexi` |
| VM 拉取方式 | 由 Win11 拉取后经 SSH 同步 Git 提交 | `scripts/sync-to-vm.ps1`（Win11） | VM 直连 `github.com` 不稳定；不在 VM 保存 GitHub 凭据 |

## 四、本次对仓库做的参数/配置修改

- `hugo.yaml`：更新本地预览注释到新 VM 地址；新增 `timeZone: Asia/Shanghai`；把社交图标改为真实 GitHub 账号，移除占位链接。
- `deploy.sh`：重写为“仅构建校验”的脚本；旧的 `/home/ubuntu/workspace/blog` 路径和向 `gh-pages` 推送的逻辑已过时（当前由 GitHub Actions 部署）。
- 新增 `deploy/hugo-preview.service`：把 VM 预览服务的 systemd 单元纳入 Git 版本管理。
- 新增 `scripts/install-preview-service.sh`：在 VM 上安装/更新预览服务，并清理早期尝试过的自动拉取单元。
- 新增 `scripts/sync-to-vm.ps1`：在 Win11 上拉取 GitHub `origin/main`，用 Git bundle 经 SSH 同步到 VM 并快进合并；由 VSCode 发布任务触发，不设置后台定时任务。
- 新增 `.vscode/`、`.gitattributes`、`.editorconfig` 与本文档，统一 Windows/Linux 行尾并提供常用任务。

## 五、验证清单

1. 在 Win11 打开 <https://github.com/hanzexi/blog/actions>，确认最新一次 `Deploy Hugo site to Pages` 为绿色成功。
2. 在 Win11 浏览器打开 <http://192.168.18.101:1313/>，确认能访问到最新文章和 GitHub 图标。
3. 打开 <https://blog.986520.xyz/>，确认线上页面正常；开启 Enforce HTTPS 后确认 `http://` 自动跳转到 `https://`。
4. 在 Win11 本地修改文章并推送后，运行 VSCode 任务「发布: 推送 GitHub 并同步 VM 预览」，刷新局域网预览；等 Actions 完成后刷新线上地址。
5. 若 Pages 设置或域名变更，按第三节的参数对照表同步修改，避免 `baseURL`、`CNAME`、DNS 不一致导致资源 404 或样式丢失。
