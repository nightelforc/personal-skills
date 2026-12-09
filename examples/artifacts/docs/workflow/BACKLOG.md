# 待办与复盘入口

每条功能在收尾复盘时把「剩余项」摘到这里；同类问题第二次出现时先改 `skills/dev-workflow/` 的规则，再改单个项目。硬缺陷（脚本 bug、路径写错、文档自相矛盾）不受「≥2 次」限制。

| 编号 | 事项 | 来源 | 优先级 | 状态 |
| --- | --- | --- | --- | --- |
| BL-001 | 在真实项目（非本仓库）跑一次 L1，验证 dw.ps1 能否从任意目录跑通、`using-git-worktrees` 的重写版能否建 `.worktrees/` | v1/v2 review | 高 | 待办 |
| BL-002 | 评估「补档模式」是否应为正式支持的模式（现为偏离）；需要的话在 gates.md 加 `-Mode catchup` 开关与校验 | v1 plan 偏离 | 中 | 待决 |
| BL-003 | 对比上游 `to-spec` 模板与本仓库 `templates/spec.md`，决定合并还是保持「上游产出 → 本地加工」分工 | v1 未知项 | 中 | 待决 |
| BL-004 | 确认 Claude Code（`~/.claude/skills`）与 DSH（`~/.agents/skills`）是否共用一份技能 | v1 未知项 | 低 | 已处理（实测两个目录内容不同；install 支持 `-Target` 多目标，按需双装） |
| BL-005 | 把 `feature/dev-workflow` 推送 origin 并开 PR；远端断线时的重试策略 | v1 review | 中 | 待办 |
| BL-006 | 复盘回写循环验证：把一次真实项目里的教训回写进 SKILL.md，看是否真的触发后续行为改变 | 流程设计缺口 | 低 | 待办 |
| BL-007 | 评估 `.githooks/pre-commit`（跑 lint + selftest）是否值得：单人仓库，先观察 3 次忘记跑 lint 的情况 | v2 计划 | 低 | 观察 |
| BL-008 | 额外借鉴技能的准入：先登记候选（brainstorming / writing-for-agents / dispatching-parallel-agents），门槛 = 同一需求 ≥2 次 + 许可证明确 + 不与现有 21 个同名 | v2 需求 1 | 低 | 观察 |
| BL-009 | v1 产物（`docs/workflow/dev-workflow-v1/`）在 v2 规则下不通过（无回滚、无三关小节）；按「不回改历史」保留，新功能一律走 v2 | v2 兼容决策 | 低 | 已处理 |
| BL-010 | 是否给 `check-artifacts.ps1` 加 `-Fix`（自动补章节骨架）；风险是鼓励先写壳后填内容 | v2 review | 低 | 待决 |
| BL-011 | `dev-workflow-v2` 落地完成（7 段 / 双层门禁 / 六阶段校验 / 证据文件 / lint / -Verify / -Prune）；下一步按 BL-001 找真实项目跑 L1 验证 | dev-workflow-v2 review | 高 | 已处理 |
| BL-012 | v3 双层模型落地：`docs/current/` 唯一信源、PRD 含 ARD、图随现状走、`new-feature`/`sync-current`、五段校验（27 例）；v1/v2 历史产物不追认 | dev-workflow-v3 review | 高 | 已处理 |
| BL-013 | 多项目现状聚合：`docs/current/` 是否需要一个跨子项目的汇总视图（monorepo 场景） | v3 范围外 | 低 | 待决 |
| BL-014 | v4 落地：多图命名（sequence-*/state-*/er）、plan/task 分离、现场只放改过的图、六段校验（34 例）；v1–v3 历史产物不追认 | dev-workflow-v4 review | 高 | 已处理 |
| BL-015 | 模板占位词（如 `通过 \| 有条件通过 \| 不通过`、`<slug>`）应被校验器识别为空，避免「有字段就算写」 | v4 retro | 中 | 待办 |
