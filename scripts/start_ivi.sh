#!/usr/bin/env bash
set -uo pipefail

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"
export DISPLAY="${DISPLAY:-:0}"
# Pi OS dùng XWayland (xcb) cho Qt 6; không ép wayland khi chưa cài qt6-wayland
unset QT_QPA_PLATFORM

APP_DIR="${HOME}/IVI-Automotive/UI_Automotive"
APP_BIN="${APP_DIR}/UI_Automotive"
LOG_FILE="/tmp/ivi_automotive.log"

exec >> "${LOG_FILE}" 2>&1
echo "========================================"
echo "[start_ivi] $(date '+%F %T') Starting IVI Automotive..."

# 1. Chờ PipeWire sẵn sàng (tối đa 8 giây) rồi khóa loa 3.5mm mặc định @ 78% (<= 0 dB, tránh rè clip)
for _ in $(seq 1 16); do
    if wpctl status >/dev/null 2>&1; then
        SINK_ID="$(wpctl status 2>/dev/null | sed -n '/Sinks:/,/Sources:/p' | grep -E 'Built-in Audio Stereo' | grep -oE '[0-9]+' | head -n 1 || true)"
        if [[ -n "${SINK_ID}" ]]; then
            wpctl set-default "${SINK_ID}" || true
            wpctl set-volume "${SINK_ID}" 0.78 || true
            echo "[start_ivi] Default sink=${SINK_ID} (Built-in Audio Stereo), vol=0.78"
            break
        fi
    fi
    sleep 0.5
done

# 2. Đảm bảo daemon wake-word offline đang chạy
systemctl --user start ivi-wakeword.service >/dev/null 2>&1 || true

# 3. Chờ kanshi áp độ phân giải 1024x600 xong rồi mở app
sleep 1

if [[ ! -x "${APP_BIN}" ]]; then
    echo "[start_ivi] ERROR: ${APP_BIN} not found or not executable"
    exit 1
fi

cd "${APP_DIR}"
exec "${APP_BIN}"
