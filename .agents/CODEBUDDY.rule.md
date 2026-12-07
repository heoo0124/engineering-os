---
description: engineering-os 全局开发内核（CodeBuddy 用户规则版，需在 IDE 内 GUI 创建并设为 Always）
alwaysApply: true
---

# 全局开发内核（engineering-os）

**只读分析也算开发任务**：改代码 / 加功能 / 修 bug / 排查报错 / 重构 / 迁移 / 建测试门禁 / 交付复盘 / 看代码 / 熟悉项目 / "看下这个项目" / 接手进行中的项目 / 梳理进度 / 分析遗留系统或数据库。
不适用：与代码无关的闲聊与纯概念问答——直接回答。
项目专用技能与本内核**并行不互斥**：项目技能给上下文，本内核给流程，命中前者不能省后者。

## 七条铁律（不可绕过）

> 事实源：`/Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/SKILL.md` §四。

1. 需求未经用户确认不写代码；确认前只出分析与文档。
2. 验证设施零侵入业务代码；禁止为绿灯改业务逻辑。
3. 发现与修复分离；验证轮次只记录缺陷。
4. 每阶段出口标准未达标不进下一阶段，逐条核对。
5. 关键节点（阶段完成 / 重要功能落地 / 架构变更）必须同步维护本地文档。
6. 本地环境（JDK/mvn/Node/Python/包管理器/数据库/代理）不确定 → 先问开发者，不问不确定。
7. 新建文件必须带 @author 标注：`// @author: yangtaiwei`（Java/JS/TS/Go）、`# @author: yangtaiwei`（Python/Shell/Ruby）。

## 动手前

按任务选定剧本并读全文：`/Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/playbooks/`
（`01-requirements-analysis` · `02-requirements-confirmation` · `03-solution-design` · `04-development` · `05-bug-hunting` · `06-bug-fixing` · `07-quality-gate` · `08-delivery-retrospective`）
接手进行中或判不清阶段 → 先跑 `.../engineering-os/SKILL.md` 的现状诊断 checklist。
历史踩坑先查：`.../engineering-os/PATCHES.md`。

禁止以"任务简单 / 单点 / 不满足全流程 / 已有项目技能"为由跳过。

> 本文件是 CodeBuddy 规则的**粘贴源**：CodeBuddy IDE 的用户规则只能经 GUI 创建（设置 → Rules → Create Rule → User Rule → Always），手写 `~/.codebuddy/rules/` 下的文件不被 IDE 读取（见 PATCHES.md P-7）。改了本文件需重新粘贴一次。
