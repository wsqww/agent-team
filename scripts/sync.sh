#!/usr/bin/env bash
# 把 references/roles/ 下的角色定义生成为 Codex 与 ZCode 的自定义代理文件。
#
# 用法：scripts/sync.sh [--apply] [codex] [zcode]
#   默认只预览：列出新增、变更、未变化的文件并显示差异，不写入。
#   --apply 才写入；被覆盖的旧文件先备份到 skill 目录的 .backup/<时间戳>/。
#   不指定平台时，处理已安装的平台（存在 $CODEX_HOME 或 ~/.codex、~/.zcode 配置目录的）。
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROLES_DIR="$SKILL_DIR/references/roles"
COMMON_FILE="$ROLES_DIR/_common.md"
CODEX_ROOT="${CODEX_HOME:-$HOME/.codex}"
ZCODE_ROOT="$HOME/.zcode"
BACKUP_DIR="$SKILL_DIR/.backup/$(date +%Y%m%d-%H%M%S)"

APPLY=0
PLATFORMS=()
COUNT_NEW=0
COUNT_CHANGED=0
COUNT_SAME=0

# 输出错误信息并退出。
die() {
  echo "错误：$*" >&2
  exit 1
}

# 读取角色文件 frontmatter 中某个键的单行值；键不存在时输出空串。
# $1 角色文件，$2 键名。
front_value() {
  awk -v key="$2" '
    NR == 1 && /^---$/ { inside = 1; next }
    inside && /^---$/ { exit }
    inside && index($0, key ": ") == 1 { print substr($0, length(key) + 3); exit }
  ' "$1"
}

# 输出代理正文：角色文件 frontmatter 之后的内容（去掉开头空行），空一行后接共同约定。
# $1 角色文件。
role_body() {
  awk '
    NR == 1 && /^---$/ { state = 1; next }
    state == 1 { if (/^---$/) state = 2; next }
    !started && /^[[:space:]]*$/ { next }
    { started = 1; print }
  ' "$1"
  printf '\n'
  cat "$COMMON_FILE"
}

# 生成 ZCode 代理文件内容（Markdown + 单行 frontmatter）。
# $1 角色文件，$2 代理名。
render_zcode() {
  local description tools color
  description="$(front_value "$1" description)"
  tools="$(front_value "$1" tools)"
  color="$(front_value "$1" color)"
  printf -- '---\nname: %s\ndescription: %s\n' "$2" "$description"
  [ -n "$tools" ] && printf 'tools: %s\n' "$tools"
  [ -n "$color" ] && printf 'color: %s\n' "$color"
  printf -- '---\n\n'
  role_body "$1"
}

# 生成 Codex 代理文件内容（TOML）。正文用 ''' 字面量字符串，避免反斜杠被转义。
# $1 角色文件，$2 代理名。
render_codex() {
  local description body
  description="$(front_value "$1" description)"
  description="${description//\\/\\\\}"
  description="${description//\"/\\\"}"
  body="$(role_body "$1")"
  case "$body" in
    *"'''"*) die "$1 的正文含有连续三个单引号，无法写入 TOML 字面量字符串" ;;
  esac
  printf 'name = "%s"\n' "$2"
  printf 'description = "%s"\n' "$description"
  printf "developer_instructions = '''\n%s\n'''\n" "$body"
}

# 把所有角色同步到一个平台：预览差异，--apply 时备份并写入。
# $1 平台名（codex 或 zcode），$2 代理目录，$3 文件扩展名。
sync_platform() {
  local platform="$1" dir="$2" ext="$3"
  local role base name target tmp
  echo "== ${platform}：${dir}"
  for role in "$ROLES_DIR"/*.md; do
    base="$(basename "$role" .md)"
    case "$base" in _*) continue ;; esac
    [ -n "$(front_value "$role" description)" ] || die "$role 缺少 description"
    name="team-$base"
    target="$dir/$name.$ext"
    tmp="$(mktemp)"
    "render_$platform" "$role" "$name" > "$tmp"
    if [ ! -e "$target" ]; then
      echo "-- 新增 $name.$ext"
      COUNT_NEW=$((COUNT_NEW + 1))
    elif cmp -s "$target" "$tmp"; then
      echo "-- 未变化 $name.$ext"
      COUNT_SAME=$((COUNT_SAME + 1))
      rm -f "$tmp"
      continue
    else
      echo "-- 变更 $name.$ext"
      diff -u "$target" "$tmp" || true
      COUNT_CHANGED=$((COUNT_CHANGED + 1))
    fi
    if [ "$APPLY" -eq 1 ]; then
      mkdir -p "$dir"
      if [ -e "$target" ]; then
        mkdir -p "$BACKUP_DIR/$platform"
        cp -p "$target" "$BACKUP_DIR/$platform/"
      fi
      cat "$tmp" > "$target"
    fi
    rm -f "$tmp"
  done
  for target in "$dir"/team-*."$ext"; do
    [ -e "$target" ] || continue
    base="$(basename "$target" ".$ext")"
    [ -e "$ROLES_DIR/${base#team-}.md" ] || echo "-- 提示：$base.$ext 没有对应的角色定义，未删除，需要时手动处理"
  done
}

for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    codex | zcode) PLATFORMS+=("$arg") ;;
    -h | --help) sed -n '2,7p' "$0"; exit 0 ;;
    *) die "未知参数：$arg" ;;
  esac
done

[ -f "$COMMON_FILE" ] || die "找不到共同约定 $COMMON_FILE"

if [ ${#PLATFORMS[@]} -eq 0 ]; then
  [ -d "$CODEX_ROOT" ] && PLATFORMS+=(codex)
  [ -d "$ZCODE_ROOT" ] && PLATFORMS+=(zcode)
  [ ${#PLATFORMS[@]} -gt 0 ] || die "未找到 Codex 或 ZCode 的配置目录，请显式指定平台"
fi

for platform in "${PLATFORMS[@]}"; do
  case "$platform" in
    codex) sync_platform codex "$CODEX_ROOT/agents" toml ;;
    zcode) sync_platform zcode "$ZCODE_ROOT/agents" md ;;
  esac
done

echo
echo "新增 ${COUNT_NEW}，变更 ${COUNT_CHANGED}，未变化 ${COUNT_SAME}。"
if [ "$APPLY" -eq 1 ]; then
  [ -d "$BACKUP_DIR" ] && echo "旧文件已备份到 $BACKUP_DIR"
  echo "已写入。代理定义通常在新会话生效。"
elif [ $((COUNT_NEW + COUNT_CHANGED)) -gt 0 ]; then
  echo "以上为预览，确认后加 --apply 写入。"
fi
