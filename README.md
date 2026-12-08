# 投资研究与复盘

个人投资研究与复盘博客，使用 Jekyll 构建并通过 GitHub Pages 自动部署。

网站首页：<https://chongchong19901111-design.github.io/Investment-Review/>

## 发布新文章

1. 在 `articles/` 目录新建 Markdown 文件，建议文件名使用 `YYYY-MM-DD-title.md` 或 `YYYY-MM-title.md`。
2. 正文第一行使用一级标题，例如 `# 文章标题`。
3. 提交并推送到 `main` 分支，GitHub Actions 会自动构建并更新网站及文章目录。

默认情况下，文件名或标题含“复盘”、`review`、`monthly` 的文章归入“月度复盘”，其余归入“专题研究”。如需明确指定栏目，可为新文章添加可选的 YAML 头信息：

```yaml
---
title: 文章标题
date: 2026-12-08
category: research # monthly 或 research
description: 用于列表展示的一句话摘要
---
```

现有文章无需添加头信息，构建程序会自动识别标题和发布日期。每篇文章生成固定独立链接。

## 现有文章

1. [从一次完整周期中学到的事](articles/2026-11-investment-review.md) — 2026 年 11 月的投资经历、反思与后续计划。
