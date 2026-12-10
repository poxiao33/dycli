# 作品发布、创作者管理与合集用法 (`publish` / `creator` / `mix`)

## 1. 图文发布（`publish images`）

```bash
# 干跑预览（校验本地图片、标题与话题，不实际发布）
dycli publish images img1.jpg img2.jpg \
  --title "标题" \
  --text "正文描述" \
  --hashtag "热点话题1" --hashtag "话题2" \
  --visibility private --dry-run

# 正式发布（visibility 可选 public | private | friends，可用 --declare 添加自主声明，--mix-id 关联合集）
dycli publish images img1.jpg img2.jpg \
  --title "标题" \
  --text "正文描述" \
  --hashtag "热点话题1" --hashtag "话题2" \
  --mix-id <MIX_ID> \
  --declare aigc \
  --visibility private

# 若发布时触发安全二次验证（退出码 4），先完成验证，再用返回的 images / creation_id 直接续发，无需重传图片：
dycli publish images --uploaded-images '[{"uri":"...","width":1080,"height":1440}]' --creation-id <CREATION_ID> \
  --title "标题" --text "正文描述" --declare aigc --visibility private
```

## 2. 视频发布（`publish video`）

```bash
# 干跑预览（含自主声明）
dycli publish video demo.mp4 --title "标题" --text "描述" --hashtag "话题" --declare aigc --visibility private --dry-run

# 正式上传并发布
dycli publish video demo.mp4 \
  --title "标题" \
  --text "描述" \
  --hashtag "话题" \
  --cover cover.jpg \
  --poi-id <POI_ID> --poi-name <POI_NAME> \
  --music-id <MUSIC_ID> \
  --mix-id <MIX_ID> \
  --declare aigc \
  --visibility private

# 若发布时触发安全二次验证（退出码 4），先执行 dycli auth verify-qr，再用返回的 video_id / poster_uri 直接续发：
dycli publish video --video-id <VIDEO_ID> --poster-uri <POSTER_URI> \
  --title "标题" --text "描述" --declare aigc --visibility private
```

### 自主声明（`--declare`）用法

视频与图文发布均支持添加创作者自主声明，可先查询最新可选声明列表：

```bash
dycli publish declarations --item-type video   # 或 --item-type image
```

常用声明参数（支持英文值或中文别名）：
- `--declare aigc`（别名：`ai`、`内容由AI生成`）→ 内容由AI生成
- `--declare personal_opinion`（别名：`个人观点`）→ 内容为个人观点或见解
- `--declare only_fun_new`（别名：`虚构演绎`）→ 虚构演绎，仅供娱乐
- `--declare marketing`（别名：`营销推广`）→ 内容含营销推广信息
- `--declare repost --declare-source outside`（站外转载）或 `--declare repost --declare-source douyin --declare-from-item-id <原作品ID或链接>`（抖音站内转载）
- 拍摄地点/时间类声明可附加 `--declare-time`、`--declare-place`、`--declare-place-id`

也可单独上传素材：`dycli publish upload-video <文件>`、`dycli publish upload-image <文件>`。

## 3. 发布辅助查询（话题 / 热点 / 地点 / 配乐 / 草稿）

```bash
dycli publish declarations            # 查询可选自主声明列表
dycli publish hashtags "关键词"       # 搜索话题联想与热度
dycli publish hotspots                # 查看创作者推荐热点
dycli publish poi "北京故宫"          # 搜索地理位置
dycli publish mentions                # 查看最近可 @ 的联系人
dycli publish music-categories        # 查看配乐分类
dycli publish music "纯音乐"          # 搜索可用配乐
dycli publish draft                   # 查看创作者草稿
```

## 4. 创作者作品管理（`creator`）

```bash
dycli creator info
dycli creator works --status all --count 20        # status: all | published | review | private | rejected
dycli creator search-works "关键词"
dycli creator work-update <ITEM_ID> --visibility public   # 修改可见性或下载权限
dycli creator work-pin <ITEM_ID>                          # 置顶作品（加 --unpin 取消置顶）
dycli creator work-delete <ITEM_ID>                       # 永久删除作品（不可逆，执行前须先确认）
dycli creator notices
```

## 5. 合集管理（`mix`）

```bash
dycli mix list
dycli mix detail <MIX_ID>
dycli mix items <MIX_ID>
dycli mix check <ITEM_ID_1> <ITEM_ID_2>               # 检查作品是否可加入合集
dycli mix create "新合集名" --desc "简介" --cover-uri <COVER_URI> --item <ITEM_ID_1>
dycli mix delete <MIX_ID>
```
