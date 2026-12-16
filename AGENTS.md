# agent-team

本目录是 agent-team skill 的源码。调度规则在 `SKILL.md`，给人看的安装说明在 `README.md`。

## 安装

skill 的安装命令见 `README.md`。生成 Codex、ZCode 的 `team-*` 代理在本目录执行：

```bash
./scripts/sync.sh            # 预览
./scripts/sync.sh --apply    # 写入 ~/.codex/agents 与 ~/.zcode/agents
```

只处理一个平台时加上 `codex` 或 `zcode`。删掉已生成的 `team-*` 后，再跑一遍即可重装。

## 改角色

角色正文只改 `references/roles/`。`_common.md` 是各角色共用的边界和报告格式。

改完后运行 `scripts/sync.sh` 看差异。`--apply` 会覆盖宿主配置目录里的代理文件，先得到明确同意再执行；旧文件备份到 `.backup/`，该目录不入库。

不要手改 `~/.codex/agents`、`~/.zcode/agents` 里的 `team-*`，下次同步会被覆盖。

`lessons/` 是使用中积累的个人记录，写入前需用户同意。分享或提交前先看里面有没有不想公开的内容。
