# One-off: check how clearly each digital voice says the script (speech recognition, Spanish).
import os, sys, json, re, subprocess, unicodedata, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from vo_segments import S
from tts import say  # same pronunciation map the voices used
from faster_whisper import WhisperModel
try:
    m = WhisperModel("large-v3-turbo", device="cpu", compute_type="int8")
except Exception as e:
    print("turbo failed", e); m = WhisperModel("medium", device="cpu", compute_type="int8")
def norm(t):
    t = unicodedata.normalize("NFKD", t.lower())
    t = "".join(c for c in t if not unicodedata.combining(c))
    return re.findall(r"[a-zñ0-9]+", t)
def ed(a, b):
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        p, d[0] = d[0], i
        for j, y in enumerate(b, 1):
            p, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, p + (x != y))
    return d[-1]
out = {}
for e in ("piper", "kokoro"):
    rows, E, N = [], 0, 0
    for i, (a, b, g, t) in enumerate(S):
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", f"import/vo/{e}/{i:03d}.wav", "-ar", "16000", "-ac", "1", "-f", "f32le", "-"], capture_output=True, check=True).stdout
        segs, _ = m.transcribe(np.frombuffer(raw, np.float32), language="es", beam_size=5)
        heard = " ".join(s.text for s in segs).strip()
        r, h = norm(t), norm(heard)
        k = ed(r, h); E += k; N += len(r)
        rows.append({"i": i, "wer": round(k / max(1, len(r)), 3), "heard": heard})
        print(e, i, rows[-1]["wer"], flush=True)
    out[e] = {"wer": round(E / N, 4), "lines": rows}
    print(e, "WER", out[e]["wer"], flush=True)
json.dump(out, open("import/vo/asr.json", "w"), ensure_ascii=False, indent=1)
