#!/usr/bin/env bash
set -euo pipefail

# Cài đặt và cấu hình Tailscale cho Raspberry Pi 4 chạy IVI (idempotent).
# Biến môi trường tuỳ chọn:
#   TS_AUTHKEY   - Reusable auth key (tag:ivi). KHÔNG ghi cứng vào repo.
#   TS_HOSTNAME  - Tên máy trên tailnet (mặc định: ivi-pi).
#   IVI_USER     - User chạy app IVI để cấp quyền ghi /etc/ivi (mặc định: $SUDO_USER hoặc $USER).

TS_HOSTNAME="${TS_HOSTNAME:-ivi-pi}"
TS_AUTHKEY="${TS_AUTHKEY:-}"
IVI_USER="${IVI_USER:-${SUDO_USER:-${USER:-pi}}}"

echo "[1/4] Kiểm tra cài đặt Tailscale..."
if command -v tailscale >/dev/null 2>&1; then
    echo "  -> Tailscale đã được cài đặt: $(tailscale version | head -n 1)"
else
    echo "  -> Đang cài đặt Tailscale..."
    curl -fsSL https://tailscale.com/install.sh | sh
fi

echo "[2/4] Bật và khởi chạy dịch vụ tailscaled..."
sudo systemctl enable --now tailscaled

echo "[3/4] Đảm bảo thư mục cấu hình /etc/ivi..."
sudo mkdir -p /etc/ivi
if id -u "${IVI_USER}" >/dev/null 2>&1; then
    sudo chown "${IVI_USER}:${IVI_USER}" /etc/ivi
fi

echo "[4/4] Kết nối Tailnet (hostname=${TS_HOSTNAME})..."
if tailscale ip -4 >/dev/null 2>&1; then
    echo "  -> Đã kết nối Tailnet trước đó, cập nhật cấu hình..."
    sudo tailscale up --hostname="${TS_HOSTNAME}" --ssh
elif [[ -n "${TS_AUTHKEY}" ]]; then
    echo "  -> Đăng nhập headless bằng TS_AUTHKEY..."
    sudo tailscale up --authkey="${TS_AUTHKEY}" --hostname="${TS_HOSTNAME}" --ssh
else
    echo "  -> Không có TS_AUTHKEY, chạy đăng nhập tương tác (mở link trên trình duyệt):"
    sudo tailscale up --hostname="${TS_HOSTNAME}" --ssh
fi

echo ""
echo "=== Tailscale IPv4 ==="
tailscale ip -4 || true
echo ""
echo "=== Tailscale Status ==="
tailscale status || true
