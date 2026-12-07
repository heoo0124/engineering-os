# engineering-os

个人软件工程方法论操作系统——一套跨智能体共享的全生命周期剧本集（需求分析 → 交付复盘），以 Skill 形式分发到本机各 AI 编码智能体，单一仓库维护、软链接分发、git 同步。

## 定位

- **单一事实源**：所有方法论内容只存在于本仓库 `.agents/skills/` 下，各智能体通过软链接挂载，改一处处处生效。
- **两个 Skill**：
  - `engineering-os`：主剧本（路由器 + 01–09 阶段剧本 + 工具映射 + 补丁日志）。
  - `quality-contract-gate`：质量契约门禁（被剧本 07 薄封装调用，也可独立使用）。
- **AGENTS.md 桥接**：`.agents/AGENTS.md` 为一页纸摘要，供只认 AGENTS.md 的智能体（Codex/Cursor/Devin/CodeBuddy）使用；仓库根 `AGENTS.md` 是指向它的相对软链接，满足「仓库根查找 AGENTS.md」的业界标准位。

## 目录结构

```
engineering-os/
├── install.sh                  # 跨智能体安装脚本（幂等可重跑）
├── scripts/
│   └── check_docs.py           # 文档一致性守卫（gate：铁律/断链/重复段/补丁ID/install.sh）
├── README.md
├── AGENTS.template.md          # 复制到其它项目根的规范模板
├── AGENTS.md -> .agents/AGENTS.md   # 标准位软链接（Devin/Codex 等在仓库根查找）
└── .agents/
    ├── AGENTS.md               # 桥接摘要（Codex/Cursor 用）
    ├── AGENTS.global.md        # 全局开发内核正文：规范本体，注入即生效（不依赖模型自觉去调 Skill）
    ├── CODEBUDDY.rule.md       # CodeBuddy 用户规则的粘贴源（IDE 只认 GUI 创建的规则）
    └── skills/
        ├── engineering-os/
        │   ├── SKILL.md        # 主路由器：进入方式 / 阶段地图 / 全局铁律（事实源）
        │   ├── playbooks/      # 01-09 阶段剧本（09 为运维部署预留插槽）
        │   ├── reference.md    # 六语言工具映射
        │   ├── PATCHES.md      # 活跃补丁（近两月）+ 已升格索引
        │   └── PATCHES-archive.md  # 历史补丁归档（原样搬移，可追溯）
        └── quality-contract-gate/
            ├── SKILL.md
            ├── reference.md
            ├── templates.md
            └── PATCHES.md
```

## 文档一致性守卫（gate）

文档即产品，所以文档漂移必须能被机器抓住，而不是靠人眼复核。

```bash
python3 scripts/check_docs.py     # 退出码 0 全绿，1 有阻断项
```

六项检查：**铁律条数与顺序**（5 份 agent 面向文件必须与 `SKILL.md` 事实源一致）、**相对链接可解析**、**无重复段落**、**SKILL frontmatter 完整**、**补丁 ID 不重复**、**install.sh 语法**（含 `$var` 紧跟中文标点导致 `unbound variable` 的隐蔽陷阱）。

「全局铁律」的**唯一事实源是 `SKILL.md` §四**；其余四处（`AGENTS.md`、`AGENTS.global.md`、`CODEBUDDY.rule.md`、`AGENTS.template.md`）是注入副本，允许措辞更简，但**条数与顺序必须一致**——由守卫强制。


## 安装

```bash
git clone <你的远程仓库地址> ~/projsourcode/engineering-os
cd ~/projsourcode/engineering-os
./install.sh
```

脚本行为：

- 只对本机**已存在**基础目录的智能体做挂载（Qoder / Claude / OpenCode / MimoCode / Copilot / Agents / CodeBuddy / Devin Desktop）。
- **逐个 skill 建软链接**（而非链接整个 skills 目录），不影响该智能体下用户已有的其它 skill。
- 幂等：已是指向本仓库的正确软链接则跳过；目标位置存在真实目录/文件则先备份为 `<name>.bak.<timestamp>`（同秒撞名时自动追加 `.1`/`.2`…）再链接；重复运行零副作用。
- CodeBuddy：自动挂载到 `~/.codebuddy/skills/`，**IDE 侧需手动开启一次**（见「CodeBuddy 支持」小节）。
- MiMoCode：除技能软链接外，另挂一份**全局内核** `~/.config/mimocode/AGENTS.md` → `.agents/AGENTS.global.md`，一次覆盖所有项目（见「MiMoCode 支持」小节）。
- Qoder（CLI + IDE）：向 `~/.qoder-cn/memory/MEMORY.md`、`~/.qoder/memory/MEMORY.md` **追加**一行「【强制·全局开发内核】」条款（marker 幂等，不改写既有条目）。
- CodeBuddy：只打印指引不动手——用户规则必须 GUI 创建，粘贴源 `.agents/CODEBUDDY.rule.md`。
- 三家合计构成「强制在场矩阵」，详见下节。
- Devin：三形态各自的生效方式见下节。Codex：**只提示不动手**——无论 `~/.codex/AGENTS.md` 是否存在，脚本都不创建、不覆盖，仅打印接入提示（可选软链接方式 `ln -s <仓库>/.agents/AGENTS.md ~/.codex/AGENTS.md`，软链接随仓库自动更新）。Gemini：只打印配置指引，不改用户 settings.json。

## Devin 支持（三形态）

| 形态 | 生效方式 |
| --- | --- |
| **Devin Web / 打开本仓库** | **零配置**——skills 已在 `.agents/skills/` 下，Devin 按 agentskills.io 标准自动扫描；仓库根 `AGENTS.md` 同时自动生效。 |
| **Devin Desktop**（原 Windsurf） | 由 `install.sh` 自动挂载到全局技能目录 `~/.codeium/windsurf/skills/`（该目录名向后兼容未改名），使两个 Skill 在**任何项目**中可用。 |
| **Devin CLI** | 项目级自动扫描 `.devin/skills/` 与 `.agents/skills/`，本仓库直接可用；全局规则为 `~/.config/devin/AGENTS.md`，脚本**只提示不动手**，需手动 `ln -s <仓库>/.agents/AGENTS.md ~/.config/devin/AGENTS.md`。 |

> 仓库根 `AGENTS.md` 是**相对软链接**（`-> .agents/AGENTS.md`），已纳入 git。Windows 用户若 git 未启用符号链接支持，可将其替换为 `.agents/AGENTS.md` 的副本，或在克隆前执行 `git config core.symlinks true`。

## CodeBuddy 支持

2026-08-03 调研核实（官方文档：[CLI Skills](https://www.codebuddy.cn/docs/cli/skills)、[IDE Skills](https://www.codebuddy.cn/docs/ide/Features/Skills)）：CodeBuddy 原生兼容 Agent Skills 标准（SKILL.md + frontmatter），与 Claude Code 生态对齐；项目级目录为 `.codebuddy/skills/`（优先于用户级），**不读** `.agents/skills/`。

| 维度 | 生效方式 |
| --- | --- |
| **挂载点** | 用户级 `~/.codebuddy/skills/`（IDE 与 CLI 共用），由 `install.sh` 自动挂载。 |
| **CLI** | **无需手动**——按 SKILL.md 的 `description` 匹配自动触发；`/skills` 查看面板验证加载，`/engineering-os` 可手动调用。官方 FAQ：技能未触发时首先检查 description 是否清晰。 |
| **IDE** | **需手动开启一次**：在「对话设置 → Skills 列表」勾选开启 `engineering-os` / `quality-contract-gate`，后续会话即可使用；或在输入框直接选择技能（4.10.0+ 输入框已接入 Skills）。 |
| **桥接兜底** | 项目根无 `CODEBUDDY.md` 时，CodeBuddy IDE 与 CLI 都会**自动全文加载仓库根 `AGENTS.md`**——在本仓库内工作时，方法论入口不依赖手动选择 skill。 |

> 挂载采用软链接方式；skills 目录下的软链接是否被 IDE 扫描，官方文档未明文说明。若 IDE 未识别，可在设置页用「导入 Skill」功能指向本仓库目录作为兜底。

## 强制在场矩阵（跨客户端）

目标：**代码相关任务无论什么对话，方法论正文都在 prompt 里**——不依赖模型自觉去检索/调用 Skill（那是概率，实测只有 ~3%）。各客户端的"每会话必定注入"入口形态不同，`install.sh` 分别处理：

| 客户端 | 注入入口 | 挂载方式 | 自动化 |
| --- | --- | --- | --- |
| MiMoCode（桌面 + CLI） | `~/.config/mimocode/AGENTS.md`（`globalFiles()` 首个命中即注入 system prompt） | 软链 → `.agents/AGENTS.global.md` | ✅ 全自动 |
| Qoder CLI | `~/.qoder-cn/memory/MEMORY.md`（每会话全文注入） | marker 守护的**追加**一行强制条款 | ✅ 全自动（幂等，不动既有条目） |
| Qoder IDE | `~/.qoder/memory/MEMORY.md` | 同上 | ✅ 全自动 |
| CodeBuddy IDE | 用户规则（**只能 GUI 创建**，手写文件不生效，见 P-7） | 粘贴源 `.agents/CODEBUDDY.rule.md`，设为 Always | ⚠️ 需手动一次；改内核后要重贴 |
| Claude / Codex / Devin CLI | `~/.claude/CLAUDE.md` · `~/.codex/AGENTS.md` · `~/.config/devin/AGENTS.md` | 本轮未纳入（Codex 位已有真实文件，需合并不能覆盖） | 待办 |

两条不可回避的限制，写下来防止按错误预期验收：

1. **注入是确定的，服从不是**。没有任何客户端提供"强制执行"的口子；本矩阵只是把服从率从"它愿不愿意去调 Skill"抬到"规范正文已在眼前"。
2. **成本**：内核约 3.2KB（≈1.5K token）进**每一个**请求，含闲聊会话。内核首段已写"不适用"出口，让模型对非编码任务直接忽略，但注入本身省不掉。

## MiMoCode 支持（桌面端 + CLI）

2026-09-22 反编译核实（桌面端 `app.asar` 内为未压缩 TS 源码 + 本机运行时数据）：MiMoCode 有**三条互相独立的 Skill 触发路径**，可靠性差别极大，只改 `description` 无法通吃。

| 触发面 | 机制 | 现状 |
| --- | --- | --- |
| **指令文件注入**（最可靠） | `src/session/instruction.ts` 把项目根与全局指令文件按 `Instructions from: <路径>` 原样注入 system prompt | ✅ 已用全局位接入，见下 |
| **检索门控** `skill_search` | 精确匹配 name/alias 子串得 1.0 分必自动加载；否则 `BM25/max×0.55 + coverage×0.35`，top1 **≥0.85** 才自动加载 | ⚠️ 8 月版本（CLI 0.1.12/0.1.13）会在首轮注入"必须调用 skill_search"的提醒，9 月起该提醒消失 → 实际不再被调用 |
| **目录 + 模型自觉** | system prompt 里列 `<available_skills>`（含 description），仅一句 "Invoke a listed skill ... when it is exposed" | ❌ 实测桌面端 29 轮自主加载 1 次（~3%），长 description 在 BM25 下 coverage 仅 9–35%，永远够不到 0.85 |

**接入方式：一份全局指令位覆盖所有项目**（`install.sh` 自动挂载，无需逐项目铺文件）：

```
~/.config/mimocode/AGENTS.md  ->  .agents/AGENTS.global.md
```

- 引擎 `globalFiles()` 按序探测 `$MIMOCODE_CONFIG_DIR/AGENTS.md` → `~/.config/mimocode/AGENTS.md` → `~/.claude/CLAUDE.md`，**首个存在即止（break 语义）**：新建全局位会遮蔽 `~/.claude/CLAUDE.md`，故桥接文件自带完整铁律，不依赖外部拼接。
- `.agents/AGENTS.global.md` 与 `.agents/AGENTS.md` 是**两份文件**：全局位会被注入到任意工作目录，引用路径必须写成绝对路径，故单开一份绝对路径版。改内容只改这一份，软链接即时生效。
- 生效范围已实测：在无技能挂载、无项目内 AGENTS.md 的第三方仓库会话中，桌面端于注入后自主调用 `skill("engineering-os")`；日志中可见 `Instructions from: /Users/heoo0124/.config/mimocode/AGENTS.md`。
- 项目内另有 `.mimocode/skills/**` 与 `.agents/skills/**` 两个被自动扫描的技能根（后者本仓库天然满足），但**发现 ≠ 触发**，仍需上面的注入面来驱动。

### 复现取证（结论怎么验出来的）

```bash
# 各客户端版本的实际触发统计（session.version 可区分桌面端与 CLI）
sqlite3 "file:$HOME/.local/share/mimocode/mimocode.db?mode=ro" \
  "select s.version, count(distinct s.id),
          sum(case when json_extract(p.data,'\$.tool')='skill' then 1 else 0 end),
          sum(case when json_extract(p.data,'\$.tool')='skill_search' then 1 else 0 end)
   from session s join part p on p.session_id=s.id group by 1 order by 2 desc;"
# 读未压缩引擎源码 / 查真实请求体
rg -a -o '.{0,200}AUTO_LOAD_THRESHOLD.{0,200}' "/Applications/Xiaomi MiMo.app/Contents/Resources/app.asar"
rg -a -c '全局开发规范' ~/.local/share/mimocode/log/*.active.log
```

## IDE 插件兼容性

2026-07-30 调研核实：

| IDE 插件 | Skills 支持 | 用户级目录共享 | 生效方式 |
| --- | --- | --- | --- |
| **Qoder**（JetBrains/VS Code 插件） | ✅ | ✅ 与桌面版共享 `~/.qoder/skills/` | **零配置**，本仓库挂载后重启 IDE 即生效（官方："Skills work identically in both Qoder IDE and CLI"） |
| **Claude Code**（JetBrains 插件） | ✅ | ✅ 本质是 CLI 包装，共享 `~/.claude/skills/` | **零配置** |
| **JetBrains AI Assistant**（Junie/Codex） | ✅ | 支持从 `~/.claude/skills/`、`~/.codex/skills/` 导入 | 半自动：UI 一键导入 |
| **GitHub Copilot**（JetBrains 插件） | ⚠️ | ❌ 已知 issue：全局技能未被识别 | 需操作：把 skill 复制/链接到项目 `.agents/skills/`（本仓库项目内使用时天然满足） |
| **Gemini Code Assist**（JetBrains） | 未确认 | 未见官方文档说明 | 待官方明确 |

通用规则：**凡 IDE 插件与其 CLI/桌面版共享用户级配置目录（或本质为 CLI 包装）的，本仓库的软链接挂载零成本生效；独立实现的插件需项目级放置。**

## 仓库位置与软链接注意事项

- 所有挂载均为**绝对路径软链接**，指向本仓库的当前位置。
- **移动或重命名仓库目录会使全部挂载静默失效**：软链接不会报错，只是各智能体读不到 Skill（表现为 Skill "消失"）。
- 恢复方法：在**新位置**重新执行 `./install.sh` 即可——脚本会将指向旧位置的失效链接备份后重建为指向新位置。

## 使用方式概览

- **全流程模式**：从 0 开始新项目，从剧本 01 顺序推进。
- **单点模式**：诉求明确指向某一阶段（如排查 bug、建门禁），直接进对应剧本。
- **中途接入模式**：接手进行中的项目，**先跑"现状诊断 checklist"**判定阶段与挂接点，再进入对应剧本。

路由逻辑、诊断清单与阶段地图详见 [`.agents/skills/engineering-os/SKILL.md`](.agents/skills/engineering-os/SKILL.md)。

## 补丁工作流（持续进化）

1. 任一智能体实战踩坑 → 按格式**追加**对应 Skill 的 `PATCHES.md`（初始状态"待验证"）。
2. 由于是软链接，改动**即时**对本机所有智能体生效，无需重装。
3. `git commit && git push` → 其它机器 `git pull` 即同步全部方法论与补丁。
4. **升格规范**：同一补丁实战验证 ≥2 次后，升格为对应剧本正文的步骤/常见坑，补丁状态改为"已升格至 xx 文件"；补丁只增不删，升格后原条目保留作为出处。

## 新智能体接入

在 `install.sh` 中加一个检测分支即可，例如：

```bash
install_agent "NewAgent" "$HOME/.newagent" "$HOME/.newagent/skills"
```

约定：以基础目录是否存在为检测条件，skills 目录按该智能体的官方约定填写。最新实例是 CodeBuddy（`install_agent "CodeBuddy" "$HOME/.codebuddy" "$HOME/.codebuddy/skills"`）——若该智能体只认全局 AGENTS.md 而无全局 skills 目录约定（如 Devin CLI、Codex），则**只加提示分支、不自动写用户配置文件**。

## 卸载

删除各智能体目录下的软链接即可（仓库本体不受影响）：

```bash
rm ~/.qoder/skills/engineering-os ~/.qoder/skills/quality-contract-gate
rm ~/.config/mimocode/AGENTS.md          # MimoCode 全局内核
# Qoder：手工删掉 ~/.qoder-cn/memory/MEMORY.md 与 ~/.qoder/memory/MEMORY.md 里
#        以「【强制·全局开发内核】」开头的那一行（install.sh 只追加，不改写其它内容）
# 其它智能体同理；若安装时产生过 *.bak.<timestamp> 备份，可按需还原
```
