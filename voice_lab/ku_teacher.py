"""🎙️ دەنگێ مامۆستای ب بادینی: تۆمارێن درێژ ➔ فایلێن بچووک assets/tts/ku_t/<fnv(دەقێ کوردی)>.mp3

  python3 voice_lab/ku_teacher.py content/ku_voice/de_a1_01.json <پۆلدەرێ تۆماران>

json: {"takes": [{"file": "a.mp3", "cuts": [[دەستپێک، دووماهی], …], "texts": ["دەقێ کوردی وەکی د ئەپی دا", …]}]}
هەر «cut» = پارچەیەک (چرکە). کلیل = هەمان VoiceService.textKey ب دەقێ _plain."""
import json, re, subprocess, sys
from pathlib import Path

CHAIN = ("silenceremove=start_periods=1:start_threshold=-46dB,areverse,silenceremove=start_periods=1:start_threshold=-46dB,areverse,"
         "highpass=f=70,loudnorm=I=-16:TP=-1.5:LRA=7,adelay=120:all=1,apad=pad_dur=0.18,aresample=24000")


def fnv(t):
    h = 0x811C9DC5
    for b in t.encode("utf-8"):
        h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF
    return f"{h:08x}"


def plain(s):
    return re.sub("[\u2066\u2069]", "", s.replace("**", "")).strip()


def main(spec, src):
    out = Path("assets/tts/ku_t")
    out.mkdir(parents=True, exist_ok=True)
    n = 0
    for t in json.loads(Path(spec).read_text(encoding="utf-8"))["takes"]:
        assert len(t["cuts"]) == len(t["texts"]), (t["file"], len(t["cuts"]), len(t["texts"]))
        for (a, b), txt in zip(t["cuts"], t["texts"]):
            if not txt:
                continue
            for x in txt if isinstance(txt, list) else [txt]:
                dst = out / f"{fnv(plain(x))}.mp3"
                subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{a:.3f}", "-to", f"{b:.3f}", "-i", str(Path(src) / t["file"]),
                                "-af", CHAIN, "-ac", "1", "-ar", "24000", "-codec:a", "libmp3lame", "-b:a", "64k", str(dst)], check=True)
                n += 1
    print(n, "clips")


if __name__ == "__main__":
    main(*sys.argv[1:3])
