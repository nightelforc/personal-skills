# personal-skills

我的技能基底。技能自己写、自己改，工作流长在这里；不再 vendor 一整批上游技能。

**现在的状态**：`skills/` 里有第一个自写技能 `using-git-push`（推送前核对现状层）；工作流技能还在定义阶段；产物样例（`docs/` 该长什么样）在 `examples/artifacts/`，不是本仓库的现状文档。

## 结构

```
skills/<name>/SKILL.md   技能本体：目录名 = frontmatter.name
skills/<name>/scripts/   技能自带脚本（需要校验时）
skills.json              来源清单（schema 2）：origin、upstream、contentDigest
tools/                   装到本机（install）、比对上游（update）
examples/artifacts/      产物样例：一个需求收尾后 `docs/` 长什么样（不是本仓库现状）
LICENSES/                带进来的上游许可证原件
```

## 加一个技能

1. 建目录 `skills/<name>/`，写 `SKILL.md`。frontmatter 的 `name` 必须等于目录名；`description` 写「什么时候用」，模型按它决定是否加载。
2. 在 `skills.json` 的 `skills` 里加一条（字段见下）。
3. `.\tools\install-skills.ps1 -DryRun` 预演，去掉 `-DryRun` 铺到 `%USERPROFILE%\.agents\skills`。
4. 重开会话让技能目录重新扫描。

一个技能只做一件事。要规定「什么时候做、留下什么产物」，写到工作流技能里，不要塞进纪律技能——否则换流程时得改一堆技能。

## 清单字段

| 字段 | 必填 | 说明 |
| --- | --- | --- |
| `name` | 是 | = 目录名 |
| `origin` | 是 | `local`（自己写）/ `local-rewrite`（基于上游重写）/ `vendored`（原样带入） |
| `upstream` | vendored 必填 | 上游仓库 URL；为 null 表示不参与上游比对 |
| `upstreamPath` | vendored 必填 | 上游技能目录路径 |
| `contentDigest` | 否 | 基线哈希，`update-skills.ps1 -Snapshot` 生成，不手写 |
| `files` / `bytes` | 否 | 目录统计，方便看体量 |
| `note` | 否 | 一句话来源或改动说明 |

## 三种归属

- `local`：自己写，随便改。上游同步完全跳过。
- `local-rewrite`：上游的骨架、本机的实现。保留 `upstream` 备查，但不参与比对，避免升级时覆盖你的改动。
- `vendored`：原样快照。`update-skills.ps1` 按 `contentDigest` 判断「未变 / 可更新 / 冲突」，`-Apply` 只覆盖没改过的。

## 常用命令

```powershell
.\tools\install-skills.ps1 -DryRun          # 预演：只打印要写哪些
.\tools\install-skills.ps1                  # 铺到 %USERPROFILE%\.agents\skills
.\tools\install-skills.ps1 -Skills <name>   # 只装几个

.\tools\update-skills.ps1                   # 只报差异，不动文件
.\tools\update-skills.ps1 -Apply            # 覆盖「本地没改过、上游变了」的技能
.\tools\update-skills.ps1 -Snapshot         # 把当前内容记成新基线

.\skills\using-git-push\scripts\prepush-check.ps1   # 推送前核对现状层（0 可推 / 1 有不一致 / 2 前置不满足）
```

`update-skills.ps1` 默认走本机 7892 代理（`-NoProxy` / `SKILLS_PROXY` 可改）。清单为空时两个脚本都直接退出，不报错。

## 编码约定

| 类型 | 约定 |
| --- | --- |
| `.ps1` | UTF-8 **with BOM** + CRLF（PowerShell 5.1 读无 BOM 会按 GBK 解码） |
| `.md` / `.json` | UTF-8 无 BOM + LF |
| 目录名 / `frontmatter.name` | 必须一致，否则部分 agent 拒绝加载 |

`.gitattributes` 已强制换行；BOM 只能靠工具保证。

## 许可

`LICENSES/` 目前只有 `superpowers-MIT.txt`（上一轮 vendored 留下的原件）。以后带进谁的技能，就把谁的许可证放进来；`local` 技能随本仓库。
