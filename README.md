# personal-skills

我的个人技能组合。从两个上游仓库挑选，按「设计段 → 执行段」分工，一份放齐。

不是已装技能的大杂烩，只收工作流里真正要上场的那 20 个（含 `find-skills`，来自 `vercel-labs/skills`）。

## 结构

```
skills/<name>/SKILL.md    技能本体（目录名 = frontmatter 里的 name）
skills.json               来源清单：上游仓库、上游路径、哈希、文件数与字节数
tools/                    update-skills.ps1（检查/同步上游）、install-skills.ps1（铺到本机）
LICENSES/                 上游许可证
```

## 清单

设计段来自 [mattpocock/skills](https://github.com/mattpocock/skills)，负责把事想清楚。

| 技能 | 用在 | 做什么 |
| --- | --- | --- |
| `domain-modeling` | 阶段 0 | 建 `GLOSSARY.md` 与 ADR，把术语钉死 |
| `grilling` | 阶段 1 | 连环追问，把模糊想法压成硬结论 |
| `grill-with-docs` | 阶段 1 | 追问的同时把结论写成 ADR 与术语 |
| `codebase-design` | 阶段 1 | 深模块语汇：边界、接缝、可测性 |
| `research` | 阶段 0/1 | 对着高可信来源查问题，结论落成 Markdown |
| `prototype` | 阶段 2 | 用完即弃的原型，回答一个具体设计问题 |
| `to-spec` | 阶段 3 | 把对话综合成可验收的 spec |
| `handoff` | 跨会话 | 把对话压成交接文档给另一个 agent |
| `retro` | 阶段 7 | 对一次开发会话做复盘 |

执行段来自 [obra/superpowers](https://github.com/obra/superpowers)，负责把事写对。

| 技能 | 用在 | 做什么 |
| --- | --- | --- |
| `using-git-worktrees` | 阶段 4 | 建隔离 worktree（本仓库为重写版，见下） |
| `writing-plans` | 阶段 4 | spec → 零上下文可执行、每步 2–5 分钟的计划 |
| `executing-plans` | 阶段 5 | 无子代理时的串行执行，带评审检查点 |
| `subagent-driven-development` | 阶段 5 | 按计划逐任务派 subagent，每任务两段评审 |
| `test-driven-development` | 阶段 5 | RED → GREEN → REFACTOR，先看测试失败 |
| `systematic-debugging` | 阶段 5 | bug 与测试失败的系统化定位流程 |
| `requesting-code-review` | 阶段 6 | 主动请评审，核对是否满足要求 |
| `receiving-code-review` | 阶段 6 | 收到意见后的处理规程：核实而非照单全收 |
| `verification-before-completion` | 阶段 6 | 说「完成」之前必须贴出刚跑过的输出 |
| `finishing-a-development-branch` | 阶段 7 | 合并、开 PR 还是丢弃，给个明确结局 |

阶段编号对应完整流水线的八个阶段，定义在另一个仓库的 `SKILLS.md` 里；本仓库只放技能本体，不放流水线。

## 安装

把 `skills/<name>` 整个目录复制到 agent 的技能目录，例如：

- DSH / 通用 agent：`C:\Users\51541\.agents\skills\`
- Claude Code：`~/.claude/skills/`

目录名与 `SKILL.md` 里的 `name` 必须一致，否则部分 agent 会拒绝加载。复制后重开会话让技能目录重新扫描。

## 三个约定

1. **`using-git-worktrees` 是本地重写版**，不是上游原版。上游假设 Unix（`ls -d`、`case`、全局 `~/.config`），这里改成 pwsh + `git -C`，worktree 固定在 `<项目根>/.worktrees/<分支名>`，并修了「`.gitignore` 忽略检查永远返回未忽略」的坑。
2. **不收 SKILLS.md §1.3 里明确排除的技能**：`using-superpowers`、`brainstorming`、`writing-skills`、`dispatching-parallel-agents`、`to-tickets`、`implement-spec`，以及 matt 的 `tdd` 和 `code-review`（与执行段同名技能规则冲突）。理由是不让两套流水线抢入口、不让同一处改动出现两份任务账。
3. **来源可追溯**：`skills.json` 记录了每个技能的上游路径与目录哈希，`mattpocock/skills` 的条目直接取自安装时的锁文件。上游更新后按哈希比对，就知道哪些被动过。

## 许可

- superpowers 部分：MIT，见 [`LICENSES/superpowers-MIT.txt`](LICENSES/superpowers-MIT.txt)。
- mattpocock/skills 部分：遵循上游仓库条款。本机副本未随附 LICENSE，对外分发前请先确认上游许可。
- `using-git-worktrees`：本机重写，随本仓库。

## 如何更新

这些技能来自两个上游，内容经本仓库中转：

```
上游仓库                         本仓库 skills/                  本机安装
mattpocock/skills   ──►   vendor 副本（git 管理）  ──►  C:\Users\51541\.agents\skills
obra/superpowers    ──►
```

`tools\update-skills.ps1` 只负责第二层（本仓库）；第三层要自己同步，见文末。

### 常用命令

```powershell
# 只检查：打印每个技能相对上游的 改/增/删，不动任何文件
.\tools\update-skills.ps1

# 写入：只覆盖"本地没改过、上游变了"的技能，并往 CHANGELOG.md 追加一行
.\tools\update-skills.ps1 -Apply

# 只处理某几个
.\tools\update-skills.ps1 -Only grilling,retro

# 本地改过某个技能后，把当前内容记成新基线（不会覆盖文件）
.\tools\update-skills.ps1 -Snapshot

# 不走本机 7892 代理（默认走；也可用 SKILLS_PROXY 指定）
.\tools\update-skills.ps1 -NoProxy
```

### 判定规则

| 本地 vs 基线 | 上游 vs 本地 | 脚本行为 |
| --- | --- | --- |
| 没动过 | 变了 | 可更新，`-Apply` 覆盖 |
| 没动过 | 没变 | 未变，跳过 |
| 改过 | 没变 | 本地领先：不动文件，需自己决定要不要提给上游 |
| 改过 | 也变了 | 冲突：不覆盖，人工合并后再 `-Snapshot` |
| `origin=local-rewrite` | 任意 | 永远跳过（`using-git-worktrees` 是本机重写版） |

基线存在 `skills.json` 的 `contentDigest` 字段（每个技能目录按相对路径排序后内容哈希；文本统一 CRLF→LF 再算，避免换行差异误报），`-Apply`/`-Snapshot` 时刷新。

### 注意事项

- 上游解析顺序：atom 提要 → `git ls-remote`（openssl 后端）→ 按分支取归档。这台机器上 `github.com` 的 HTTPS 常被掐断、`api.github.com` 又撞共享出口 IP 的 60 次/小时限额，所以常见结果是退化成 `refs/heads/main`，此时 `skills.json` 里记录的基线是一个分支名而不是提交号。
- 执行侧上游 v7.0.2 起移除了全部 `agents/openai.yaml`，新增 `references/`、`scripts/`，reviewer prompt 也改了名；`-Apply` 会按新结构整体替换技能目录，不会保留旧文件。
- 追加记录：每次 `-Apply` 在 `CHANGELOG.md` 写一行「时间 + 上游提交号 + 技能名」。
- 脚本本身必须存成 **UTF-8 with BOM**：PowerShell 5.1 读无 BOM 的 .ps1 会按 GBK 解码，中文全乱。

### 同步到本机安装目录

本仓库是源，agent 加载的是安装副本。更新后复制过去（或重跑安装器）：

```powershell
Get-ChildItem skills -Directory | ForEach-Object {
    Copy-Item $_.FullName "C:\Users\51541\.agents\skills\$($_.Name)" -Recurse -Force
}
```

之后用 `/skills` 或重启会话让新版本生效。

## 来源与换机

本仓库是这批技能的**唯一来源**：20 个技能本体、来源清单（`skills.json`）、更新脚本都在这里。`C:\Users\<用户>\.agents\skills\` 只是安装副本，agent 从那里加载；改技能改本仓库，再复制过去。项目仓库（如 `harness-workbench`）只引用技能名，不再保留技能文件。

换电脑：

```powershell
git clone https://github.com/nightelforc/personal-skills.git D:\lab\personal-skills
cd D:\lab\personal-skills
.\tools\install-skills.ps1            # 铺到 %USERPROFILE%\.agents\skills
.\tools\install-skills.ps1 -DryRun    # 只看会写哪些，不动文件
.\tools\install-skills.ps1 -Target 'D:\其他\skills'   # 换目标目录
```

只装其中几个：`.\tools\install-skills.ps1 -Only grilling,retro` 形式不支持，用 `-Skills grilling,retro`。

安装脚本只复制、不删目标里多出来的文件；目标目录与源内容一致就跳过。远端是 `origin`，首个提交还需要 push 一次。