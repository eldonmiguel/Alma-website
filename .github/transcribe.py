import glob
from faster_whisper import WhisperModel

model = WhisperModel("small", device="cpu", compute_type="int8")
for f in sorted(glob.glob("import/v*.mp4")):
    segs, info = model.transcribe(f, vad_filter=True, beam_size=5)
    with open(f[:-4] + "-transcript.txt", "w") as out:
        out.write(f"language {info.language} ({info.language_probability:.2f}), {info.duration:.1f}s\n")
        for s in segs:
            out.write(f"[{s.start:6.1f}-{s.end:6.1f}] {s.text.strip()}\n")
    print("transcribed", f)
