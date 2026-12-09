# Spec：dev-workflow v4

- **lane**: L2
- **状态**: 已完成
- **prd**: [prd.md](./prd.md)
- **图**: 见 `docs/current/`；本需求改的三张在 [sequence-skill-install.md](./sequence-skill-install.md)、[state-feature-lifecycle.md](./state-feature-lifecycle.md)、[er.md](./er.md)
- **日期**: 2026-12-09

## 技术方案

在 v3 双层模型上做三处结构变更，能力沿用：

1. 现状层图文件改为 `sequence-<流程>.md` / `state-<机>.md` / `er.md`；`PROJECT.md` 图索引表列出全部。
2. 工作层只放这次改过的同名图文件；`prd` 的图变更表按图名登记，`close` 比对现场与现状同名文件内容。
3. `plan.md` 写阶段并引用 `T-N`；`task.md` 定义任务四要素与测试证据，`review` 段要求全 done。

被否掉的方案：

- **单文件多图**：图名无法作为约束被 spec 引用，评审要数到第几节。
- **保留整目录快照**：两份完整副本必然漂移，收尾比对也失去意义。
- **把任务塞回 plan.md**：任务多时依赖图与测试证据混在一起，逐任务验收找不到。

## 接口

- `check-artifacts.ps1 -FeatureDir <dir> -Stage prd|spec|plan|task|review|close [-Kind feature|change] [-WriteEvidence]`
- `new-feature.ps1 <slug> -Lane L0|L1|L2 [-Init] [-Force]`（L0 只生成 prd + review）
- `sync-current.ps1 <slug> [-DryRun]`（只合并现场 `sequence-*/state-*/er.md`）
- `dw.ps1 [-Feature] [-Stage] [-Kind] [-Evidence] [-List]`

## 数据与状态

无数据库。文件状态：
- 需求/规格/计划状态词 5 个；任务状态 `todo|doing|done`。
- 现状层 `PROJECT.md` 的「最后同步」由 `sync-current.ps1` 改写。
- 生命周期新增 `tasked`，见 [state-feature-lifecycle.md](./state-feature-lifecycle.md)。

## 测试策略

- `-SelfTest` 34 例：合规 L1 四段、缺 ARD、图名非法、说「是」缺文件、说「否」有文件、触发节冲突、feature 全否 / change 全否、缺落点、spec 未决、未引用图、plan 缺阶段、plan 占位符、task 缺依赖、依赖不存在、状态非法、review 未完成、证据为空、缺图合规、evidence 缺失、close 未合并、图索引缺图、L0 最小、缺现状层、全流程六段。
- 端到端：`new-feature.ps1` 生成本需求 → 五段过 → `sync-current.ps1` 合并 → `close` 过。
- 不测：Mermaid 渲染、非 Windows、第三方 Markdown 解析器。

## 实现决策

- 接缝：图名是唯一标识，贯穿 PRD 图变更表、现场文件、现状文件、PROJECT 索引、close 比对五处；任何一处对不上都能被脚本抓到。
- 约束来源：`sequence-skill-install`（开工→校验→合并→安装）、`state-feature-lifecycle`（8+1 阶段）、`er`（8 实体）、PRD 的 `D-1`~`D-3`。
- 兼容：v1/v2/v3 目录保留不动；v4 校验器对旧目录会报错（缺 task.md、缺前缀图名），属预期。
- 安全：脚本只读写 `docs/`；`sync-current` 只覆盖同名图文件，不删任何东西。

## 验收清单

- [x] `-SelfTest` 34 例全过（证据：命令输出）。
- [x] 本需求 prd/spec/plan/task/review 五段通过（证据：evidence 文件）。
- [x] `sync-current.ps1` 合并三张图后 `close` 通过；未合并时 `close` 失败（证据：两次运行）。
- [x] `new-feature.ps1` 生成五份文档且不复制现状（证据：实跑输出）。
- [x] `lint-repo.ps1` 0 错误、安装二次「未变」、`-Verify` 0 漂移（证据：命令输出）。
- [x] `PROJECT.md` 图索引含三张图名（证据：文件内容）。

## 未决问题

无。
