---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from the current workspace, or before executing an implementation plan - creates an isolated git worktree under .worktrees/ in the project root, with directory and gitignore safety checks.
---

# 用 Git Worktree 隔离开发

worktree 让同一仓库的多个分支各有独立工作目录，共享 `.git`，切分支不用 stash、不会互相踩文件。

**核心原则：位置固定 + 先确认被忽略 + 建完立刻自检。三者缺一，就不该开新 worktree。**

## 0. 前置检查

```powershell
$root   = (git rev-parse --show-toplevel).Replace('\','/')
$common = (git rev-parse --git-common-dir).Replace('\','/')
```

- `$root` 是项目根，后文所有路径都基于它，**不是当前工作目录**。
- 若 `$common` 不是 `.git`，说明你已经在某个 worktree 里。**不要在这里再建**：`.worktrees/` 会嵌进 worktree，变成套娃。改用 `git -C <主仓库> worktree add`，或先回主仓库。
- 有未提交改动时先跟用户确认：worktree 只检出新提交的 HEAD，未提交的改动不会跟过去。

## 1. 位置

固定为 `<项目根>/.worktrees/<分支名>`，不询问、不检测其它目录。

单一约定好记，且天然能被一条 gitignore 规则覆盖。

## 2. 安全校验：确认 `.worktrees/` 被忽略

```powershell
# 目录型规则要带斜杠探测：.worktrees/ 在目录还不存在时就已经生效
git -C $root check-ignore -q '.worktrees/'
if ($LASTEXITCODE -ne 0) {
  if (-not (Test-Path "$root/.gitignore")) { New-Item -ItemType File -Path "$root/.gitignore" | Out-Null }
  if (-not (Select-String -Path "$root/.gitignore" -Pattern '^\.worktrees/?\s*$' -Quiet)) {
    Add-Content -Path "$root/.gitignore" -Value '.worktrees/'
  }
  git -C $root check-ignore -q '.worktrees/'
  if ($LASTEXITCODE -ne 0) { throw "无法让 .worktrees/ 生效，手工处理后重试" }
}
```

这步必须做，否则 `git add -A` 会把整个 worktree 的内容装进仓库。

两个实测过的坑。**探测必须带斜杠**：`.gitignore` 里写的是 `.worktrees/`，只匹配目录；而执行 `git check-ignore -q .worktrees` 时目录还没落盘，git 按文件处理、目录规则不命中，永远返回 1，于是每次都误判成「没忽略」再追加一行。**写入前先查**：`.gitignore` 里已有这一行就不再追加，避免重复。

`.gitignore` 不存在就新建；改完告诉用户一声，提交与否交给用户，本地忽略已经生效。

## 3. 创建

先定分支名，默认 `feat/<slug>`（短横线、小写）。

```powershell
git -C $root rev-parse --verify --quiet $branch   # 有输出 = 分支已存在，换名或改用已有分支
git -C $root worktree add "$root/.worktrees/$branch" -b $branch
```

成功时输出 `Preparing worktree`。两种常见失败：分支已存在（换名），路径已被占用（先 `git worktree list` 看清楚是谁）。

## 4. 初始化

```powershell
Set-Location "$root/.worktrees/$branch"
if     (Test-Path package.json)   { pnpm install }
elseif (Test-Path pyproject.toml) { poetry install }
elseif (Test-Path Cargo.toml)     { cargo build }
```

没有包管理器就跳过，不要为了"看起来完整"造一个。

## 5. 汇报

给用户三件事，缺一不可：

- worktree 的绝对路径、分支名、基于哪个 commit（`git -C <路径> rev-parse --short HEAD`）；
- 后续命令都要在该目录下执行，别在主仓库里改代码；
- 如果下一步是 `writing-plans`，就在 worktree 内运行它。

## 清理

```powershell
git -C $root worktree remove "$root/.worktrees/$branch"   # 有未提交改动会拒绝；--force 才强删
git -C $root worktree prune

# 空壳目录一并删掉：remove 不删父目录，分支名带斜杠时会留下 .worktrees/chore/ 这种空壳
$d = Split-Path "$root/.worktrees/$branch" -Parent
$rootWorktrees = "$root/.worktrees"
while ($d -and $d.Length -gt $rootWorktrees.Length -and (Test-Path $d) -and -not (Get-ChildItem $d -Force)) {
    Remove-Item $d -Force
    $d = Split-Path $d -Parent
}
```

合并或丢弃之后都要清理，否则 `.worktrees/` 会越堆越多。`git worktree remove` 只删内容、不删它自己，所以「清理」= 删 worktree + 逐级删空父目录；`.worktrees/` 本身留着（`.gitignore` 认的就是这一条），但它下面的空壳不该留到下个分支。

## 不要做

- 不要放到 `~/.config` 或仓库之外：备份迁移会丢，团队也看不见这个约定。
- 不要在 worktree 里递归建 worktree（见 §0）。
- 不要 `worktree add` 完还留在原目录里改代码——那样隔离等于没做。
