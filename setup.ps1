# setup.ps1 — 一键安装 Claude Code 每日学习系统 (Windows)
$ErrorActionPreference = "Stop"

Write-Host "🚀 安装 Claude Code 每日学习系统..." -ForegroundColor Cyan

$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$CommandsDir = Join-Path $ClaudeDir "commands"
$ScriptsDir = Join-Path $ClaudeDir "scripts"
$LearningsDir = Join-Path $ClaudeDir "learnings" "cards"
$ConfigFile = Join-Path $ClaudeDir "learning.config"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. 创建目录
New-Item -ItemType Directory -Force -Path $CommandsDir | Out-Null
New-Item -ItemType Directory -Force -Path $ScriptsDir | Out-Null
New-Item -ItemType Directory -Force -Path $LearningsDir | Out-Null

# 2. 安装 slash command
Copy-Item (Join-Path $ScriptDir "daily-learn.md") -Destination (Join-Path $CommandsDir "daily-learn.md") -Force
Write-Host "✅ slash command: $CommandsDir\daily-learn.md" -ForegroundColor Green

# 3. 安装 Python 脚本
Copy-Item (Join-Path $ScriptDir "save_learning.py") -Destination (Join-Path $ScriptsDir "save_learning.py") -Force
Copy-Item (Join-Path $ScriptDir "review_learning.py") -Destination (Join-Path $ScriptsDir "review_learning.py") -Force
Write-Host "✅ 脚本: $ScriptsDir\save_learning.py, review_learning.py" -ForegroundColor Green

# 4. 安装配置文件（不覆盖已有配置）
if (-not (Test-Path $ConfigFile)) {
    Copy-Item (Join-Path $ScriptDir "learning.config") -Destination $ConfigFile -Force
    Write-Host "✅ 配置: $ConfigFile" -ForegroundColor Green
} else {
    Write-Host "⏭️  配置已存在，跳过: $ConfigFile" -ForegroundColor Yellow
}

# 5. 检查 Python
$python = $null
foreach ($cmd in @("python3", "python")) {
    try {
        $ver = & $cmd --version 2>&1
        if ($ver -match "Python 3") {
            $python = $cmd
            break
        }
    } catch {}
}

if ($python) {
    Write-Host "✅ Python: $python" -ForegroundColor Green
} else {
    Write-Host "⚠️  未检测到 Python 3，请先安装: https://python.org" -ForegroundColor Red
}

# 6. 完成
Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "🎉 安装完成！" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "使用方法："
Write-Host "  对话结束时输入: /daily-learn"
Write-Host ""
Write-Host "可选：在 Claude Code 中创建每日复习定时任务"
Write-Host "可选：在 CLAUDE.md 中加入学习系统规则启用重复检测"
Write-Host ""
