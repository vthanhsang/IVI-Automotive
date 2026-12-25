#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
APP_DIR="${HOME}/.local/share/ivi-wakeword"
VENV_DIR="${APP_DIR}/venv"
MODEL_ROOT="${APP_DIR}/model"
PW_CONF_DIR="${HOME}/.config/pipewire/pipewire.conf.d"
PW_AEC_CONF="${PW_CONF_DIR}/10-echo-cancel.conf"
SYSTEMD_USER_DIR="${HOME}/.config/systemd/user"

MODEL_ARCHIVE_NAME="sherpa-onnx-kws-zipformer-gigaspeech-3.3M-2024-01-01-mobile"
MODEL_URL="https://github.com/k2-fsa/sherpa-onnx/releases/download/kws-models/${MODEL_ARCHIVE_NAME}.tar.bz2"

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

echo "[1/5] Cấu hình PipeWire WebRTC Echo Cancellation..."
mkdir -p "${PW_CONF_DIR}"
cat > "${PW_AEC_CONF}" << 'EOF'
context.modules = [
    {
        name = libpipewire-module-echo-cancel
        args = {
            library.name = aec/libspa-aec-webrtc
            monitor.mode = false
            aec.args = {
                webrtc.gain_control = true
                webrtc.noise_suppression = true
                webrtc.extended_filter = true
                webrtc.high_pass_filter = true
                webrtc.voice_detection = false
            }
            capture.props = {
                node.passive = true
            }
            source.props = {
                node.name = "ivi.aec.source"
                node.description = "IVI Echo-Cancel Mic"
                priority.session = 2000
                priority.driver = 2000
            }
            sink.props = {
                node.name = "ivi.aec.sink"
                node.description = "IVI Echo-Cancel Speaker"
                priority.session = 2000
                priority.driver = 2000
            }
            playback.props = {
                node.passive = true
            }
        }
    }
]
EOF

systemctl --user restart pipewire.service pipewire-pulse.service wireplumber.service || true
sleep 2

echo "[2/5] Tạo venv và cài sherpa-onnx + numpy + sentencepiece..."
mkdir -p "${APP_DIR}"
if [[ ! -d "${VENV_DIR}" ]]; then
    python3 -m venv "${VENV_DIR}"
fi
"${VENV_DIR}/bin/pip" install --upgrade pip
"${VENV_DIR}/bin/pip" install --upgrade sherpa-onnx numpy sentencepiece

echo "[3/5] Tải model sherpa-onnx KWS Zipformer GigaSpeech 3.3M (mobile)..."
mkdir -p "${MODEL_ROOT}"
if [[ ! -f "${MODEL_ROOT}/tokens.txt" ]]; then
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "${TMP_DIR}"' EXIT
    curl -fSL "${MODEL_URL}" -o "${TMP_DIR}/model.tar.bz2"
    tar -xjf "${TMP_DIR}/model.tar.bz2" -C "${TMP_DIR}"
    cp -rf "${TMP_DIR}/${MODEL_ARCHIVE_NAME}/"* "${MODEL_ROOT}/"
    rm -rf "${TMP_DIR}"
    trap - EXIT
else
    echo "  -> Model đã có sẵn tại ${MODEL_ROOT}, bỏ qua bước tải."
fi

echo "[4/5] Tạo keywords.txt cho 'Hey Sory'..."
"${VENV_DIR}/bin/python" - "${MODEL_ROOT}" << 'PYEOF'
import sys
from pathlib import Path
import sentencepiece as spm

model_dir = Path(sys.argv[1])
bpe_path = model_dir / "bpe.model"
if not bpe_path.exists():
    raise SystemExit(f"Không tìm thấy {bpe_path}")

sp = spm.SentencePieceProcessor()
sp.load(str(bpe_path))

phrases = [
    ("HEY SORY", "HEY_SORY"),
    ("HEY SORRY", "HEY_SORY"),
    ("OK SORY", "HEY_SORY"),
    ("OKAY SORY", "HEY_SORY"),
    ("OK SORRY", "HEY_SORY"),
    ("HI SORY", "HEY_SORY"),
    ("HI SORRY", "HEY_SORY"),
]

lines = []
for phrase, tag in phrases:
    pieces = sp.encode(phrase, out_type=str)
    if pieces:
        lines.append(f"{' '.join(pieces)} @{tag}")

out_path = model_dir / "keywords.txt"
out_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"Wrote {len(lines)} keywords to {out_path}:")
for line in lines:
    print("  ", line)
PYEOF

echo "[5/5] Cài đặt và khởi chạy systemd user service ivi-wakeword.service..."
cp -f "${SCRIPT_DIR}/wakeword_service.py" "${APP_DIR}/wakeword_service.py"
chmod +x "${APP_DIR}/wakeword_service.py"

mkdir -p "${SYSTEMD_USER_DIR}"
cp -f "${REPO_DIR}/systemd/ivi-wakeword.service" "${SYSTEMD_USER_DIR}/ivi-wakeword.service"

systemctl --user daemon-reload
systemctl --user enable --now ivi-wakeword.service
if command -v loginctl >/dev/null 2>&1; then
    loginctl enable-linger "${USER}" 2>/dev/null || true
fi

sleep 2
echo "=== wpctl status ==="
wpctl status || true
echo "=== ivi-wakeword.service ==="
systemctl --user status ivi-wakeword.service --no-pager -l || true
