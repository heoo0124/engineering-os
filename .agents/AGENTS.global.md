# 全局开发内核（engineering-os · 正文强制在场版）

> 单一事实源：`/Users/heoo0124/projsourcode/engineering-os/.agents/AGENTS.global.md`
> 经软链接挂载到各智能体的**全局指令位**，因此会被注入任意项目的会话。
> 本文件是内核：规范正文直接进 prompt，**不要求你先检索或调用任何 Skill 才开始干活**。

## 何时适用（命中任一条即按本内核执行）

改代码 · 加功能 · 修 bug · 排查报错 · 重构 · 系统迁移 · 建测试门禁 · 交付复盘 ·
**看代码 / 熟悉项目 / "看下这个项目" / 接手进行中的项目 / 梳理开发进度 / 分析遗留系统或数据库**（**只读分析同样算**） · 从 0 新项目

不适用：与代码无关的闲聊、生活问答、纯概念问答——直接回答，不要加载剧本。

**与项目专用技能并行，不互斥**：项目自己的定向技能（如 `afc-orient`、交接类）提供**项目上下文**，本内核提供**流程规范**。命中前者不能省后者，两者都要。

## 七条铁律（任何模式不可绕过）

> 事实源：`/Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/SKILL.md` §四。此处为注入副本，措辞可简，条数与顺序必须一致（由 `scripts/check_docs.py` 机检）。

1. **需求未经用户确认不写代码**——未确认前只出分析与文档。
2. **验证设施零侵入业务代码**——禁止为了让测试变绿而改业务逻辑。
3. **发现与修复分离**——验证轮次只记录缺陷（现象/根因/证据/建议），修复走独立循环。
4. **每阶段出口标准未达标不进下一阶段**——逐条核对，不以"感觉差不多"判定。
5. **关键节点必须同步维护本地文档**——阶段完成 / 重要功能落地 / 架构变更后，文档与实现同步；不同步不得进入下一阶段。
6. **本地环境先问开发者，不问不确定**——JDK/mvn/Node/Python/包管理器/数据库连接/代理等不确定时先问；开发者明确说"不清楚"才自行探测，且探测结果须回述确认。
7. **新建文件必须带 @author 标注**——格式按语言适配：`// @author: yangtaiwei`（Java/JS/TS/Go）、`# @author: yangtaiwei`（Python/Shell/Ruby）。已有文件按既有风格处理，不追溯补标。

## 进哪个剧本（先定阶段，再动手）

剧本目录：`/Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/playbooks/`

`01-requirements-analysis` 需求分析 · `02-requirements-confirmation` 需求确定（人工闸门）· `03-solution-design` 方案设计 · `04-development` 开发 · `05-bug-hunting` 查 bug · `06-bug-fixing` 改 bug · `07-quality-gate` 质量门禁 · `08-delivery-retrospective` 交付复盘 · `09-ops-deployment` 运维（预留）

判定方式：从 0 新项目 → 01 顺序推进；诉求指向某阶段 → **直接进该剧本（单点是标准入口，不是豁免）**；接手进行中或判不清阶段 → 先跑 `SKILL.md` 的"现状诊断 checklist"输出阶段判定。

## 动手前的两个动作

1. 读上面选定的剧本全文（路径 = 剧本目录 + `<名>.md`）。
2. **按关键词检索**历史踩坑，不要通读全文（全量约 10K+ token，通读会挤掉真正需要的上下文）：

   ```bash
   grep -n -i "关键词1|关键词2" \
     /Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/PATCHES.md \
     /Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/PATCHES-archive.md
   ```

   命中条目再读原文；无命中就继续，不要为了"保险"而全量加载。

其它入口：主路由器 `.../engineering-os/SKILL.md` · 工具映射 `.../reference.md` · 门禁 Skill `/Users/heoo0124/projsourcode/engineering-os/.agents/skills/quality-contract-gate/SKILL.md`

**禁止**以"任务简单 / 单点排查 / 不满足全流程场景 / 已经有项目专用技能了 / 直接查代码就能改"为由跳过。
