import glob, subprocess
import numpy as np
from faster_whisper import WhisperModel

model = WhisperModel("medium", device="cpu", compute_type="int8")
for f in sorted(glob.glob("import/v*.mp4")):
    raw = subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-i", f, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"],
                         check=True, capture_output=True).stdout
    audio = np.frombuffer(raw, np.int16).astype(np.float32) / 32768.0
    segs, info = model.transcribe(audio, vad_filter=True, beam_size=5)
    with open(f[:-4] + "-transcript.txt", "w") as out:
        out.write(f"language {info.language} ({info.language_probability:.2f}), {info.duration:.1f}s\n")
        for s in segs:
            out.write(f"[{s.start:6.1f}-{s.end:6.1f}] {s.text.strip()}\n")
    print("transcribed", f, flush=True)
