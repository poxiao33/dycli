# 私信、推荐流、搜索、互动、用户、直播与电商用法

## 1. 抖音私信（`im`，支持日常私信与 `--creator` 创作者私信）

```bash
# 查询类命令
dycli im conversations --count 20                  # 会话列表（加 --creator 查看创作者私信）
dycli im info <CONV_ID> --short-id <SHORT_ID>      # 会话详情
dycli im history <CONV_ID> --short-id <SHORT_ID>   # 历史聊天记录
dycli im poll                                      # 拉取最新消息
dycli im members <CONV_ID> --short-id <SHORT_ID>   # 查看群成员
dycli im read-status <CONV_ID> --short-id <SHORT_ID>
dycli im contacts                                  # 私信联系人列表
dycli im unread                                    # 未读消息数
dycli im groups                                    # 群聊列表

# 写入类命令（发送前请先向用户确认接收人与内容）
dycli im send-text <USER_ID_OR_CONV_ID> "消息正文"
dycli im send-text <CONV_ID> "创作者回复" --creator
dycli im share-video <USER_ID_OR_CONV_ID> <AWEME_ID>
dycli im mark-read <CONV_ID> --short-id <SHORT_ID> --read-index <INDEX>
```

## 2. 推荐流与搜索（`feed` / `search`）

```bash
dycli feed hot                       # 抖音热搜榜（免登录可用）
dycli feed recommend --count 10      # 首页推荐流
dycli feed jingxuan                  # 精选频道
dycli feed follow                    # 关注流
dycli feed friend                    # 朋友流

dycli search general "关键词" --count 10
dycli search sug "关键词"
dycli search suggest-words --aweme-id <AWEME_ID>
dycli search likes "关键词"          # 搜索自己点赞过的视频
```

## 3. 视频详情与互动（`video`）

```bash
# 查询
dycli video detail <AWEME_ID_OR_URL>
dycli video comments <AWEME_ID> --count 20
dycli video replies <AWEME_ID> <COMMENT_ID>
dycli video related <AWEME_ID>
dycli video danmaku <AWEME_ID> --duration <MS>

# 互动（点赞 / 收藏 / 评论 / 弹幕）
dycli video like <AWEME_ID>          # 另有 unlike / batch-unlike
dycli video collect <AWEME_ID>       # 另有 uncollect
dycli video comment <AWEME_ID> "评论内容"
dycli video reply <AWEME_ID> <COMMENT_ID> "回复内容"
dycli video send-danmaku <AWEME_ID> "弹幕" --offset-ms 5000
```

## 4. 用户资料、收藏夹与钱包（`user`）

```bash
dycli user me
dycli user profile <SEC_UID_OR_URL>
dycli user posts [SEC_UID]           # 省略 SEC_UID 查看自己作品
dycli user likes [SEC_UID]           # 喜欢列表
dycli user collections               # 收藏列表
dycli user collect-folders           # 收藏夹列表
dycli user following [SEC_UID]
dycli user followers [SEC_UID]
dycli user history
dycli user notices
dycli user wallet
dycli user wallet-bills
```

## 5. 直播与电商查询（`live` / `ecom`）

```bash
dycli live following
dycli live room <WEB_RID_OR_URL>
dycli live anchor-info
dycli ecom detail <PRODUCT_ID>
dycli ecom coupons <PRODUCT_ID>
dycli ecom addresses
```

> 任何命令的完整选项均可通过 `dycli <分组> <命令> --help` 或 `dycli schema --group <分组>` 查询。
