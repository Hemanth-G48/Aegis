#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="${SCRIPT_DIR}/backend"

echo "=========================================="
echo "         Aegis Startup Script             "
echo "=========================================="

if [ ! -f "${SCRIPT_DIR}/.env" ]; then
    touch "${SCRIPT_DIR}/.env"
    echo "[!] Created empty .env at ${SCRIPT_DIR}/.env"
fi

echo "[*] Checking for running instances..."
pkill -f "python3 app.py" 2>/dev/null || true
pkill -f "embedder_service.py" 2>/dev/null || true
sleep 1

cd "${BACKEND_DIR}" || exit 1

echo "[*] Starting Aegis Backend..."
nohup python3 app.py > app.log 2>&1 &
APP_PID=$!

sleep 3

if ps -p ${APP_PID} > /dev/null; then
    echo "[✓] Aegis successfully started! (PID: ${APP_PID})"
    echo ""
    echo "  - Web Dashboard:     http://127.0.0.1:5000"
    echo "  - Embedder Service:  http://127.0.0.1:5001"
    echo "  - Log File:          ${BACKEND_DIR}/app.log"
    echo "  - Authentication:    Any Username / Password from SUPERVISOR_PASS in .env"
    echo "=========================================="
else
    echo "[✗] Failed to start. Check ${BACKEND_DIR}/app.log for details:"
    tail -n 20 app.log
fi
