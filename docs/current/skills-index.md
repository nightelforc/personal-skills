# 技能索引

本仓库自己维护的技能。上游技能（mattpocock/skills、obra/superpowers）已于 2026-12-09 清空，设计史见 `docs/workflow/dev-workflow-v4/`。

| 技能 | 触发 | 职责 | 关键文件 |
| --- | --- | --- | --- |
| `using-git-push` | 人（user-invoked） | 推送前核对 `docs/current` 与未推送改动，不一致就停下列清单；要改就改现状层、生成 docs 提交，再整体推送 | `skills/using-git-push/SKILL.md` |

工作流技能（编排与产物契约）仍在定义中，未落地；六段的阶段划分先定，再写 SKILL.md。

## 安装

`.\tools\install-skills.ps1` 逐文件复制到 `%USERPROFILE%\.agents\skills`；`-DryRun` 预演，`-Verify` 比对漂移。

## 清单

`skills.json` 是唯一登记处：`origin` 取值 `local` / `local-rewrite` / `vendored`；带 `upstream` 的条目才参与 `update-skills.ps1` 比对。`contentDigest` 用 `install-skills.ps1` 里 `DirDigest` 的算法：目录内文件按 FullName 排序，逐行拼 `相对路径:文件摘要`，再整体取 SHA256。

## 约束

- `SKILL.md` ≤ 150 行，细则进 `references/`，模板进 `templates/`，脚本进 `scripts/`
- 目录名 = frontmatter `name`；frontmatter 只要 `name` + `description`
- `.ps1` 必须 UTF-8 BOM + CRLF；`.md` / `.json` 无 BOM、LF
