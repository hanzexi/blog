# PaperMod 版本记录与升级方法

核查时间：2026-12-23（Asia/Shanghai）

上游仓库：<https://github.com/adityatelange/hugo-PaperMod>

## 一、核查结论

| 项目 | 更新前 | 更新后（当前） |
| --- | --- | --- |
| 上游提交 | `154d006e0182dfc7da38008323976b02e6bfab4a`（2026-05-10） | `2ede2cdb9cdbfffdf2419a40d238bc80dd87c227`（2026-12-20） |
| 与上游关系 | 旧版 master 快照，落后 27 个提交 | 与上游 master 最新提交逐文件一致 |
| 主题要求 | Hugo >= 0.146.0 | Hugo >= 0.158.0 |
| 本站 Hugo | 0.161.1 extended | 0.161.1 extended，满足要求 |

说明：

- 上游 Releases 里最新的正式版本仍是 2024-11-03 的 `v8.0`，没有 `v9.0.0` 标签；PaperMod 的新功能和修复持续进入 `master`，因此按上游默认分支的最新提交更新。
- 旧版文件与上游 `154d006e` 的源码归档核对一致，仅站点早先翻译的 `README.md` 与 `LICENSE` 有差异。
- 新版已恢复上游的 `LICENSE` 和官方 `README.md`，并删除了 `themes/` 下过时的源码压缩包，避免版本混淆。
- 站点自定义不写进主题目录：首页头像由 `layouts/_partials/home_info.html` 覆盖实现，样式在 `assets/css/extended/home-avatar.css`，升级主题不会覆盖它们。

## 二、这次更新带来的改进

从 `154d006e` 到 `2ede2cdb` 的 27 个上游提交主要包括：

- **兼容性**：移除 Hugo 0.158 的弃用调用，修复标准版 Hugo 的 WebP 图片处理。
- **性能**：样式表按语言只构建一次；文章目录、上下篇导航复用计算结果；封面图优先加载；Markdown 图片写入固有宽高；搜索索引不再等待 `window.load`；滚动监听使用逐帧节流。
- **搜索**：不再打包 Fuse.js，改用主题内置的轻量匹配器，支持子串、模糊纠错和更短的 50 ms 输入防抖，搜索脚本体积更小。
- **正确性与无障碍**：关键词改用 `.Keywords`；JSON-LD 保留代码与行内 HTML 文本；锚点跳转后焦点跟随；修复页脚空锚点默认行为；修复正文外带尺寸图片被拉伸的问题。

站点侧另行完成的优化：

- 显式配置 `zh-CN` 中文语言与 CJK 分词，使用 Hugo 0.158+ 的 `label` 键替代已弃用的 `languageName`；同时启用 `robots.txt`，补齐作者与站点描述。
- 启用主题新版 `params.search` 配置，索引包含标题、标签、摘要和正文（每篇最多 5000 字符），最多显示 10 条结果。
- 由头像生成完整的 favicon、Apple Touch Icon 与 Safari 固定标签图标，消除默认图标路径的 404。
- 首页头像移入 `assets/icons/`，配置中按 Hugo 资源路径写为 `icons/avatar.png`，生成 96×96 的优化资源并真正显示在欢迎卡片中。
- 删除没有任何模板引用的 `toc-sidebar.css`，改用主题原生目录并默认展开。
- 补齐首页、归档、搜索、标签和分类页的中文标题、描述与作者信息；搜索结果页设为 `noindex`，首页社交卡片标题与站点名称一致。
- 修复命令速查文章中破坏渲染的代码围栏、几处错别字和已经过期的部署/虚拟机说明，使其与当前仓库一致。

## 三、以后如何升级

1. 在 <https://github.com/adityatelange/hugo-PaperMod/commits/master> 查看最新提交，确认 `theme.toml` 的 `min_version` 不高于本站 Hugo 版本。
2. 下载该提交的源码归档，解压后将其中的主题文件整体替换到 `themes/PaperMod/`；不要保留旧版的 `fuse.basic.min.js` 等已删除文件。
3. 对照上游 `layouts/_partials/home_info.html` 检查本站的同名覆盖文件，只移植头像相关代码。
4. 运行 `hugo --gc --minify --panicOnWarning`，检查构建无警告，并验证首页头像、搜索、文章目录、代码复制与图标资源。
5. 更新本文件的提交号与核查日期。
