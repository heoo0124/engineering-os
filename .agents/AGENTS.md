# engineering-os（AGENTS.md 桥接摘要）

> 本文件供只读取 AGENTS.md 的智能体（Codex/Cursor 等）使用。完整剧本见 `.agents/skills/engineering-os/` 下各文件；质量门禁配套 Skill 见 `.agents/skills/quality-contract-gate/`。

> **强制使用**：任何软件开发任务——包括单点 bug 排查/修复、改代码、加功能、重构、迁移、建测试、复盘——都必须先按本文件路由到对应剧本，单点模式是三种标准进入方式之一（如"排查 bug"→05、"修复 bug"→06）。禁止以"任务简单、直接查代码即可"为由跳过；全局铁律对任何模式生效。

> **强制使用**：任何软件开发任务——包括单点 bug 排查/修复、改代码、加功能、重构、迁移、建测试、复盘——都必须先按本文件路由到对应剧本，单点模式是三种标准进入方式之一（如"排查 bug"→05、"修复 bug"→06）。禁止以"任务简单、直接查代码即可"为由跳过；全局铁律对任何模式生效。

## 定位

个人软件工程方法论操作系统：一套可路由的全生命周期剧本集，覆盖需求分析到交付复盘。主路由文件只做路由与全局约束，具体方法在各剧本中。

## 三种进入方式

1. **全流程模式**：从 0 开始新项目 → 从剧本 01 顺序推进，每阶段达到出口标准才进下一阶段。
2. **单点模式**：诉求明确指向某一阶段 → 直接进入对应剧本（如"排查 bug"→05、"修复 bug"→06、"建门禁"→07）。
3. **中途接入模式**：接手进行中的项目 → 先按主路由文件的"现状诊断 checklist"判定阶段与挂接点，再进入对应剧本。

## 阶段地图（精简）

| # | 阶段 | 剧本文件（相对本文件） | 出口标准 |
|---|---|---|---|
| 01 | 需求分析 | skills/engineering-os/playbooks/01-requirements-analysis.md | 结构化需求理解，未知项归零或显式列为风险 |
| 02 | 需求确定 | skills/engineering-os/playbooks/02-requirements-confirmation.md | 人工闸门：用户明确答复"开始写代码" |
| 03 | 方案设计 | skills/engineering-os/playbooks/03-solution-design.md | 方案选定、拒绝方案留档、任务分解、契约固化 |
| 04 | 开发 | skills/engineering-os/playbooks/04-development.md | 全部任务实现且 gate-fast 绿 |
| 05 | 查 bug | skills/engineering-os/playbooks/05-bug-hunting.md | 根因确认且有最小复现 |
| 06 | 改 bug | skills/engineering-os/playbooks/06-bug-fixing.md | 回归红→绿、门禁绿、同类缺陷排查完成 |
| 07 | 质量门禁 | skills/engineering-os/playbooks/07-quality-gate.md | 分层门禁建成且绿灯经自证实验可信 |
| 08 | 交付复盘 | skills/engineering-os/playbooks/08-delivery-retrospective.md | 交付物清单完成、复盘三问回答完毕、补丁已记 |
| 09 | 运维部署 | skills/engineering-os/playbooks/09-ops-deployment.md | （预留插槽，未启用） |

其他资源：`skills/engineering-os/reference.md`（六语言工具映射）、`skills/engineering-os/PATCHES.md`（全局补丁日志）。

## 人工闸门

需求确定（剧本 02）设有唯一人工闸门：**必须得到用户对"是否开始写代码"的肯定答复**；未确认前只允许分析与文档产出。

## 全局铁律（任何模式不可绕过）

1. 需求未经用户确认不写代码。
2. 验证设施零侵入业务代码；禁止为绿灯改业务代码。
3. 发现与修复分离：验证轮次只记录缺陷，修复走 05→06 独立循环。
4. 每阶段出口标准未达标不进下一阶段，逐条核对，不以"感觉差不多"判定。
5. 开发到达关键节点（阶段完成/重要功能落地/架构变更）必须同步维护本地相关文档，文档与实现不同步不得进入下一阶段。
6. 本地环境先问开发者，不问不确定；智能体不确定时先向开发者确认。
7. 新建文件必须带 `@author` 标注，格式按语言适配注释语法：`// @author: yangtaiwei`（Java/JS/TS/Go）、`# @author: yangtaiwei`（Python/Shell/Ruby）。

## 持续进化

踩坑 → 按格式追加 PATCHES.md（状态"待验证"）→ 实战验证 ≥2 次后升格进剧本正文。补丁只增不删。
