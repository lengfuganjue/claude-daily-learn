#!/usr/bin/env python3
"""更新卡片的复习状态。跨平台（macOS/Linux/Windows）。"""
import sys
import re
from pathlib import Path
from datetime import date, timedelta


INTERVALS = {
    # review_count -> days until next review (for "good")
    1: 3,
    2: 7,
    3: 14,
    4: 30,
}
DEFAULT_INTERVAL = 60


def update_frontmatter(content: str, updates: dict) -> str:
    for key, value in updates.items():
        content = re.sub(
            rf"^{key}: .*$",
            f"{key}: {value}",
            content,
            flags=re.MULTILINE,
        )
    return content


def main():
    if len(sys.argv) < 3 or sys.argv[2] not in ("good", "hard", "forgot"):
        print("用法: review_learning.py <card-id> <good|hard|forgot>")
        sys.exit(1)

    card_id = sys.argv[1]
    quality = sys.argv[2]

    card_file = Path.home() / ".claude" / "learnings" / "cards" / f"{card_id}.md"

    if not card_file.exists():
        print(f"错误: 卡片不存在 {card_file}")
        sys.exit(1)

    content = card_file.read_text(encoding="utf-8")
    today = date.today().isoformat()

    # 读取当前 review_count
    match = re.search(r"^review_count: (\d+)", content, re.MULTILINE)
    current_count = int(match.group(1)) if match else 0

    if quality == "good":
        new_count = current_count + 1
        days = INTERVALS.get(new_count, DEFAULT_INTERVAL)
        new_status = "mastered" if new_count >= 5 else "learning"
    elif quality == "hard":
        new_count = current_count  # 不增加计数
        days = 1
        new_status = "learning"
    else:  # forgot
        new_count = 0
        days = 1
        new_status = "new"

    next_review = (date.today() + timedelta(days=days)).isoformat()

    content = update_frontmatter(content, {
        "review_count": new_count,
        "last_reviewed": today,
        "next_review": next_review,
        "status": new_status,
    })

    card_file.write_text(content, encoding="utf-8")
    print(f"已更新: {card_id} | 质量: {quality} | 下次复习: {next_review} | 状态: {new_status}")


if __name__ == "__main__":
    main()
