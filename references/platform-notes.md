# 代理定义平台说明

`scripts/sync.sh` 按这里的格式，把 `references/roles/<角色>.md` 生成为各宿主的代理文件 `team-<角色>`。
生成的正文 = 角色正文 + `_common.md`（共同约定）。角色文件 frontmatter 里的 `description` 两边通用，`tools`、`color` 只用于 ZCode。
生成的文件不要手改，下次同步会被覆盖；要改就改 `references/roles/` 后重新同步。

## ZCode

- 位置：`~/.zcode/agents/team-<角色>.md`，每个角色一个 Markdown 文件。
- 文件格式（逐行解析）：键顶格、值写在同一行；`description` 不能折行；`tools` 用单行数组，多行列表会被静默丢弃。

```yaml
---
name: team-architect
description: <取自角色文件>
tools: [Glob, Grep, Read, WebFetch, WebSearch, TodoWrite]
color: green
---
<角色正文，后接共同约定>
```

- `tools` 显式列出，工具名以所装版本的内置代理定义为准；旧插件里的工具名可能已经不存在。
  工具集里有 Bash 时，ZCode 会注销 `Glob`、`Grep`，搜索改由 Bash 完成；写了不生效，也无害。
- `model` 和 `thoughtLevel` 默认不写，跟随主 Agent；确有需要再按任务复杂度指定高阶或低阶模型。
  写 `model` 要用宿主认可的完整写法：不带斜杠的简称会被静默丢弃，完整但不存在的型号会在启动时报错。
- ZCode 会让子代理加载全局指令。全局指令里若有「先给方案、同意后再写入」这类规则，会让成员不肯直接执行，所以共同约定的边界里写了授权条款。

## Codex

- 位置：`$CODEX_HOME/agents/team-<角色>.toml`（默认 `~/.codex/agents/`），每个角色一个 TOML 文件。
- 字段：`name`、`description`、`developer_instructions`。正文用 `'''` 字面量多行字符串写入，不转义反斜杠；正文里不能出现连续三个单引号。

```toml
name = "team-architect"
description = "<取自角色文件>"
developer_instructions = '''
<角色正文，后接共同约定>
'''
```

- 无工具权限字段：工具与权限继承主会话。Architect 的只读完全靠正文「不修改任何文件」约束，主 Agent 验收时核对实际改动。
- Codex 同样会让子代理加载全局 AGENTS.md，授权条款的作用相同。

## 其他平台

- 查看该宿主已有自定义代理定义的位置与格式，用角色正文 + `_common.md` 按该格式拼出代理定义。
- 没有自定义代理机制时，不生成文件；派发通用子代理时，把对应角色正文和 `_common.md` 写进任务。
