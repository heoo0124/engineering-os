#!/usr/bin/env python3
# @author: yangtaiwei
"""文档一致性守卫（engineering-os）。

把"散文里写的约定"变成可执行的断言：只要文档与事实源漂移，本脚本就红。
零侵入：只读文档，不修改任何文件。

检查项：
  1. KERNEL-RULES  5 份 agent 面向文件的全局铁律必须条数与顺序完全一致
  2. LINKS         所有 markdown 相对链接必须可解析
  3. DUP-LINES     文档内不得出现重复段落（忽略空行）
  4. FRONTMATTER   SKILL.md 必须含 name 与 description
  5. PATCH-IDS     补丁日志的条目 ID 不得重复
  6. ABS-PATH      硬编码绝对路径仅报告，不阻断（全局位文件必须用绝对路径，属正当例外）

用法：python3 scripts/check_docs.py [--root <仓库根>]
退出码：0 全绿；1 有阻断项失败。
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

# ---- 唯一事实源：7 条全局铁律（顺序即权威顺序） ----
# 每条给一组必须命中的关键词：允许各文件用更简的措辞，但不允许缺条、缺义或错序。
CANON_RULES: list[tuple[str, list[str]]] = [
    ("需求闸门", ["需求未经用户确认不写代码"]),
    ("零侵入", ["验证设施零侵入业务代码"]),
    ("发现修复分离", ["发现与修复分离"]),
    ("阶段出口", ["出口标准未达标不进下一阶段"]),
    ("文档同步", ["关键节点", "维护"]),
    ("环境先问", ["先问开发者"]),
    ("@author", ["@author"]),
]

# 必须携带全局铁律全文的 agent 面向文件
RULE_BEARING_FILES = [
    ".agents/AGENTS.md",
    ".agents/AGENTS.global.md",
    ".agents/CODEBUDDY.rule.md",
    "AGENTS.template.md",
    ".agents/skills/engineering-os/SKILL.md",
]

SKILL_FILES = [
    ".agents/skills/engineering-os/SKILL.md",
    ".agents/skills/quality-contract-gate/SKILL.md",
]

PATCH_LOGS = [
    ".agents/skills/engineering-os/PATCHES.md",
    ".agents/skills/quality-contract-gate/PATCHES.md",
]

PUNCT = "——；。：，、 "


def normalize_rule(text: str) -> str:
    """把一条铁律正文归一成可比较的短标题。"""
    s = text.strip()
    s = re.sub(r"^[\d]+[.、)]\s*", "", s)          # 去掉序号
    s = s.replace("**", "").replace("`", "").replace("_", "")
    # 截断到第一个分隔符，保留主谓短句
    for sep in ("——", "；", "。", "：", "，"):
        if sep in s:
            s = s.split(sep, 1)[0]
            break
    s = re.sub(r"\s+", " ", s).strip()
    return s.strip(PUNCT)


def extract_rules(path: Path) -> list[str]:
    """提取文件中"铁律"小节下的编号条目，归一后返回。"""
    if not path.exists():
        return []
    lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
    rules: list[str] = []
    in_section = False
    for line in lines:
        if re.match(r"^#{1,6}\s", line):
            if "铁律" in line:
                in_section = True
                continue
            if in_section:
                break
        elif in_section and re.match(r"^\s*\d+[.、)]\s+", line):
            rules.append(normalize_rule(line))
    return rules


def check_kernel_rules(root: Path) -> list[str]:
    fails: list[str] = []
    for rel in RULE_BEARING_FILES:
        p = root / rel
        found = extract_rules(p)          # 原始行（未归一），用于关键词匹配与报错
        if not found:
            fails.append(f"  {rel}: 未找到铁律小节")
            continue
        if len(found) != len(CANON_RULES):
            fails.append(f"  {rel}: {len(found)} 条，事实源为 {len(CANON_RULES)} 条")
        # 顺序 + 语义双重校验：第 i 条必须命中第 i 组的全部关键词
        for idx, (label, keywords) in enumerate(CANON_RULES):
            if idx >= len(found):
                fails.append(f"  {rel}: 缺少第 {idx + 1} 条 [{label}]")
                continue
            line = found[idx]
            missing = [k for k in keywords if k not in line]
            if missing:
                fails.append(
                    f"  {rel}: 第 {idx + 1} 条应为 [{label}]，缺关键词 {missing}\n"
                    f"      实际: {line.strip()[:90]}"
                )
    return fails


def check_links(root: Path) -> list[str]:
    fails: list[str] = []
    md_files = [p for p in root.rglob("*.md") if ".git" not in p.parts]
    for p in md_files:
        txt = p.read_text(encoding="utf-8", errors="ignore")
        for m in re.finditer(r"\]\(([^)#\s]+)(?:#[^)]*)?\)", txt):
            target = m.group(1)
            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            if not (p.parent / target).exists():
                fails.append(f"  {p.relative_to(root)}: 断链 -> {target}")
    return fails


def check_duplicate_paragraphs(root: Path) -> list[str]:
    fails: list[str] = []
    for rel in RULE_BEARING_FILES:
        p = root / rel
        if not p.exists():
            continue
        lines = [ln.strip() for ln in p.read_text(encoding="utf-8", errors="ignore").splitlines()]
        lines = [ln for ln in lines if ln]  # 忽略空行
        seen: dict[str, int] = {}
        for ln in lines:
            if len(ln) < 20:  # 短行如标题、分隔符不算
                continue
            if ln in seen:
                fails.append(f"  {rel}: 重复段落（第 {seen[ln]} 与再次出现处）: {ln[:60]}...")
            else:
                seen[ln] = 0
    return fails


def check_frontmatter(root: Path) -> list[str]:
    fails: list[str] = []
    for rel in SKILL_FILES:
        p = root / rel
        if not p.exists():
            fails.append(f"  {rel}: 文件缺失")
            continue
        txt = p.read_text(encoding="utf-8", errors="ignore")
        if not txt.startswith("---"):
            fails.append(f"  {rel}: 缺少 YAML frontmatter")
            continue
        fm = txt.split("---", 2)[1]
        for key in ("name:", "description:"):
            if key not in fm:
                fails.append(f"  {rel}: frontmatter 缺少 {key}")
    return fails


def check_patch_ids(root: Path) -> list[str]:
    fails: list[str] = []
    for rel in PATCH_LOGS:
        p = root / rel
        if not p.exists():
            continue
        ids = re.findall(r"^#{2,3}\s+(P-[\w-]+)", p.read_text(encoding="utf-8", errors="ignore"), re.M)
        dup = {i for i in ids if ids.count(i) > 1}
        if dup:
            fails.append(f"  {rel}: 重复补丁 ID {sorted(dup)}")
    return fails


def report_absolute_paths(root: Path) -> list[str]:
    """仅报告，不阻断。"""
    notes: list[str] = []
    md_files = [p for p in root.rglob("*.md") if ".git" not in p.parts]
    for p in md_files:
        txt = p.read_text(encoding="utf-8", errors="ignore")
        for m in re.finditer(r"/Users/[^\s`\"')]+", txt):
            notes.append(f"  {p.relative_to(root)}: {m.group(0)}")
    return notes


def check_install_sh_syntax(root: Path) -> list[str]:
    p = root / "install.sh"
    if not p.exists():
        return ["  install.sh: 文件缺失"]
    fails: list[str] = []
    r = subprocess.run(["bash", "-n", str(p)], capture_output=True, text=True)
    if r.returncode != 0:
        fails.append(f"  install.sh: bash -n 失败\n{r.stderr.strip()}")
    # bash -n 抓不到的问题：$var 紧跟非 ASCII 字符时，该非 ASCII 序列被吞进变量名。
    # 在 set -u 下等于 unbound variable 崩溃；不加 set -u 时则静默插值失败。
    # 只扫非注释行，注释里写成 .bak.$TS.1 之类无害。
    for i, line in enumerate(p.read_text(encoding="utf-8", errors="ignore").splitlines(), 1):
        stripped = line.lstrip()
        if stripped.startswith("#"):
            continue
        for m in re.finditer(r"\$[A-Za-z_][A-Za-z0-9_]*", line):
            end = m.end()
            if end < len(line) and ord(line[end]) > 127:
                fails.append(
                    f"  install.sh:{i}: {m.group(0)} 后紧跟非 ASCII 字符 "
                    f"'{line[end]}'，请改用 ${{{m.group(0)[1:]}}} 加花括号"
                )
                break
    return fails


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=None)
    args = ap.parse_args()
    root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parent.parent

    checks = [
        ("KERNEL-RULES", check_kernel_rules(root)),
        ("LINKS", check_links(root)),
        ("DUP-LINES", check_duplicate_paragraphs(root)),
        ("FRONTMATTER", check_frontmatter(root)),
        ("PATCH-IDS", check_patch_ids(root)),
        ("INSTALL-SH", check_install_sh_syntax(root)),
    ]

    print(f"== 文档一致性守卫 == root={root}")
    failed = 0
    for name, fails in checks:
        if fails:
            failed += 1
            print(f"[FAIL] {name}")
            for f in fails:
                print(f)
        else:
            print(f"[ ok ] {name}")

    notes = report_absolute_paths(root)
    if notes:
        print(f"[info] ABS-PATH {len(notes)} 处硬编码绝对路径（不阻断，全局位文件属正当例外）")

    print()
    if failed:
        print(f"结果：{failed} 项阻断失败")
        return 1
    print("结果：全绿")
    return 0


if __name__ == "__main__":
    sys.exit(main())
