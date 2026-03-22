#!/bin/bash
# setup.sh — 一键安装 Claude Code 每日学习系统 (macOS/Linux)
set -e

echo "🚀 安装 Claude Code 每日学习系统..."

COMMANDS_DIR="$HOME/.claude/commands"
SCRIPTS_DIR="$HOME/.claude/scripts"
LEARNINGS_DIR="$HOME/.claude/learnings/cards"
CONFIG_FILE="$HOME/.claude/learning.config"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. 创建目录
mkdir -p "$COMMANDS_DIR" "$SCRIPTS_DIR" "$LEARNINGS_DIR"

# 2. 安装 slash command
cp "$SCRIPT_DIR/daily-learn.md" "$COMMANDS_DIR/daily-learn.md"
echo "✅ slash command: $COMMANDS_DIR/daily-learn.md"

# 3. 安装 Python 脚本
cp "$SCRIPT_DIR/save_learning.py" "$SCRIPTS_DIR/save_learning.py"
cp "$SCRIPT_DIR/review_learning.py" "$SCRIPTS_DIR/review_learning.py"
chmod +x "$SCRIPTS_DIR/save_learning.py" "$SCRIPTS_DIR/review_learning.py"
echo "✅ 脚本: $SCRIPTS_DIR/save_learning.py, review_learning.py"

# 4. 安装配置文件（不覆盖已有配置）
if [ ! -f "$CONFIG_FILE" ]; then
  cp "$SCRIPT_DIR/learning.config" "$CONFIG_FILE"
  echo "✅ 配置: $CONFIG_FILE"
else
  echo "⏭️  配置已存在，跳过: $CONFIG_FILE"
fi

# 5. 检查 Python
PYTHON=""
for cmd in python3 python; do
  if command -v "$cmd" &>/dev/null && "$cmd" --version 2>&1 | grep -q "Python 3"; then
    PYTHON="$cmd"
    break
  fi
done

if [ -n "$PYTHON" ]; then
  echo "✅ Python: $($PYTHON --version)"
else
  echo "⚠️  未检测到 Python 3，请先安装: https://python.org"
fi

# 6. 完成
echo ""
echo "════════════════════════════════════════"
echo "🎉 安装完成！"
echo "════════════════════════════════════════"
echo ""
echo "使用方法："
echo "  对话结束时输入: /daily-learn"
echo "  Claude 会提炼知识点并生成问答卡片。"
echo ""
echo "可选：配置每日复习定时任务"
echo "  在 Claude Code 中输入以下内容让 Claude 帮你创建："
echo "  \"帮我创建一个每日晨间复习的 scheduled task，"
echo "   读取 ~/.claude/learnings/cards/ 中到期的卡片进行间隔复习\""
echo ""
echo "可选：在 CLAUDE.md 中加入以下规则以启用重复问题提醒："
echo "  ## 学习系统"
echo "  知识卡片存储在 ~/.claude/learnings/cards/ 目录下。"
echo "  当用户第 2 次及以上问到同类问题时，简短提醒后正常回答。"
echo ""
