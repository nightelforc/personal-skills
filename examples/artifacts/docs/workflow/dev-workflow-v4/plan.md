# 计划：dev-workflow v4

- **Spec:** [spec.md](./spec.md)
- **PRD:** [prd.md](./prd.md)
- **任务:** [task.md](./task.md)
- **lane:** L2
- **worktree:** 未开（单仓库单分支，理由见「偏离」）
- **状态:** 已完成
- **最后更新:** 2026-12-09 18:05

## 回滚

- 代码回滚：`git checkout <上一提交> -- skills/dev-workflow tools`，再 `install-skills.ps1 -Skills dev-workflow -Prune`。
- 文档回滚：`docs/current/` 与 `docs/workflow/<slug>/` 都是历史，不回滚；要撤销另开需求。
- 数据：无 schema；`skills.json` 只刷新 digest 与文件数，同一提交一起退回。

## 阶段

### 阶段 1：契约与校验
- 目标：多图命名、plan/task 分离、现场图规则写进契约与门禁，校验器能拦住反例。
- 任务：T-1、T-2
- 验收：`check-artifacts.ps1 -SelfTest` 34 例全过。

### 阶段 2：脚本与自证
- 目标：开工脚手架不复制现状、收尾只合并现场图；本需求自身六段跑通。
- 任务：T-3、T-4
- 验收：`new-feature.ps1` 实跑输出、`sync-current.ps1` 合并后 `-Stage close` 通过。

## 偏离

- **实施先于产物**：契约、校验器、脚本先落地，PRD/spec/plan/task 后补（与前几轮相同的工作方式）。
- **现状层直接改名**：v3 的 `sequence.md`/`state.md` 用 `git mv` 改成新命名，没有走「复制到现场再合并」；因为这是一次结构迁移，现场图随后按新规则改并合并。
- **未开 worktree**：改动集中在 `feature/dev-workflow` 单分支。
