# templates.md — 可复制模板

> 四个模板均来自真实项目落地形态，`<>` 标注处按技术栈/项目替换。命令示例为 Python 生态，其他栈按 reference.md 选型表替换。

## 一、Makefile 门禁骨架

```makefile
# ============================================================================
# <项目名> 质量门禁
# ▎覆盖率：实测 <X>%，阈值 <X-2>，爬坡计划：每轮 +5 至 85 封顶
# ▎豁免清单：<存量 lint 豁免逐条登记：文件 + 规则 + 理由>
# ▎markers 分层：slow(性能)、resilience(健壮性) 归 gate-deep
# 约定：实测数据变化时同步更新本注释与门禁说明文档
# ============================================================================

COV_THRESHOLD := <实测-2>

.PHONY: gate-fast gate-deep check-services mutation schema-snapshot

# 快速门禁：每次提交必跑，任一步失败即失败
gate-fast:
	<静态检查命令>                      # ruff check src/ tests/
	<高危安全扫描命令>                  # bandit -r src -lll -q
	<测试+覆盖率命令>                   # pytest -m "not slow and not resilience" \
	                                   #   --cov=src --cov-fail-under=$(COV_THRESHOLD)

# 深度门禁环境前置检查：依赖服务任一不可达即 exit 1，
# 拒绝运行——防止用例全 skip 仍返回 0 的假绿灯（关键！）
check-services:
	@<探测脚本：逐个 TCP 探测 MySQL/Redis/... 端口；\
	  有不可达 → 打印哪些服务挂了并 exit 1；全可达 → 打印通过>

# 深度门禁：合并主干/发版前跑；目录分别判断分别执行，
# 皆缺时提示跳过——门禁脚本先于测试交付时也可安全运行
gate-deep: check-services
	@if [ -d tests/resilience ]; then <pytest tests/resilience/ -m "">; fi
	@if [ -d tests/perf ]; then <pytest tests/perf/ -m "">; fi
	@if [ ! -d tests/resilience ] && [ ! -d tests/perf ]; then \
		echo "[gate-deep] 健壮性/性能层尚未交付，跳过"; fi
	$(MAKE) mutation

# 变异测试：非阻断（|| true），仅观察杀灭率，不卡门禁
mutation:
	<变异测试命令> || true              # mutmut run
	-<结果展示命令>                     # mutmut results

# 契约快照：有意变更 API 后运行并 review diff，与代码同提交
schema-snapshot:
	<快照生成脚本>
```

## 二、Gherkin feature 模板

```gherkin
# language: zh-CN
功能: <业务能力名，如：账号推送行为>
  <2-3 行描述该能力的完整业务规则，本段即需求文档：
  正常路径 + 重试/上限等边界规则 + 排除条件>

  场景: <正常路径：动作 → 预期状态>
    假如 <前置状态，如：部署模式为 saas 且存在启用的推送目标>
    当 <触发动作，如：一个账号完成手动授权>
    那么 <可观测结果，断言状态/数据，如：该账号标记为等待推送>

  场景: <失败路径：失败后计数与状态>
    假如 <前置状态>
    并且 <故障条件，如：下游接口返回 500>
    当 <触发动作>
    那么 <重试计数 +1 且保持等待等精确断言>

  场景: <边界：达到上限后的终态>
    假如 <已失败 N-1 次的前置状态>
    当 <再次触发>
    那么 <置为最终失败、不再重试>

  场景: <排除条件：不应参与的对象>
    假如 <排除态，如：已软删除的账号>
    那么 <集合中不包含该对象>
```

要点：场景覆盖"正常 + 失败重试 + 上限终态 + 排除条件"四类；断言写可观测结果（状态字段/集合成员），不写实现细节。

## 三、API schema 快照测试模式（三要素：生成 + 对比 + 更新指引）

```python
"""schema 快照守护：运行时 schema 与快照文件深度对比。
不一致时输出可读 unified diff（限前 50 行），提示走 make schema-snapshot 更新。
纯进程内测试，不依赖外部服务。
"""
import difflib, itertools, json
from pathlib import Path
import pytest

SNAPSHOT_PATH = Path(__file__).resolve().parents[2] / "<schema-snapshot.json>"
UPDATE_HINT = "如属有意变更请运行 make schema-snapshot 更新快照并 review diff"

def _canonical_lines(schema: dict) -> list[str]:
    # key 排序后的稳定 JSON 文本行，口径须与生成脚本一致
    return json.dumps(schema, indent=2, ensure_ascii=False, sort_keys=True).splitlines()

def test_schema_matches_snapshot():
    if not SNAPSHOT_PATH.exists():
        pytest.fail(f"快照缺失: {SNAPSHOT_PATH}，先运行 make schema-snapshot 生成并入库")

    current = json.loads(json.dumps(<运行时导出 schema>))   # 序列化归一消除类型差异
    snapshot = json.loads(SNAPSHOT_PATH.read_text(encoding="utf-8"))
    if current == snapshot:
        return

    diff = list(itertools.islice(difflib.unified_diff(
        _canonical_lines(snapshot), _canonical_lines(current),
        fromfile="快照", tofile="当前运行时", lineterm=""), 50))
    pytest.fail("schema 与快照不一致（diff 前 50 行）：\n" + "\n".join(diff) + f"\n\n{UPDATE_HINT}")
```

三要素缺一不可：**生成**（独立脚本/make 目标，与测试同口径序列化）、**对比**（深度相等 + 可读 diff，失败信息本身可判因）、**更新指引**（失败信息告诉人"有意变更怎么办、无意漂移先查实现"）。建成后立即做自证实验：篡改一个字段确认变红。

## 四、发现报告结构

```markdown
# 健壮性验证发现报告

> <验证范围：故障注入 + 并发竞态 + 重试边界 + 性能压测>
> 环境：<机器/依赖服务版本/日期>；B 组各项与测试中 TODO-IMPROVEMENT 注释一一对应。

## A. 已验证正确并被守护的行为
| # | 已守护行为（一句话 + 关键断言点） | 证据（测试文件::用例名） |
| --- | --- | --- |
| A-1 | ... | ... |

## B. 待改进缺陷（只记录不修复，零侵入）
评级口径：Major = 影响故障恢复/数据一致性/可感知容量瓶颈；Minor = 语义歧义/可观测性欠缺/仅边界或规模下显现。

### B-1 <一句话现象> —— Major|Minor
- **现象**：<触发条件下的实际行为，与预期的差距>
- **根因位置**：<文件 + 函数 + 为什么>
- **证据**：<测试用例名（按当前实际行为断言 + TODO-IMPROVEMENT 标注）>
- **建议修复方向**：<最小改动方向；根本解法可另列>

## 性能基线快照
<关键端点/任务的 P50/P95/P99 表格，注明"仅作同环境纵向对比">

## 下一轮修复优先级建议
<P0/P1/P2 排序，每条一句话理由（收益/成本/连带关系）>
```
