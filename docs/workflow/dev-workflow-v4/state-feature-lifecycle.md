# 状态图：一次需求的生命周期

applies: yes

```mermaid
stateDiagram-v2
    [*] --> baseline
    baseline --> prd: 检查命令能跑 + 现状层就绪
    prd --> spec: ARD/PRD 齐 + 图变更表按图名
    spec --> planned: 未决=0 + 引用图
    planned --> tasked: 阶段划分完成，任务拆到 T-N
    tasked --> impl: 每任务有四要素
    impl --> review: 每任务 done + 测试证据
    review --> planned: 阶段安排失效
    review --> tasked: 任务拆分或依赖要改
    review --> spec: 图与实现不符
    spec --> prd: 范围变了
    review --> closed: 三关过 + 验收全勾 + 现场图已合并
    review --> dropped: 放弃（写理由）
    closed --> [*]
    dropped --> [*]
```

## 不变式

1. 阶段集合恰为 `baseline|prd|spec|planned|tasked|impl|review|closed|dropped`；需求状态词只取 `草稿|已确认|执行中|已完成|已放弃`，任务状态只取 `todo|doing|done`，三套词不混用。
   - 落点：`skills/dev-workflow/references/artifacts.md`「十、状态词」；测试：`-SelfTest`「task 状态非法」「close prd 状态未完成」。
2. `tasked` 只在 `plan.md` 有阶段且 `task.md` 有 `T-N` 后进入；`impl` 要求每个任务四要素齐全。
   - 落点：`check-artifacts.ps1` 的 plan 与 task 段；测试：`-SelfTest`「plan 缺阶段」「task 缺依赖」。
3. `closed` 只能由 `review` 进入，进入时验收全勾、任务全 done、现场图与现状一致。
   - 落点：`check-artifacts.ps1` 的 review/close 段；测试：`-SelfTest`「review 任务未完成」「close 现场图未合并」。
4. 每条回退边都要在上游文件留记录：回 PRD 写「变更」，回计划写「偏离」，回任务改依赖并说明。
   - 落点：`references/gates.md`「门禁失败怎么办」；测试：人工项，由 review 记录。
5. `dropped` 是终态且必须写理由与去向，不静默删除需求目录。
   - 落点：`references/artifacts.md`「十一、保留策略」；测试：人工项。

## 映射

| 图元素 | 代码 | 测试 |
| --- | --- | --- |
| 9 个阶段名 + 3 套状态词 | `skills/dev-workflow/references/artifacts.md` | `-SelfTest` 状态词两例 |
| prd → spec | `check-artifacts.ps1` 的 spec 段 | `-SelfTest`「spec 未引用图」 |
| planned → tasked | `check-artifacts.ps1` 的 plan/task 段 | `-SelfTest`「task 缺依赖」 |
| review → closed | `check-artifacts.ps1` 的 close 段 | `-SelfTest`「close 现场图未合并」 |
| dropped | 保留策略 + BACKLOG | 人工项 |
