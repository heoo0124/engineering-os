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
- 幂等：已是指向本仓库的正确软链接则跳过；目标位置存在真实目录/文件则先备份为 `<name>.bak.<timestamp>` 再链接；重复运行零副作用。
- Codex：仅在 `~/.codex/AGENTS.md` 不存在时创建桥接副本，已存在则提示手动合并。Gemini：只打印配置指引，不改用户 settings.json。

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
