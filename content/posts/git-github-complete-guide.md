---
title: "Git 与 GitHub 详细使用教程"
date: 2026-12-23T03:30:00+08:00
draft: false
summary: "从基础概念到团队协作，系统梳理 Git 与 GitHub 的安装配置、日常提交、分支合并、PR、Rebase、撤销恢复与常见问题排查。"
tags:
  - "Git"
  - "GitHub"
  - "版本控制"
  - "协作"
categories:
  - "教程"
# 正文已包含手工目录，关闭主题自动目录以避免重复。
ShowToc: false
---

> 适用对象：刚接触版本控制，或会几个零散命令、希望系统掌握 Git 与 GitHub 协作的开发者。
> 阅读方式：第 1～6 章是必须掌握的核心；第 7～10 章是协作与进阶；第 11～15 章可当手册随时查阅。
> 约定：`<尖括号>` 表示需要替换的内容；`origin` 是远程仓库的默认别名；`main` 是默认主分支名。

---

## 目录

1. [基础概念](#1-基础概念)
2. [安装与初始配置](#2-安装与初始配置)
3. [连接 GitHub：HTTPS 与 SSH](#3-连接-githubhttps-与-ssh)
4. [创建仓库与第一次提交](#4-创建仓库与第一次提交)
5. [日常开发：查看、暂存、提交](#5-日常开发查看暂存提交)
6. [分支、合并与冲突](#6-分支合并与冲突)
7. [远程仓库与多人协作](#7-远程仓库与多人协作)
8. [Pull Request 完整流程](#8-pull-request-完整流程)
9. [Fork 与开源贡献](#9-fork-与开源贡献)
10. [Rebase、Cherry-pick 与提交整理](#10-rebasecherry-pick-与提交整理)
11. [撤销与恢复大全](#11-撤销与恢复大全)
12. [Stash、标签与 Release](#12-stash标签与-release)
13. [GitHub 进阶功能](#13-github-进阶功能)
14. [常见问题排查](#14-常见问题排查)
15. [最佳实践、命令速查与术语表](#15-最佳实践命令速查与术语表)

---

## 1. 基础概念

### 1.1 Git 与 GitHub 是什么关系

| 名称 | 是什么 | 作用 |
|---|---|---|
| Git | 分布式版本控制工具（软件） | 在本地记录文件每次变化，支持分支、合并、回退 |
| GitHub | 托管 Git 仓库的在线平台（服务） | 备份代码、多人协作、PR 审查、Issues、CI/CD、发布 |
| GitLab / Gitee / Bitbucket | 其他代码托管平台 | 功能类似，命令基本相同 |

Git 不联网也能工作；GitHub 只是众多远程仓库之一。**先在本机提交，再推送到 GitHub。**

### 1.2 四个区域与文件状态

```text
┌─────────────┐   git add   ┌─────────────┐  git commit  ┌─────────────┐  git push  ┌─────────────┐
│   工作区     │ ──────────▶ │   暂存区     │ ───────────▶ │  本地仓库    │ ─────────▶ │  远程仓库    │
│ Working Tree │             │  Index/Stage │              │  .git/      │            │  GitHub     │
└─────────────┘             └─────────────┘              └─────────────┘            └─────────────┘
       ▲                                                                                     │
       └──────────────────────────── git pull / git fetch + merge ───────────────────────────┘
```

- **工作区**：你看到并编辑的项目文件。
- **暂存区**：下一次提交的“快照草稿”，用 `git add` 把改动放进去。
- **本地仓库**：`.git` 目录，保存所有提交历史和分支指针。
- **远程仓库**：GitHub 上的副本，用于备份和协作。

文件在 Git 中的四种状态：

| 状态 | 含义 | 下一步 |
|---|---|---|
| Untracked（未跟踪） | 新文件，Git 还没记录 | `git add` |
| Modified（已修改） | 已跟踪文件有改动，未暂存 | `git add` |
| Staged（已暂存） | 改动在暂存区，等待提交 | `git commit` |
| Committed（已提交） | 已安全保存在本地仓库 | `git push` 到远程 |

### 1.3 提交、分支与 HEAD

- **提交（commit）**：一次带说明、作者、时间、唯一哈希（如 `a1b2c3d`）的快照。每次提交指向它的父提交，串起来就是历史。
- **分支（branch）**：本质上是一个指向某次提交的可移动指针。默认分支通常叫 `main`。
- **HEAD**：指向“你当前所在的分支”（或某次提交）。切换分支就是移动 HEAD。
- **origin**：克隆仓库时 Git 自动给远程地址起的别名，不是关键字。
- **origin/main**：远程跟踪分支，记录你上次与远程同步时 `main` 的位置，是只读的本地引用。
- **上游分支（upstream）**：本地分支关联的远程分支，设置后可直接 `git push` / `git pull`。

### 1.4 为什么需要分支

分支让你在不影响 `main` 的情况下开发新功能或修复 Bug。典型做法：

```text
main      ●──●────────────●────────●   (始终可发布)
              \          /          /
feature/a      ●──●──●──●          /     (开发、提交、推送、开 PR)
                                   /
feature/b      ●──●──●──●──●──●──●      (独立开发，互不干扰)
```

---

## 2. 安装与初始配置

### 2.1 安装 Git

- **Windows**：到 [git-scm.com/downloads](https://git-scm.com/downloads) 下载 Git for Windows，安装时保持默认选项即可（会附带 Git Bash 和 Git Credential Manager）。安装后在 PowerShell 或 Git Bash 验证。
- **macOS**：`brew install git`，或 `xcode-select --install`。
- **Linux（Debian/Ubuntu）**：`sudo apt update && sudo apt install git`。

验证：

```bash
git --version
git config --list --show-origin    # 查看所有配置及来源
```

### 2.2 必做配置

```bash
# 身份信息：会写入每个提交，建议与 GitHub 账号邮箱一致
git config --global user.name "Zhang San"
git config --global user.email "you@example.com"

# 新仓库默认分支名
git config --global init.defaultBranch main

# 中文文件名不转义（否则显示为 \344\270\255...）
git config --global core.quotepath false
```

配置有三个作用域，优先级从高到低：`--local`（当前仓库，`.git/config`）> `--global`（当前用户）> `--system`（整台机器）。查看某项：

```bash
git config --global --list
git config user.email
```

只给某个仓库单独设置身份（比如公司仓库用公司邮箱）：

```bash
cd <仓库目录>
git config --local user.email "you@company.com"
git config --local user.name "Zhang San"
```

> 修改配置**不会**改变已有提交的作者信息，只影响之后的提交。

### 2.3 推荐的可选配置

```bash
# 指定提交说明编辑器（示例为 VS Code，需已安装 code 命令）
git config --global core.editor "code --wait"

# git pull 时默认使用变基，保持历史线性（也可按团队约定设为 false）
git config --global pull.rebase true

# 记住冲突解决结果，减少重复解冲突
git config --global rerere.enabled true

# 给常用命令起别名
git config --global alias.st status
git config --global alias.co switch
git config --global alias.sw switch
git config --global alias.br branch
git config --global alias.ci commit
git config --global alias.lg "log --oneline --graph --decorate --all"

# 让 git push 在远端同名分支不存在时自动创建并设置上游（Git 2.37+，可选）
git config --global push.autoSetupRemote true
```

换行符处理（重要）：

```bash
# Windows 建议 true：提交时 CRLF 转 LF，检出时转回 CRLF
git config --global core.autocrlf true
# macOS / Linux 建议 input：提交时 CRLF 转 LF，检出时不转换
git config --global core.autocrlf input
```

团队项目更推荐在仓库根目录放 `.gitattributes` 统一规则：

```gitattributes
* text=auto
*.sh text eol=lf
*.bat text eol=crlf
*.png binary
```

---

## 3. 连接 GitHub：HTTPS 与 SSH

GitHub 已停用账号密码直接进行 Git 操作，HTTPS 需要 **Personal Access Token（PAT）** 或浏览器登录授权，SSH 需要配置密钥。

### 3.1 注册与准备

1. 在 [github.com](https://github.com) 注册账号并验证邮箱。
2. 打开 **Settings → Password and authentication**，开启两步验证（2FA）。
3. 设置公开显示的名称、头像，可选申请学生包等。

### 3.2 方式一：HTTPS + Personal Access Token

1. 打开 **Settings → Developer settings → Personal access tokens**。
   - **Fine-grained token（推荐）**：可限定只访问某个仓库，权限选 `Contents: Read and write`、`Metadata: Read`，并设置过期时间。
   - **Tokens (classic)**：权限范围较大，勾选 `repo` 即可操作私有仓库。
2. 生成后**立即复制保存**，页面关闭后无法再次查看。
3. 执行 `git clone https://github.com/<用户名>/<仓库>.git` 时：
   - 用户名填 GitHub 用户名；
   - 密码处粘贴 Token（不是账号密码）。

Windows 的 Git for Windows 自带 Git Credential Manager，登录一次后会安全保存到系统凭据管理器，不必每次输入。检查凭据助手：

```bash
git config --global credential.helper
# 未配置时可执行：git config --global credential.helper manager
```

> 不要把 Token 写进仓库文件、脚本或远程 URL 中（如 `https://token@github.com/...`）。Token 一旦泄露，立即到 GitHub 撤销并重新生成。

### 3.3 方式二：SSH 密钥（推荐长期使用）

**第一步：生成密钥**

```bash
ssh-keygen -t ed25519 -C "you@example.com"
```

连续回车使用默认路径（`~/.ssh/id_ed25519`）；建议设置密钥口令（passphrase）。会生成两个文件：

- `id_ed25519`：私钥，**绝不能泄露或提交**；
- `id_ed25519.pub`：公钥，可以公开。

**第二步：查看并复制公钥**

```bash
# Git Bash / macOS / Linux
cat ~/.ssh/id_ed25519.pub

# Windows PowerShell
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub
```

**第三步：添加到 GitHub**

打开 GitHub **Settings → SSH and GPG keys → New SSH key**，Title 任意（如“工作电脑”），Key type 选 `Authentication Key`，粘贴以 `ssh-ed25519` 开头的整行内容。

**第四步：测试**

```bash
ssh -T git@github.com
```

首次连接会询问是否信任主机指纹，输入 `yes`。看到 `Hi <用户名>! You've successfully authenticated, but GitHub does not provide shell access.` 即成功。

**第五步：使用 SSH 地址克隆或修改已有远程地址**

```bash
git clone git@github.com:<用户名>/<仓库>.git

# 已有仓库从 HTTPS 换成 SSH
git remote set-url origin git@github.com:<用户名>/<仓库>.git
```

**多账号场景**（工作账号 + 个人账号），编辑 `~/.ssh/config`：

```text
Host github-work
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_work
    IdentitiesOnly yes
```

克隆时使用别名主机：`git clone git@github-work:<公司组织>/<仓库>.git`。

### 3.4 方式三：GitHub CLI（可选，效率高）

安装 [GitHub CLI](https://cli.github.com/) 后：

```bash
gh auth login                                   # 交互式登录，可选 HTTPS/SSH、浏览器授权
gh repo create my-project --public --source=. --remote=origin --push
gh pr create --fill                             # 根据提交生成 PR
gh pr checkout 123                              # 检出别人的 PR 到本地
gh pr view 123 --web                            # 在浏览器打开 PR
gh issue list
```

### 3.5 常见鉴权错误

| 报错 | 原因与处理 |
|---|---|
| `Support for password authentication was removed` | 用了账号密码；改用 PAT 或 SSH |
| `Permission denied (publickey)` | 公钥没添加到 GitHub、用错密钥；执行 `ssh -T git@github.com` 或 `ssh -vT git@github.com` 排查 |
| `remote: Permission to xxx denied to yyy` | 当前登录账号对目标仓库无写权限；检查远程地址和凭据 |
| `Authentication failed` | Token 过期或权限不足，重新生成并更新凭据 |

---

## 4. 创建仓库与第一次提交

### 4.1 场景 A：GitHub 上新建，再克隆到本地（推荐新手）

1. 点击 GitHub 右上角 **+ → New repository**。
2. 填写 Repository name，选择 Public / Private。
3. 可勾选 **Add a README**、添加 `.gitignore` 模板、选择 License。
4. 点击 **Create repository**。
5. 复制仓库地址，在本地执行：

```bash
git clone git@github.com:<用户名>/<仓库>.git
cd <仓库>
```

### 4.2 场景 B：本地已有项目，推送到 GitHub

先在 GitHub 创建一个**空仓库**（不要勾选 README、.gitignore、License，避免远程先有提交）。

```bash
cd <项目目录>
git init -b main                 # 初始化本地仓库，默认分支 main
git add .
git commit -m "chore: initial commit"
git remote add origin git@github.com:<用户名>/<仓库>.git
git push -u origin main          # 首次推送，并设置上游分支
```

如果 GitHub 仓库不是空的（例如创建时勾选了 README），远程已有你本地没有的提交，直接 push 会被拒绝。可先把远程历史整合进来：

```bash
git pull --rebase origin main    # 把本地提交放到远程提交之后
git push -u origin main
```

如果本地项目与远程的 README 等文件发生冲突，按第 6.3 节解决后执行 `git rebase --continue`，再推送。更简单的做法是：先 `git clone` 该远程仓库到本地，再把项目文件复制进去提交。

> `-u` 即 `--set-upstream`，只需第一次执行。之后在 `main` 分支上直接 `git push`、`git pull` 即可。若忘记设置，报错 `The current branch main has no upstream branch`，按提示执行 `git push -u origin main`。

### 4.3 常用克隆参数

```bash
git clone <地址>                          # 默认克隆默认分支
git clone <地址> my-folder                # 克隆到指定文件夹
git clone -b develop --single-branch <地址>   # 只克隆 develop 分支
git clone --depth 1 <地址>                # 浅克隆：只取最近一次提交，适合只看代码
```

---

## 5. 日常开发：查看、暂存、提交

### 5.1 查看状态与差异

```bash
git status                    # 完整状态：当前分支、暂存、未暂存、未跟踪文件
git status -sb                # 精简格式
git diff                      # 工作区 vs 暂存区（还没 add 的改动）
git diff --staged             # 暂存区 vs 上次提交（即将提交的改动）
git diff HEAD                 # 工作区+暂存区 vs 上次提交（所有改动）
git diff main..feature/login  # 两个分支的差异
git diff --stat               # 只看改了哪些文件、多少行
```

养成习惯：**提交前先 `git status`，再 `git diff --staged`**，确认没有把无关文件或密钥提交进去。

### 5.2 暂存（git add）

```bash
git add README.md             # 暂存指定文件
git add src/                  # 暂存目录下所有改动
git add .                     # 暂存当前目录下所有改动（含新增、修改、删除）
git add -u                    # 只暂存已跟踪文件的修改和删除，不包含新文件
git add -p                    # 交互式逐块选择要暂存的改动（非常实用）
git add '*.js'                # 按通配符暂存
```

### 5.3 提交（git commit）

```bash
git commit -m "feat: 添加用户登录功能"
git commit -am "fix: 修正文案错别字"   # 仅对已跟踪文件：add + commit 合并（不含新文件）
```

写多行提交说明：直接 `git commit` 会打开编辑器，第一行是摘要，空一行后写正文；也可以用多个 `-m`：

```bash
git commit -m "fix: 修复订单金额计算错误" -m "原因：优惠券叠加时重复扣减。修复：#128"
```

**提交信息规范（Conventional Commits）**：

```text
<类型>(可选范围): <简短摘要，一般不超过 50 个字符>

可选正文：解释为什么改、改了什么、影响范围（每行约 72 字符换行）

可选页脚：BREAKING CHANGE: ... / Closes #123
```

| 类型 | 含义 |
|---|---|
| `feat` | 新功能 |
| `fix` | Bug 修复 |
| `docs` | 仅文档 |
| `style` | 格式调整，不影响逻辑 |
| `refactor` | 重构，不是新功能也不是修 Bug |
| `perf` | 性能优化 |
| `test` | 测试相关 |
| `build` / `ci` | 构建系统或 CI 配置 |
| `chore` | 杂项（依赖更新、脚本等） |
| `revert` | 回滚之前的提交 |

示例：`feat(auth): 支持手机验证码登录`、`fix(order): 修复优惠券叠加金额计算错误`。

### 5.4 查看历史

```bash
git log                                  # 完整日志
git log --oneline                        # 每行一个提交
git log --oneline --graph --decorate --all   # 图形化查看所有分支
git log -n 5                             # 最近 5 条
git log --stat                           # 显示每次提交改动的文件统计
git log -p README.md                     # 查看某文件的详细修改历史
git log --author="Zhang"                 # 按作者筛选
git log --grep="登录"                    # 按提交说明筛选
git log -S "functionName"                # 搜索某段代码何时被增删
git show <commit哈希>                    # 查看某次提交的内容
git blame README.md                      # 逐行查看最后修改者和提交
```

### 5.5 忽略文件（.gitignore）

在仓库根目录创建 `.gitignore`，只对**尚未被跟踪**的文件生效：

```gitignore
# 依赖与构建产物
node_modules/
dist/
build/
*.class

# 日志与缓存
*.log
.cache/
__pycache__/

# 编辑器与系统文件
.vscode/
.idea/
.DS_Store
Thumbs.db

# 环境变量与密钥
.env
.env.*
!.env.example

# 反向规则：不忽略某文件
!important.log
```

- 末尾 `/` 表示只匹配目录；`**/temp` 匹配任意层级；`!` 表示排除（不忽略）。
- 全局忽略本机编辑器文件：`git config --global core.excludesfile ~/.gitignore_global`。
- 已跟踪的文件即使写进 `.gitignore` 也不会自动失效，需要停止跟踪：

```bash
git rm --cached .env                   # 仅从 Git 索引移除，本地文件保留
git rm -r --cached node_modules/       # 目录
git commit -m "chore: 停止跟踪应忽略的文件"
```

> 如果 `.env` 或密钥已经提交并推送，**仅删除文件不够**，历史里仍然可见。应立即更换密钥，再用 `git filter-repo` 等工具清理历史（见第 13.6 节）。

---

## 6. 分支、合并与冲突

### 6.1 分支操作

```bash
git branch                       # 本地分支列表，* 表示当前分支
git branch -vv                   # 显示各分支跟踪的远程分支及落后/领先情况
git branch -a                    # 包含远程跟踪分支
git branch feature/login         # 仅创建分支（不切换）
git switch feature/login         # 切换到已有分支
git switch -c feature/login      # 创建并切换（旧写法 git checkout -b）
git switch -                    # 切回上一个分支
git branch -m old-name new-name  # 重命名分支
git branch -d feature/login      # 删除已合并的分支
git branch -D feature/login      # 强制删除（未合并也会删，谨慎）
git push -u origin feature/login # 推送新分支并设置上游
git push origin --delete feature/login   # 删除远程分支
git fetch --prune                # 清理本地已不存在的远程跟踪分支
```

分支命名建议：`feature/用户登录`、`fix/订单金额计算`、`hotfix/线上崩溃`、`docs/安装说明`、`chore/升级依赖`。名称用小写英文、数字和连字符/斜杠。

**推荐的功能开发流程**：

```bash
git switch main
git pull                          # 确保主干最新
git switch -c feature/login       # 从最新 main 拉出新分支
# 开发、add、commit ……
git push -u origin feature/login  # 推送到远程
# 到 GitHub 创建 Pull Request，审查通过后合并
git switch main
git pull
git branch -d feature/login       # 删除本地已合并分支
git fetch --prune                 # 同步清理远程分支引用
```

### 6.2 合并（git merge）

```bash
git switch main
git pull
git merge feature/login           # 把 feature/login 合并进当前分支 main
git push
```

- **快进合并（fast-forward）**：main 在分叉后没有新提交，Git 直接把 main 指针前移，不产生合并提交。
- **三方合并（three-way merge）**：两边都有新提交，Git 自动生成一个合并提交（merge commit），有两个父提交。
- `git merge --no-ff feature/login`：即使能快进也强制生成合并提交，便于保留“这是一个功能分支”的记录。
- `git merge --abort`：放弃本次合并，回到合并前状态。
- `git merge --squash feature/login`：把分支所有改动压成一个未提交的变更集，需要再 `git commit`，不保留分支提交历史。

合并前建议先更新分支：在 feature 分支上 `git switch main && git pull && git switch feature/login && git merge main`，解决冲突后再切回 main 合并。

### 6.3 解决冲突

当两个分支修改了同一文件的同一位置，Git 无法自动决定保留哪一个，就会产生冲突：

```bash
git merge feature/login
# Auto-merging README.md
# CONFLICT (content): Merge conflict in README.md
# Automatic merge failed; fix conflicts and then commit the result.
```

1. 用 `git status` 查看冲突文件（`both modified:`），或 `git diff --name-only --diff-filter=U`。
2. 打开文件，会看到冲突标记：

```text
<<<<<<< HEAD
这是当前分支（main）的内容
=======
这是要合并进来的 feature/login 的内容
>>>>>>> feature/login
```

3. 编辑文件，保留正确内容（可以二选一、合并两者或重写），并**删除三行标记**。
4. 标记为已解决并提交：

```bash
git add README.md
git status                 # 确认所有冲突已解决
git commit                 # 完成合并提交（Git 已预填提交信息）
# 或 git merge --continue
```

- 想完全放弃合并：`git merge --abort`。
- 想恢复某个文件到冲突前：`git restore --ours <文件>`（保留我方）或 `git restore --theirs <文件>`（采用对方），然后 `git add`。
- VS Code 等编辑器提供冲突的 Accept Current / Accept Incoming / Accept Both 按钮，也可使用 `git mergetool`。
- 冲突解决后应运行测试，确认功能正常再提交。

> 注意：合并时 `HEAD` 指向的“我方”是当前所在分支（如 main），`theirs` 是待合并分支（feature/login）；在 **rebase** 时含义相反，`ours` 是被变基到的上游分支。

### 6.4 如何减少冲突

- 功能分支生命周期短，小步提交、尽早集成。
- 不同人尽量不长期并行修改同一文件的同一区域。
- 格式化工具统一配置，避免整文件格式变动。
- 合并前先同步主干，冲突在自己的分支里解决。

---

## 7. 远程仓库与多人协作

### 7.1 远程仓库管理

```bash
git remote -v                                      # 查看远程别名及地址
git remote add origin <地址>                       # 添加远程
git remote set-url origin <新地址>                 # 修改远程地址
git remote rename origin upstream                  # 重命名远程
git remote remove upstream                         # 移除远程关联（不删除远端数据）
git remote show origin                             # 查看远程详情
```

### 7.2 fetch、pull、push 的区别

| 命令 | 做什么 | 是否改动你的工作区 |
|---|---|---|
| `git fetch` | 下载远程新提交，更新 `origin/main` 等远程跟踪分支 | 否 |
| `git pull` | `fetch` + 合并（merge 或 rebase）到当前分支 | 是 |
| `git push` | 把本地提交上传到远程分支 | 否（改远程） |

```bash
git fetch origin                  # 安全：先看看远程有什么变化
git log --oneline main..origin/main   # 查看远程比本地多哪些提交
git merge origin/main             # 手动整合（或 git rebase origin/main）

git pull                          # 拉取并整合
git pull --rebase                 # 拉取后把本地提交变基到远程最新之上
git pull --ff-only                # 只允许快进，分叉时直接报错，最安全

git push                          # 推送当前分支到其上游
git push origin main              # 推送到指定远程和分支
git push -u origin feature/login  # 首次推送并设置上游
git push --tags                   # 推送所有标签（也可只推单个标签）
```

**关于 `git push` 被拒绝**：

```text
! [rejected] main -> main (fetch first)
error: failed to push some refs ... Updates were rejected because the remote contains work that you do not have locally.
```

说明远程有你本地没有的提交（常见于别人先推送了，或远程初始化了 README）。处理方式：

```bash
git pull --rebase origin main     # 把本地提交接到远程最新提交之后
# 如有冲突，解决后 git add . && git rebase --continue
git push
```

不要直接用 `git push --force` 覆盖别人的提交。只有在确认远程只有你自己的提交且需要改写历史时，才使用更安全的 `git push --force-with-lease`。

**分叉（diverged）提示**：新版 Git 首次遇到本地与远程都有各自新提交时会提示 `Need to specify how to reconcile divergent branches`，按提示选择：

```bash
git pull --rebase                 # 本次用变基
# 或永久设置
git config --global pull.rebase true    # 以后 pull 默认 rebase
git config --global pull.ff only        # 或：只允许快进，否则报错让你手动处理
```

### 7.3 远程跟踪分支与上游

```bash
git branch -vv
# * main    a1b2c3d [origin/main: ahead 2, behind 1] fix: ...
#   feature 4d5e6f7 [origin/feature: ahead 1] feat: ...
```

- `ahead 2`：本地有 2 个提交未推送；`behind 1`：远程有 1 个提交未拉取。
- 设置上游：`git branch --set-upstream-to=origin/main main`，或推送时用 `-u`。
- 取消上游：`git branch --unset-upstream`。
- 拉取其他同事的分支到本地：`git fetch origin && git switch -c feature/xxx origin/feature/xxx`。
- 远程分支在 GitHub 上已被删除，但本地 `git branch -a` 仍显示：`git fetch --prune`（或 `git remote prune origin`）。

### 7.4 团队协作流程示例（GitHub Flow）

```text
1. 从最新 main 创建分支 feature/xxx
2. 本地开发、小步提交、推送分支到 origin
3. 在 GitHub 发起 Pull Request，写清背景、改动、测试方式，关联 Issue
4. 触发 CI 自动测试，请求同事 Review
5. 根据意见继续提交，自动更新 PR
6. 审查通过、检查全绿，合并到 main（Merge / Squash / Rebase 由团队约定）
7. 删除远程功能分支；本地切回 main 并 pull，删除本地分支
8. 从 main 部署或继续下一个分支
```

`main` 应始终保持可发布状态。功能分支短生命周期、通过 PR 合入，是 GitHub 上最常用的协作模式。

其他模型简述：

- **Git Flow**：`main`（生产）+ `develop`（开发集成分支）+ `feature/*` + `release/*` + `hotfix/*`，流程较重，适合有固定发版周期的大型项目。
- **Trunk-based**：所有人频繁合入主干，配合特性开关，适合持续交付能力强、测试自动化完善的团队。

---

## 8. Pull Request 完整流程

Pull Request（PR，GitLab 中叫 Merge Request）是“请求把你的分支合并到目标分支”的协作机制，包含代码对比、讨论、审查、自动检查。

### 8.1 作为作者：发起 PR

1. 推送功能分支到 GitHub：`git push -u origin feature/login`。
2. 在仓库页面点击 **Compare & pull request**；或进入 **Pull requests → New pull request**，选择：
   - base（目标分支）：通常 `main`
   - compare（来源分支）：`feature/login`
3. 填写标题（清晰概括改动）和描述，建议包含：
   - 背景/关联 Issue：`Closes #12`（PR 合并后自动关闭该 Issue）
   - 改了什么、为什么这样改
   - 如何测试、影响范围、截图（UI 改动）
   - 需要注意的风险或兼容性变化
4. 可先创建 **Draft pull request**，完成后点 **Ready for review**。
5. 在右侧指定 **Reviewers**、**Assignees**、**Labels**、**Projects**、**Milestone**。
6. 点击 **Create pull request**。之后该分支的新推送会自动追加到 PR 中。

命令行快捷方式：`gh pr create --fill`（用提交信息生成标题和描述）、`gh pr view --web`。

### 8.2 审查循环

- **CI 检查**：GitHub Actions 等会显示在 PR 底部，失败时点 Details 查看日志并修复。
- **Review 意见**：同事可在具体代码行留言，有三种结论：Comment（仅评论）、Approve（通过）、Request changes（要求修改）。
- **回复与修改**：修改代码 → `git add` → `git commit` → `git push`，PR 自动更新。逐条回复评论并点击 **Resolve conversation**。
- **重新请求审查**：修改后点右上角重新 request review。
- **冲突**：PR 页面会提示 This branch has conflicts；本地更新主干并在分支上合并或变基后推送即可。

```bash
git switch feature/login
git fetch origin
git merge origin/main             # 或 git rebase origin/main
# 解决冲突、测试
git push
```

- 如果同事在 GitHub 网页上对你的分支做了修改，本地先 `git pull` 再继续。
- 审查者可在 **Files changed** 中逐行评论，用 **Start a review** 汇总多条意见后一次提交，使用 **Add a suggestion** 给出可直接应用的修改。

### 8.3 合并 PR 的三种方式

仓库 **Settings → General → Pull Requests** 可勾选允许的方式；合并按钮旁可选择：

| 方式 | 结果 | 适用 |
|---|---|---|
| Create a merge commit | 保留分支所有提交，并生成合并提交 | 需要保留完整开发历史 |
| Squash and merge | 把 PR 的所有提交压成一个提交合入 | 最常用，主干历史整洁；PR 内小修小补不污染主干 |
| Rebase and merge | 把 PR 各提交逐个重放到主干之上，不产生合并提交 | 要求线性历史且提交本身干净 |

合并后点击 **Delete branch** 删除远程功能分支。随后本地清理：

```bash
git switch main
git pull --ff-only                # 或 git pull
git fetch --prune                 # 清理远程跟踪引用
git branch -d feature/login       # 若为 squash 合并，用 -D（确认 PR 已合并后）
```

> PR 合并后**不要**再在同一个分支上继续开发，应从最新 main 重新拉分支。

### 8.4 PR 相关小技巧

- 在提交信息或 PR 描述中用 `Closes #12`、`Fixes #34`、`Resolves #56` 自动关闭 Issue；用 `Refs #78` 仅关联不关闭。
- 用 `@用户名` 提醒相关同事；用 ```` ```suggestion ```` 或 GitHub 的 Add a suggestion 提交行内修改建议。
- **Files changed → Viewed** 可标记已读文件，方便大 PR 审查。
- 让 PR 尽量小（建议几百行以内），一个 PR 只做一件事，审查效率最高。
- 不要在 PR 分支上做无关重构或大规模格式化。
- 对公共分支启用分支保护（见第 13.5 节），强制至少一人审查并通过检查后才能合并。

---

## 9. Fork 与开源贡献

Fork 是把别人的仓库复制一份到你自己的 GitHub 账号下。你对自己的 Fork 有写权限，通过 PR 请求原仓库（上游）接受你的修改。适合没有原仓库写权限的开源协作。

### 9.1 一次性设置

1. 打开原仓库页面，点击右上角 **Fork**（可取消勾选 “Copy the main branch only” 以复制所有分支）。
2. 克隆你的 Fork：

```bash
git clone git@github.com:<你的用户名>/<仓库>.git
cd <仓库>
git remote add upstream git@github.com:<原作者>/<仓库>.git   # 添加上游仓库
git remote -v                                                # 应看到 origin 和 upstream
```

### 9.2 贡献流程

```bash
# 1. 同步上游最新代码
git fetch upstream
git switch main
git merge --ff-only upstream/main
git push origin main              # 更新你的 Fork（可选但推荐）

# 2. 从最新 main 创建分支
git switch -c fix/typo-in-readme

# 3. 修改、测试、提交
git add README.md
git commit -m "docs: 修正安装说明中的拼写错误"

# 4. 推送到你的 Fork
git push -u origin fix/typo-in-readme
```

5. 在 GitHub 上进入你的 Fork，点击 **Compare & pull request**；确认 base 是 `原作者/仓库:main`，head 是 `你的用户名/仓库:fix/...`。
6. 按 PR 模板填写说明，关联 Issue，等待维护者审查。根据意见在**同一分支**继续提交并推送即可更新 PR。
7. 若维护者要求重新变基：

```bash
git fetch upstream
git rebase upstream/main
# 解决冲突后 git add . && git rebase --continue
git push --force-with-lease        # 只改写你自己 Fork 里的功能分支
```

8. PR 合并后清理并同步：

```bash
git switch main
git fetch upstream --prune
git merge --ff-only upstream/main
git push origin main
git branch -d fix/typo-in-readme
```

> 提示：Fork 的 `main` 只用于同步上游，不要直接在 Fork 的 `main` 上开发后提 PR。始终用独立功能分支。提 PR 前先看项目的 `CONTRIBUTING.md`、代码规范和 PR 模板。

---

## 10. Rebase、Cherry-pick 与提交整理

### 10.1 什么是 rebase

`git rebase main` 把当前分支的提交“摘下来”，逐个重放到 `main` 最新提交之后，形成一条直线历史。

```text
合并前：
main      A──B──C
               \
feature        D──E

git switch feature && git rebase main 之后：
main      A──B──C
                  \
feature            D'──E'   (D、E 被重写为新提交 D'、E')
```

合并 vs 变基：

| 维度 | merge | rebase |
|---|---|---|
| 历史 | 保留分叉，有合并提交 | 线性整洁 |
| 提交哈希 | 原有提交不变 | 被重放的提交生成新哈希 |
| 冲突解决 | 一次性解决 | 可能每个提交都要处理 |
| 适用 | 合入公共分支、保留分支记录 | 整理本地/个人分支，同步上游 |

**黄金法则：不要对已经推送到共享分支、可能被别人基于其开发的提交做 rebase。** 只变基自己的功能分支；变基后推送需 `git push --force-with-lease`。

### 10.2 基本用法

```bash
git switch feature/login
git fetch origin
git rebase origin/main

# 遇到冲突：
git status                        # 查看冲突文件
# 编辑解决冲突
git add <文件>
git rebase --continue
# 跳过当前提交：git rebase --skip
# 放弃整个变基：git rebase --abort
```

### 10.3 交互式变基（整理提交）

```bash
git rebase -i HEAD~3              # 整理最近 3 个提交（或 git rebase -i main）
```

编辑器会列出待处理提交（从上到下是从旧到新）：

```text
pick a1b2c3d feat: 添加登录页面
pick e4f5g6h fix: 修正按钮样式
pick i7j8k9l fix: 补充测试
```

把 `pick` 改成对应指令后保存退出：

| 指令 | 作用 |
|---|---|
| `pick` / `p` | 保留该提交 |
| `reword` / `r` | 保留改动，修改提交说明 |
| `edit` / `e` | 停下让你修改内容或拆分提交，之后 `git commit --amend`、`git rebase --continue` |
| `squash` / `s` | 合并到前一个提交，并编辑合并后的提交说明 |
| `fixup` / `f` | 合并到前一个提交，丢弃本条说明 |
| `drop` / `d` | 删除该提交（也可直接删掉整行） |
| 调整行顺序 | 调整提交顺序 |

示例：把三个提交压成一个：

```text
pick a1b2c3d feat: 添加登录页面
squash e4f5g6h fix: 修正按钮样式
squash i7j8k9l fix: 补充测试
```

保存后编辑合并后的提交说明，完成。交互式变基只适合整理**尚未共享的本地提交**。

### 10.4 Cherry-pick：挑一个提交

把其他分支的某一个（或几个）提交复制到当前分支：

```bash
git switch main
git cherry-pick a1b2c3d           # 把该提交的改动应用到 main，并生成新提交
git cherry-pick a1b2c3d..e4f5g6h  # 应用一段提交范围（不含起点，含终点）
git cherry-pick --continue        # 解决冲突并 git add 后继续
git cherry-pick --abort           # 放弃
```

常用于把已合并到开发分支的 Bug 修复同步到发布分支。注意它会生成新的提交哈希。

### 10.5 其他常用

```bash
git revert <commit>               # 生成一个反向提交来抵消某次提交（安全，适合已推送）
git cherry-pick -x <commit>       # 在提交说明中记录来源提交哈希
git show <commit>:path/to/file    # 查看某次提交中某文件的内容
```

---

## 11. 撤销与恢复大全

先判断三件事：**改动是否已提交？提交是否已推送？是否与别人共享？**

### 11.1 场景速查

| 场景 | 命令 | 是否改写历史 |
|---|---|---|
| 丢弃工作区某文件的修改 | `git restore <文件>` | 否 |
| 丢弃工作区所有未暂存修改 | `git restore .` | 否 |
| 把文件从暂存区撤下（保留修改） | `git restore --staged <文件>` | 否 |
| 取消暂存并丢弃修改 | `git restore --staged --worktree <文件>` | 否 |
| 删除未跟踪的文件 | `git clean -fd`（先 `git clean -nd` 预览） | 否 |
| 修改最近一次提交的说明 | `git commit --amend -m "新说明"` | 是（仅本地） |
| 把漏掉的文件补进最近一次提交 | `git add <文件> && git commit --amend --no-edit` | 是（仅本地） |
| 撤销最近一次提交，改动回到暂存区 | `git reset --soft HEAD~1` | 是 |
| 撤销最近一次提交，改动回到工作区 | `git reset HEAD~1` | 是 |
| 撤销最近一次提交并丢弃所有改动 | `git reset --hard HEAD~1` | 是，危险 |
| 撤销已推送的提交 | `git revert <commit>` 然后 `git push` | 否，新增提交 |
| 恢复被误删的分支或 reset 掉的提交 | `git reflog` 找到哈希后恢复 | — |
| 恢复某文件到某次提交的版本 | `git restore --source=<commit> -- <文件>` | 否 |

> `git restore`、`git switch` 需要 Git 2.23+。旧版本对应 `git checkout -- <文件>`、`git checkout -b <分支>`。新命令语义更清晰，建议使用。

### 11.2 详细说明

**（1）撤销工作区修改（未 add）**

```bash
git restore README.md            # 用暂存区版本覆盖工作区，修改不可恢复
git restore .                    # 丢弃所有未暂存修改（不影响未跟踪文件）
```

**（2）取消暂存（已 add，未 commit）**

```bash
git restore --staged README.md   # 改动仍在工作区
# 旧写法：git reset HEAD README.md
```

**（3）修改最近一次提交（未 push）**

```bash
git commit --amend -m "feat: 更准确的说明"
git add forgotten.js && git commit --amend --no-edit
```

提交哈希会改变。如果已经推送，需要 `git push --force-with-lease`，且确认没有其他人基于该提交工作。

**（4）reset 的三种模式**

```bash
git reset --soft HEAD~1    # 撤销提交；改动保留在暂存区（想重新提交或合并提交时用）
git reset --mixed HEAD~1   # 默认；撤销提交和暂存，改动保留在工作区
git reset --hard HEAD~1    # 撤销提交、暂存并丢弃工作区改动（危险）
```

- `HEAD~1` 表示上一个提交，`HEAD~3` 表示往前三个；也可以写具体哈希 `git reset --hard a1b2c3d`。
- `git reset --hard origin/main`：丢弃本地所有提交和修改，强制与远程 `main` 一致（确认本地没有要保留的东西）。
- `--hard` 只影响已跟踪文件，未跟踪文件需另行处理。

**（5）revert：安全地撤销已推送的提交**

```bash
git revert a1b2c3d               # 生成一个新提交，内容与 a1b2c3d 相反
git revert HEAD                  # 撤销最近一次提交
git revert --no-commit a1b2c3d e4f5g6h   # 连续撤销多个但不自动提交，最后统一 commit
git push
```

revert 不改写历史，适合共享分支。撤销合并提交需指定主线父提交：`git revert -m 1 <merge-commit>`。

**（6）reflog：误操作后的后悔药**

Git 会在本地记录 HEAD 的移动，默认保留约 90 天：

```bash
git reflog
# a1b2c3d HEAD@{0}: reset: moving to HEAD~1
# e4f5g6h HEAD@{1}: commit: feat: 重要功能

git reset --hard HEAD@{1}        # 回到 reset 之前
# 更安全：基于旧提交新建分支
git switch -c rescue e4f5g6h
```

reflog 是本地记录，不能恢复从未提交过的内容，也不在远程服务器上。

**（7）恢复被删除的分支**

```bash
git reflog                       # 找到被删分支最后一次提交的哈希
git switch -c feature/login e4f5g6h
```

前提是该提交仍存在于 reflog 中（本地删除通常可以恢复；远程删除需看 GitHub 是否还能找到对应提交）。

**（8）提交到了错误的分支（尚未推送）**

假设本应在 `feature/login` 开发，却提交到了 `main`：

```bash
git branch feature/login         # 在当前提交处创建正确分支，保留提交
git switch main
git reset --hard HEAD~1          # main 回退到提交前
git switch feature/login         # 继续在正确分支开发
```

**（9）清理未跟踪文件**

```bash
git clean -n                     # 预览将被删除的文件（dry-run）
git clean -nd                    # 包含目录
git clean -fd                    # 确认无误后真正删除未跟踪文件和目录
git clean -fdx                   # 连同 .gitignore 忽略的文件一起删（极度危险，如 node_modules、.env）
```

### 11.3 安全建议

- 执行 `reset --hard`、`clean -fd`、`push --force-with-lease` 前先用 `git status` 和 `git stash` 确认。
- 不确定时先建一个备份分支：`git branch backup-before-reset`。
- 已推送的公共历史优先用 `revert`，不要强推。

---

## 12. Stash、标签与 Release

### 12.1 暂存工作现场（git stash）

需要临时切分支修 Bug，但当前改动还没完成不想提交时：

```bash
git stash push -m "wip: 登录页做到一半"    # 保存已跟踪文件的修改
git stash push -u -m "wip: 含新文件"       # -u 包含未跟踪文件
git stash push -m "只保存某文件" -- src/login.js
git stash list                            # 查看列表：stash@{0} 是最近的
git stash show -p stash@{0}               # 查看具体内容
git stash pop                             # 恢复最近一次并删除该记录
git stash apply stash@{0}                 # 恢复但不删除记录
git stash drop stash@{0}                  # 删除指定记录
git stash clear                           # 清空所有记录（谨慎）
git stash branch feature/fix stash@{0}    # 基于某次 stash 新建分支并恢复
```

- stash 只保存在本地，不会推送，也不按分支隔离。
- `pop` 时如与当前代码冲突，需解决冲突后手动 `drop`。
- 长期未完成的工作应提交到功能分支，而不是一直放在 stash。

### 12.2 标签（git tag）

标签是指向某个提交的固定标记，通常用于版本发布。

```bash
git tag -a v1.0.0 -m "发布 1.0.0：新增登录与导出"   # 附注标签（推荐）
git tag v1.0.0-beta                                # 轻量标签（仅指针）
git tag                                            # 列出标签
git tag -l "v1.*"                                  # 按模式筛选
git show v1.0.0                                    # 查看标签信息
git push origin v1.0.0                             # 推送单个标签
git push --tags                                    # 推送所有未推送标签
git tag -d v1.0.0                                  # 删除本地标签
git push origin --delete v1.0.0                    # 删除远程标签
```

给历史提交补打标签：`git tag -a v1.0.0 a1b2c3d -m "..."`。发布版本应使用语义化版本号 `MAJOR.MINOR.PATCH`（主版本.次版本.修订号）。

### 12.3 GitHub Releases

在仓库页面 **Releases → Draft a new release**：

- 选择或新建标签（如 `v1.0.0`）；
- 填写标题和发布说明（可点 Generate release notes 自动生成）；
- 上传编译好的二进制文件、压缩包等附件；
- 勾选 pre-release 表示预发布；发布后不会自动包含源码压缩包以外的构建产物。

```bash
gh release create v1.0.0 --generate-notes ./dist/app.zip
```

---

## 13. GitHub 进阶功能

### 13.1 Issues 与项目管理

- **Issue**：任务、Bug、需求、讨论的记录。标题写清楚，正文附复现步骤、期望行为、实际行为、环境版本。
- **Labels**：如 `bug`、`enhancement`、`documentation`、`good first issue`。
- **Assignees**：负责人；**Milestone**：里程碑/版本。
- **Projects**：看板（Todo / In Progress / Done），可自动关联 Issue 和 PR。
- **Discussions**：问答、公告等社区讨论。
- 提交信息或 PR 描述写 `Closes #12`，合并后自动关闭 Issue；`Refs #12` 只引用不关闭。

### 13.2 GitHub Actions（CI/CD 入门）

在仓库根目录创建 `.github/workflows/ci.yml`，每次 push 或 PR 自动运行测试：

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: npm

      - name: Install dependencies
        run: npm ci

      - name: Run tests
        run: npm test
```

- 在仓库 **Actions** 标签页查看运行日志。
- 密钥放在 **Settings → Secrets and variables → Actions**，在 YAML 中用 `${{ secrets.MY_TOKEN }}` 引用，切勿硬编码。
- 给工作流设置最小权限（如 `permissions: contents: read`）。
- 第三方 Action 建议锁定到具体版本或提交哈希。
- 上述 Action 版本号会更新，使用前可在 GitHub Marketplace 确认最新稳定版本。

### 13.3 GitHub Pages（静态站点）

- 在 **Settings → Pages** 选择部署来源：某分支的 `/docs` 目录或根目录，或 GitHub Actions。
- 部署后可通过 `https://<用户名>.github.io/<仓库名>/` 访问。
- 常见做法：用 Actions 构建 Vite、Vue、React 等站点并发布到 Pages。

### 13.4 仓库协作配置

- **About**：仓库描述、官网链接、Topics 标签。
- **README.md**：项目介绍、安装、使用、贡献指南、许可证。
- **LICENSE**：开源许可证（MIT、Apache-2.0 等）。
- **CONTRIBUTING.md**：贡献流程与规范。
- **CODEOWNERS**：按路径自动指定审查人，如 `.github/CODEOWNERS` 中写 `/frontend/ @your-team`。
- **PR 模板**：`.github/pull_request_template.md`；Issue 模板放在 `.github/ISSUE_TEMPLATE/`。
- **CODE_OF_CONDUCT.md**：社区行为准则。

### 13.5 分支保护（Rules / Branch protection）

在 **Settings → Branches / Rules** 为 `main` 设置规则：

- 禁止直接推送，必须通过 PR；
- 要求至少 1 个批准审查，新提交后自动失效旧批准；
- 要求状态检查（CI）通过、对话已解决；
- 要求线性历史或签名提交；
- 禁止强制推送和删除分支；
- 可设置仅管理员可绕过。

### 13.6 安全清单

- 开启 2FA，定期检查 **Settings → Sessions** 和 **SSH keys**。
- 使用细粒度、最小权限、会过期的 Token，不提交 Token、私钥、`.env`、数据库密码。
- 可为提交配置 GPG/SSH 签名并在 GitHub 显示 Verified。
- 开启 **Dependabot alerts** 和 **Dependabot security updates** 自动升级有漏洞的依赖。
- 开启 **Secret scanning** 与 **Push protection**，阻止推送疑似密钥。
- **密钥已泄露的处理**：① 立即撤销/轮换密钥；② 从当前代码删除；③ 用 `git filter-repo` 或 BFG 清理整个历史并强推；④ 通知协作者重新克隆；⑤ 若仓库公开且已被 Fork/缓存，视为永久泄露，轮换才是根本。
- 大文件：GitHub 拒绝推送超过 100 MB 的单文件，超过 50 MB 会警告。构建产物、数据集不要进仓库；确需版本化的大文件用 Git LFS：

```bash
git lfs install
git lfs track "*.psd"
git add .gitattributes
git add .gitattributes design.psd && git commit -m "chore: 用 LFS 管理设计稿"
```

### 13.7 GitHub Copilot 与其他

- **Copilot**：代码补全、聊天、代码审查辅助（部分功能需订阅；学生和开源维护者可申请免费）。
- **GitHub Sponsors**：赞助开源作者。
- **Packages**：托管 npm、Docker 等包。
- **Wiki**：项目文档。
- **Insights**：提交活跃度、贡献者、流量统计。

---

## 14. 常见问题排查

| 现象/报错 | 原因 | 解决 |
|---|---|---|
| `fatal: not a git repository` | 当前目录不是 Git 仓库或其子目录 | `cd` 到仓库目录，或 `git init` |
| `Author identity unknown` | 未配置用户名/邮箱 | 执行第 2.2 节配置 |
| `fatal: The current branch main has no upstream branch` | 新分支没有上游 | `git push -u origin main` |
| `src refspec main does not match any` | 还没有任何提交，或分支名不是 main（可能是 master） | 先 `git commit`；用 `git branch` 确认分支名 |
| `Support for password authentication was removed` | HTTPS 用了账号密码 | 改用 PAT 或 SSH |
| `Permission denied (publickey)` | SSH 公钥未配置或密钥不对 | `ssh -vT git@github.com` 排查，重新添加公钥 |
| `Updates were rejected ... fetch first` / `non-fast-forward` | 远程有你没有的提交 | `git pull --rebase origin <分支>` 后 `git push` |
| `Need to specify how to reconcile divergent branches` | 本地和远程分叉，未配置 pull 策略 | `git pull --rebase`，或配置 `pull.rebase` |
| `refusing to merge unrelated histories` | 两个没有共同祖先的历史（如本地 init 后又 pull 带 README 的仓库） | 确认要合并后 `git pull origin main --allow-unrelated-histories`；更推荐重新克隆或空仓库初始化 |
| `Your local changes would be overwritten by merge` | 工作区有未提交修改会被覆盖 | 先 `git stash` 或 `git commit`，再合并 |
| `error: You have not concluded your merge` | 上次合并冲突未完成 | 解决冲突后 `git add` + `git commit`，或 `git merge --abort` |
| `CONFLICT (content)` | 合并/变基冲突 | 见第 6.3 节；rebase 用 `git rebase --continue` |
| `warning: LF will be replaced by CRLF` | 换行符转换提示 | 配置 `core.autocrlf` 并用 `.gitattributes` 统一 |
| `detached HEAD` | 检出了某个提交或标签而不是分支 | 想保留提交：`git switch -c rescue`；否则 `git switch main` |
| `fatal: A branch named 'xxx' already exists` | 分支已存在 | `git switch xxx` 切换；或换个分支名 |
| `error: The following untracked working tree files would be overwritten by checkout` | 目标分支有同名未跟踪文件 | 备份/删除/重命名该文件后再切换 |
| 推送提示文件超过 100 MB | GitHub 大小限制 | 从历史移除大文件（filter-repo）或使用 LFS，见 13.6 |
| 提交作者显示不对 | 该仓库或全局配置了别的身份 | `git config --local user.email ...`；过去提交需 amend 或 filter-repo 重写 |
| 修改文件名大小写后 Git 无变化 | Windows/macOS 文件系统不区分大小写 | `git mv --force README.md readme.md` 或经临时文件名两步重命名 |
| 每次 push 都要输入密码 | 未启用凭据助手 | 配置 Git Credential Manager 或改用 SSH |
| `git pull` 后出现多余合并提交 | 默认 pull 是 merge | 设置 `pull.rebase true` 或使用 `git pull --rebase` |

**排查通用思路**：先 `git status` 看当前状态和 Git 给出的提示；再 `git log --oneline --graph --all --decorate` 看历史；不确定时用 `git reflog` 找回；遇到报错先复制报错信息搜索，不要盲目 `--force` 或 `--hard`。

---

## 15. 最佳实践、命令速查与术语表

### 15.1 最佳实践清单

**提交**

- 一个提交只做一件事，保持原子性；小步提交、频繁推送功能分支。
- 提交说明写“为什么”和“做了什么”，用 Conventional Commits 规范。
- 提交前检查 `git status`、`git diff --staged`，不提交无关文件、调试代码、密钥、大文件。
- 一次提交应能通过测试（至少不破坏构建）。

**分支**

- `main` 永远可发布，通过 PR 合入，不直接在主干开发。
- 分支名带类型和简短描述；功能分支短生命周期，及时同步主干。
- 合并后删除功能分支。

**协作**

- 推送前先拉取；共享分支不改写历史，不 `push --force`。
- PR 小而聚焦，写清背景、改动、测试、关联 Issue；认真对待审查意见。
- 用分支保护 + CI + 至少一名审查者保障主干质量。
- 定期 `git fetch --prune`，保持本地引用干净。

**安全**

- 最小权限 Token、SSH 密钥设口令、开启 2FA、开启 Secret scanning。
- 密钥只放在环境变量或 GitHub Secrets 中。

### 15.2 命令速查表

```bash
# ---------- 配置 ----------
git config --global user.name "Name"
git config --global user.email "you@example.com"
git config --list --show-origin

# ---------- 创建与克隆 ----------
git init -b main
git clone <url>
git clone -b <branch> --single-branch <url>

# ---------- 日常 ----------
git status -sb
git diff
git diff --staged
git add <file> | git add . | git add -p
git commit -m "message"
git commit --amend --no-edit
git log --oneline --graph --decorate --all
git show <commit>
git blame <file>

# ---------- 分支 ----------
git branch -vv
git switch <branch>
git switch -c <new-branch>
git branch -d <branch>
git branch -D <branch>
git branch -m <old> <new>
git push -u origin <branch>
git push origin --delete <branch>
git fetch --prune

# ---------- 远程 ----------
git remote -v
git remote add origin <url>
git remote set-url origin <url>
git fetch origin
git pull --rebase
git push
git push --force-with-lease

# ---------- 合并与整理 ----------
git merge <branch>
git merge --abort
git merge --squash <branch>
git rebase <branch>
git rebase -i HEAD~3
git rebase --continue | --skip | --abort
git cherry-pick <commit>

# ---------- 撤销 ----------
git restore <file>
git restore --staged <file>
git restore --source=<commit> -- <file>
git reset --soft HEAD~1
git reset --hard HEAD~1
git revert <commit>
git reflog
git clean -nd | git clean -fd

# ---------- 暂存与标签 ----------
git stash push -u -m "msg"
git stash list | pop | apply | drop
git tag -a v1.0.0 -m "msg"
git push origin v1.0.0
```

### 15.3 术语表

| 术语 | 解释 |
|---|---|
| Repository（仓库） | 包含项目文件和历史记录的存储库 |
| Commit（提交） | 一次快照，有唯一哈希、作者、时间、说明 |
| Branch（分支） | 指向提交的可移动指针，用于并行开发 |
| HEAD | 当前所在分支/提交的指针 |
| main / master | 默认主分支名；GitHub 新仓库默认为 main |
| origin | 远程仓库的默认本地别名 |
| upstream | 上游远程仓库（Fork 场景常指原仓库），或本地分支跟踪的远程分支 |
| Index / Stage（暂存区） | 下一次提交的内容集合 |
| Working Tree（工作区） | 当前检出的可编辑文件 |
| Remote-tracking branch | 如 `origin/main`，记录上次 fetch 时远程分支的位置 |
| Fast-forward | 无需合并提交的直接前移 |
| Merge commit | 有两个父提交的合并提交 |
| Conflict（冲突） | 无法自动合并、需人工选择的情况 |
| Rebase（变基） | 把提交重放到另一基线上，重写提交哈希 |
| Cherry-pick | 挑选某个提交应用到当前分支 |
| Stash | 临时保存未提交改动的栈 |
| Tag（标签） | 指向某提交的版本标记，如 `v1.0.0` |
| Fork | 在 GitHub 上复制他人仓库到自己账号下 |
| Pull Request（PR） | 请求合并分支的协作机制，含审查、讨论、检查 |
| Issue | 任务、Bug、需求跟踪单 |
| Release | 基于标签发布的版本，可附构建产物和说明 |
| CI/CD | 持续集成/持续交付，如 GitHub Actions |
| Protected branch | 受保护分支，限制直接推送、强推、删除等 |

### 15.4 推荐学习路径

1. **第 1 周**：配置身份和 SSH → 创建仓库 → `status/add/commit/log` → 熟悉 `.gitignore`。
2. **第 2 周**：分支创建、切换、推送 → 在 GitHub 上开第一个 PR → 练习解决一次冲突。
3. **第 3 周**：`fetch/pull --rebase` → 交互式变基整理提交 → 掌握 `restore/reset/revert/reflog`。
4. **持续**：Fork 一个开源项目提 PR → 给仓库配置 Actions 和分支保护 → 学习 Conventional Commits、代码审查和发布流程。

**实践建议**：在自己的练习仓库里刻意制造冲突、误删分支、提交错文件，再用本教程的方法恢复。Git 的安全性来自“几乎所有本地操作都可以用 reflog 找回”，前提是不要在不理解的情况下使用 `--hard` 和 `--force`。
