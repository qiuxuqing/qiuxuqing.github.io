# CYBER·ROOM

个人网站：千禧年 Y2K 风格的首页 + 博客 + 资源导航。单文件静态站，无框架、无构建、无后端。

- 线上地址：https://qiuxuqing.github.io/
- 入口文件：`index.html`

## 怎么改内容

所有内容都在 `index.html` 顶部的一个 `<script>` 里：

- `SITE`：名字、简介、位置、邮箱、社交链接、NOW 状态、技能条、时间线
- `POSTS`：文章数组。往最前面加一条对象就是最新文章（`slug / title / date / tags / excerpt / body`，`body` 支持 Markdown 子集）
- `RESOURCES`：资源库。每加一行就是一张卡片（`cat / ico / name / url / desc / host`）

改完提交到 `main` 分支，GitHub Pages 会自动重新发布（约 1 分钟）。

## 本地预览

双击 `index.html` 用浏览器打开即可，不依赖任何服务器。

## 说明

- 博客草稿、留言、访客计数都存在浏览器 localStorage 里，换设备不同步
- 字体走 `miaoda.feishu.cn` 镜像，加载失败会自动退回系统字体
