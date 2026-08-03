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
├── README.md
├── AGENTS.md -> .agents/AGENTS.md   # 标准位软链接（Devin/Codex 等在仓库根查找）
└── .agents/
    ├── AGENTS.md               # 桥接摘要（Codex/Cursor 用）
    └── skills/
        ├── engineering-os/
        │   ├── SKILL.md        # 主路由器：进入方式 / 阶段地图 / 全局铁律
        │   ├── playbooks/      # 01-09 阶段剧本（09 为运维部署预留插槽）
        │   ├── reference.md    # 六语言工具映射
        │   └── PATCHES.md      # 全局补丁日志
        └── quality-contract-gate/
            ├── SKILL.md
            ├── reference.md
            ├── templates.md
            └── PATCHES.md
```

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
# 其它智能体同理；若安装时产生过 *.bak.<timestamp> 备份，可按需还原
```
