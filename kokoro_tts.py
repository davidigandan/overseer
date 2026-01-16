import argparse
import numpy as np
import soundfile as sf
from kokoro import KPipeline

def load_text(text_arg: str) -> str:
    if text_arg.startswith("@"):
        path = text_arg[1:]
        with open(path, "r", encoding="utf-8") as f:
            return f.read()
    return text_arg

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--text", required=True, help="True or @path/to/file.txt")
    ap.add_argument("--voice", default="af_heart")
    ap.add_argument("--lang_code", default="a")
    ap.add_argument("--speed", type=float, default=1.0)
    ap.add_argument("--out", default="out.wav")
    args = ap.parse_args()

    pipeline = KPipeline(lang_code=args.lang_code)
    chunks = []
    text = load_text(args.text)
    for _, _, audio in pipeline(text, voice=args.voice, speed=args.speed):
        chunks.append(audio)

    if not chunks:
        raise SystemExit("No audio produced")

    audio = np.concatenate(chunks, axis=0)
    sf.write(args.out, audio, 24000, subtype="FLOAT")
    print(args.out)

if __name__ == "__main__":
    main()
