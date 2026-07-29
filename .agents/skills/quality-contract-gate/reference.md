# reference.md — 工具选型与判定标准

> 原则：给默认项而非罗列选项。默认项均在真实项目验证过或为该生态事实标准；替换前先确认默认项确实不适用。

## 一、跨技术栈工具选型表

每个门禁关卡按技术栈取默认工具：

| 关卡 | Python | JS/TS | Java | Go |
| --- | --- | --- | --- | --- |
| 静态检查（阻断） | ruff | eslint（+typescript-eslint） | Checkstyle + Error Prone | go vet + staticcheck |
| 安全扫描（阻断，仅高危） | bandit（`-lll` 只卡 High） | eslint-plugin-security + `npm audit --audit-level=high` | SpotBugs + find-sec-bugs | gosec |
| 测试框架 | pytest | vitest（Vite 生态零配置；遗留项目 jest） | JUnit 5 | go test |
| 覆盖率 | pytest-cov（`--cov-fail-under`） | vitest --coverage（v8 provider） | JaCoCo（check 规则卡阈值） | go test -cover + go-test-coverage 卡阈值 |
| BDD | pytest-bdd（与 pytest 生态无缝，支持中文 Gherkin） | @cucumber/cucumber | Cucumber-JVM | godog |
| 变异测试 | mutmut（3.x 用 pyproject `[tool.mutmut]` 配置；异步/ORM/Celery 已验证兼容） | @stryker-mutator（vitest/jest runner 均支持） | PIT（pitest，Maven/Gradle 插件成熟） | go-mutesting（生态较弱，试点从严判定） |
| 类型检查（观察不阻断） | mypy | tsc --noEmit（TS 项目本身即阻断，可直接入 gate-fast） | 编译器自带 | 编译器自带 |
| API 快照 | 框架导出 OpenAPI（FastAPI `app.openapi()`）→ JSON 快照 | 同左（后端框架导出）或 openapi-typescript 生成类型 | springdoc-openapi 导出 | swag / oapi-codegen |

选型理由（一句话版）：
- **Python**：ruff 一个工具覆盖 lint+import+现代语法，速度快一个量级；bandit `-lll` 只报 High 保证信号确定性；mutmut 3.x fork 模式对 async/真实 DB 全兼容（实测 0 timeout 0 报错）。
- **JS/TS**：vitest 与 Vite 共享配置且速度快；stryker 是 JS 变异测试唯一成熟选项。
- **Java**：PIT 是所有语言里最成熟的变异测试工具，Java 项目变异测试试点成本最低。
- **Go**：静态与类型由编译器兜底，门禁重心放在 staticcheck + 竞态检测（`go test -race` 应纳入 gate-deep）。

## 二、变异测试 go/no-go 判定标准

试点方法：选 2-3 个**纯逻辑核心模块**（加密/安全/状态机类，避开胶水代码），配置只变异这些文件 + 关联测试子集，跑一轮拿数据。

| 维度 | Go 条件 | No-go 信号 |
| --- | --- | --- |
| 耗时 | 试点范围一轮 <5min（参考：382 变异 <1min） | 单轮 >30min 且无法用测试子集/并行压下来 |
| 兼容性 | 0 timeout、0 崩溃、0 框架冲突（async/ORM/任务队列全链路跑通） | 事件循环冲突、DB 连接跨进程复用报错等需 hack 才能跑 |
| 信号质量 | 存活变异中能人工确认出真实测试盲区（非全是等价变异） | 存活几乎全为等价变异或"需集成环境才能断言"的噪声 |
| 杀灭率基线 | 无硬门槛——低杀灭率恰是价值所在（暴露盲区）；但每批**扩大范围前**须补测把该批杀灭率提到 ≥70% 再纳入 | — |

Go 之后的约束（固定三条）：
1. 始终非阻断（`|| true`），杀灭率作观察指标——硬卡阈值会逼出凑数测试；
2. 分批推广：纯逻辑 → service 层 → api/任务层，每批先补测再纳入；
3. 慢 runner 模块优先补纯单元级测试（脱离 DB/网络），既提杀灭率又提速。

已知假阴性模式：模块级全局状态（单例、注册表）在 clean run 阶段初始化后被 fork 继承，会掩盖变异——对这类代码写显式重置状态的定向测试。

## 三、覆盖率阈值策略

- **起步**：阈值 = 当前实测值向下取整再 -2（如实测 86.6% → 阈值 84；若实测很低如 40%，取 38 起步，先保住存量）。ec_fire 实践取了更保守的"实测以下最近台阶"（86.63% → 75），团队信心不足时可用。
- **爬坡**：每轮迭代 +5，随测试补充逐轮上调；只升不降，降阈值需书面理由。
- **封顶**：85 封顶。不追求把阈值顶到实测值——阈值是下限约束，留出重构缓冲；最后 10-15% 通常是防御分支与胶水代码，强推会产生凑数测试。
- **必配套**：omit 生成代码/迁移脚本/脚手架目录，否则阈值失真；实测值变化时同步更新门禁脚本注释与门禁说明文档。
- **提醒**：覆盖率达标 ≠ 断言充分（86% 覆盖率下变异杀灭率仅 51% 的实测教训），核心模块的测试质量以变异测试为准。
