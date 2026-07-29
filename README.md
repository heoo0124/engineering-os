# engineering-os

个人软件工程方法论操作系统——一套跨智能体共享的全生命周期剧本集（需求分析 → 交付复盘），以 Skill 形式分发到本机各 AI 编码智能体，单一仓库维护、软链接分发、git 同步。

## 定位

- **单一事实源**：所有方法论内容只存在于本仓库 `.agents/skills/` 下，各智能体通过软链接挂载，改一处处处生效。
- **两个 Skill**：
  - `engineering-os`：主剧本（路由器 + 01–09 阶段剧本 + 工具映射 + 补丁日志）。
  - `quality-contract-gate`：质量契约门禁（被剧本 07 薄封装调用，也可独立使用）。
- **AGENTS.md 桥接**：`.agents/AGENTS.md` 为一页纸摘要，供只认 AGENTS.md 的智能体（Codex/Cursor）使用。

## 目录结构

```
engineering-os/
├── install.sh                  # 跨智能体安装脚本（幂等可重跑）
├── README.md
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

- 只对本机**已存在**基础目录的智能体做挂载（Qoder / Claude / OpenCode / MimoCode / Copilot / Agents）。
- **逐个 skill 建软链接**（而非链接整个 skills 目录），不影响该智能体下用户已有的其它 skill。
- 幂等：已是指向本仓库的正确软链接则跳过；目标位置存在真实目录/文件则先备份为 `<name>.bak.<timestamp>`（同秒撞名时自动追加 `.1`/`.2`…）再链接；重复运行零副作用。
- Codex：**只提示不动手**——无论 `~/.codex/AGENTS.md` 是否存在，脚本都不创建、不覆盖，仅打印接入提示（可选软链接方式 `ln -s <仓库>/.agents/AGENTS.md ~/.codex/AGENTS.md`，软链接随仓库自动更新）。Gemini：只打印配置指引，不改用户 settings.json。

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

约定：以基础目录是否存在为检测条件，skills 目录按该智能体的官方约定填写。

## 卸载

删除各智能体目录下的软链接即可（仓库本体不受影响）：

```bash
rm ~/.qoder/skills/engineering-os ~/.qoder/skills/quality-contract-gate
# 其它智能体同理；若安装时产生过 *.bak.<timestamp> 备份，可按需还原
```
