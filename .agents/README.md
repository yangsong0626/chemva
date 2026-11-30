# Chemva agent swarm（第 1 步 + 第 3 步）

一个任务 = 一个分支 + 一个 worktree + 一个 tmux session，里面跑一个 Claude Code 或 Codex。cron 每 10 分钟跑一次纯脚本盯着这些任务：PR 开了没、CI 过没、agent 是不是挂了或卡住了。只有需要你出手的时候才提醒你。

监控脚本不调用 LLM，所以不花 token。

## 第一次用（Mac）

```bash
brew install tmux gh          # 已经有就跳过
gh auth login                 # gh 要登录，监控靠它查 PR 和 CI
cd ~/projects/chemva          # 你 clone 的位置
cp .agents/.env.example .agents/.env   # 可选：填 Telegram、模型
```

**先手动跑一次 agent**，把首次运行的确认框点掉（不然脚本拉起来的 agent 会卡在确认框上）：

```bash
claude --dangerously-skip-permissions     # 同意 bypass 提示，然后 /exit
codex --dangerously-bypass-approvals-and-sandbox   # 如果用 codex
```

装上监控：

```bash
.agents/install-cron.sh
```

macOS 第一次可能会弹窗问是否允许 cron 访问文件夹，要点允许。如果 `~/projects` 在受保护的位置（Documents、Desktop），要去 系统设置 → 隐私与安全性 → 完全磁盘访问权限 里给 `/usr/sbin/cron` 打开。

## 日常用法

```bash
# 派活
.agents/spawn.sh fix-scatter-legend claude "散点图图例和数据点重叠了，把图例移到图外右侧"
.agents/spawn.sh adme-thresholds codex -f ~/notes/adme-task.md   # 长需求写在文件里

# 看所有任务
.agents/status.sh

# 看 agent 在干嘛（Ctrl-b 再按 d 退出，agent 继续跑）
tmux attach -t agent-fix-scatter-legend

# 跑偏了，不用杀掉，直接插话
.agents/redirect.sh fix-scatter-legend "停一下，先只改 PPT 导出那部分，网页上的先别动"

# 不要了
.agents/cleanup.sh fix-scatter-legend
```

worktree 建在 repo 旁边：`~/projects/chemva-worktrees/<任务名>`。

## 监控做了什么（check-agents.sh）

| 情况 | 动作 |
|---|---|
| PR 开着、CI 全绿（或者 repo 还没 CI） | 提醒你一次：可以 review 了 |
| PR 开着、CI 还在跑 | 等着 |
| CI 挂了 / 跟 main 冲突 | agent 还开着就直接在它终端里告诉它去修；已经退出了就重新拉起 |
| 还没 PR，agent 已经退出 | 重新拉起，把失败原因加进 prompt，让它接着已有的提交继续 |
| 还没 PR，终端 30 分钟没动静 | 提醒你一次，它多半在等你回答问题 |
| 重试了 3 次还不行 | 不再重试，提醒你 |
| PR 已合并 / 已关闭 | 标记完成；每天 3:17 cleanup 删掉 worktree 和本地分支 |

手动跑一次：`.agents/check-agents.sh`。日志都在 `.agents/logs/`：每个任务一份完整终端记录 `<任务名>.log`，提醒记录在 `notify.log`，cron 输出在 `cron.log`。

## 提醒

默认是 macOS 通知。想在手机上收到，就在 `.agents/.env` 里填上 Telegram bot 的 token 和 chat id（怎么拿见 `.env.example`）。

## 改设置

都在 `.agents/.env` 里：`CLAUDE_MODEL`、`CODEX_MODEL`、`MAX_ATTEMPTS`（默认 3）、`STALL_MINUTES`（默认 30）。agent 要遵守的规则和"什么才算做完"写在 `prompts/definition-of-done.md`，想改要求就改这个文件。

## 注意

- agent 跑的时候权限是全开的。只在 Chemva 这种副项目上用，别拿到有公司代码或者有密钥的目录里跑。
- 每个任务一份 worktree。Chemva 没有 `node_modules`，很轻，开 3–5 个也没问题。
- Chemva 现在还没有 PR 的 CI，所以"CI 全绿"这一步等于直接跳过，提醒里会写 "no CI on this repo yet"。补 CI 是第 2 步要做的事。
