# 产物样例

这里**不是**本仓库的现状文档，是工作流产物的样例：拿来看一个需求从开工到收尾，`docs/` 该长什么样。

```
docs/current/           现状层：PROJECT.md + 三张图（sequence-* / state-* / er）
docs/workflow/<slug>/   工作层：prd / spec / plan / task / review + evidence/
```

## 怎么用

- **看形状**：先读 `docs/workflow/dev-workflow-v4/prd.md`（ARD + 需求 + 图变更），再对照 `docs/current/PROJECT.md`（现状层）。
- **当模板**：把 `docs/` 整个复制进目标仓库，删掉 `workflow/` 下的示例目录，`current/` 作为起点。
- **配合技能**：`using-git-push` 的检查器只认仓库根的 `docs/current/`，所以样例放在这里不会误触发。

## 注意

样例里的图描述的是「`dev-workflow` v4 技能在这个仓库落地」这件事，里面的路径（`skills/dev-workflow/…`、`tools/*.ps1`）只在那个语境下成立；复制到别的仓库必须按那边的模块重画，不能照抄。
