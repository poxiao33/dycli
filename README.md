# dycli

[![Platform](https://img.shields.io/badge/platform-Windows%20x86__64-0078D6)](#安装与升级)
[![Commands](https://img.shields.io/badge/commands-151-fe2c55)](#功能覆盖)
[![Agent Skill](https://img.shields.io/badge/AI%20Agent-Skill%20Ready-6366f1)](#配合-ai-agent-使用)
[![QQ Group](https://img.shields.io/badge/QQ%20%E4%BA%A4%E6%B5%81%E7%BE%A4-1106081425-12B7F5)](https://qm.qq.com/q/2i7uudcoNi)

**`dycli`** 是一款面向 **AI Agent 与个人开发者** 的抖音命令行工具。下载解压即用，所有命令统一输出结构化 JSON，方便在终端直接执行或接入各类 AI 助手自动化完成抖音日常操作。

> 本仓库仅提供独立可执行程序（见 [Releases](../../releases)）、一键安装脚本及 AI Agent Skill 使用说明。

---

## 交流群

欢迎加入 **dycli** QQ 交流群，反馈问题、交流使用技巧或获取版本更新通知：

- **点击加群**：[加入群聊【dycli】](https://qm.qq.com/q/2i7uudcoNi)
- **QQ 群号**：`1106081425`

<img src="assets/qq-group.jpg" alt="dycli QQ 交流群二维码" width="220" />

---

## 功能覆盖（共 151 条命令）

- **全站搜索与内容浏览**：全站综合搜索、搜索联想与推荐词、主页内搜索、喜欢列表内搜索；热搜榜、推荐流、精选流、关注流、朋友流。
- **视频互动**：查看视频详情与相关推荐、点赞与批量取消点赞、收藏与取消收藏、发表评论、回复评论、查看与发送弹幕、获取分享链接与二维码、播放记录查看。
- **作品投稿与发布**：上传并发布本地视频与图文、添加自主声明（AI 生成、个人观点、虚构演绎、营销推广、转载等）、设置封面/话题/地理位置/配乐/所属合集、定时发布、发布前干跑预览，以及触发二次验证后的免重传续发。
- **作品与合集管理**：查看与搜索作品列表、修改作品可见范围（公开/好友/仅自己可见）与下载权限、作品置顶与取消置顶、删除作品、查看通知；合集列表、详情、名称校验、创建、编辑与删除。
- **用户与关系管理**：查看个人与他人主页资料、作品/喜欢/收藏/收藏夹/合集/短剧/历史记录/稍后再看/预约列表；关注、取消关注、移除粉丝、隐私设置、通知与钱包账单查询。
- **私信沟通**：查看会话列表（单聊、群聊、陌生人等）、查看历史聊天记录与群成员、拉取新消息、发送文本消息与视频卡片、标记已读与查看未读数。
- **数据分析与趋势洞察**：账号核心数据总览、粉丝增长趋势与画像、热门作品排行、账号诊断、作品明细数据、收益概况；热点话题榜、热词榜、关键词指数趋势与解读、关联词、人群画像、行业类目分析与洞察报告。
- **直播与商品只读查询**：关注开播列表、直播间信息与批量开播状态、弹幕预览、开播权限查询；商品详情、规格、优惠券、地址与价格预览（仅只读查询，不支持下单支付）。
- **账号登录与安全**：自动刷新扫码登录（扫码完成或 10 分钟无操作自动结束，也可随时手动取消）、安全二次验证（扫码 / 短信）、Cookie 导入、多账号独立切换（`--account`）与代理配置。

---

## 安装与升级

### 方式一：Windows PowerShell 一键安装（推荐）

自动下载最新版本、校验完整性、安装到 `%USERPROFILE%\.local\bin\dycli` 并加入 `PATH`，同时自动安装 AI Agent Skill：

```powershell
irm https://raw.githubusercontent.com/poxiao33/dycli/main/install.ps1 | iex
```

如需指定版本或自定义安装目录：

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/poxiao33/dycli/main/install.ps1))) -Version v0.1.1 -InstallDir "$HOME\.local\bin\dycli"
```

### 方式二：手动下载安装

1. 前往 [Releases](../../releases) 下载最新 `dycli-v*-windows-x86_64.zip` 与 `SHA256SUMS.txt`。
2. （可选）核对文件校验值：
   ```powershell
   Get-FileHash .\dycli-v0.1.1-windows-x86_64.zip -Algorithm SHA256
   Get-Content .\SHA256SUMS.txt
   ```
3. 解压至任意目录（例如 `%USERPROFILE%\.local\bin\dycli\`），并将该目录加入用户 `PATH`。
4. 验证安装：
   ```powershell
   dycli capabilities
   ```

---

## 快速上手

```powershell
# 1. 查看当前登录状态
dycli auth status

# 2. 扫码登录（二维码自动刷新，扫码完成后自动保存并退出）
dycli auth login-qr

# 如需中途取消扫码：
dycli auth login-qr --cancel

# 3. 热搜、全站搜索与热点趋势
dycli --pretty feed hot --count 10
dycli search general "AI 短剧" --count 10
dycli index hot-topics --count 10

# 4. 视频互动（点赞、收藏、评论、回复评论）
dycli video like <视频ID>
dycli video collect <视频ID>
dycli video comment <视频ID> "评论内容"
dycli video reply <视频ID> <评论ID> "回复内容"

# 5. 查询可选自主声明并预览投稿参数（不实际发布）
dycli publish declarations --item-type video
dycli publish video demo.mp4 --title "示例标题" --text "正文描述" --hashtag "AI" --declare aigc --visibility private --dry-run

# 6. 上传投稿视频或图文
dycli publish video demo.mp4 --title "示例标题" --text "正文描述" --hashtag "AI" --declare aigc --visibility private
dycli publish images p1.jpg p2.jpg --title "图文标题" --text "图文正文" --declare only_fun_new --visibility private

# 7. 若投稿时提示需要二次验证，完成验证后直接续发（无需重传视频）
dycli auth verify-qr
dycli publish video --video-id <VIDEO_ID> --poster-uri <POSTER_URI> --title "示例标题" --text "正文描述" --declare aigc --visibility private

# 8. 作品管理（列表、改权限、置顶、删除）
dycli creator works --status all --count 20
dycli creator work-update <作品ID> --visibility public
dycli creator work-pin <作品ID>
dycli creator work-delete <作品ID>

# 9. 多账号独立操作
dycli --account studio auth login-qr
dycli --account studio creator works --status all --count 20
```

---

## 配合 AI Agent 使用

本仓库附带标准 AI Agent Skill 目录 [`skills/dycli/`](skills/dycli/)：

- 使用上方 PowerShell 一键安装脚本时，会自动安装到 `~/.agents/skills/dycli/`；
- 手动接入时，将 `skills/dycli/` 复制到你使用的 AI 客户端 Skills 目录即可。接入后可直接用自然语言让 AI 完成搜索、互动、数据分析、作品管理与投稿发布。

---

## 命令分组速查

随时可通过 `dycli capabilities` 查看全部 151 条命令，或通过 `dycli <分组> <命令> --help`、`dycli schema --group <分组>` 查看参数详情：

| 命令分组 | 命令数 | 覆盖功能 |
| :--- | :---: | :--- |
| `root` | 2 | 查看全部命令列表与参数说明（`capabilities`、`schema`） |
| `auth` | 17 | 登录状态、自动刷新扫码登录与取消、Cookie 导入、扫码/短信二次验证、多账号管理、代理设置、退出登录 |
| `feed` | 6 | 热搜榜、推荐流、精选流、关注流、朋友流、标记已读 |
| `search` | 5 | 全站综合搜索、搜索联想、主页内搜索、喜欢列表内搜索、推荐词 |
| `video` | 20 | 视频详情、点赞/批量取消点赞、收藏/取消收藏、评论与回复评论、弹幕读写、分享链接/二维码、播放历史、相关推荐 |
| `user` | 28 | 个人与他人主页、作品/喜欢/收藏/收藏夹/合集/短剧/历史/稍后再看/预约、关注/取关/移除粉丝、隐私设置、通知与钱包账单 |
| `im` | 16 | 私信会话列表、发送文字与视频卡片、单聊/群聊、历史消息、新消息拉取、已读与未读数 |
| `publish` | 12 | 视频与图文上传投稿、自主声明查询与设置、干跑预览、免重传续发、话题/热点/地点/@联系人/配乐/草稿查询 |
| `creator` | 7 | 创作者资料、作品列表与搜索、修改可见性与下载权限、作品置顶、删除作品、通知 |
| `mix` | 6 | 合集列表、详情、作品列表、名称校验、创建与更新、删除 |
| `analytics` | 6 | 账号核心数据总览、粉丝增长与画像、热门作品排行、账号诊断、作品明细、收益概况 |
| `index` | 13 | 热点话题、热词、联想、多词趋势与解读、关联词、人群画像、行业类目分析、洞察报告 |
| `live` | 6 | 关注开播列表、直播间信息、批量开播状态、弹幕预览、开播权限查询 |
| `ecom` | 7 | 商品详情、图文介绍、规格、优惠券、地址与价格只读预览（不支持下单支付） |

---

## 输出格式与常用退出码

所有命令均输出标准 JSON（加 `--pretty` 可格式化排版）：

- **成功**：`{"ok":true,"command":"...","data":...}`
- **失败**：`{"ok":false,"command":"...","error_code":"...","message":"...","details":...}`

| 退出码 | 说明 |
| :---: | :--- |
| `0` | 执行成功 |
| `1` | 操作或网络错误 |
| `2` | 命令参数错误 |
| `3` | 未登录或登录已失效（重新执行 `dycli auth login-qr`） |
| `4` | 需要安全二次验证（执行 `dycli auth verify-qr` 或 `dycli auth verify-sms`） |
| `5` | 触发平台访问限制（稍后重试或切换网络/代理） |

---

## 隐私与使用说明

- 所有登录状态与账号配置仅保存在本机 `~/.dycli/` 目录中，不会上传至任何第三方服务器。
- 本工具仅供个人学习、内容创作提效及经授权的账号管理使用，请遵守相关平台服务协议及法律法规。
- 本软件以免费闭源成品形式提供，使用条款见 [LICENSE](LICENSE)。
