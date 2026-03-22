#!/usr/bin/env python3
"""将知识点写入学习卡片。跨平台（macOS/Linux/Windows）。"""
import sys
import os
from pathlib import Path
from datetime import date


def main():
    if len(sys.argv) < 7:
        print("用法: save_learning.py <id> <title> <tags> <difficulty> <question> <answer>")
        sys.exit(1)

    card_id = sys.argv[1]
    title = sys.argv[2]
    tags = sys.argv[3]
    difficulty = sys.argv[4]
    question = sys.argv[5]
    answer = sys.argv[6]

    cards_dir = Path.home() / ".claude" / "learnings" / "cards"
    index_file = Path.home() / ".claude" / "learnings" / "index.md"
    today = date.today().isoformat()

    cards_dir.mkdir(parents=True, exist_ok=True)

    card_file = cards_dir / f"{card_id}.md"

    if card_file.exists():
        print(f"跳过: {card_file} 已存在")
        return

    # 生成 tags YAML
    tags_yaml = ", ".join(t.strip() for t in tags.split(","))

    # 写入卡片
    content = f"""---
title: "{title}"
date: {today}
tags: [{tags_yaml}]
difficulty: {difficulty}
review_count: 0
last_reviewed: null
next_review: {today}
status: new
---

## Q

{question}

## A

{answer}
"""
    card_file.write_text(content, encoding="utf-8")
    print(f"已写入: {card_file}")

    # 更新索引
    if not index_file.exists():
        index_file.write_text("# 学习知识库索引\n\n按日期倒序排列。\n\n", encoding="utf-8")

    index_content = index_file.read_text(encoding="utf-8")
    if card_id not in index_content:
        with open(index_file, "a", encoding="utf-8") as f:
            f.write(f"- [{today}] **{title}** — `cards/{card_id}.md` (tags: {tags})\n")


if __name__ == "__main__":
    main()
