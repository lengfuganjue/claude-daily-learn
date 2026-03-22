#!/bin/bash
# review-learning.sh — 更新卡片的复习状态
# 用法: review-learning.sh <card-id> <quality: good|hard|forgot>
set -e

CARDS_DIR="$HOME/.claude/learnings/cards"
TODAY=$(date +%Y-%m-%d)

CARD_ID="$1"
QUALITY="$2"

CARD_FILE="$CARDS_DIR/$CARD_ID.md"

if [ ! -f "$CARD_FILE" ]; then
  echo "错误: 卡片不存在 $CARD_FILE"
  exit 1
fi

# 读取当前 review_count
CURRENT_COUNT=$(grep "^review_count:" "$CARD_FILE" | sed 's/review_count: //')
NEW_COUNT=$((CURRENT_COUNT + 1))

# 根据回答质量计算下次复习间隔
case "$QUALITY" in
  good)
    case "$NEW_COUNT" in
      1) DAYS=3 ;;
      2) DAYS=7 ;;
      3) DAYS=14 ;;
      4) DAYS=30 ;;
      *) DAYS=60 ;;
    esac
    NEW_STATUS="learning"
    if [ "$NEW_COUNT" -ge 5 ]; then
      NEW_STATUS="mastered"
    fi
    ;;
  hard)
    DAYS=1
    NEW_STATUS="learning"
    # hard 不增加 review_count
    NEW_COUNT=$CURRENT_COUNT
    ;;
  forgot)
    DAYS=1
    NEW_STATUS="new"
    NEW_COUNT=0
    ;;
  *)
    echo "用法: review-learning.sh <card-id> <good|hard|forgot>"
    exit 1
    ;;
esac

NEXT_REVIEW=$(date -v+${DAYS}d +%Y-%m-%d 2>/dev/null || date -d "+${DAYS} days" +%Y-%m-%d)

# 更新 frontmatter
sed -i '' "s/^review_count: .*/review_count: $NEW_COUNT/" "$CARD_FILE"
sed -i '' "s/^last_reviewed: .*/last_reviewed: $TODAY/" "$CARD_FILE"
sed -i '' "s/^next_review: .*/next_review: $NEXT_REVIEW/" "$CARD_FILE"
sed -i '' "s/^status: .*/status: $NEW_STATUS/" "$CARD_FILE"

echo "已更新: $CARD_ID | 质量: $QUALITY | 下次复习: $NEXT_REVIEW | 状态: $NEW_STATUS"
