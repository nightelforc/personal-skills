# ER 图：技能、清单、安装副本、需求、产物、图、现状、证据

applies: yes

```mermaid
erDiagram
    SKILL ||--|| MANIFEST_ENTRY : "skills.json 恰一条"
    SKILL ||--o{ INSTALL_COPY : "可装到多个目标"
    FEATURE ||--o{ WORK_ARTIFACT : "一次需求一组"
    FEATURE ||--o{ DIAGRAM : "现场改过的图"
    CURRENT_STATE ||--o{ DIAGRAM : "现状图（多张）"
    FEATURE ||--o{ EVIDENCE : "每段一份"

    SKILL {
        string name PK
        string origin "local | local-rewrite | upstream"
    }
    MANIFEST_ENTRY {
        string skill_name FK
        string contentDigest
    }
    INSTALL_COPY {
        string skill_name FK
        string target_path
        string digest
    }
    FEATURE {
        string slug PK
        string lane "L0 | L1 | L2"
        string status "5 个状态词之一"
    }
    WORK_ARTIFACT {
        string slug FK
        string kind "prd | spec | plan | task | review"
    }
    DIAGRAM {
        string name PK "sequence-* | state-* | er"
        string scope "flow | machine | global"
        string side "current | workflow"
    }
    CURRENT_STATE {
        string file "PROJECT | 图文件"
        string last_sync "YYYY-MM-DD"
    }
    EVIDENCE {
        string slug FK
        string stage
        string git_sha
    }
```

## 不变式

1. 每个 `skills/<name>/` 在 `skills.json` 中恰一条 `MANIFEST_ENTRY`；清单外目录安装时被报告。
   - 落点：`tools/install-skills.ps1` 的目录枚举与 `-Verify`；测试：`install-skills.ps1 -Verify` 零漂移。
2. `DIAGRAM.name` 全局唯一：`sequence-<流程>` 一流程一张、`state-<状态机>` 一机一张、`er` 全局一张。
   - 落点：`check-artifacts.ps1` 的 `Test-DiagramName`；测试：`-SelfTest`「图名不合法」。
3. 一个 `FEATURE` 的 `DIAGRAM` 只是「这次改过的图」，其名字必须能在 `CURRENT_STATE` 找到同名文件；收尾后两者内容一致。
   - 落点：`check-artifacts.ps1` 的 close 比对；测试：`-SelfTest`「close 现场图未合并」。
4. `WORK_ARTIFACT.kind` 随 lane 收敛：L0 = {prd, review}；L1/L2 加 {spec, plan, task}。
   - 落点：`check-artifacts.ps1` 按 lane 决定必查文件；测试：`-SelfTest` L0 最小与全流程。
5. `CURRENT_STATE.last_sync` 必须写日期与来源 slug；`PROJECT.md` 图索引列出全部 `DIAGRAM`。
   - 落点：`tools/sync-current.ps1` 与 close 检查；测试：`-SelfTest`「PROJECT 图索引缺图」。
6. 删除语义：`FEATURE`/`WORK_ARTIFACT`/`EVIDENCE` 只增不删；`INSTALL_COPY` 可覆盖；`DIAGRAM` 现状侧可被收尾覆盖，需求侧随目录保留。
   - 落点：`skills/dev-workflow/references/artifacts.md`「十一、保留策略」；测试：人工项。

## 映射

| 图元素 | 代码 | 测试 |
| --- | --- | --- |
| SKILL / MANIFEST_ENTRY | `skills.json` | `install-skills.ps1 -DryRun` 报 21 条 |
| INSTALL_COPY | `~/.agents/skills/<name>` | 二次安装「未变」 |
| FEATURE / WORK_ARTIFACT | `docs/workflow/<slug>/` | 全流程自测 |
| DIAGRAM / CURRENT_STATE | `docs/current/` | `sync-current.ps1` 合并后 close 通过 |
| EVIDENCE | `docs/workflow/<slug>/evidence/` | `-WriteEvidence` 生成并校验 |
