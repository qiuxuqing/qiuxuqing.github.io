# ICEBERG

按深度分层的个人站：水面之上公开，往下面是“浅层 / 中层 / 深层”，越深权限越高。内容可在网页后台直接编辑，不再改代码。

- 线上地址：https://qiuxuqing.github.io/
- 数据：Supabase（Auth + Postgres + RLS）

## 四层权限

| 层级 | 谁能看 | 说明 |
| --- | --- | --- |
| 水面之上（0m） | 所有人 | 公开文章与常用资源 |
| 浅层（−40m） | 注册用户 | 登录后可见的笔记与教程 |
| 中层（−120m） | 资深用户 | 站长手动授予 |
| 深层（−300m） | 管理员 | 站长本人，含后台 |

## 开通步骤（一次性）

1. https://supabase.com/dashboard 用 GitHub 登录 → New project（区域选 Singapore/Tokyo）
2. SQL Editor → 粘贴 `supabase-setup.sql` 全文 → Run
3. Authentication → Sign In / Providers → Email → 关掉 **Confirm email**
4. Project Settings → API：复制 **Project URL** 和 **anon public key**
5. 把两个值填进 `supa-config.js` 的 `window.SUPA`，提交

第一个注册的账号会自动成为管理员，之后可在“控制台 → 用户”里把别人提升为资深用户。

## 怎么发内容

登录管理员账号 → 顶部“控制台”：

- **文章**：标题、链接标识（slug）、层级、标签、正文（支持 Markdown 子集），保存即生效
- **资源**：名称、链接、图标、分类、层级
- **用户**：改角色

不接 Supabase 也能用，只是进入“本地演示模式”：账号与内容都存在当前浏览器，换设备不同步。演示管理员：`admin@iceberg.dev / admin123`。

## 文件

- `index.html` — 整站（单文件，含路由、权限门、编辑器、Markdown 渲染）
- `supa-config.js` — 后端连接参数（唯一需要改的配置）
- `supabase-setup.sql` — 建表与权限策略
