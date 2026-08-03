#!/usr/bin/env bash
# engineering-os 跨智能体分发安装脚本
# 用法：./install.sh
# 行为：检测本机已存在的智能体基础目录，逐个 skill 建软链接指向本仓库。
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
    local bak
    bak="$(backup_dst "$dst")"
    mv "$dst" "$bak"
    ln -s "$src" "$dst"
    RESULT="$name: 已挂载（原软链接指向 $current，已备份为 $(basename "$bak")）"
    return 0
  fi

  if [ -e "$dst" ]; then
    # 真实目录/文件占位：备份后链接，绝不覆盖删除
    local bak
    bak="$(backup_dst "$dst")"
    mv "$dst" "$bak"
    ln -s "$src" "$dst"
    RESULT="$name: 已挂载（原有真实文件已备份为 $(basename "$bak")）"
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
# CodeBuddy（腾讯，2026-08-03 调研）：用户级技能目录 ~/.codebuddy/skills/，IDE 与 CLI 共用；
# IDE 侧需在「对话设置 → Skills 列表」手动开启（详见 README「CodeBuddy 支持」小节）
install_agent "CodeBuddy" "$HOME/.codebuddy"       "$HOME/.codebuddy/skills"
# Devin Desktop（原 Windsurf，2026-06 迁移完成）：全局技能目录保持向后兼容未改名
install_agent "Devin Desktop" "$HOME/.codeium/windsurf" "$HOME/.codeium/windsurf/skills"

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
