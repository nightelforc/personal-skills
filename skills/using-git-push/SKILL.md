---
name: using-git-push
description: 推送前检查 docs/current 与本地已提交未推送的改动是否一致：命中规则、悬空引用、未合并的现场图会逐条列出，发现不一致就停下等人决定，更新后生成 docs 提交，再与代码提交一起推送。用于用户要求推送、上传、发布、合并到远端，或需求收尾时。
disable-model-invocation: true
---

# 推送前同步现状

`docs/current/` 是「现在是什么样」的唯一信源。代码先走、现状层不跟，地图就开始骗人——AI 比人更容易被骗，它会照着旧地图自信地动手。这个技能把「改地图」钉在推送前，因为推送是唯一一个同时满足两件事的时刻：边界精确（未推送提交的集合查得到），且你反正都要做。

纯指令技能：没有脚本、没有依赖，只要目标仓库有 `docs/current/`。

## 什么时候用

- 用户说 推送 / 推上去 / push / 上传 / 发布 / 合进远端
- 任何收尾流程的最后一步（需求收尾、分支合并前的最后一道）
- 手上有一批已提交未推送的改动，准备离开这个项目一阵

不适用：
- 仓库根没有 `docs/current/`——没有可核对的现状层。**跳过，并在报告里写明「无现状层，未检查」**，不要假装通过。
- 工作区有未提交内容——先提交，文档只描述已提交的现实。

## 六步

1. **看工作区**：`git status --porcelain`。有输出就停。
2. **定范围**：`git rev-parse --abbrev-ref --symbolic-full-name @{u}` 取上游；没有上游就问人指定基准。范围 = `$(git merge-base <基准> HEAD)..HEAD`，只算自己推出去的那部分。
3. **采集**：跑下面七条命令，**原样跑，不许改、不许等效替换**，输出原样贴进报告。
4. **判读**：照判读表下结论。全部「可推」才继续。
5. **可推** → `git push`，推送结果原样报告。
6. **不可推** → **停**，把清单给人看：哪个文档、因为哪条、建议怎么改。不要自己决定「先推再说」。人说改 → 改文档 → `git add docs/` → `git commit -m "docs: <改了什么现状>（覆盖 <a>..<b>）"` → 回到第 3 步重跑，全绿才推。

人若说「先推，不更新」：照推，但**必须留债**——在 `docs/workflow/BACKLOG.md` 加一条「<文档> 与 <提交> 不一致，待补」，或写进这次提交消息。没有记录的话，「不更新」就等于遗忘。

## 七条命令

```bash
# 1 有没有没提交的东西
git status --porcelain
# 2 上游是谁
git rev-parse --abbrev-ref --symbolic-full-name @{u}
# 3 领先/落后：N 0 = 只有自己没推的
git rev-list --left-right --count HEAD...@{u}
# 4 要推什么（三点 = merge-base..HEAD，只算自己的改动）
git diff --name-only '@{u}...HEAD'
# 5 摘要素材
git log --oneline @{u}..HEAD
# 6 悬空引用候选
git grep -noE '`[^`]+\.(md|ps1|py|json)`' -- docs/current
# 7 现场图是否已合并 —— 见下
```

第 6 条的 PowerShell 写法：

```powershell
git grep -noE '`[^`]+\.(md|ps1|py|json)`' -- docs/current | ForEach-Object {
  $p = ($_ -split ':', 3)[2].Trim('`'); if (-not (Test-Path -LiteralPath $p)) { "悬空: $p" }
}
```

## 判读表

| 看到的 | 结论 |
| --- | --- |
| 第 1 条有行 | 脏工作区，停 |
| 第 2 条报错 `no upstream` | 无上游：问人基准，别自己猜 |
| 第 3 条为 `N 0` | 只有自己没推的提交，可推 |
| 第 3 条为 `N M`（M > 0） | 远端有别人的提交，停（需要合并或 rebase） |
| 第 4 条的每个文件 | 逐个对规则表：命中且目标文档存在 → 该文档要确认 |
| 第 5 条 | 摘要素材，不单独判 |
| 第 6 条有任何「悬空:」 | 该文档里的路径在仓库里不存在，停 |
| 第 7 条 exit 1 | 现场图没合并，停（先合并再推） |

现场图单独一条（有 `docs/workflow/<slug>/` 时）：

```bash
git diff --no-index --quiet docs/current/<图>.md docs/workflow/<slug>/<图>.md   # bash 看 $?
```

PowerShell 里看 `$LASTEXITCODE`（别用 `echo $?`，那是 True/False）：`"exit=$LASTEXITCODE"`。

`0` = 已合并，`1` = 没合并（停：先合并再推）。两条路径都不存在时不检查。

## 规则表

默认映射（改这份表，别加新机制）：

| 改到的文件 | 需要确认的现状文档 |
| --- | --- |
| `src/**`、`lib/**` | `docs/current/sequence-*.md` 里相关的时序 |
| `**/*.sql`、`migrations/**` | `docs/current/er.md` |
| `skills/**`、`tools/**` | `docs/current/PROJECT.md` |
| 状态机相关（`**/state*`、`**/status*`） | `docs/current/state-*.md` |

目标仓库可在根放 `.prepush-rules.json` 覆盖上面这张表，形如：

```json
[{ "glob": "src/api/**", "docs": ["docs/current/sequence-request.md"], "reason": "接口改动，时序图要跟" }]
```

由你按 glob 语义匹配（`*` 不跨目录、`**` 跨目录），不靠工具展开。

## 一次真实回合

改了 `tools/a.ps1`，命中 `tools/**` → `docs/current/PROJECT.md`：

```
第 1 条：空
第 3 条：3 0
第 4 条：tools/a.ps1
第 6 条：空
第 7 条：exit 0（PROJECT.md 与现场图一致，或没有现场图）
结论：1 处需确认 —— docs/current/PROJECT.md（tools/**：tools/a.ps1）
```

人确认后更新模块地图，提交 `docs: 模块地图补 tools/a.ps1（覆盖 a1b2c3d..d4e5f6a）`，重跑到第 3 条 `0 0`、第 6 条空，再 `git push`。

## 硬约束

- **没贴输出 = 没做这一步。** 不许写「已核对」「检查通过」而不带命令原文和输出——门禁的确定性来自证据，不来自自述。
- **不用 `--no-verify` 绕过检查。** 那是唯一一次「明知不一致还推」的许可，必须由人明确说出。
- **不在脏工作区上改现状层**：会把未提交的实验写成「现实」。
- docs 提交消息写**改了什么现状**（例：「技能索引加 `using-git-push`，拆开触发方式」），不写「更新文档」；覆盖的提交范围写进去，事后能对上。
- 一次推送混了多个无关改动时，在消息里列出覆盖范围；能拆就提前拆。

## 独立性

不依赖其它技能，也不假设仓库用过某套流程：规则表跟着技能走，目标仓库用 `.prepush-rules.json` 覆盖。它可以单独拷进任何仓库，也可以和其它工作流技能叠加——别的技能负责「产出什么」，它只负责「推之前现状层还准不准」。

收尾流程（如 `close-feature`）要「需求结束」的语义时，按本技能的六步做一遍，别另写一套比对逻辑——两套逻辑必然说两套话。
