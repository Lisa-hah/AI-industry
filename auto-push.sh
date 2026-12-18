#!/bin/bash
set -e

REPO_DIR="/Users/ziqi/Documents/AI产业发展周报"
LOG_FILE="/tmp/aiweekly-push.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

cd "$REPO_DIR"

# 1. 先拉取远程最新（处理可能由 GitHub Actions 自动提交的变更）
log "拉取远程更新..."
git pull origin main --rebase 2>&1 | tee -a "$LOG_FILE" || {
    log "⚠️ 拉取失败，可能存在冲突，跳过本次推送"
    exit 1
}

# 2. 检查是否有本地变更（新增/修改的文件）
if [[ -z $(git status --porcelain) ]]; then
    # 工作区干净，检查是否有未推送的本地提交
    UNPUSHED=$(git log origin/main..HEAD --oneline 2>/dev/null)
    if [[ -n "$UNPUSHED" ]]; then
        log "有未推送的本地提交，执行推送..."
        git push origin main 2>&1 | tee -a "$LOG_FILE"
        log "✅ 推送成功"
    else
        log "无变更，跳过推送"
    fi
    exit 0
fi

# 3. 有变更：提交并推送
git add -A
COMMIT_MSG="auto: 更新周报内容 $(date '+%Y-%m-%d %H:%M')"
git commit -m "$COMMIT_MSG" || { log "无内容可提交"; exit 0; }
git push origin main 2>&1 | tee -a "$LOG_FILE"
log "✅ 推送成功"
