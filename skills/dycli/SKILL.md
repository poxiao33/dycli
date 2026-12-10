---
name: dycli
description: 通过独立命令行工具 `dycli` 完成抖音全站搜索、推荐流浏览、点赞/收藏/评论/回复评论/弹幕等视频互动、作品上传投稿（视频与图文、自主声明与二次验证）、作品权限/置顶/删除管理、合集管理、数据分析与热点趋势查询、私信收发、用户关系管理、直播与商品查询（共 151 条命令）。当用户提出搜索或浏览抖音内容、互动评论、上传发布作品、管理作品/合集、查看数据与热点趋势、读写抖音私信或管理账号等需求时，先阅读此 Skill 并直接调用 `dycli` 命令。
---

# 抖音 CLI（`dycli`）Agent Skill

本 Skill 用于指导 AI 助手调用独立命令行工具 **`dycli`**（默认安装于 `~/.local/bin/dycli/dycli.exe` 并已加入用户 `PATH`）。所有命令均向 `stdout` 输出单行标准 JSON。

## 1. 启动前快速检查

1. 若当前终端找不到 `dycli`，可使用绝对路径：`~/.local/bin/dycli/dycli.exe`（Windows 下为 `%USERPROFILE%\.local\bin\dycli\dycli.exe`）。
2. 执行需要登录的命令前，先检查当前登录状态：
   ```bash
   dycli auth status
   ```
   - 若 `data.logged_in` 为 `false`，发起**自动刷新扫码登录**（默认开启自动刷新，不自动弹出浏览器；扫码成功自动结束、默认 10 分钟自动超时结束、也可随时主动取消，完整用法见 [认证与安全指引](references/auth_and_safety.md)）：
     1. 后台启动 `dycli auth login-qr`（如客户端可直接引用指定路径的 HTML 文件，可加 `--widget-html <path>`）；
     2. 二维码就绪后，`dycli` 会自动生成完整的动态卡片 HTML 文件，并输出 `DYCLI_QR_READY {...}`（含 `card_html_path`、`page_url`、`cancel_url`）；
     3. **不要手动编写或拼接卡片 HTML**：
        - **支持内嵌 HTML 卡片的客户端**：直接读取 `card_html_path` 的全部内容原样展示/嵌入，并顺手附上 `page_url` 备用；
        - **不支持内嵌 HTML 的客户端**：直接把 `page_url` 发给用户自行用浏览器打开，不要擅自弹窗；
     4. **结束方式**：扫码确认后会自动保存登录态并退出（返回 `status: "confirmed"`）；如需提前取消，执行 `dycli auth login-qr --cancel`（或由用户点击页面中的「结束会话」按钮）。

## 2. 输出格式与退出码

- **成功**：`{"ok": true, "command": "...", "data": ...}`（退出码 `0`）
- **失败**：`{"ok": false, "command": "...", "error_code": "...", "message": "...", "details": ...}`
  - 退出码 `1`：业务、网络或文件错误
  - 退出码 `2`：命令行参数错误
  - 退出码 `3`：未登录或登录失效（`NOT_LOGGED_IN`）→ 引导重新执行 `dycli auth login-qr` 或 `dycli auth import-cookies`
  - 退出码 `4`：需要安全二次验证（`NEEDS_VERIFICATION`）→ 按提示执行 `dycli auth verify-qr` 或 `dycli auth verify-sms`
  - 退出码 `5`：触发访问限制（`BLOCKED`）→ 降低频率、稍后重试或切换网络/代理

## 3. 写操作安全护栏（必须遵守）

以下外部可见或不可逆操作，**执行前必须先向用户确认**（用户在当前轮次已明确指令执行的除外）：

- **公开发布作品**：`dycli publish video` / `dycli publish images` 测试时请默认加 `--visibility private`；正式发布前先执行 `--dry-run` 确认本地文件、标题与话题无误。
- **删除作品 / 合集**：`dycli creator work-delete`、`dycli mix delete`（不可逆）。
- **对外互动与社交写操作**：发送私信（`im send-text` / `im share-video`）、发评论/回复/弹幕（`video comment` / `video reply` / `video send-danmaku`）、取消关注（`user unfollow`）、批量取消点赞（`video batch-unlike`）。
- **保护用户隐私**：不要把本地会话凭证、Cookie、私信原文或用户未要求展示的私密内容随意输出到对话中。

## 4. 命令分组指引（按需查阅）

随时可通过 `dycli capabilities` 查看全部 151 条命令，或通过 `dycli schema --group <分组>`、`dycli <分组> <命令> --help` 查询精确参数：

| 使用场景 | 命令分组 | 详细用法 |
|---|---|---|
| 登录、多账号（`--account`）、代理、安全二次验证 | `auth` (17) | [references/auth_and_safety.md](references/auth_and_safety.md) |
| 发视频、发图文、自主声明、查话题/热点/地点/配乐、作品管理、合集管理 | `publish` (12), `creator` (7), `mix` (6) | [references/publishing_and_creator.md](references/publishing_and_creator.md) |
| 创作者数据总览/粉丝/热作/诊断/收益、巨量算数热点/趋势/人群画像/报告 | `analytics` (6), `index` (13) | [references/analytics_and_index.md](references/analytics_and_index.md) |
| 抖音私信、推荐流、搜索、视频互动、用户资料、直播、电商查询 | `im` (16), `feed` (6), `search` (5), `video` (20), `user` (28), `live` (6), `ecom` (7) | [references/im_and_social.md](references/im_and_social.md) |

## 5. 常用全局参数

全局参数写在子命令之前，例如 `dycli --account work --pretty creator works`：

- `--pretty`：格式化缩进输出 JSON
- `--raw`：返回完整原始数据字段
- `--account <名称>`（或环境变量 `DYCLI_ACCOUNT`）：切换独立账号槽位
- `--proxy <地址>`（或 `DYCLI_PROXY`）：临时指定代理（支持 `http://`、`socks5://`、`socks5h://`）
- `--timeout <秒>`：设置单次请求超时时间
