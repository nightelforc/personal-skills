# 项目现状：personal-skills

- **最后同步**: 2026-12-09（`main` 重置；设计史来源 `docs/workflow/dev-workflow-v1..v4/`）
- **技术栈**: 纯 PowerShell 5.1（Windows）、Markdown、JSON；无构建步骤
- **运行命令**: `.\tools\install-skills.ps1 -DryRun` / `.\tools\update-skills.ps1`（清单为空时两者都直接退出）

## 模块地图

| 模块 | 路径 | 职责 |
| --- | --- | --- |
| 技能库 | `skills/` | **当前为空**；只放自己写或改的技能 |
| 仓库工具 | `tools/` | 装到本机（install）、上游比对（update）。lint/new-feature/sync-current/close-feature 只在 `feature/dev-workflow` 分支 |
| 来源清单 | `skills.json` | schema 2，`skills` 为空数组；字段：origin / upstream / contentDigest |
| 现状层 | `docs/current/` | 项目现状 + 三张图，唯一信源 |
| 工作层 | `docs/workflow/<slug>/` | v1–v4 的 PRD/spec/plan/review/evidence + BACKLOG + retro |
| 许可 | `LICENSES/` | 上游许可证原件（当前仅 `superpowers-MIT.txt`） |

## 现状要点

- 已具备：`main` 已清空 20 个上游技能（matt 9 + superpowers 10 + `find-skills`），`skills/` 目录保留为空；`git restore skills` 可还原。
- 已具备：`docs/` 从 `feature/dev-workflow` 恢复 54 个文件（未提交），流程设计史完整。
- 已具备：两个脚本在空清单下可运行——install 报「无可安装」并退出 0，update 报「清单为空」并退出 0。
- 已具备：清单 schema 2 支持三种归属 `local` / `local-rewrite` / `vendored`；不带 `upstream` 的条目自动跳过上游比对。
- 当前重点：在 `skills/` 里长出第一版属于自己的工作流技能。
- 已知缺口：`dev-workflow` 技能本体（SKILL.md/references/templates/scripts）只存在于 `feature/dev-workflow`；`lint-repo.ps1` 等四个脚本同在该分支；三张图仍是 v4 设计，尚未按新骨架重画。

## 关键决策索引

| 编号 | 决策 | 日期 | 来源 |
| --- | --- | --- | --- |
| D-1 | 流程与业务分离，上游技能只读、本地技能承载流程 | 2026-12-09 | `docs/workflow/dev-workflow-v2/prd.md`（历史） |
| D-2 | 门禁分自动/人工两层，自动项只认退出码 | 2026-12-09 | `docs/workflow/dev-workflow-v2/prd.md`（历史） |
| D-3 | 现状层 `docs/current/` 为唯一信源，图随现状走 | 2026-12-09 | `docs/workflow/dev-workflow-v3/prd.md` |
| D-4 | `main` 不再 vendor 上游技能，只放自己的技能 | 2026-12-09 | 本次重置 |
| D-5 | 需要上游技能时按 vendored 快照带入，条目保留 `upstream` + `contentDigest` | 2026-12-09 | 本次重置 |
| D-6 | 工作流从 v4 设计生长，不直接继承上游编排 | 2026-12-09 | 本次重置 |

## 图索引

| 图名 | 文件 | 覆盖 | 状态 |
| --- | --- | --- | --- |
| sequence-skill-install | `sequence-skill-install.md` | 一次需求从开工到安装、会话加载的链路 | v4 设计，待按新骨架重画 |
| state-feature-lifecycle | `state-feature-lifecycle.md` | 需求生命周期（8 段 + 放弃态） | 同上 |
| er | `er.md` | 技能 / 清单 / 安装副本 / 需求 / 产物 / 现状 / 证据 | 同上 |
