#!/usr/bin/env bash
# One-off: transcript of "What does ALMA do?" with timings (for Spanish subtitles).
set -u
pip install -q faster-whisper
python3 - <<'PY'
import subprocess, numpy as np
from faster_whisper import WhisperModel
raw = subprocess.run(["ffmpeg","-nostdin","-loglevel","error","-allowed_extensions","ALL","-i","import/what-alma-does/v1/index.m3u8",
                      "-ac","1","-ar","16000","-f","s16le","-"],check=True,capture_output=True).stdout
audio = np.frombuffer(raw, np.int16).astype(np.float32)/32768.0
m = WhisperModel("medium", device="cpu", compute_type="int8")
segs, info = m.transcribe(audio, vad_filter=True, beam_size=5, multilingual=True, word_timestamps=False)
with open("import/what-alma-does-transcript.txt","w") as o:
    o.write(f"main language {info.language} ({info.language_probability:.2f}), {info.duration:.1f}s\n")
    for s in segs:
        o.write(f"[{s.start:7.2f}-{s.end:7.2f}] {s.text.strip()}\n")
print("done")
PY
tail -5 import/what-alma-does-transcript.txt
