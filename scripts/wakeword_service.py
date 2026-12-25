#!/usr/bin/env python3
"""Offline wake-word detector daemon (sherpa-onnx KWS) for IVI Automotive.

Listens on local UDP (default 127.0.0.1:18765) for 16 kHz mono Int16 PCM frames
from UI_Automotive. Replies with JSON:
  - {"event": "pong", "engine": "sherpa-onnx"} on b"PING"
  - {"event": "wake", "keyword": "..."} when a wake phrase is spotted
"""
from __future__ import annotations

import json
import os
import socket
import time
from pathlib import Path

import numpy as np
import sherpa_onnx

SAMPLE_RATE = 16000
UDP_HOST = os.getenv("WAKE_UDP_HOST", "127.0.0.1")
UDP_PORT = int(os.getenv("WAKE_UDP_PORT", "18765"))
MODEL_DIR = Path(os.getenv("WAKE_MODEL_DIR", str(Path.home() / ".local/share/ivi-wakeword/model")))
NUM_THREADS = int(os.getenv("WAKE_THREADS", "2"))
KEYWORDS_SCORE = float(os.getenv("WAKE_SCORE", "1.5"))
KEYWORDS_THRESHOLD = float(os.getenv("WAKE_THRESHOLD", "0.25"))
COOLDOWN_S = float(os.getenv("WAKE_COOLDOWN_S", "1.5"))


def _pick(pattern: str, fallback: str | None = None) -> str:
    matches = sorted(MODEL_DIR.glob(pattern))
    if matches:
        return str(matches[0])
    if fallback:
        matches = sorted(MODEL_DIR.glob(fallback))
        if matches:
            return str(matches[0])
    raise FileNotFoundError(f"Missing model file matching {pattern!r} in {MODEL_DIR}")


def build_spotter() -> sherpa_onnx.KeywordSpotter:
    encoder = _pick("encoder-*-int8.onnx", "encoder-*.onnx")
    decoder = _pick("decoder-*.onnx")
    joiner = _pick("joiner-*-int8.onnx", "joiner-*.onnx")
    tokens = _pick("tokens.txt")
    keywords = _pick("keywords.txt")

    print(
        f"[WAKE] Loading sherpa-onnx KWS from {MODEL_DIR}\n"
        f"       encoder={Path(encoder).name} decoder={Path(decoder).name} "
        f"joiner={Path(joiner).name}\n"
        f"       score={KEYWORDS_SCORE} threshold={KEYWORDS_THRESHOLD} threads={NUM_THREADS}",
        flush=True,
    )

    return sherpa_onnx.KeywordSpotter(
        tokens=tokens,
        encoder=encoder,
        decoder=decoder,
        joiner=joiner,
        num_threads=NUM_THREADS,
        max_active_paths=4,
        keywords_file=keywords,
        keywords_score=KEYWORDS_SCORE,
        keywords_threshold=KEYWORDS_THRESHOLD,
        num_trailing_blanks=1,
        provider="cpu",
    )


def main() -> None:
    kws = build_spotter()
    stream = kws.create_stream()

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind((UDP_HOST, UDP_PORT))
    print(f"[WAKE] Listening on udp://{UDP_HOST}:{UDP_PORT}", flush=True)

    last_wake = 0.0
    pong_bytes = json.dumps({"event": "pong", "engine": "sherpa-onnx"}).encode("utf-8")

    while True:
        data, addr = sock.recvfrom(8192)
        if not data:
            continue

        if data == b"PING":
            sock.sendto(pong_bytes, addr)
            continue

        if data == b"RESET":
            stream = kws.create_stream()
            continue

        if len(data) < 64 or (len(data) % 2) != 0:
            continue

        samples = np.frombuffer(data, dtype=np.int16).astype(np.float32) / 32768.0
        stream.accept_waveform(SAMPLE_RATE, samples)

        while kws.is_ready(stream):
            kws.decode_stream(stream)
            kw = kws.get_result(stream)
            if kw:
                now = time.monotonic()
                kws.reset_stream(stream)
                if now - last_wake >= COOLDOWN_S:
                    last_wake = now
                    print(f"[WAKE] Detected: {kw}", flush=True)
                    payload = json.dumps({"event": "wake", "keyword": kw}).encode("utf-8")
                    sock.sendto(payload, addr)


if __name__ == "__main__":
    main()
