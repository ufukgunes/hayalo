"""Turns the frames written by paper_pipeline's swim_preview_test into GIFs.

Usage (after `flutter test test/swim_preview_test.dart` in packages/paper_pipeline):
    python tools/photo_gen/make_gifs.py [out_dir]
Requires: pillow.
"""

import sys
from pathlib import Path

from PIL import Image

REPO = Path(__file__).resolve().parents[2]
FRAMES = REPO / "packages/paper_pipeline/build/swim"


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else FRAMES
    out.mkdir(parents=True, exist_ok=True)
    for folder in sorted(p for p in FRAMES.iterdir() if p.is_dir()):
        frames = [Image.open(f).convert("RGB") for f in sorted(folder.glob("f*.png"))]
        if not frames:
            continue
        # 24 frames over a 2 s loop.
        frames[0].save(out / f"{folder.name}.gif", save_all=True, append_images=frames[1:],
                       duration=2000 // len(frames), loop=0, optimize=True)
        print(folder.name, (folder / "info.txt").read_text().strip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
