# 时序图：一次需求的完整链路

applies: yes

```mermaid
sequenceDiagram
    autonumber
    actor Dev as 开发者
    participant New as new-feature.ps1
    participant Check as check-artifacts.ps1
    participant Sync as sync-current.ps1
    participant Cur as docs/current
    participant Boot as 会话运行时

    Dev->>New: <slug> -Lane L1/L2
    New-->>Dev: prd/spec/plan/task/review 骨架（不复制现状）
    Dev->>Cur: 复制要改的图到需求目录（只复制这几张）
    Dev->>Check: -Stage prd|spec|plan|task
    Check-->>Dev: 退出码 + evidence/<stage>-<sha7>-<ts>.md
    alt 自动项失败
        Dev->>Check: 改产物后重跑
    end
    Dev->>Sync: 收尾合并现场图
    Sync->>Cur: 同名覆盖 + 补图索引 + 最后同步
    Dev->>Check: -Stage close（比对现场图与现状）
    Dev->>Boot: 安装后重开会话
    Boot-->>Dev: 加载 dev-workflow/SKILL.md
```

## 不变式

1. 需求进行中不得直接改 `docs/current/`：要改图先把同名文件复制到 `workflow/<slug>/`，`close` 比对两者。
   - 落点：`tools/sync-current.ps1`；测试：`check-artifacts.ps1 -SelfTest` 的「close 现场图未合并」一例。
2. 任何阶段结论只能由 `check-artifacts.ps1` 的退出码给出；人工项只能由 `review.md` 给出。
   - 落点：`skills/dev-workflow/scripts/check-artifacts.ps1` 的 `Write-Report`；测试 `-SelfTest` 34 例。
3. 开工只生成文档、不复制现状整套；要改的图逐张复制。
   - 落点：`tools/new-feature.ps1`；测试：实跑输出「要改的图」清单。
4. 收尾合并只覆盖同名图文件，不删除现状层任何文件。
   - 落点：`tools/sync-current.ps1` 的 `Copy-Item` 分支；测试：`-DryRun` 预演 + 实际合并计数。
5. 证据文件由脚本生成，`review.md` 只引用文件名，引用的文件必须存在。
   - 落点：`check-artifacts.ps1 -WriteEvidence` 与 review 段引用检查；测试：引用不存在 evidence 必须退出 1。

## 映射

| 图元素 | 代码 | 测试 |
| --- | --- | --- |
| 开工脚手架 | `tools/new-feature.ps1` | 生成本需求五份文档 |
| 阶段校验 | `skills/dev-workflow/scripts/check-artifacts.ps1` | `-SelfTest`（34 例） |
| 收尾合并 | `tools/sync-current.ps1` | 合并后 `-Stage close` 通过 |
| 现状层 | `docs/current/PROJECT.md` | 图索引与「最后同步」检查 |
| 会话加载 | `~/.agents/skills/dev-workflow/SKILL.md` | `install-skills.ps1 -Verify` 零漂移 |
