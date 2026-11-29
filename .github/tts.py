# One woman reads every part (Mike, 2026-11-28).
# One-off: Spanish digital voice for "What does ALMA do?" with two open voices (Piper, Kokoro).
import os, sys, wave, json, subprocess
sys.path.insert(0, os.path.dirname(__file__))
from vo_segments import S

# How names should sound in Spanish (only for the digital voice).
SAY = {
    "Coeur d'Alene": "Cor Dalén", "Sariah Olsen": "Saraia Olsen", "Marae Carr": "Marái Car",
    "Torgenson": "Tórguenson", "Mike Oswald": "Maik Ósuald", "Jonathan King": "Yónatan King",
    "A Love for Missions Abroad": "A Lov for Míshons Abród", "Jacob Sarkis": "Yéicob Sárkis",
}
def say(t):
    for k, v in SAY.items():
        t = t.replace(k, v)
    return t

def main():
    out = "import/vo"
    os.makedirs(out + "/piper", exist_ok=True)
    os.makedirs(out + "/kokoro", exist_ok=True)
    meta = []

    # Piper
    from piper import PiperVoice
    pv = {"f": PiperVoice.load("voices/es_MX-claude-high.onnx"), }
    for i, (a, b, g, t) in enumerate(S):
        p = f"{out}/piper/{i:03d}.wav"
        with wave.open(p, "wb") as wf:
            v = pv["f"]
            if hasattr(v, "synthesize_wav"):
                v.synthesize_wav(say(t), wf)
            else:
                v.synthesize(say(t), wf)
        print("piper", i, flush=True)

    # Kokoro
    import numpy as np, soundfile as sf
    from kokoro import KPipeline
    kp = KPipeline(lang_code="e")
    kv = {"f": "ef_dora", "m": "em_alex"}
    for i, (a, b, g, t) in enumerate(S):
        parts = [np.asarray(x[2]) for x in kp(say(t), voice=kv["f"], speed=1.0)]
        sf.write(f"{out}/kokoro/{i:03d}.wav", np.concatenate(parts), 24000, subtype="PCM_16")
        print("kokoro", i, flush=True)

    for i, (a, b, g, t) in enumerate(S):
        d = {}
        for e in ("piper", "kokoro"):
            info = sf.info(f"{out}/{e}/{i:03d}.wav")
            d[e] = round(info.frames / info.samplerate, 2)
        meta.append({"i": i, "start": a, "end": b, "voice": g, **d})
    json.dump(meta, open(out + "/durations.json", "w"), indent=1)
    print("done")

if __name__ == "__main__":
    main()
