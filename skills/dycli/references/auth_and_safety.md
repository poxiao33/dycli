# 登录、多账号与安全二次验证用法 (`auth`)

## 1. 扫码登录与二维码二次验证（默认自动刷新，不弹浏览器）

`dycli auth login-qr` 与 `dycli auth verify-qr` 默认开启二维码自动刷新模式：

- **扫码成功自动结束**：用户在手机确认后自动保存登录态（或完成验证）并退出（退出码 `0`）；
- **10 分钟自动超时结束**：默认最长等待 10 分钟（可通过 `--timeout <秒>` 调整），超时后自动结束；
- **随时主动结束**：执行 `dycli auth login-qr --cancel`（多账号加 `--account <名称>`，二次验证用 `dycli auth verify-qr --cancel`），或由用户直接点击卡片上的「结束会话」按钮即可立即关闭。

> 除非用户明确要求，不要传入 `--open` 自动打开浏览器窗口。

### 推荐调用步骤

1. **后台启动扫码**：
   ```bash
   # 默认账号登录（若需同步写入指定 HTML 文件，可加 --widget-html <目标路径>）
   dycli auth login-qr --widget-html "<artifact_dir>/douyin_qr_card.html"

   # 独立多账号登录（例如 studio）
   dycli --account studio auth login-qr --widget-html "<artifact_dir>/douyin_qr_card.html"

   # 安全二次验证（遇到退出码 4 / NEEDS_VERIFICATION 时）
   dycli auth verify-qr --widget-html "<artifact_dir>/douyin_verify_qr_card.html"
   ```
2. **获取就绪信息**：二维码就绪后，`dycli` 会自动生成可直接展示的完整 HTML 动态卡片，并在输出中返回 `DYCLI_QR_READY {...}`（包含 `card_html_path`、`page_url`、`cancel_url`、`timeout_s` 等字段）。
3. **展示给用户（不要手动编写或拼接 HTML）**：
   - **支持内嵌 HTML 卡片的客户端**：直接读取 `card_html_path` 文件原文，原样保存并内嵌展示，同时在正文中附上 `page_url` 作为浏览器备用链接；
   - **不支持内嵌 HTML 的客户端**：直接将 `page_url` 发给用户，由用户自行在浏览器中打开扫码。
4. **提前结束扫码（如需取消）**：
   ```bash
   dycli auth login-qr --cancel
   dycli --account studio auth login-qr --cancel
   dycli auth verify-qr --cancel
   ```

## 2. 其他常用账号命令

```bash
# 查看当前登录状态
dycli auth status

# 单次静态拉码（仅脚本兼容需要时使用）
dycli auth login-qr --no-live --no-ascii
dycli auth login-poll <TOKEN> --trace-id <TRACE_ID> --verify-portrait <PORTRAIT> --timeout 120

# 从文件导入浏览器 Cookie（免扫码）
dycli auth import-cookies --file cookies.txt

# 多账号管理与代理绑定
dycli auth accounts
dycli --account work auth login-qr
dycli --account work auth set-proxy http://127.0.0.1:7890

# 退出登录（清除本地登录状态）
dycli auth logout
```

## 3. 安全二次验证（退出码 `4` / `NEEDS_VERIFICATION`）

当互动操作或创作者发布作品返回 `NEEDS_VERIFICATION` 时，可按以下方式完成验证（系统会自动识别当前需要验证的场景，也可通过 `--creator` 或 `--web` 手动指定）：

```bash
# 查看本次支持的验证方式
dycli auth verify-decision

# 方式 A：扫码验证（推荐，二维码自动刷新）
dycli auth verify-qr

# 方式 B：手机短信验证
dycli auth verify-sms
dycli auth verify-sms-code <6位验证码>
```

- **视频/图文发布免重传续发**：如果在 `dycli publish video` 或 `dycli publish images` 时触发二次验证，返回的错误详情 `details.uploaded_media` 中会给出已上传好的素材信息。完成 `dycli auth verify-qr`（或短信验证）后，直接续发即可，无需重新上传：
  ```bash
  # 视频续发
  dycli publish video --video-id <VIDEO_ID> --poster-uri <POSTER_URI> --title "..." --text "..." --declare aigc

  # 图文续发
  dycli publish images --uploaded-images '<IMAGES_JSON>' --creation-id <CREATION_ID> --title "..." --text "..." --declare aigc
  ```

## 4. 常见提示处理

- `NOT_LOGGED_IN`（退出码 `3`）：当前未登录或登录已过期 → 重新执行 `dycli auth login-qr` 或 `dycli auth import-cookies`。
- **手机端安全确认提示**：若卡片提示前往抖音 App 完成安全验证，用户在手机完成确认后点击卡片中的「立即换新二维码」即可继续扫码，无需重启命令。
- **网络异常**：请检查本机网络连接或代理配置后重试。
