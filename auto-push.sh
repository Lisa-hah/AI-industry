#!/bin/bash
set -e

REPO_DIR="/Users/ziqi/Documents/AI产业发展周报"
LOG_FILE="/tmp/aiweekly-push.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

cd "$REPO_DIR"

# 确保工作区干净
if [[ -n $(git status --porcelain 2>/dev/null) ]]; then
    log "工作区有未提交变更，先提交"
    git add -A
    git commit -m "auto: 本地未提交变更 $(date '+%Y-%m-%d %H:%M')" || true
fi

# 拉取远程最新
log "拉取远程更新..."
git pull origin main --rebase 2>&1 | tee -a "$LOG_FILE" || {
    log "⚠️ 拉取失败，可能存在冲突，跳过本次推送"
    exit 1
}

# 检查本地是否有新变更
if [[ -z $(git status --porcelain) ]]; then
    log "无变更，跳过推送"
    exit 0
fi

# 提交并推送
git add -A
COMMIT_MSG="auto: 更新周报内容 $(date '+%Y-%m-%d %H:%M')"
git commit -m "$COMMIT_MSG" || { log "无内容可提交"; exit 0; }
git push origin main 2>&1 | tee -a "$LOG_FILE"
log "✅ 推送成功"
