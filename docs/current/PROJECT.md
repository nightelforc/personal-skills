# 项目现状：personal-skills

- **最后同步**: 2026-12-09（`main` 重置后重建技能库，首个技能 `using-git-push`；设计史见 `docs/workflow/dev-workflow-v4/`）
- **技术栈**: 纯 PowerShell 5.1（Windows）、Markdown、JSON；无构建步骤
- **运行命令**: `.\tools\install-skills.ps1 -DryRun` / `.\tools\update-skills.ps1` / `.\skills\using-git-push\scripts\prepush-check.ps1`（推送前核对现状层，退出码 0 可推 / 1 有不一致 / 2 前置不满足）

## 模块地图

| 模块 | 路径 | 职责 |
| --- | --- | --- |
| 技能库 | `skills/` | 现有 1 个技能 `using-git-push`；工作流技能（编排 + 产物契约）待定义 |
| 仓库工具 | `tools/` | 装到本机（install）、上游比对（update）。lint/new-feature/sync-current/close-feature 只在 `feature/dev-workflow` 分支 |
| 来源清单 | `skills.json` | schema 2，`skills` 现 1 条 local 条目；字段：origin / upstream / contentDigest |
| 现状层 | `docs/current/` | 项目现状 + 三张图，唯一信源 |
| 工作层 | `docs/workflow/<slug>/` | v1–v4 的 PRD/spec/plan/review/evidence + BACKLOG + retro |
| 许可 | `LICENSES/` | 上游许可证原件（当前仅 `superpowers-MIT.txt`） |

## 现状要点

- 已具备：`main` 已清空 20 个上游技能（matt 9 + superpowers 10 + `find-skills`）；`git restore skills` 可还原。
- 已具备：首个自写技能 `using-git-push`：SKILL.md 定六步流程、`scripts/prepush-check.ps1` 做三类检查（规则命中 / 悬空引用 / 现场图未合并）、`scripts/prepush-rules.json` 存 glob 规则。
- 已具备：两个工具脚本在清单只有 local 条目时行为正确——install 复制、update 跳过无上游条目。
- 已具备：清单 schema 2 支持三种归属 `local` / `local-rewrite` / `vendored`；不带 `upstream` 的条目自动跳过上游比对。
- 当前重点：定义工作流的阶段划分（intent / design / plan / build / verify / close 六段），再写编排与产物契约两个技能。
- 已知缺口：三张图（er / sequence-skill-install / state-feature-lifecycle）仍是 v4 设计，描述的是已删掉的 `dev-workflow` 技能，待按新骨架重画；`prepush-check.ps1` 因此会报若干悬空引用，属已知债务。

## 关键决策索引

| 编号 | 决策 | 日期 | 来源 |
| --- | --- | --- | --- |
| D-1 | 流程与业务分离，上游技能只读、本地技能承载流程 | 2026-12-09 | `docs/workflow/dev-workflow-v4/prd.md`（历史） |
| D-2 | 门禁分自动/人工两层，自动项只认退出码 | 2026-12-09 | `docs/workflow/dev-workflow-v4/prd.md`（历史） |
| D-3 | 现状层 `docs/current/` 为唯一信源，图随现状走 | 2026-12-09 | `docs/workflow/dev-workflow-v4/prd.md`（历史） |
| D-4 | `main` 不再 vendor 上游技能，只放自己的技能 | 2026-12-09 | 本次重置 |
| D-5 | 需要上游技能时按 vendored 快照带入，条目保留 `upstream` + `contentDigest` | 2026-12-09 | 本次重置 |
| D-6 | 工作流从 v4 设计生长，不直接继承上游编排 | 2026-12-09 | 本次重置 |
| D-7 | 现状与代码一致靠「出口动作 + 自动检测」，不靠「每次改动都产文档」：推送前强制核对，不一致就停下等人决定 | 2026-12-09 | `skills/using-git-push/SKILL.md` |

## 图索引

| 图名 | 文件 | 覆盖 | 状态 |
| --- | --- | --- | --- |
| sequence-skill-install | `sequence-skill-install.md` | 一次需求从开工到安装、会话加载的链路 | v4 设计，待按新骨架重画 |
| state-feature-lifecycle | `state-feature-lifecycle.md` | 需求生命周期（8 段 + 放弃态） | 同上 |
| er | `er.md` | 技能 / 清单 / 安装副本 / 需求 / 产物 / 现状 / 证据 | 同上 |
