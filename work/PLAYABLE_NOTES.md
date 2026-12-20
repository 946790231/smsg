# 神魔三国 APK —— 单机增强版记录

## 第十轮（全卡牌技能审计与修复，2026-12-20）

- 全量数据：`gm_static.heroes` 1404 张卡（315 名武将）→ 92 个主动技能、78 个卡牌被动、495 个被动条目、162 条组合技定义（126 个唯一战斗组合）。
- 输出：`work/task_test/audit/技能数据总表.csv`、`技能验证明细.csv`、`卡牌验证明细.csv`、`技能数据与战斗验证报告.md` 及原始 TSV。
- 诸葛亮「卧龙」416：引擎可解析（`noMoraleGain/drainMorale`），但首击对 0 士气目标吸取为 0；修复主动技能 516 误触发吸取后清零、新增战报 382/244 士气特效；并修正“受击 +25 在减士气后结算”导致古之召虎/断谋/天水麒麟被覆盖的顺序问题。
- 卡牌被动修复：古之恶来双防、一骑当千/其徐如林误加最大生命、坚守开局常驻减伤、枪魂必触发、火神误加生命、苦肉漏格挡、嗜血技能吸血、卧龙技能吸取；补齐联姻/美人计/天香/锦帆/人王传承/归心/诗词歌赋/洛神/国色，光环类（其疾如风/侵略如火/王佐×2/固若金汤/福将）改全队生效。
- 主动技能补齐：击杀条件士气（502/503/531/570/572/588/599）、溅射（504/577）、诸葛连弩连击（523）、飞龙在天无视防御（517/587）、杀意箭压闪避格挡（522）、贯穿射击降攻（566/575）、铜墙铁壁加防（527）、穿心箭回士气（563/595）、仁义加格挡（565/597）、神箭天袭/强弩骑射暴击解析（514/542/583）、御剑术全军攻暴（544）；有概率/高概率/小概率按 50%/70%/25% 口径。
- 组合技去重：同一（技能 ID + 成员集合）只生效一次，修复五虎上将 ×1.25⁵ 等重复叠加；数据修正乐进「五子良将」need 134→95（补齐张郃）。
- 验证：`SkillAuditTest` 742 断言 0 失败、`TaskTest` 284 通过 0 失败、`CardBattleAudit` 1404/1404 卡 30 回合均能释放主动技能且无异常、407 个可学习被动条目数值校验通过。

## 第九轮（在线礼包 / 貂蝉卡死 / 吞噬升级材料，版本 1.3.5，2026-12-20）

- 在线礼包：`gm_static.json` 新增 `onlineGifts`（取自 systemGiftbag + giftbagDropTool，7 档各 3 项）；`Activity.receiveOnlineGiftBag` 按展示内容发银币/元宝/火急令/兵粮丸/经验卡包/武将礼包/武魂/装备（`makeGiftEquip` 生成 200001 护甲、300001 坐骑）/背包扩充（toolType 6/7），回包带 `dr.eqs/hls/tls`。
- 貂蝉卡死：治疗战报 `defs` 从空数组改为 `[["0",0,0,0]]` 哨兵，避免客户端 `FightReport` 在 `process[2][1]` 为 nil 时索引崩溃；客户端按 giddiness 跳过攻击但仍播放回血 buff。
- 吞噬材料：`grantUpgradeMaterials` 一次性补给（`upgrade_kit`）含 40008/40009/40025/40026/40027 与 40020/40007/30004/30005/30012；剧情/活动/扫荡/VIP 每日礼包/GM 发材料均增加经验卡包掉落。
- 自动化测试：`TestOnline` 0 失败、`TestMain` HEAL CHECK 155 casts bad=0、`TestPassives`/`TestFlow2`/`TestStatus` 0 失败。

## 第八轮（P0 清单：扫荡/重置/体力/活跃度/兑换/出售/进阶/碎片/战斗/突击/每日重置，版本 1.3.4，2026-12-19）

- `gm_static.json` 合并 `shardNum`（1346 英雄）、`activityTaskRewards`（5 档）、`activityTasks`（10 项）、`vipLevels`（12 级）、`equipUpgrade`（42 条）、`equipUpgradeTool`（104 条）。
- `dailyReset` + `tickPower` 接入 `beforeHandle`（每次请求前跨天重置、体力恢复、跨天推送 `User.pushMidnightData`）。
- 扫荡（时长 `ts*2*60*1000`、加速扣元宝/2002、停止回滚 `force_times`、重复开始拦截）；精英重置（按 forces.sceneId 清理真实 20001+ 部队、200 元宝、VIP 上限、每日 `rsft`）。
- `User.resumePower`（扣 `nbpc`、补满、`buyPowerLimit`）；剧情/活动战斗扣 `needPower`、次数校验、失败无奖励。
- 活跃度按静态表发放并校验 `pt`；武将兑换改用 20000 与 `newHeroFromShid`；出售校验与返回 `uhids`/总银币；`Equipment.merge` 严格校验；碎片 `shardNum*(stage+1)`。
- 战斗：被动解析扩展到固定值/命中/隐匿/破击/韧性/最大攻防/鬼谋/死亡触发/普通攻击触发；武圣条件乘区；眩晕、灼烧/中毒/流血、减防、减士气、叠属性；攻守统一基础公式；主动倍率按 remark/prop/目标数计算。
- 突击只处理已通关部队并扣 12001；在线礼包第 7 档当日完成；限时在线奖励领取置 0。
- 自动化测试：`TestPassives` 0 失败、`TestFlow2` 0 失败、`TestStatus` 0 失败（眩晕/持续伤害/伤害对称比 1.0056）。

## 第七轮（背包/装备页无法打开修复，版本 1.3.3，2026-12-19）

- 现象：主页点“背包”无反应，面板打不开。
- 根因：客户端 Lua 期望 `uhid` 为字符串（`EquipmentListSorter.compareCanUpgradeAsc`、`DataManager.getSellEquipmentListByType` 直接 `#userHeroId`；`DataManager.getUpgradeHeros` 与 `"873"` 等字符串比较）；服务端 `buildEquip` 的 `uhid` 初始为 `""`，但 `Equipment.dress` 后写入 JSON 数字，导致任意已穿戴装备时排序报 `attempt to get length of a number value`，`EquipmentPanel:Create` 中断。
- 修复：
  - `LocalServerExt.normalizeOutgoing(JSONObject)` 递归把下发 JSON 中所有 `uhid` 数字转字符串、`uhids` 数组元素转字符串。
  - `patch_smali.py` 在 `LocalServer$Client.send(JSONObject)` 入口注入 `invoke-static {p1}, Lcom/single/gm/LocalServerExt;->normalizeOutgoing(Lorg/json/JSONObject;)V`，覆盖所有回包与推送。
  - 新武将 `newHeroFromShid`、技能 `hskls`、英雄碎片兑换等写入的 `uhid` 直接写字符串；`migrate()` 对老存档 `hls/eqs/hskls` 的 `uhid` 做一次字符串规范化。
- 验证：`TestNorm` 校验 hls/eqs/hskls/`dt.uhid`/`dt.uhids` 下发后均为 `String`；APK 1.3.3 (16) 已通过 adb 覆盖安装到 AYBMSCLRUOTGLJ59。

## 第六轮（剧情掉落 / 背包 / 关卡梯度与 BOSS / 治疗，版本 1.3.2，2026-12-19）

### 1. 剧情副本掉落回归原版

- 原 `handleStageBattle` 在精英关胜利时调用原版 `dropRandomEquip()`：固定从 12 件满级红/神装（color 7 专属神兵 + color 6 鬼玉套）里抽一件成品武器直接塞进背包；`Scene.assault` 也会一次掉多件。
- 现改为原版装备进阶材料（武魂）：按关卡等级（1~140）掉 11005 绿 → 11006 蓝 → 11007 紫 → 11008 橙 → 11009 红 → 11021 黑；精英必掉 2~3 个，普通 55% 掉 1 个，关底 40% 额外 +1，90 级以上 10% 额外掉黑色武魂。
- `handleSceneAssaultExt` 接管 `Scene.assault`：给武魂 + 木令牌，`dr.eqs` 恒为空。
- 扫荡 `Scene.receiveSweep` 按推荐等级发武魂与银币/经验。

### 2. 背包修复

- 原 `blankState` / `freshUserState` 把 `ebl/hbl` 压成 40（原单机初始为 200），成品装备每场必掉，40 格很快满导致提示“装备背包满了”无法出征。
- 改为 `BAG_DEFAULT=200`；`migrate` 对老存档自动补到 `max(200, 现有数量+20)`。
- 剧情/突击不再返回 `eqs` 成品装备，武魂直接在道具页叠加。

### 3. 关卡难度梯度与 BOSS 阵容

- 根因：`forces.json` 中 840 个普通 + 840 个精英部队 `forcesLevel` 全是 1，原 `buildDefenderUnits` 永远生成 2~3 个 1 级白卡，属性只有 `hp=1420 atk=64`。
- `gm_static.json` 的 `scenes` 原本只有 sceneLevel/sceneName，没有 `levelInfo/heroInfo`；已从 `static_json/scene.json` 合并补齐（187 个场景，374 个字段）。
- `recommendedLevel(fid)`：解析每章 `levelInfo`（如 `1-10级`、`138~140级`），按 12 个小关线性插值，精英 +1 → 覆盖 1~141 级。
- `buildDefenderUnits` 重写：
  - 等级、属性按推荐等级 + 章节进度 + 卡牌品质（color/heroStar）+ 精英/关底倍率成长
  - 人数：第 1 章 2 人（BOSS 3）→ 2~3 章 2~3 → 4~40 章 3~5（BOSS 4~5）→ 41 章后 3~5（BOSS 5~6）
  - 品质：白 <20 级 → 绿 <40 → 蓝 <60 → 紫 <80 → 橙 <100 → 红；BOSS 额外 +1，56 章后魔将(color 6)、66 章后神将(color 7)；精英再 +1
  - 阵容：`heroNameInForce` / 章节 `heroInfo` 取出本章主题武将并选对应品质变体（`heroVariant`），不足用高星高品质池（`qualityHeroPool`）补齐；普通关按小关进度逐步加入本章武将
  - 关底 BOSS 倍率：1~5 章 2.05/1.38，6~20 章 2.30/1.48，21~40 章 2.55/1.58，41 章后 3.00/1.70（生命/攻击）
  - 抽样：`212 张角(蓝4★)+邓茂+张宝+张梁`、`412 董卓(蓝4★)+李儒+貂蝉+吕布`、`4012 吕布(红5★)+张飞+关羽+赵云`、`6012 孙权+孙尚香(魔)+周瑜(魔)+…`、`7012 吕布(神7★)+高顺+张辽+臧霸+…`、精英 `27012 吕布(神)+…`
- 平衡抽测（30 场/关，白卡队伍、按等级给基础吞噬成长）：1~40 章普通/关底全胜；50 章后关底 BOSS 白卡队明显吃力（0~9/30 胜），高练度/装备队 30/30 胜，梯度符合预期。

### 4. 治疗技能修正

- `isHealSkill(meta, skillId)` 增加纯治疗技能白名单（185/187/506/510/511/521/565/573/576/593/594/597），并以“含恢复/治疗/回复且不含敌方/敌军/对敌/敌人”判定；不会再因为描述里出现“恢复士气/恢复自身血量”的伤害技能误判。
- `addHealAction`：
  - `defs` 恒为空数组（客户端 `FightPlayer:playAtk` 会把 `defs` 当作受击目标播放受击特效+震屏，这是之前治疗看起来像打人的原因）
  - 回血只写入正数 buff `[目标位置, +回血, 1, -2, 当前血量]`，目标只取自施法者同侧存活单位
  - 附带效果：曼舞 +25 士气（除自身外友军）、回春诀 5%/8% 每回合回血 3 回合、续命诀 全军攻击 +25% 1 回合、仲景之术 目标防御 +20% 2 回合
- 实测：含貂蝉/蔡文姬/大乔队伍 30 场，共 99~133 次治疗释放，`defs` 均为 0、buff 全在同侧且为正，异常 0。

### 验证（v1.3.2）

- 代码编译（JDK8 目标）→ dx → baksmali/smali 注入 → apktool 重建 → 合并 dex → uber-apk-signer（v1+v2+v3、zipalign 通过）。
- 模拟流程：`Battle.fight 101` 胜 → 银币 5000→5580、经验 0→100、`fid 101→102`、掉落 `木令牌×1 + 绿色武魂×1`、`eqs=[]`；精英 `20101` 掉落 `绿色武魂×3`、`eqs=[]`；`Scene.assault 20001` 返回 `eqs=[]`、武魂与木令牌并写入 `force_times`；`migrate` 将 40 上限修复为 200。

## 第五轮（敌人阵容 / 被动技能 / 登录限领 / 默认 VIP11，版本 1.3.1，2026-12-18）

### 1. 关卡敌人按部队生成

- 原 `handleBattle` 由原始 LocalServer 处理，固定生成 曹操/刘备/孙权。
- 新增 `handleStageBattle` 接管全部 `Battle.fight(tp=1)`（普通+精英，活动副本仍走 `handleActivityBattle`），并抽出 `buildDefenderUnits` 供两者共用：
  - `forceEnemyPool(force)`：先按 `heroName` 匹配 `forcesName`（程远志训练关→程远志、张角→张角、蔡文姬→蔡文姬等）；特殊怪物按 `imgId`（稻草人 1059→shid 923~926、木头人 1060→927~930、程序猿 1064→932、设计狮 1063→931）；其余按兵种关键字映射（斥候→女弓箭手、枪兵/步兵/近卫→群雄枪兵、盾兵→群雄盾兵、谋士/军师→群雄谋士、医者→群雄医者、骑兵→骑兵小将、小兵→董卓军小兵等）；最后按 `imgId`/白色品质兜底。
  - 敌人数 2/3（`forcesLevel>=3` 为 3），等级/属性公式保持原版：hp = lv*120+1300+i*200，atk = lv*4+60，技能取静态 `plan`。
- 实测日志：`enemy force=稻草人训练关 pos=d1 shid=923 name=稻草人`、`d2 shid=924 name=稻草人`；战斗与结算正常。

### 2. 被动技能触发

- `ext_skills.json` 新增 `passiveSkills`（495 个被动/组合技能 remark 与 `skill_effect_list` 特效映射）与 `comboSkills`（162 条 `systemHeroSkill` 组合技）。
- `simulateBattle` 在战前解析每名武将的 `skill1~skill4` 与已学习 `hskls`：
  - 属性类：生命/攻击/防御/暴击/闪躲/格挡/反击百分比加成，并生成开局增益文字 buff（9043 攻击提升、9044 暴击提升、9037 闪躲提升等）
  - 周期/触发类：每回合回血（自身/友军/全军）、每回合叠加攻防暴击、每回合/初始/额外士气、吸血、二连击（善射）、武圣条件增伤、卧龙吸士气、虎痴叠加减防、暴击/格挡/闪避/反击
  - 组合技：按 `comboSkills` 检查同侧阵容所需 heroId，满足则写入 `rp.msl`，应用生命/攻击/防御百分比加成并显示组合技动画与增益文字
- 实测：曹操“侵略如火”触发 `passiveFx=2`（攻击提升+暴击提升），战斗 5 回合正常胜利；日志 `battle done ... combos=0 passiveFx=2`。

### 3. 连续登录 / 登录奖励每日限领

- 7 天连续登录：新增 `lrd` 记录最后领取日期；`Activity.getLoginReward` 同日重复返回 2002；`Activity.getLoginRewardList` 同日领取后 `day=0`（界面只显示“知道了”）；`lri` 按 `claimed>=7 || 今日已领` 计算。
- 30 天登录：新增 `ulrd`；`Activity.receive30LoginReward` 同日重复返回 2002；`Activity.get30LoginRewardInfo` 当天已领后下一天 `rs=0`（按钮置灰）；`gulri` 当天已领为 2。
- `blankState` 初始化 `lrd=""`、`ulrd=""`；`migrate` 按日期刷新 `lri`/`gulri`。
- 实测：7 天第 1 天领取后重开面板无“领取”按钮；30 天第 1 天领取后第 2 天按钮置灰。

### 4. 默认最高 VIP 与 VIP 奖励

- `applyVipDefault(st)`：`uinfo.vl=11`、`ve=now+10年`；一次性发放 VIP2~VIP11 一次性奖励（写入 `vip_once` 防重复）：
  - 40008×1、20000×100、40009×1、40003×1、30003×5、40009×5、貂蝉(shid 125)×1、30012×1、11051×100、吕布(shid 86)×1。
  - `freshUserState` 与 `migrate`（已有 created 账号自动升级）都会调用。
- `Activity.getGiftBagStatus(tp=1)`：VIP 面板返回 `st=1`（可领）或 `st=2`（今日已领）。
- 新增 `handleVipGift` 处理 `Activity.receiveVipGiftBag`：按 VIP 等级发放每日奖励（VIP11：40001×3、40002×2、银币 4,000,000、12001×100），以 `vipgd` 做每日限领（同日返回 2002），响应 `dt.dr` 并 refresh。
- 客户端 VIP 特权（体力上限 200、争霸 60 次、转生塔重置 10 次、剧情重置 4 次、3 倍速、无限跳过等）随 `vl=11` 自动生效。
- 实测：新号首页显示 VIP 11、体力 100/200；VIP 界面显示“当前 VIP 11 级特权”；领取每日 VIP 奖励成功，银币 5,580→4,005,580，再次点击不再发送领取请求。
- 最终干净新号：角色“鲜于文涛”、Lv.1、VIP 11、100 元宝、5000 银币、100/200 体力、曹操 + 貂蝉 + 吕布，位于首页。

### 最终发布包

- `/Users/shuzhiqing/smsg/神魔三国_单机增强版1.3.1.apk`（SHA256 `fbe585fbcac73d533a1340d97ca0c459e6f88d1f95e84ae7af69c715d0b4248c`）
- 版本：`versionName 1.3.1` / `versionCode 14` / `assets/version 1.3.1`

## 第四轮（战斗技能 / 品质进阶 / 魔化 / 神化 / 抽卡品质，2026-12-18）

### 战斗技能修复

- 根因：原 `LocalServer.simulate()` 把每次行动的战报技能 ID 写死为 `PORT=10000`（普通攻击），士气也不参与技能判定。
- 修复：`patch_smali.py` 将 `LocalServer.simulate` 替换为 `LocalServerExt.simulateBattle`：
  - 每次普攻/受击累积 25 士气，满 100 后下一次行动释放主动技能并清空士气
  - 支持单体/随机多目标/横排/竖列/群攻/治疗技能；攻守双方均释放技能
  - 技能元数据写入 `ext_skills.json` 的 `active`（来自 `system_skill.json`）
- 实测日志：`battle skill r=3 a1 cast=513 n=2`、`r=4 d2 cast=544 n=1`、`r=6 a1 cast=513 n=1`、`battle done rounds=6 rf=1`；客户端正常播放并胜利结算。

### 抽卡 / 蛋默认白色品质

- `ensurePools()` 与 `pickHeroByStar()` 的候选池只保留 `color == 0`（白色）普通武将（1~5 星共 296 名）。
- 酒馆三档、四星礼包、势力彩蛋、2~5/3~5/4~5 星彩蛋、五星礼包均只出白色基础卡；品质通过“品质进阶”提升。
- 素材卡包（校场教头）保持原有彩色素材卡设计，用于吞噬升级。
- 实测：市井偶遇 9 连抽 9 张全部为白色品质（含 1★/2★）。

### 品质进阶（Hero.upgradePre / Hero.upgrade）

- 数据：`ext_skills.json` 的 `heroUpgrade`（来自 `system_hero_upgrade.json`，720 条）。
- 规则：目标需 `heroStar >= 2`、`level >= 当前品质 maxLevel`、`color < 5` 且有下一品质映射；消耗 4 张同品质、2★+、未上阵、未锁定的材料武将；成功后 `shid` 升级到下一品质，属性 +18% 生命 / +15% 攻击 / +15% 防御，删除材料武将及技能。
- 实测：白色曹操（Lv10）→ 绿色曹操，预览 +432 生命 / +54 攻击 / +31 防御；4 张白色材料卡被消耗，武将数 12/40→8/40。

### 魔化（Hero.transformPre / contractTransform / heroTransform）

- 数据：`ext_skills.json` 的 `regenerate`（来自 `regenerateFilter.json`，29 条）。
- 规则：目标需红色（color 5）、5★、等级 >=100 且有魔化映射；契约魔化消耗 100 转生丹(11051) + 1 鬼之合约(11050)；相同武将魔化消耗 100 转生丹 + 1 名同基础武将（未上阵/未锁定）。
- 成功：`shid` 变为魔将（color 6），等级归 1，exp=0，hp/pha/phd = 原值×1.8 + (2000/200/150)，sdfid=0。
- 实测：典韦预览 20000/3000/2000 → 38000/5600/3750；契约魔化成功（转生丹 500→400、合约 5→4），客户端弹出“武将鬼化”“鬼化完成！”。
- 材料来源：活动副本 12% 掉转生丹×3、4% 掉鬼之合约×1；扫荡 12% 掉转生丹×2；30 天登录第 30 天额外送 100 转生丹 + 1 鬼之合约 + 10 万神魂；GM“发全部材料”补充 11050×5、11051×500、神魂 150 万、素材卡包。

### 修神 / 神化（Deify.*）

- 数据：`ext_skills.json` 的 `deifyTowers`（4 座塔）、`deityNodes`（29 个英雄的 6 节点表）、`godForm`（29 个魔将→神将 shid）。
- 状态字段：save 内 `deify`（utid/rid/st/ed/ptm/dptm/ex），`uinfo.md` 为神魂。
- 已实现：`Deify.getTowerList`、`checkLevel`、`getRoomList`、`getDeifyStatus`、`occupy`、`doubleProfit`、`protect`、`buyDeifyTime`、`activateNode`。
- 修神：占领修炼室消耗塔对应银币 + 5 体力，单次 16 小时，按塔每分钟产出神魂（离线累计，双倍时 ×2）。`cd` 按客户端要求返回绝对结束时间戳（毫秒）。
- 神化：魔将（color 6）120 级可依次激活 6 个节点（消耗 `needGodSoulNum` 神魂，增加生命/攻击/防御）；激活第 6 节点后 `shid` 转为对应神将（color 7）。
- 实测：修神之塔界面正常、占领后显示“正在修炼”与倒计时；化神界面正常，节点 1 激活后总生命 +7031、神魂 1,500,000→1,397,000、下一节点需 192,000。
- 注意：`Deify.forge*` / `Deify.anima*`（神兵锻造/注灵）未实现，仍返回 rc 2001。

### GM 调整

- `max_heroes`：改为把每名武将设置到当前品质的 `maxLevel`（白 10/绿 30/蓝 50/紫 70/橙 90/红 100/魔将 140/神将 150），避免设为 149 后客户端因 `level >= 100` 禁用进阶按钮。
- `grant_materials`：额外发放 11050×5、11051×500、40020/40007/30004/30005/30012 各 2、神魂 150 万（由原处理器继续发放装备材料并保存）。
- 测试注入脚本 `work/toggle_test_progress.py` 已关闭；最终包不含测试英雄或等级注入。

### 最终发布包与设备

- 最终包：`/Users/shuzhiqing/smsg/神魔三国_单机增强版1.3.0.apk`（SHA256 `b668c686b2d5eda037211b47a4a92186486ad5acaa9d8b954e0fcaf82e18d935`）
- 版本：`versionName 1.3.0` / `versionCode 13` / `assets/version 1.3.0`
- 设备已重置为干净新号：角色“卢礼萧”、Lv.1、元宝 100、银币 5000、体力 100/100、仅曹操 1 名，停在首页。

## 第三轮（战斗/技能/血祭检查与版本 1.2，2026-12-18）

### 版本号

- `work/apktool_test/apktool.yml`：`versionName: 1.2.0`、`versionCode: 12`
- `assets/version`：`1.2.0`
- 设备验证：`dumpsys package com.fanting.sghhr.eng` → `versionName=1.2.0`、`versionCode=12`
- 最终发布包：`/Users/shuzhiqing/smsg/神魔三国_单机增强版1.2.0.apk`（= `work/ext_build/signed/shenmo_ext_unsigned-aligned-debugSigned.apk`，SHA256 `800297243956b42a8c62960dde39bd7f3b4e497e02ef4bed757efcba75c908ce`）

### 战斗系统（检查）

- 实测正常：Lv1 新号曹操 → 出征第一章 → 稻草人训练关 → 点“马上出征”→ 点“战斗开始”→ 战斗胜利结算。
- 结算后服务端状态：银币 5000→5580、等级 1→2、关卡进度 101→102。
- 结论：战斗/结算/关卡推进均可用，原版逻辑；进入战斗画面后还需再点一次“战斗开始”。

### 技能系统（补齐）

- 原版被动技能需要武将达到 30 级才开放（`SkillUIPanel.lua` 中 `heroLevel = 30`），新号看到锁/问号属于原版等级限制。
- `LocalServerExt` 新增 `handleSkills()`，补齐：
  `Hero.studySkill` / `Hero.getTrainList` / `Hero.trainSkill` / `Hero.trainSkillSave` / `Hero.trainSkillCancel` / `Hero.forgetSkill` / `Hero.upgradeSkill`
- 技能组配置 `work/ext_assets/ext_skills.json`（已打包到 `assets/ext_skills.json`）：57 个技能组（type/color/toolId/train/lock/skills/up/upTool）、15/15/15/12 本 1~4 色技能书。
- 技能书来源：GM“发常用道具”附带 11 本；7 天登录第 4/6 天；宝箱 40012~40016；活动副本 20% 掉 40012/40013；扫荡 15% 掉 40012。
- 实测流程：学习技能书（`Hero.studySkill`）→ 被动格出现“初级命中”→ 训练技能（`Hero.trainSkill`）→ 保存（`Hero.trainSkillSave`）→ 数值刷新 → 技能升阶按钮（`Hero.upgradeSkill`，材料不足时按原版提示，不会报错/卡死）。
- 升阶材料严格按 `systemSkillUpgrade.json` 的 `needToolId`（如 group 1 → 60002）扣除。

### 血祭系统（补齐）

- `LocalServerExt` 接管 `Hero.bloodSacrificePre` / `Hero.bloodSacrifice`。
- 规则：目标 3★/4★/5★ 血祭上限分别为 5/9/14；材料须为同基础武将（`heroId`，跨品质同名将也可）、未上阵、未锁定、非神将（`color < 6`）；消耗银币按阶段递增 `(stage+1)*20000`；每次 +1 血祭等级，生命 +300、攻击 +80、防御 +50，并按职业更新血祭技能（狂暴 20001~20004 / 医者救赎 20005~20008）。
- 修复：材料匹配改为静态 `heroId`（不再只匹配 `shid`），神将判断改为静态 `color`；`gm_static.json` 每位武将补充 `heroId` 字段。
- 实测（临时造两个曹操）：血祭界面显示 `花费银币 -20000 / 血祭等级 0→+1 / 生命 +300 / 攻击 +80 / 防御 +50 / 血祭效果 提升自身1%伤害...`；点击开始血祭后：
  - 武将 2/40→1/40（材料曹操被消耗）
  - 银币 1005000→985000
  - 目标曹操血祭等级 0→1、生命 1380→1680、攻击 152→232、防御 84→134
- 测试用 `TEST-DUPE` 已关闭，最终包不含重复英雄逻辑。

### 最终设备状态

- 已安装最终 1.2.0 包并重置为干净原味新号：角色“公坚姜悟”、Lv.1、元宝 100、银币 5000、体力 100/100、仅曹操 1 名，停在首页。
- 注意：华为平板锁屏后冷启动旧 Cocos 引擎可能在 `nativeOnPause` 出现空指针崩溃，点亮解锁后再启动即可（不是本次改动引起）。

## 第二轮（原汁原味修复，2026-12-18）

用户反馈：抽卡全是神将、开局满神将、四星蛋也是神将、活动副本没开、希望体验原味。原因都在原单机版魔改数据/逻辑里，本轮按原版机制重做：

| 问题 | 原因 | 修复 |
|---|---|---|
| 招募到的全是神将 | 原 `Tavern.draw` 只从 `GOD_SHIDS`（color=7 的 25 个神将）里随机 | Ext 重写 `Tavern.draw`：按英雄表真实池抽（排除 color 7 神将，只用 1~5 星共 1288 个普通将），星级概率 市井偶遇 62/28/8.5/1.4/0.1、广交豪杰 45/32/17/5/1、大摆筵席 25/30/27/13/5；9 连抽保底至少 1 个 4★+；并按 UI 价格扣费（市井 1000/9000 银币；广交首抽免费 CD 3h，之后 10/90 元宝；大摆首抽免费 CD 6h，之后 50/430 元宝） |
| 开局满神将 | 原 `initialState()` 直接给 25 个 60 级神将 + 12 件红装 + Lv80/500万元宝 | Ext 改为原版新号流程：首次登录返回 `rc=2001` → 客户端原生“穿越时空的旅行者”取名 → 选择主公（曹操/刘备/孙权/董卓）→ `User.create` 生成 Lv1 新号（100 元宝 / 5000 银币 / 100 体力 / 仅 1 个所选主公）；旧魔改存档按 `ver` 自动清空 |
| 四星蛋开出神将 | 原 `Tool.openGiftBox` 对彩蛋统一调 `grantHero`（GOD_SHIDS） | Ext 重写 `Tool.openGiftBox`：四星武将礼包→4★池、4~5星彩蛋/各势力彩蛋→4~5★（可按魏蜀吴群过滤）、2~5星/3~5星彩蛋→对应区间、五星礼包→5★池；同时处理银票/体力/元宝/素材卡包/经验卡包/技能书箱等 |
| 活动副本没开 | pushUserData 的 `ac` 为空 → `getActivitySceneList` 过滤后没有可进入的副本；`Scene.getForcesTimes` 也返回空 `fbm` | `ac` 补齐所有 sceneType=3 活动场景（劫富济贫/沙场点兵/逐鹿群雄 + 节日活动 + 鬼神乱斗），开放时间永久；`Scene.getForcesTimes` 返回各活动部队的真实次数上限；活动副本 `Battle.fight` 由 Ext 单独模拟结算（不污染普通/精英关进度，扣次数、发奖励） |
| 原汁原味 | — | 等级/功能按原版解锁（酒馆二/三档 18 级开放、活动副本 13/17/20/80 级开放、扫荡 15 级等均按原设定）；经验升级按静态 `level_exp` 表逐级结算 |

已实测验证（Lv20 测试号 + 最终 Lv1 新号）：
- 新建角色流程：小秘书欢迎 → 取名 → 选主公 → 进入游戏 Lv1、曹操、100元宝/5000银币/100体力
- 酒馆“市井偶遇”单抽：出 1★ 袁绍军小兵（普通池），扣 1000 银币（服务端 co 5000→4000）
- 酒馆“广交豪杰”9 连抽（Lv20 解锁）：确认框“元宝消费 90”→ 9 张卡 1★/2★ 为主 + 1 张 4★ 甄姬，元宝 100→10
- 四星武将礼包：开出 4★ 大乔（color1 普通品质），礼包 ×9999→×9998，英雄数 10→11
- 活动副本：列表显示“花好月圆夜/情人节爱情保卫战 活动永久开放”、“鬼神乱斗 80级开放”等；进入后显示 0/1、0/2、0/3 次数；开战（东方琪程 VS 魅动巾帼(史诗)）正常跑完战斗并结算
- 重置存档（GM 面板）：清档 → 重启回到新玩家欢迎对话；最终已重建 Lv1 原味新号并停在主界面

## 第一轮（功能补齐，2026-12-17）

## 结论

`神魔三国.apk.1.1` 原本就是一份 **单机 GM 版** 客户端，内置服务端 `com.single.gm.LocalServer`（监听 `127.0.0.1:10000`）。
原内置服务端只实现了一部分协议：**未实现的请求统一返回 `rc=1000, dt={}`**，导致酒馆空白、帮派空白、签到空白、活跃度空、排行/扫荡等无效。

本次在原 APK 基础上增加了一个扩展层 `com.single.gm.LocalServerExt`（`classes2.dex`），
在 `LocalServer.handle()` / `handleStateful()` 入口注入钩子，补齐/修复了下列功能，并重新打包签名安装。

## 改动内容（已实现的补齐）

| 模块 | 修复/新增 |
|---|---|
| 酒馆（集市） | 初始状态补全 `tis` 三档数据（广交豪杰/大摆筵席/市井偶遇），酒馆页正常显示 |
| 帮派 | 未入帮时 `Faction.enterFaction` 补发帮派列表 `fls`（桃园结义/曹魏铁骑/…），列表→申请→帮派主页全通 |
| 每日签到 | 补 30 天签到奖励表 `cidr`、`ciif` 每日重置；`Activity.checkIn` 可领奖并弹奖励框 |
| 吃包子 | `Activity.getReciveInfo` 返回当天两个时段（12:00-14:00 / 18:00-20:00）；`Activity.recivePower` 可领体力 |
| 活跃度 | `Activity.getActivityTaskList` 返回 10 项已完成任务（pt=100）；`Activity.receiveActivityReward` 可领 5 档奖励并计数 |
| 7 天登录 | `Activity.getLoginRewardList` / `Activity.getLoginReward` 可逐天领取 |
| 30 天登录 | `Activity.get30LoginRewardGift` / `get30LoginRewardInfo` / `receive30LoginReward` 可逐天领取 |
| 在线礼包 | `olgb` 重置为第 1 档在线 1 分钟礼包；`Activity.receiveOnlineGiftBag` 领取并推进 7 档（1/5/10/20/40/60/120 分钟） |
| 限时在线奖励 | `Activity.getLimOnlineRewardList` / `getLimOnlineReward` 可领取 |
| 扫荡 | `Scene.sweep`（扣体力/次数、写 swp 计时）、`getSweepStatus`（到点自动完成）、`finishSweep`（加速）、`stopSweep`、`receiveSweep`（发奖励）全套；`Scene.resetForcesTimes` 重置精英副本次数 |
| 排行榜 | `Rank.getRanks` 返回战力/财富/关卡/攻击/防御/生命/品质 7 张榜（10 名含玩家） |
| 武将升级预览 | 原版把请求名写成 `Hero.UpgradePre`（大写 U），与客户端的 `Hero.upgradePre` 不匹配；扩展层把 `Hero.upgradePre` 转回原处理器 |
| 武将出售 | `Hero.sell` 删除武将并返银币 |
| 武将碎片兑换 | `Hero.exchangeShard` 换为碎片；`Activity.getHeroExchangeList` / `refreshHeroList` / `heroExchange` 武将兑换 |
| 转生塔 | `Tower.usePower` / `Tower.useTool` 返回成功并扣体力 |
| 买背包/买银币/买VIP | `User.buyBag` / `User.buyCopper` / `User.buyVip` |
| 聊天/邮件/系统 | `Chat.sendMessage`、`Email.read/receive/delete/deleteAll`、`System.getApkUrl`、`System.ack` |
| 百人斩/擂台赛/修神 | 这些大型活动未完整实现：`Arena.enter`→rc 2001（提示“每日20:00-20:30活动开启”）；`Contest.getStatus`→rc 2001（提示“擂台赛未开放”）；`Deify.getTowerList` 返回 4 座塔的空闲列表（点击提示定时开放） |

未实现（保持原样）：`ActivityDraw.*`（节日抽奖）、`War.*` 部分子接口、`Hero` 技能学习/训练/转生系列、`Boss` 组队子接口、商城充值相关（`Config.isOpenRecharge=false` 本来就不开放）。

## 技术实现

- 扩展类：`work/ext_src/src/com/single/gm/LocalServerExt.java`（编译时用 stub + android.jar + org.json 编译）
- 注入方式：baksmali 反汇编 `classes.dex` → 在 `LocalServer.handle()` 顶部加 `beforeHandle`（数据迁移/状态日志），
  在 `LocalServer.handleStateful()` 顶部加 `LocalServerExt.handle()`（命中则提前返回）→ smali 重新汇编
- 合并：原 APK 其余文件原样复制，替换 `classes.dex`，新增 `classes2.dex`（`LocalServerExt`），去掉旧签名
- 签名：uber-apk-signer（v1+v2+v3，zipalign 校验通过）
- 一键重建脚本：`work/build.sh`；产物：`work/ext_build/signed/shenmo_ext_unsigned-aligned-debugSigned.apk`

## 安装与使用

- 平板（华为 BBG7-W00 / Android 12）已安装增强版并验证通过
- 装新包（签名不同）需先卸载原包：`adb uninstall com.fanting.sghhr.eng && adb install -r <apk>`
- 同签名升级包可直接 `adb install -r`
- 首次启动/更新后：鸿蒙会弹“风险提示”（可勾“不再提示”后点“继续使用”）、“移入管控”（点“取消”）、
  “此应用 SDK 版本过低”（点“确定”）；老应用权限确认页点“继续”
- 游戏内右侧“单机GM”悬浮球：加元宝/银币/体力/军令、武将全满级、补发25神将、解锁全关卡、发红装/道具/材料、重置任务/存档
- 存档位置：应用私有目录 `files/gm_save.json`（同签名覆盖安装不丢档）

## 已验证（增强版）

1. 酒馆三档招募正常显示
2. 结算弹窗领取 7 天登录礼包（逻辑实现）
3. 30 天签到列表 30 格、点击签到 → 弹“银币 ×21000”奖励 → 领取成功（银币 +21000）
4. 活跃度 10 项任务全部 1/1 / 2/2 完成显示；领取第 1 档 → 银币 +200000（50021580 → 50221580）
5. 帮派列表（桃园结义等）→ 申请 → 帮派主页（成员/公告）正常
6. 任务“初出茅庐”领取 → 任务消失（+火急令×5）
7. 排行榜 7 张榜正常显示（夜雨闻铃/一骑当千/人中吕布…）
8. 邮件界面正常（暂无个人邮件提示）
9. 扫荡全流程：确认框（10 次/50 体力/20 分钟）→ 进度条倒计时 → 已完成 → 领取奖励 →
   结算面板（银币 +6000、Exp +600、道具 ×10）；体力 999→949，银币 50221580→50227580
10. 强制关闭后重新启动：进度持久化（co=50227580, fc=949, fid=102）正常回首页
