# 创建 Agent 团队提示词

## 目标
为当前宿主创建五个全局自定义代理：`team-architect`、`team-designer`、`team-implementer`、`team-tester`、`team-docs`，所有项目都能按名字调用。

## 执行方式
1. 角色正文的唯一来源是本 skill 的 `references/roles/`：`_common.md` 是共同约定，其余每个文件一个角色。不要手写或改写正文。
2. 宿主是 Codex 或 ZCode：在本 skill 目录运行 `bash scripts/sync.sh <codex|zcode>` 预览要生成的文件和差异，把结果给用户看；
   用户明确同意后运行 `bash scripts/sync.sh --apply <codex|zcode>`。被覆盖的旧文件会备份到 skill 目录的 `.backup/`。
3. 其他宿主：按 `platform-notes.md`「其他平台」一节处理。先把文件清单和完整内容列给用户，得到明确同意后再写入。
4. 写完后验证：代理定义通常在新会话才生效。新开会话后逐个角色派发一个最小任务，确认能按名字调用、工具权限符合预期。
5. 不要 git add、commit、push。

## 增减角色
- 在 `references/roles/` 增删一个角色文件：frontmatter 写 `description`，以及 ZCode 用的 `tools`、`color`；正文不含共同约定。
- 同步更新 `SKILL.md` 的角色表，再运行 sync。
- sync 不删除已生成的旧代理文件，只提示；删除需用户确认后再做。
