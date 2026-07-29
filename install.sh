#!/usr/bin/env bash
# engineering-os 跨智能体分发安装脚本
# 用法：./install.sh
# 行为：检测本机已存在的智能体基础目录，逐个 skill 建软链接指向本仓库。
# 幂等：正确软链接→跳过；真实目录/文件占位→先备份为 <name>.bak.<timestamp> 再链接。
# 红线：不删除用户任何文件（备份用 mv），不覆盖非本仓库内容。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$REPO_DIR/.agents/skills"
SKILLS=(engineering-os quality-contract-gate)
TS="$(date +%s)"

SUMMARY=()
RESULT=""

# link_skill <目标 skills 目录> <skill 名>：结果写入全局 RESULT
link_skill() {
  local target_dir="$1" name="$2"
  local src="$SKILLS_SRC/$name"
  local dst="$target_dir/$name"

  mkdir -p "$target_dir"

  if [ -L "$dst" ]; then
    local current
    current="$(readlink "$dst")"
    if [ "$current" = "$src" ]; then
      RESULT="$name: 跳过（已是指向本仓库的软链接）"
      return 0
    fi
    # 指向别处的软链接：备份后重建（mv 不删除任何数据）
    mv "$dst" "$dst.bak.$TS"
    ln -s "$src" "$dst"
    RESULT="$name: 已挂载（原软链接指向 $current，已备份为 $name.bak.$TS）"
    return 0
  fi

  if [ -e "$dst" ]; then
    # 真实目录/文件占位：备份后链接，绝不覆盖删除
    mv "$dst" "$dst.bak.$TS"
    ln -s "$src" "$dst"
    RESULT="$name: 已挂载（原有真实文件已备份为 $name.bak.$TS）"
    return 0
  fi

  ln -s "$src" "$dst"
  RESULT="$name: 已挂载（新建软链接）"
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

# Codex：AGENTS.md 桥接（不自动覆盖已有文件）
if [ -d "$HOME/.codex" ]; then
  if [ -e "$HOME/.codex/AGENTS.md" ]; then
    SUMMARY+=("[Codex] 跳过：~/.codex/AGENTS.md 已存在，请手动合并 $REPO_DIR/.agents/AGENTS.md 的内容")
  else
    cp "$REPO_DIR/.agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
    SUMMARY+=("[Codex] 已创建 ~/.codex/AGENTS.md 桥接副本（副本不随仓库自动更新，更新后请重跑手动合并）")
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
