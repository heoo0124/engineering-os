---
name: engineering-os
description: 个人软件工程方法论操作系统——覆盖需求分析到交付复盘的全生命周期剧本，支持全流程/单阶段/中途接入三种模式。Use when：从 0 开始新项目、分析需求、确定需求范围、排查 bug、修复 bug、系统重构、系统迁移、逆向分析数据库或遗留系统，或用户提到"全流程开发""方法论""从需求开始""接手项目"等。
---

# 个人软件工程方法论操作系统（engineering-os）

本 Skill 是一套可路由的全生命周期剧本集：主文件只做**路由与全局约束**，具体方法在 playbooks/ 各剧本中。读完本文件即可判定"从哪个剧本进入、何时可以进入下一个剧本"。

## 一、三种进入方式（路由逻辑）

收到任务后，先按以下顺序判定进入方式：

1. **全流程模式**——用户从 0 开始新项目、或明确要求"全流程/从需求开始"：从剧本 01 顺序推进，每个剧本达到出口标准后才进入下一个。
2. **单点模式**——用户诉求明确指向某一阶段：直接进入对应剧本，不强制走完整流程。典型映射：
   - "排查这个 bug / 为什么会这样" → 05
   - "修复这个 bug" → 06（若根因未确认，先回 05）
   - "分析一下这份 PRD / 这套 DDL / 这个遗留系统" → 01
   - "帮我确定需求范围 / 收敛一下需求" → 02
   - "设计一下方案 / 做技术选型" → 03
   - "建质量门禁 / 加测试防线" → 07
   - "复盘 / 整理交付物" → 08
3. **中途接入模式**——接手进行中的项目、或无法判定当前处于哪个阶段：先执行下方"现状诊断"，输出阶段判定与挂接点，再从对应剧本进入。

三种方式共用同一套剧本与出口标准；区别只在入口，不在执行标准。

## 二、现状诊断 checklist（中途接入用）

逐项确认，允许"未知"但必须显式标出：

- [ ] 需求边界是否清晰？有无"明确不做"清单？
- [ ] 有无需求/设计文档？文档与代码是否一致？
- [ ] 代码所处阶段：空仓 / 骨架 / 主流程可跑 / 接近交付？
- [ ] 关键契约（API schema、跨端类型）是否已固化为机器可校验形式？
- [ ] 测试与门禁现状：有无 gate-fast / gate-deep？绿灯是否可信（做过自证实验）？
- [ ] 有无已知缺陷清单？缺陷是否可复现？
- [ ] 外部依赖与集成点（第三方 API / CLI / 中间件）是否已实测探明？
- [ ] 构建与运行环境是否一键可起？

**诊断产出**（必须给出，不许含糊）：当前所处阶段判定 + 建议挂接点（剧本编号）+ 挂接前需补齐的缺口清单。规则：某阶段的出口标准未达标，就从该阶段挂接，而不是从代码进度对应的阶段挂接。

## 三、阶段地图

| # | 阶段 | 剧本文件 | 入口条件 | 出口标准 |
|---|---|---|---|---|
| 01 | 需求分析 | playbooks/01-requirements-analysis.md | 有诉求但边界或背景未理清 | 产出结构化需求理解，未知项归零或显式列为风险 |
| 02 | 需求确定 | playbooks/02-requirements-confirmation.md | 需求理解已成文 | 通过人工闸门：用户明确答复"开始写代码" |
| 03 | 方案设计 | playbooks/03-solution-design.md | 需求已经用户确认 | 方案选定且拒绝方案留档，任务分解完毕，关键契约固化 |
| 04 | 开发 | playbooks/04-development.md | 任务清单与契约就绪 | 全部任务实现且 gate-fast 绿 |
| 05 | 查 bug | playbooks/05-bug-hunting.md | 有缺陷现象或异常报告 | 根因确认且有最小复现 |
| 06 | 改 bug | playbooks/06-bug-fixing.md | 根因已确认 | 回归测试红→绿，门禁绿，同类缺陷排查完成 |
| 07 | 质量门禁 | playbooks/07-quality-gate.md | 首个可运行模块产生 | 分层门禁建成且绿灯经自证实验可信 |
| 08 | 交付复盘 | playbooks/08-delivery-retrospective.md | 交付物齐备且门禁绿 | 交付物清单完成，复盘三问回答完毕，补丁已记 |
| 09 | 运维部署 | playbooks/09-ops-deployment.md | （预留插槽，未启用） | （待经验注入后填充） |

## 四、全局铁律

少而硬，任何剧本、任何模式下都不可绕过：

1. **需求未经用户确认不写代码**——确认动作是剧本 02 的人工闸门，必须得到用户对"是否开始写代码"的肯定答复；未确认前只允许分析与文档产出。
2. **验证设施零侵入业务代码**——测试、门禁、探针的引入不改业务逻辑；禁止为绿灯改业务代码。
3. **发现与修复分离**——验证过程发现的缺陷只记录（现象/根因/证据/建议/评级），修复走 05→06 独立循环，验证轮次不夹带修复。
4. **每阶段出口标准未达标不进下一阶段**——达标与否以阶段地图的出口标准逐条核对，不以"感觉差不多"判定。
5. **关键节点必须同步维护本地文档**——开发到达关键节点（阶段完成/重要功能落地/架构变更）必须同步维护本地相关文档，文档与实现不同步不得进入下一阶段。

## 五、持续进化机制

- 任何阶段踩坑，按 PATCHES.md 的补丁格式**追加**一条，初始状态"待验证"。
- 同一补丁在实战中验证 ≥2 次后，**升格**为对应剧本正文的步骤或常见坑，并把补丁状态改为"已升格至 xx 文件"。
- 补丁只增不删；升格后原条目保留，作为正文结论的出处。

## Additional resources

- [playbooks/01-requirements-analysis.md](playbooks/01-requirements-analysis.md)：需求分析，按起点类型（模糊想法/PRD/DDL 逆向/API 对接/遗留系统/重构/迁移）分路径。
- [playbooks/02-requirements-confirmation.md](playbooks/02-requirements-confirmation.md)：需求确定与人工闸门。
- [playbooks/03-solution-design.md](playbooks/03-solution-design.md)：方案设计、任务分解、契约固化。
- [playbooks/04-development.md](playbooks/04-development.md)：开发工作流。
- [playbooks/05-bug-hunting.md](playbooks/05-bug-hunting.md)：查 bug 默认方法链。
- [playbooks/06-bug-fixing.md](playbooks/06-bug-fixing.md)：改 bug 与回归守护。
- [playbooks/07-quality-gate.md](playbooks/07-quality-gate.md)：质量门禁（薄封装，调用 quality-contract-gate Skill）。
- [playbooks/08-delivery-retrospective.md](playbooks/08-delivery-retrospective.md)：交付复盘。
- [playbooks/09-ops-deployment.md](playbooks/09-ops-deployment.md)：运维部署（预留插槽）。
- [reference.md](reference.md)：六语言工具映射（默认项 + 理由）。
- [PATCHES.md](PATCHES.md)：全局补丁日志（本 Skill 的进化载体）。
