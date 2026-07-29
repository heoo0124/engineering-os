# reference.md — 六语言工具映射

方法论与工具解耦：剧本只说"做什么"，本文件回答"在这个语言里用什么做"。**给默认项而非罗列候选**——默认项直接用，除非项目已有既定选择或默认项实测不兼容（届时把结论记入 PATCHES.md）。

各维度的使用策略（阈值爬坡、变异测试 go/no-go 判定等）以 quality-contract-gate Skill 的 reference 为准，本表只解决"选什么"。

## Python

| 维度 | 默认项 | 一句理由 |
|---|---|---|
| 构建 | uv + pyproject.toml | 依赖解析与虚拟环境一体，速度碾压 pip 工作流 |
| 测试框架 | pytest | fixture/marker/参数化生态事实标准，marker 天然支撑 gate 分层 |
| 静态分析 | ruff（lint+format）+ mypy | ruff 一个工具顶多件套且极快；mypy 管类型 |
| 安全扫描 | bandit + pip-audit | 一个扫代码模式、一个扫依赖漏洞，互补且零配置起步 |
| 覆盖率 | coverage.py（pytest-cov） | pytest 原生集成，阈值可直接做门禁阻断项 |
| 变异测试 | mutmut | 配置最少即可跑通，适合小模块试点策略 |
| 调试手段 | pdb/breakpoint() + structlog 结构化日志 | 内置零依赖；结构化日志让证据可检索 |

## JS / TS

| 维度 | 默认项 | 一句理由 |
|---|---|---|
| 构建 | Vite（应用）/ tsup（库） | 秒级冷启动；库场景 tsup 零配置出双格式产物 |
| 测试框架 | Vitest | 与 Vite 同配置体系，速度快且兼容 Jest API |
| 静态分析 | ESLint + tsc --noEmit | ESLint 管风格与缺陷模式，tsc 独立跑管类型 |
| 安全扫描 | npm audit（CI 中 audit-ci 阻断高危） | 内置免装，先用起来再考虑更重的方案 |
| 覆盖率 | Vitest 内置（v8 provider） | 免额外插桩，一个开关出报告 |
| 变异测试 | Stryker | JS 生态唯一成熟选项，支持 Vitest runner |
| 调试手段 | Node --inspect + 浏览器 DevTools | 前后端同一套协议，断点/性能剖析一体 |

## Java

| 维度 | 默认项 | 一句理由 |
|---|---|---|
| 构建 | Maven | 生命周期约定强、插件生态最全，团队间迁移成本最低 |
| 测试框架 | JUnit 5 + Mockito | 事实标准，@Tag 支撑 gate 分层 |
| 静态分析 | SpotBugs + Checkstyle | 一个抓缺陷模式、一个管风格，各司其职 |
| 安全扫描 | OWASP Dependency-Check | 依赖漏洞扫描的 JVM 生态默认答案 |
| 覆盖率 | JaCoCo | Maven 插件一行接入，阈值可绑定 verify 阶段阻断 |
| 变异测试 | PIT (pitest) | JVM 变异测试唯一成熟选项，报告可读性好 |
| 调试手段 | IDE 远程调试（JDWP）+ SLF4J/Logback | JDWP 对容器内进程同样有效；日志走门面不锁实现 |

## PHP

| 维度 | 默认项 | 一句理由 |
|---|---|---|
| 构建 | Composer | 唯一事实标准，scripts 节可承载门禁命令 |
| 测试框架 | PHPUnit | 生态默认，@group 支撑 gate 分层 |
| 静态分析 | PHPStan（level 逐级爬坡） | 无类型历史代码可从 level 0 起步渐进收紧 |
| 安全扫描 | composer audit | 内置免装，覆盖依赖已知漏洞 |
| 覆盖率 | PHPUnit + Xdebug/PCOV | PCOV 只做覆盖率时远快于 Xdebug |
| 变异测试 | Infection | PHP 生态唯一成熟选项，与 PHPUnit 直接集成 |
| 调试手段 | Xdebug 断点 + Monolog 结构化日志 | Xdebug 管交互调试，Monolog 管留证 |

## Go

| 维度 | 默认项 | 一句理由 |
|---|---|---|
| 构建 | go build + Makefile 封装门禁入口 | 工具链内置，Makefile 统一 gate-fast/gate-deep 命令 |
| 测试框架 | go test + testify | 标准库为骨、testify 补断言可读性；-short 区分快慢测试 |
| 静态分析 | golangci-lint | 聚合数十个 linter 一次跑完，一个配置文件管全部 |
| 安全扫描 | govulncheck | 官方出品，基于调用可达性误报少 |
| 覆盖率 | go test -cover | 内置零依赖，配合 -coverprofile 出明细 |
| 变异测试 | go-mutesting（试点性质） | 生态尚无成熟事实标准，仅小模块试点，结论进 PATCHES |
| 调试手段 | Delve + log/slog | Delve 是 Go 调试唯一答案；slog 标准库结构化日志 |

## 前端构建（工程链维度，与 JS/TS 语言维度互补）

| 维度 | 默认项 | 一句理由 |
|---|---|---|
| 构建 | Vite | 开发态即时热更、产物基于 Rollup，覆盖绝大多数场景 |
| 测试框架 | Vitest（单元/组件）+ Playwright（E2E） | 分层清晰：组件测试进 gate-fast，E2E 进 gate-deep |
| 静态分析 | ESLint + Stylelint + tsc | 脚本、样式、类型三条线各自独立可阻断 |
| 安全扫描 | audit-ci（依赖）+ CSP 检查 | 前端主要风险面是供应链与注入，先守住这两处 |
| 覆盖率 | Vitest coverage | 组件层覆盖率有意义，E2E 层不追覆盖率指标 |
| 变异测试 | Stryker（仅纯逻辑工具模块） | 组件渲染层变异噪音大，只对纯函数模块试点 |
| 调试手段 | 浏览器 DevTools + Vue/React Devtools | 组件状态与网络请求证据的第一来源 |
