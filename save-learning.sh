#!/bin/bash
# save-learning.sh — 将知识点写入学习卡片
# 用法: save-learning.sh <id> <title> <tags> <difficulty> <question> <answer>
set -e

CARDS_DIR="$HOME/.claude/learnings/cards"
INDEX_FILE="$HOME/.claude/learnings/index.md"
TODAY=$(date +%Y-%m-%d)

# 参数
CARD_ID="$1"
TITLE="$2"
TAGS="$3"
DIFFICULTY="$4"
QUESTION="$5"
ANSWER="$6"

if [ -z "$CARD_ID" ] || [ -z "$TITLE" ] || [ -z "$QUESTION" ] || [ -z "$ANSWER" ]; then
  echo "用法: save-learning.sh <id> <title> <tags> <difficulty> <question> <answer>"
  exit 1
fi

# 确保目录存在
mkdir -p "$CARDS_DIR"

CARD_FILE="$CARDS_DIR/$CARD_ID.md"

# 如果卡片已存在，跳过
if [ -f "$CARD_FILE" ]; then
  echo "跳过: $CARD_FILE 已存在"
  exit 0
fi

# 将 tags 转为 YAML 数组格式: "a,b,c" -> "[a, b, c]"
TAGS_YAML=$(echo "$TAGS" | sed 's/,/, /g')

# 写入卡片文件
printf '%s\n' "---" > "$CARD_FILE"
printf '%s\n' "title: \"$TITLE\"" >> "$CARD_FILE"
printf '%s\n' "date: $TODAY" >> "$CARD_FILE"
printf '%s\n' "tags: [$TAGS_YAML]" >> "$CARD_FILE"
printf '%s\n' "difficulty: $DIFFICULTY" >> "$CARD_FILE"
printf '%s\n' "review_count: 0" >> "$CARD_FILE"
printf '%s\n' "last_reviewed: null" >> "$CARD_FILE"
printf '%s\n' "next_review: $TODAY" >> "$CARD_FILE"
printf '%s\n' "status: new" >> "$CARD_FILE"
printf '%s\n' "---" >> "$CARD_FILE"
printf '\n' >> "$CARD_FILE"
printf '%s\n' "## Q" >> "$CARD_FILE"
printf '\n' >> "$CARD_FILE"
printf '%s\n' "$QUESTION" >> "$CARD_FILE"
printf '\n' >> "$CARD_FILE"
printf '%s\n' "## A" >> "$CARD_FILE"
printf '\n' >> "$CARD_FILE"
printf '%s\n' "$ANSWER" >> "$CARD_FILE"

echo "已写入: $CARD_FILE"

# 更新索引文件
if [ ! -f "$INDEX_FILE" ]; then
  printf '%s\n' "# 学习知识库索引" > "$INDEX_FILE"
  printf '\n' >> "$INDEX_FILE"
  printf '%s\n' "按日期倒序排列。" >> "$INDEX_FILE"
  printf '\n' >> "$INDEX_FILE"
fi

# 在索引中添加条目（如果不存在）
if ! grep -q "$CARD_ID" "$INDEX_FILE" 2>/dev/null; then
  printf '%s\n' "- [$TODAY] **$TITLE** — \`cards/$CARD_ID.md\` (tags: $TAGS)" >> "$INDEX_FILE"
fi
