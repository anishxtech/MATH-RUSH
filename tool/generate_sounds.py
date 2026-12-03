"""Generates Math Rush's sound effects as small WAV files (no downloads).

Usage (from the project root, standard library only):
    python tool/generate_sounds.py .

Writes into android/app/src/main/res/raw/ where Android's SoundPool loads them.
"""
import math
import os
import struct
import sys
import wave

RATE = 22050
OUT = os.path.join(sys.argv[1] if len(sys.argv) > 1 else ".", "android", "app", "src", "main", "res", "raw")


def tone(freq, ms, volume=0.5, shape="sine", slide=0.0):
    """One note with a quick attack and smooth release (avoids clicks)."""
    n = int(RATE * ms / 1000)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / n
        f = freq * (1 + slide * t)
        phase += 2 * math.pi * f / RATE
        if shape == "square":
            v = 1.0 if math.sin(phase) >= 0 else -1.0
            v *= 0.35
        else:
            v = math.sin(phase) + 0.25 * math.sin(2 * phase)
        attack = min(1.0, i / (RATE * 0.005))
        release = (1 - t) ** 2
        out.append(v * volume * attack * release)
    return out


def silence(ms):
    return [0.0] * int(RATE * ms / 1000)


def save(name, samples):
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))


C6, E6, G6, C7 = 1046.5, 1318.5, 1568.0, 2093.0

save("correct", tone(C6, 70, 0.45) + tone(G6, 120, 0.45))
save("wrong", tone(220, 220, 0.5, shape="square", slide=-0.3))
save("tick", tone(880, 60, 0.35))
save("go", tone(C7, 220, 0.45))
save("finish", tone(C6, 110, 0.45) + tone(E6, 110, 0.45) + tone(G6, 110, 0.45) + tone(C7, 320, 0.45))
save("tap", tone(1500, 25, 0.25))
print("sounds written to", OUT)
