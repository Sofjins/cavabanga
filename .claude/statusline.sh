#!/usr/bin/env bash
# Multi-line statusline for Butler workspaces
# Reads JSON from stdin, outputs two formatted lines
set -euo pipefail

# Read JSON from stdin
INPUT=$(cat)

# Parse fields with jq
MODEL=$(echo "$INPUT" | jq -r '.model.display_name // "Claude"')
CURRENT_DIR=$(echo "$INPUT" | jq -r '.workspace.current_dir // ""')
CONTEXT_PCT=$(echo "$INPUT" | jq -r '.context_window.used_percentage // 0')
COST=$(echo "$INPUT" | jq -r '.cost.total_cost_usd // 0')
DURATION_MS=$(echo "$INPUT" | jq -r '.cost.total_duration_ms // 0')

# Detect workspace persona from directory path
WORKSPACE=$(basename "$CURRENT_DIR")
case "$WORKSPACE" in
  alpha) PERSONA="⚔️ Alpha" ;;
  beta)  PERSONA="🔍 Beta" ;;
  gamma) PERSONA="📋 Gamma" ;;
  delta) PERSONA="🗡️ Delta" ;;
  *)     PERSONA="$WORKSPACE" ;;
esac

# --- Git info with caching ---
CACHE_FILE="/tmp/statusline-git-cache-${WORKSPACE}"
CACHE_TTL=5
GIT_INFO=""

if [[ -f "$CACHE_FILE" ]]; then
  CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
  if [[ $CACHE_AGE -lt $CACHE_TTL ]]; then
    GIT_INFO=$(cat "$CACHE_FILE")
  fi
fi

if [[ -z "$GIT_INFO" ]]; then
  if [[ -n "$CURRENT_DIR" ]] && git -C "$CURRENT_DIR" rev-parse --git-dir &>/dev/null; then
    BRANCH=$(git -C "$CURRENT_DIR" symbolic-ref --short HEAD 2>/dev/null || echo "detached")
    STAGED=$(git -C "$CURRENT_DIR" diff --cached --numstat 2>/dev/null | wc -l | tr -d ' ')
    MODIFIED=$(git -C "$CURRENT_DIR" diff --numstat 2>/dev/null | wc -l | tr -d ' ')
    GIT_INFO="${BRANCH}|${STAGED}|${MODIFIED}"
  else
    GIT_INFO="||"
  fi
  echo "$GIT_INFO" > "$CACHE_FILE" 2>/dev/null || true
fi

IFS='|' read -r BRANCH STAGED MODIFIED <<< "$GIT_INFO"

# --- Line 1: [Model] [Persona] folder | git branch +staged ~modified ---
LINE1="${MODEL} [${PERSONA}] ${WORKSPACE}"
if [[ -n "$BRANCH" ]]; then
  LINE1+=" | 🌿 ${BRANCH}"
  [[ "${STAGED:-0}" -gt 0 ]] && LINE1+=" ✅${STAGED}"
  [[ "${MODIFIED:-0}" -gt 0 ]] && LINE1+=" ✏️${MODIFIED}"
fi

# --- Line 2: Progress bar | cost | duration ---
PCT=${CONTEXT_PCT%.*}
PCT=${PCT:-0}
FILLED=$(( PCT / 10 ))
EMPTY=$(( 10 - FILLED ))

BAR=""
for ((i=0; i<FILLED; i++)); do BAR+="█"; done
for ((i=0; i<EMPTY; i++)); do BAR+="░"; done

# Color: green <70%, yellow 70-89%, red 90%+
if [[ $PCT -ge 90 ]]; then
  BAR="\033[31m${BAR}\033[0m"
elif [[ $PCT -ge 70 ]]; then
  BAR="\033[33m${BAR}\033[0m"
else
  BAR="\033[32m${BAR}\033[0m"
fi

# Format cost
COST_FMT=$(printf '$%.2f' "$COST")

# Format duration
DURATION_S=$(( ${DURATION_MS%.*} / 1000 ))
MINUTES=$(( DURATION_S / 60 ))
SECONDS=$(( DURATION_S % 60 ))
if [[ $MINUTES -gt 0 ]]; then
  DURATION_FMT="${MINUTES}m ${SECONDS}s"
else
  DURATION_FMT="${SECONDS}s"
fi

LINE2="${BAR} ${PCT}% | 💰 ${COST_FMT} | ⏱️ ${DURATION_FMT}"

echo -e "$LINE1"
echo -e "$LINE2"
