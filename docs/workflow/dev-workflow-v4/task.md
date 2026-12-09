# 任务：dev-workflow v4

- **lane**: L2
- **plan**: [plan.md](./plan.md)
- **最后更新**: 2026-12-09 18:05

## 依赖总览

| 任务 | 依赖 | 状态 | 需求 |
| --- | --- | --- | --- |
| T-1 | — | done | R-1、R-2 |
| T-2 | T-1 | done | R-2、R-3、R-4 |
| T-3 | T-2 | done | R-4、R-5 |
| T-4 | T-3 | done | R-1~R-5 |

## T-1 契约与模板

- **需求**: R-1、R-2
- **依赖**: 无
- **文件**: `skills/dev-workflow/references/artifacts.md`、`references/gates.md`、`references/diagrams.md`、`SKILL.md`、`templates/prd.md`、`templates/spec.md`、`templates/plan.md`、`templates/task.md`、`templates/PROJECT.md`
- **状态**: done

### 做法

1. `artifacts.md` 重写为 v4：多图命名、现场只放改过的图、plan/task 分工、lane 收敛。
2. `gates.md` 增至六段（prd/spec/plan/task/review/close），标自动/人工并附脚本分支表。
3. `diagrams.md` 写多图命名、拆图标准、触发节按类型判定。
4. `SKILL.md` 改八段叙事；`templates/` 换 prd/spec/plan/task/PROJECT。

### 测试证据

```text
$ .\tools\lint-repo.ps1
lint 通过（警告 0）
```

## T-2 校验器 v4

- **需求**: R-2、R-3、R-4
- **依赖**: T-1
- **文件**: `skills/dev-workflow/scripts/check-artifacts.ps1`
- **状态**: done

### 做法

1. 六段 + `-Kind feature|change`。
2. 图变更表按图名校验：命名合法、说「是」须有现场文件、说「否」不得有、触发节按类型。
3. 新增 `task` 段：四要素、状态词、依赖存在；review 段要求全 done 且证据非空。
4. `close` 比对现场图与 `docs/current/` 同名文件；`PROJECT.md` 须含 slug、最后同步、图索引。
5. 自测扩到 34 例。

### 测试证据

```text
$ .\skills\dev-workflow\scripts\check-artifacts.ps1 -SelfTest
SELFTEST PASS（34 例）
```

## T-3 开工与收尾脚本

- **需求**: R-4、R-5
- **依赖**: T-2
- **文件**: `tools/new-feature.ps1`、`tools/sync-current.ps1`、`skills/dev-workflow/scripts/dw.ps1`
- **状态**: done

### 做法

1. `new-feature.ps1`：不再复制整套现状；L0 只生成 prd/review；输出「要改的图」清单。
2. `sync-current.ps1`：只合并现场 `sequence-*/state-*/er.md`，自动补图索引行与「最后同步」。
3. `dw.ps1`：阶段增 `task`。

### 测试证据

```text
$ .\tools\new-feature.ps1 dev-workflow-v4 -Lane L2
已生成：...\prd.md
已生成：...\review.md
已生成：...\spec.md
已生成：...\plan.md
已生成：...\task.md
要改的图：从 docs/current/ 复制同名文件到本目录再改
```

## T-4 现状层迁移与自证

- **需求**: R-1~R-5
- **依赖**: T-3
- **文件**: `docs/current/*`、`docs/workflow/dev-workflow-v4/*`、`tools/sync-current.ps1`
- **状态**: done

### 做法

1. 现状层图改名：`sequence.md → sequence-skill-install.md`、`state.md → state-feature-lifecycle.md`；`PROJECT.md` 图索引改表。
2. 现场改三张图（时序加 plan→task、状态加 tasked、ER 加 DIAGRAM）。
3. 五段校验 + `sync-current` 合并 + `close` 校验。

### 测试证据

```text
$ .\tools\sync-current.ps1 dev-workflow-v4
  更新 sequence-skill-install.md
  更新 state-feature-lifecycle.md
  更新 er.md
合并到 docs/current：新增 0、更新 3、未变 0
已更新 PROJECT.md 的「最后同步」与图索引

$ .\skills\dev-workflow\scripts\check-artifacts.ps1 -FeatureDir docs\workflow\dev-workflow-v4 -Stage close
结果：通过（自动项）
```
