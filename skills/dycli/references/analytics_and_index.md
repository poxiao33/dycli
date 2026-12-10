# 创作者数据分析与巨量算数用法 (`analytics` / `index`)

## 1. 创作者数据分析（`analytics`，需登录）

```bash
dycli analytics overview --days 7        # 账号核心数据总览（7/14/30 天）
dycli analytics fans --days 7            # 粉丝增长趋势与来源
dycli analytics top-works --days 7       # 近期热门作品排行
dycli analytics diagnosis --days 7       # 账号与内容诊断建议
dycli analytics works --days 7           # 作品明细数据表现
dycli analytics income                   # 创作者收益概况
```

## 2. 巨量算数（`index`）

```bash
# 查看可用日期范围
dycli index valid-dates

# 实时热点榜与飙升榜（适合选题参考）
dycli index hot-topics

# 热词榜与关键词联想
dycli index hot-words
dycli index suggest "故宫雪"

# 关键词综合指数趋势、指数解读、关联词与人群画像（支持 1-3 个词对比）
dycli index trend "故宫雪" --start 20261201 --end 20261208
dycli index interpret "故宫雪"
dycli index related "故宫雪"
dycli index portrait "故宫雪"

# 行业类目与热门内容分析
dycli index industries
dycli index category-keywords --industry-id <ID>
dycli index category-items --industry-id <ID>
dycli index category-duration --industry-id <ID>
dycli index reports                      # 查看巨量算数行业洞察报告
```

> 提示：每日零点附近（00:00–00:30）巨量算数数据更新期间偶发短暂不可用，稍后重试即可。
