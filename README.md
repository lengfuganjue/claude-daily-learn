# Claude Code 每日学习系统

将 Claude Code 对话中的知识点自动提炼为问答卡片，通过间隔重复实现长期记忆。

跨平台支持：macOS / Linux / Windows。

## 为什么需要这个？

用 AI 编程时最常见的学习失败模式：**问题解决了，但你什么也没学到。**

这个系统在不打扰工作流的前提下，把每次对话变成学习机会：

1. **捕获** — 对话结束时提炼知识点，生成问答卡片
2. **巩固** — 间隔重复定时复习（1→3→7→14→30 天）
3. **连接** — 重复问同类问题时自动提醒

## 前置要求

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
- Python 3.6+

## 安装

**macOS / Linux：**

```bash
git clone https://github.com/lengfuganjue/claude-daily-learn.git
cd claude-daily-learn
./setup.sh
```

**Windows (PowerShell)：**

```powershell
git clone https://github.com/lengfuganjue/claude-daily-learn.git
cd claude-daily-learn
.\setup.ps1
```

## 使用

### 1. 提炼知识（对话结束时）

在 Claude Code 任意对话结束时输入：

```
/daily-learn
```

Claude 会：
- 回顾对话，识别你可能不熟悉的知识点
- 问你一个问题（30 秒微互动，强化记忆）
- 生成问答卡片写入 `~/.claude/learnings/cards/`

### 2. 间隔复习（每日定时）

安装后在 Claude Code 中创建 scheduled task：

> "帮我创建一个每日晨间复习的 scheduled task，读取 ~/.claude/learnings/cards/ 中到期的卡片进行间隔复习"

复习间隔：
| 回答质量 | 间隔变化 |
|---------|---------|
| good（记住了） | 1→3→7→14→30→60 天 |
| hard（模糊） | 重置为 1 天 |
| forgot（忘了） | 重新开始 |

### 3. 重复检测（自动）

在 `CLAUDE.md` 中加入学习系统规则后，当你重复问同类问题时，Claude 会简短提醒"这个你之前遇到过"。

## 文件结构

```
~/.claude/
├── commands/daily-learn.md          # /daily-learn 命令
├── scripts/
│   ├── save_learning.py             # 写入知识卡片（Python 跨平台）
│   └── review_learning.py           # 更新复习状态（Python 跨平台）
└── learnings/
    ├── index.md                     # 知识点索引
    └── cards/                       # 问答卡片
        ├── git-rebase-onto.md
        ├── cors-preflight.md
        └── ...
```

## 卡片格式

每张卡片是带 frontmatter 的 markdown：

```markdown
---
title: "Git rebase --onto 的用法"
date: 2026-03-22
tags: [git, workflow]
difficulty: 3
review_count: 0
last_reviewed: null
next_review: 2026-03-23
status: new
---

## Q

你想把一个分支的部分提交移到另一个基底上，应该怎么做？

## A

使用 git rebase --onto <新基底> <旧基底> <分支名>...
```

## 设计理念

- **问答对 > 笔记**：问答格式为间隔重复打基础，比被动笔记更有效
- **30 秒微互动**：提炼时问你一个问题，从零加工变为主动加工
- **间隔重复**：利用遗忘曲线，在即将遗忘时复习，记忆效果最好
- **零额外负担**：学习嵌入在自然工作流中，不需要打开额外工具
