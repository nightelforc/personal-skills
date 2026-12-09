# 评审：dev-workflow-v4

- **段**: 评审
- **日期**: 2026-12-09
- **结论**: 通过
- **严重度**: P0 0 / P1 0 / P2 3

## 需求合规

- **R-1 多图现状层**：`docs/current/` 现有 `sequence-skill-install.md`、`state-feature-lifecycle.md`、`er.md`；`PROJECT.md` 图索引列出三张；缺索引时 `-Stage prd` 报错（自测「PROJECT 图索引缺图」）。通过。
- **R-2 图变更按图名**：PRD 表三行用图名；说「是」须有现场文件（自测「图说「是」但文件缺失」）；说「否」不得有（「图说「否」却有文件」）；图名非法报错（「图名不合法」）。通过。
- **R-3 plan/task 分离**：`plan.md` 有 `### 阶段1/2` 并引用 T-1~T-4；`task.md` 四个任务各有需求/依赖/文件/状态与测试证据；依赖链 T-1→T-2→T-3→T-4；评审段要求全 done 且证据非空（两例自测）。通过。
- **R-4 收尾只合并现场图**：`sync-current.ps1` 只处理现场 `sequence-*/state-*/er.md`，本次「更新 3、新增 0、未变 0」；未合并时 `close` 报错（自测「close 现场图未合并」）。通过。
- **R-5 脚手架不复制现状**：`new-feature.ps1` 只生成五份文档并列出「要改的图」；不创建 `current/`。通过。

## 图合规

- `sequence-skill-install`：6 参与者、11 条消息，覆盖「开工→四段校验→收尾合并→close→安装加载」；5 条不变式均带落点。
- `state-feature-lifecycle`：9 个阶段名（含 `tasked`），三套状态词分离；5 条不变式均带落点。
- `er`：8 个实体，`DIAGRAM` 的 `side` 区分现状/现场；6 条不变式均带落点。
- 三张图映射路径存在：`tools/new-feature.ps1`、`tools/sync-current.ps1`、`skills/dev-workflow/scripts/check-artifacts.ps1`、`skills.json`、`docs/current/PROJECT.md`。
- 图外实现检查：现场只出现这三张图，PRD 图变更表三行全「是」，与 diff 一致。

## 代码质量

- `check-artifacts.ps1`：六段 + `-Kind` + 图名/现场文件/触发节/task 检查 + close 同名比对；`-SelfTest` 34 例。
- `new-feature.ps1`：L0 只生成 prd/review；模板抽取复用 `templates/`，不复制现状。
- `sync-current.ps1`：只合并图文件、补图索引行与「最后同步」。
- P2 项 1：现状层图改名（`sequence.md`→`sequence-skill-install.md` 等）用 `git mv` 完成，未走「复制到现场再合并」，已记入 `plan.md`「偏离」。
- P2 项 2：`plan/task` 的证据仍是实施后补写（与前几轮相同），已记入偏离。
- P2 项 3：`close` 比对时忽略「最后同步」行（由收尾脚本写入），属必要例外。

## 证据

- `evidence/prd-5ce3854-20261209-171037.md` → 自动项 77 条、失败 0
- `evidence/spec-5ce3854-20261209-171038.md` → 自动项 77 条、失败 0
- `evidence/plan-5ce3854-20261209-171038.md` → 自动项 77 条、失败 0
- `evidence/task-5ce3854-20261209-171038.md` → 自动项 77 条、失败 0
- `evidence/review-5ce3854-20261209-171046.md` → 自动项 94 条、失败 0
- `-SelfTest` → `SELFTEST PASS（34 例）`
- `lint-repo.ps1` → `lint 通过（警告 0）`
- `sync-current.ps1 dev-workflow-v4` → 新增 0、更新 3、未变 0

## 未解决项

- [ ] 真实项目试跑（BL-001）
- [ ] v1/v2/v3 历史产物不追认（BL-012）
- [ ] 多项目现状聚合（BL-013）

## 图变更

三张图全改，已由 `sync-current.ps1` 合并入 `docs/current/`。
