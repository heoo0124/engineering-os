# <项目名> 开发规范

> 本文件由 engineering-os 方法论生成：把本文件复制到任意工作项目根目录（重命名为 `AGENTS.md`），
> 该项目的 AI 智能体（CodeBuddy/Claude Code/Cursor 等兼容 AGENTS.md 的工具）将自动加载本规范。

## 强制规则

本项目所有开发任务（含单点 bug 排查/修复、报错分析、改代码、加功能、重构、迁移、建门禁、复盘）
**必须在动手前调用 engineering-os Skill 获取对应剧本与全局铁律**：

- 方法论完整剧本与铁律：`/Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/`（SKILL.md 为路由入口）
- 只读 AGENTS.md 的工具：直接读取 `/Users/heoo0124/projsourcode/engineering-os/AGENTS.md` 桥接摘要

## 全局铁律（任何任务生效）

> 事实源：`/Users/heoo0124/projsourcode/engineering-os/.agents/skills/engineering-os/SKILL.md` §四。条数与顺序必须与之一致。

1. 需求未经用户确认不写代码
2. 验证设施零侵入业务代码；禁止为绿灯改业务代码
3. 发现与修复分离：验证发现的缺陷只记录，修复走独立循环
4. 每阶段出口标准未达标不进下一阶段
5. 关键节点必须同步维护本地文档
6. 本地环境先问开发者，不问不确定
7. 新建文件必须带 @author 标注：`// @author: yangtaiwei`（Java/JS/TS/Go）、`# @author: yangtaiwei`（Python/Shell/Ruby）

禁止以"任务简单""单点排查""直接改代码即可"为由跳过以上规则。
