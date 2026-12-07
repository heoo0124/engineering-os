#!/usr/bin/env bash
# engineering-os 跨智能体分发安装脚本
# 用法：./install.sh
# 行为：检测本机已存在的智能体基础目录，逐个 skill 建软链接指向本仓库；另挂 MimoCode 全局 AGENTS.md 桥接。
# 幂等：正确软链接→跳过；真实目录/文件占位→先备份为 <name>.bak.<timestamp>（撞名时追加 .1/.2…）再链接。
# 红线：不删除用户任何文件（备份用 mv），不覆盖非本仓库内容。
set -euo pipefail

# 解析脚本真实路径：兼容通过软链接调用（macOS readlink 无 -f，用循环解析）
SCRIPT_PATH="${BASH_SOURCE[0]}"
while [ -L "$SCRIPT_PATH" ]; do
  LINK_TARGET="$(readlink "$SCRIPT_PATH")"
  case "$LINK_TARGET" in
    /*) SCRIPT_PATH="$LINK_TARGET" ;;
    *)  SCRIPT_PATH="$(dirname "$SCRIPT_PATH")/$LINK_TARGET" ;;
  esac
done
REPO_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
SKILLS_SRC="$REPO_DIR/.agents/skills"
SKILLS=(engineering-os quality-contract-gate)
TS="$(date +%s)"

# 源目录保护：源缺失则立即报错退出，防止生成指向不存在路径的坏链接
if [ ! -d "$SKILLS_SRC" ]; then
  echo "错误：skills 源目录不存在：$SKILLS_SRC" >&2
  exit 1
fi
for name in "${SKILLS[@]}"; do
  if [ ! -d "$SKILLS_SRC/$name" ]; then
    echo "错误：skill 源目录不存在：$SKILLS_SRC/$name" >&2
    exit 1
  fi
done

SUMMARY=()
RESULT=""

# backup_dst <目标路径>：输出一个不存在的备份名（.bak.$TS，撞名时依次尝试 .bak.$TS.1、.bak.$TS.2…）
backup_dst() {
  local dst="$1" bak="$1.bak.$TS" i=1
  while [ -e "$bak" ] || [ -L "$bak" ]; do
    bak="$dst.bak.$TS.$i"
    i=$((i + 1))
  done
  printf '%s' "$bak"
}

# link_single <源文件> <目标路径>：结果写入全局 RESULT。单文件挂载（用于 AGENTS.md 等指令位桥接）
link_single() {
  local src="$1" dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ]; then
    local current
    current="$(readlink "$dst")"
    if [ "$current" = "$src" ]; then
      RESULT="跳过（已是指向本仓库的软链接）"
      return 0
    fi
    # 指向别处的软链接：备份后重建（mv 不删除任何数据）
    local bak
    bak="$(backup_dst "$dst")"
    mv "$dst" "$bak"
    ln -s "$src" "$dst"
    RESULT="已挂载（原软链接指向 ${current}，已备份为 $(basename "$bak")）"
    return 0
  fi

  if [ -e "$dst" ]; then
    # 真实目录/文件占位：备份后链接，绝不覆盖删除
    local bak
    bak="$(backup_dst "$dst")"
    mv "$dst" "$bak"
    ln -s "$src" "$dst"
    RESULT="已挂载（原有真实文件已备份为 $(basename "$bak")）"
    return 0
  fi

  ln -s "$src" "$dst"
  RESULT="已挂载（新建软链接）"
}

# link_skill <目标 skills 目录> <skill 名>：结果写入全局 RESULT
link_skill() {
  local target_dir="$1" name="$2"
  link_single "$SKILLS_SRC/$name" "$target_dir/$name"
  RESULT="$name: $RESULT"
}

# install_agent <智能体名> <基础目录> <skills 目录>
install_agent() {
  local agent="$1" base="$2" skills_dir="$3"
  if [ ! -d "$base" ]; then
    SUMMARY+=("[$agent] 跳过：$base 不存在")
    return 0
  fi
  local name
  for name in "${SKILLS[@]}"; do
    RESULT=""
    link_skill "$skills_dir" "$name"
    SUMMARY+=("[$agent] $RESULT")
  done
}

echo "== engineering-os install =="
echo "仓库位置: $REPO_DIR"
echo ""

install_agent "Qoder"    "$HOME/.qoder"           "$HOME/.qoder/skills"
install_agent "Claude"   "$HOME/.claude"          "$HOME/.claude/skills"
install_agent "OpenCode" "$HOME/.config/opencode" "$HOME/.config/opencode/skills"
install_agent "MimoCode" "$HOME/.config/mimocode" "$HOME/.config/mimocode/skills"
install_agent "Copilot"  "$HOME/.copilot"         "$HOME/.copilot/skills"
install_agent "Agents"   "$HOME/.agents"          "$HOME/.agents/skills"
# CodeBuddy（腾讯，2026-08-03 调研）：用户级技能目录 ~/.codebuddy/skills/，IDE 与 CLI 共用；
# IDE 侧需在「对话设置 → Skills 列表」手动开启（详见 README「CodeBuddy 支持」小节）
install_agent "CodeBuddy" "$HOME/.codebuddy"       "$HOME/.codebuddy/skills"
# Devin Desktop（原 Windsurf，2026-06 迁移完成）：全局技能目录保持向后兼容未改名
install_agent "Devin Desktop" "$HOME/.codeium/windsurf" "$HOME/.codeium/windsurf/skills"

# MimoCode 全局指令桥接（2026-09-22 反编译核实）：引擎 src/session/instruction.ts 的 globalFiles()
# 按序探测 $MIMOCODE_CONFIG_DIR/AGENTS.md → ~/.config/mimocode/AGENTS.md → ~/.claude/CLAUDE.md，
# **首个存在即注入 system prompt**（是 break 不是全量）。放全局位可一次覆盖所有项目，
# 免去逐项目投放；因探测顺序在前，它会遮蔽 ~/.claude/CLAUDE.md，故桥接文件需自带完整规则。
if [ -d "$HOME/.config/mimocode" ]; then
  if [ ! -f "$REPO_DIR/.agents/AGENTS.global.md" ]; then
    echo "错误：全局桥接文件不存在：$REPO_DIR/.agents/AGENTS.global.md" >&2
    exit 1
  fi
  RESULT=""
  link_single "$REPO_DIR/.agents/AGENTS.global.md" "$HOME/.config/mimocode/AGENTS.md"
  SUMMARY+=("[MimoCode 全局桥接] AGENTS.md: $RESULT")
else
  SUMMARY+=("[MimoCode 全局桥接] 跳过：~/.config/mimocode 不存在")
fi

# Qoder（CLI 与 IDE 两个变体）无全局 AGENTS.md 位，但 ~/.<variant>/memory/MEMORY.md
# 会被**每个会话全文注入**——等价于全局指令位。此处只做 marker 守护的追加：
# 已含条款则跳过，绝不改写或删除既有条目（追加是纯增量，可手工回退）。
KERNEL_MARKER="【强制·全局开发内核】"
# 铁律条数从事实源动态读取，避免此处硬编码的"六条/七条"与 SKILL.md 漂移。
# 读取失败（文件缺失/格式变化）时退化为不写条数，绝不写死一个可能过时的数字。
SKILL_SRC="$SKILLS_SRC/engineering-os/SKILL.md"
RULE_COUNT=""
if [ -f "$SKILL_SRC" ]; then
  RULE_COUNT="$(awk '/^## 四、全局铁律/{f=1;next} f&&/^## /{exit} f&&/^[0-9]+\./{c++} END{print c+0}' "$SKILL_SRC")"
fi
if [ -n "$RULE_COUNT" ] && [ "$RULE_COUNT" -gt 0 ] 2>/dev/null; then
  RULE_PHRASE="按其 ${RULE_COUNT} 条铁律与剧本入口执行"
else
  RULE_PHRASE="按其全局铁律与剧本入口执行"
fi
KERNEL_LINE="- ${KERNEL_MARKER}任何代码相关任务（含看代码/熟悉项目/改bug/重构/迁移/建门禁/复盘，**只读也算**）动手前先读 ${REPO_DIR}/.agents/AGENTS.global.md，${RULE_PHRASE}；项目专用技能与之并行不互斥"
ensure_kernel_line() {
  local label="$1" mem="$2"
  if [ ! -f "$mem" ]; then
    SUMMARY+=("[$label] 跳过：$mem 不存在")
    return 0
  fi
  if grep -qF "$KERNEL_MARKER" "$mem"; then
    SUMMARY+=("[$label] 跳过：内核条款已在 $mem")
    return 0
  fi
  printf '%s\n' "$KERNEL_LINE" >> "$mem"
  SUMMARY+=("[$label] 已追加内核条款到 ${mem}（该文件每会话全文注入）")
}
ensure_kernel_line "Qoder CLI" "$HOME/.qoder-cn/memory/MEMORY.md"
ensure_kernel_line "Qoder IDE" "$HOME/.qoder/memory/MEMORY.md"

# CodeBuddy：用户规则无文件挂载点（P-7 实证：IDE 只读 GUI 创建的规则，手写 ~/.codebuddy/rules/ 不生效）
# → 与 Codex/Devin CLI 同策略，只提示不动手。
if [ -d "$HOME/.codebuddy" ]; then
  SUMMARY+=("[CodeBuddy 规则] 提示：需在 IDE 内 GUI 创建（设置 → Rules → Create Rule → User Rule → Always），粘贴源为 $REPO_DIR/.agents/CODEBUDDY.rule.md；改该文件后要重贴一次。项目根 CODEBUDDY.md/AGENTS.md 会被全文加载，可作兜底")
else
  SUMMARY+=("[CodeBuddy 规则] 跳过：~/.codebuddy 不存在")
fi

# Devin CLI：官方只约定全局 AGENTS.md（~/.config/devin/AGENTS.md），无全局 skills 目录约定
# → 与 Codex 同策略，只提示不动手；项目内 .agents/skills/ 本就自动扫描，无需挂载
if [ -d "$HOME/.config/devin" ]; then
  SUMMARY+=("[Devin CLI] 提示：Devin CLI 会自动读取项目内 .agents/skills/ 与仓库根 AGENTS.md，本仓库天然零配置生效；如需全局规则可手动执行 ln -s $REPO_DIR/.agents/AGENTS.md ~/.config/devin/AGENTS.md（本脚本不自动写全局 AGENTS.md；若已存在请先自行备份）")
else
  SUMMARY+=("[Devin CLI] 跳过：~/.config/devin 不存在")
fi

# Codex：AGENTS.md 桥接只提示不动手（不自动创建/覆盖任何文件）
if [ -d "$HOME/.codex" ]; then
  if [ -e "$HOME/.codex/AGENTS.md" ]; then
    SUMMARY+=("[Codex] 提示：~/.codex/AGENTS.md 已存在，本脚本不改动；如需接入请手动合并 $REPO_DIR/.agents/AGENTS.md 的内容，或改用软链接 ln -s $REPO_DIR/.agents/AGENTS.md ~/.codex/AGENTS.md（先自行备份原文件）")
  else
    SUMMARY+=("[Codex] 提示：本脚本不自动创建 ~/.codex/AGENTS.md；如需接入可执行 ln -s $REPO_DIR/.agents/AGENTS.md ~/.codex/AGENTS.md（软链接随仓库自动更新）")
  fi
else
  SUMMARY+=("[Codex] 跳过：~/.codex 不存在")
fi

# Gemini：只打印配置指引，不修改用户 settings.json
if [ -d "$HOME/.gemini" ]; then
  SUMMARY+=("[Gemini] 提示：请手动在 ~/.gemini/settings.json 的 contextFileName 加入 AGENTS.md，或将 $REPO_DIR/.agents/AGENTS.md 并入 ~/.gemini/GEMINI.md（本脚本不改动用户配置）")
else
  SUMMARY+=("[Gemini] 跳过：~/.gemini 不存在")
fi

echo "== 安装摘要 =="
for line in "${SUMMARY[@]}"; do
  echo "  $line"
done
echo ""
echo "完成。重复运行本脚本零副作用。"
