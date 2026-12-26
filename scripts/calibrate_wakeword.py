#!/usr/bin/env python3
"""Ghi 3 lượt giọng thật từ ivi.aec.source và in chính xác token sherpa-onnx nghe được."""
import os
import subprocess
import wave
from pathlib import Path

import numpy as np
import sherpa_onnx

os.environ.setdefault("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
model_dir = Path.home() / ".local/share/ivi-wakeword/model"

rec = sherpa_onnx.OnlineRecognizer.from_transducer(
    tokens=str(model_dir / "tokens.txt"),
    encoder=str(sorted(model_dir.glob("encoder*.int8.onnx"))[0]),
    decoder=str(sorted(model_dir.glob("decoder*.onnx"))[0]),
    joiner=str(sorted(model_dir.glob("joiner*.int8.onnx"))[0]),
    num_threads=2,
    sample_rate=16000,
    feature_dim=80,
    provider="cpu",
)
kws = sherpa_onnx.KeywordSpotter(
    tokens=str(model_dir / "tokens.txt"),
    encoder=str(sorted(model_dir.glob("encoder*.int8.onnx"))[0]),
    decoder=str(sorted(model_dir.glob("decoder*.onnx"))[0]),
    joiner=str(sorted(model_dir.glob("joiner*.int8.onnx"))[0]),
    num_threads=2,
    keywords_file=str(model_dir / "keywords.txt"),
    keywords_score=2.6,
    keywords_threshold=0.13,
    provider="cpu",
)

print("=== Hieu chuan Wake-Word (3 luot, moi luot 3 giay) ===")
print("Luu y: tam tat nhac de ghi mau giong sach nhat.\n")

for idx in range(1, 4):
    input(f"[Luot {idx}/3] Nhan Enter roi noi ngay cau goi cua ban (VD: Hey Sory)...")
    wav_path = f"/tmp/calib_{idx}.wav"
    subprocess.run(
        [
            "timeout", "3", "pw-cat", "--record",
            "--rate", "16000", "--channels", "1", "--format", "s16",
            "--target", "ivi.aec.source", wav_path,
        ],
        stderr=subprocess.DEVNULL,
    )
    with wave.open(wav_path, "rb") as wf:
        pcm = np.frombuffer(wf.readframes(wf.getnframes()), dtype=np.int16).astype(np.float32) / 32768.0
    rms = float(np.sqrt(np.mean(pcm * pcm)))
    peak = float(np.max(np.abs(pcm))) if len(pcm) else 0.0
    sig = np.tanh(pcm * 5.0).astype(np.float32)

    s = rec.create_stream()
    s.accept_waveform(16000, sig)
    s.input_finished()
    while rec.is_ready(s):
        rec.decode_stream(s)
    res = rec.get_result_all(s)
    toks = " ".join(t.replace(" ", "▁") for t in res.tokens)

    ks = kws.create_stream()
    hits = []
    for i in range(0, len(sig), 320):
        ks.accept_waveform(16000, sig[i:i + 320])
        while kws.is_ready(ks):
            kws.decode_stream(ks)
            kw = kws.get_result(ks)
            if kw:
                hits.append(kw)
                kws.reset_stream(ks)

    print(f"  -> RMS={rms:.4f} peak={peak:.4f} | KWS_HIT={hits}")
    print(f"  -> TEXT  : {res.text!r}")
    print(f"  -> TOKENS: {toks}\n")
