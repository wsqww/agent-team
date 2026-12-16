# agent-team

非小型代码任务的分阶段协作 skill。主 Agent 按任务需要派发架构、设计、实现、测试、文档五类角色，验收后再进入下一阶段。

适用于新项目从零创建，以及存量项目的功能增改、缺陷修复、重构、性能优化、批量改动和补测试。小改动、问答、审查、纯文档和环境操作不走这套流程。

需要宿主支持子代理。Codex 和 ZCode 用 `scripts/sync.sh` 安装 `team-*` 自定义代理；没有自定义代理的宿主，把角色正文写进通用子代理的任务里。

## 安装

```bash
npx skills add https://github.com/wsqww/agent-team
```

装进当前项目。要在所有项目里用，加 `-g`，并用 `-a` 指定宿主：

```bash
npx skills add https://github.com/wsqww/agent-team -g -a codex
```

不带 `-a` 时，命令会列出检测到的宿主供选择，并装进该宿主自己的 skills 目录。skill 内的路径都相对本目录。

## 生成团队代理

Codex 和 ZCode 还需要 `team-*` 自定义代理。在 skill 目录里执行，默认只预览，`--apply` 才写入；覆盖前备份到 `.backup/<时间戳>/`。

```bash
./scripts/sync.sh              # 预览已安装的 Codex、ZCode
./scripts/sync.sh --apply      # 写入
./scripts/sync.sh zcode        # 只处理一个平台
```

代理定义在新会话才生效。删掉已生成的 `team-*` 后，再跑一遍即可重装，正文以 `references/roles/` 为准。没有自定义代理的宿主，派发时把角色正文写进通用子代理的任务。

## 角色

| 角色 | 代理名 | 何时派发 |
| --- | --- | --- |
| Architect | `team-architect` | 新项目设计；存量项目方案与缺陷根因。只读，不改文件 |
| Designer | `team-designer` | 任务包含用户界面时 |
| Implementer | `team-implementer` | 规范或方案确认后实现。不改测试文件 |
| Tester | `team-tester` | 编写并运行测试。不改产品代码 |
| Docs | `team-docs` | 需要同步使用说明或开发文档时 |

不必每次都派五个。调度规则在 `SKILL.md`。

## 目录

```
SKILL.md                      主 Agent 的调度规则
references/roles/<角色>.md    角色正文，唯一来源
references/roles/_common.md   各角色共用的边界与报告格式
references/platform-notes.md  Codex、ZCode 的文件格式
references/create-team-prompt.md  成员缺失时的安装步骤
scripts/sync.sh               生成 Codex 与 ZCode 的 team-* 代理
lessons/                      候选经验，写入前需用户同意
```

改角色只改 `references/roles/`，然后重新跑 `scripts/sync.sh`。不要手改生成出来的代理文件，下次同步会被覆盖。

## 经验沉淀

成员无状态，能留下的只有文件。每次任务汇总时，主 Agent 把可复用经验列出来，用户同意后才写入：

- 项目特有的事实进项目 `AGENTS.md`
- 通用角色经验进 `lessons/<角色>.md`，主 Agent 自己的进 `lessons/lead.md`

同类问题出现 2 次以上，或用户明确要求时，再提议改 `references/roles/` 或 `SKILL.md`。同意后写入并重新同步。单个角色正文不超过 60 行。成员不修改本 skill 的文件。

`lessons/` 是使用过程中积累的个人记录。分享或更新本仓库前，先看里面有没有不想公开的内容。

## 许可证

MIT，全文见仓库根目录的 `LICENSE`。
