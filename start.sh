#!/usr/bin/env bash

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/faber-rag"
FRONTEND_DIR="$ROOT_DIR/faber-rag-ui"
LOG_DIR="$ROOT_DIR/.logs"

API_PORT="${API_PORT:-}"
UI_PORT="${UI_PORT:-3001}"

BACKEND_PID=""
FRONTEND_PID=""

mkdir -p "$LOG_DIR"

log() {
  printf '[RAGX] %s\n' "$1"
}

fail() {
  printf '[RAGX] 错误：%s\n' "$1" >&2
  exit 1
}

port_is_listening() {
  lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1
}

is_rag_api() {
  local health
  health="$(curl -fsS --max-time 2 "http://localhost:$1/health" 2>/dev/null)" || return 1
  [[ "$health" == *'"service":"faber-rag-api"'* ]]
}

wait_for_url() {
  local name="$1"
  local url="$2"
  local attempts=30

  while (( attempts > 0 )); do
    if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
      log "$name 已就绪：$url"
      return 0
    fi
    sleep 1
    ((attempts -= 1))
  done

  log "$name 未在预期时间内就绪，请检查日志。"
  return 1
}

cleanup() {
  trap - INT TERM EXIT
  log "正在停止本次启动的服务..."

  if [[ -n "$FRONTEND_PID" ]] && kill -0 "$FRONTEND_PID" >/dev/null 2>&1; then
    kill "$FRONTEND_PID" >/dev/null 2>&1 || true
  fi
  if [[ -n "$BACKEND_PID" ]] && kill -0 "$BACKEND_PID" >/dev/null 2>&1; then
    kill "$BACKEND_PID" >/dev/null 2>&1 || true
  fi

  wait >/dev/null 2>&1 || true
  log "服务已停止。"
}

[[ -d "$BACKEND_DIR" ]] || fail "找不到后端目录：$BACKEND_DIR"
[[ -d "$FRONTEND_DIR" ]] || fail "找不到前端目录：$FRONTEND_DIR"
command -v lsof >/dev/null 2>&1 || fail "缺少 lsof 命令，无法检查端口。"
command -v curl >/dev/null 2>&1 || fail "缺少 curl 命令，无法检查服务状态。"

if [[ -z "$API_PORT" ]]; then
  API_PORT=8000
  while port_is_listening "$API_PORT" && ! is_rag_api "$API_PORT"; do
    ((API_PORT += 1))
  done
elif port_is_listening "$API_PORT" && ! is_rag_api "$API_PORT"; then
  fail "端口 $API_PORT 已被其他服务占用，请更换 API_PORT。"
fi

trap cleanup INT TERM EXIT

if port_is_listening "$API_PORT"; then
  log "端口 $API_PORT 已被监听，保留现有后端服务。"
else
  BACKEND_PYTHON="$BACKEND_DIR/.venv/bin/python"
  [[ -x "$BACKEND_PYTHON" ]] || fail "后端虚拟环境不存在，请先按 README 完成后端环境准备。"

  log "正在启动后端 API，日志：.logs/backend.log"
  (
    cd "$BACKEND_DIR" || exit 1
    exec "$BACKEND_PYTHON" -m uvicorn src.api.server:app --host 0.0.0.0 --port "$API_PORT"
  ) >"$LOG_DIR/backend.log" 2>&1 &
  BACKEND_PID=$!
fi

if port_is_listening "$UI_PORT"; then
  log "端口 $UI_PORT 已被监听，保留现有前端服务。"
else
  command -v npm >/dev/null 2>&1 || fail "缺少 npm，请先安装 Node.js。"
  [[ -d "$FRONTEND_DIR/node_modules" ]] || fail "前端依赖尚未安装，请先在 faber-rag-ui 中执行 npm install。"

  log "正在启动前端，日志：.logs/frontend.log"
  (
    cd "$FRONTEND_DIR" || exit 1
    VITE_API_BASE_URL="http://localhost:$API_PORT/api" exec npm run dev -- --host 0.0.0.0 --port "$UI_PORT" --strictPort
  ) >"$LOG_DIR/frontend.log" 2>&1 &
  FRONTEND_PID=$!
fi

wait_for_url "后端 API" "http://localhost:$API_PORT/health" || fail "后端 API 未就绪。"
wait_for_url "前端页面" "http://localhost:$UI_PORT" || fail "前端未就绪。"

log "启动完成。按 Ctrl+C 停止由本脚本启动的服务。"

if [[ -z "$BACKEND_PID" && -z "$FRONTEND_PID" ]]; then
  trap - INT TERM EXIT
  log "两个端口均已有服务，脚本无需保持运行。"
  exit 0
fi

wait
