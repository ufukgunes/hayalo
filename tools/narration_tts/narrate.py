r"""Generates narration for every lesson step with Azure TTS (SPEC Faz 7).

usage (from the repo root):
  python -I tools/narration_tts/narrate.py en-US-AvaMultilingualNeural tr en
  dart run packages/lesson_core/tool/narration.dart link

The voice is Ava (multilingual), chosen 2026-11-28. The key stays outside
the repo, in %USERPROFILE%\.hayalo\azure-speech.env (AZURE_SPEECH_KEY,
AZURE_SPEECH_REGION). To redo a changed step, delete its file first.
Writes content/lessons/<path>/<lesson>/audio/<lang>/<step>.mp3 and skips
files that already exist (so it can resume). Retries on 429/5xx.
"""
import json
import pathlib
import sys
import time
import urllib.error

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import azure_tts  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2] / "content" / "lessons"
LOCALE = {"tr": "tr-TR", "en": "en-US", "it": "it-IT", "pl": "pl-PL",
          "id": "id-ID", "ja": "ja-JP", "ko": "ko-KR", "ar": "ar-SA"}

voice = sys.argv[1]
langs = sys.argv[2:]
paths = json.loads((ROOT.parent / "paths.json").read_text(encoding="utf-8"))["paths"]
made = skipped = failed = 0
for path in paths:
    for lesson_id in path["lessons"]:
        folder = ROOT / lesson_id.replace(".", "/", 1)
        lesson = json.loads((folder / "lesson.json").read_text(encoding="utf-8"))
        for lang in langs:
            if path.get("locales") and lang not in path["locales"]:
                continue
            for step in lesson["steps"]:
                text = step["instruction"].get(lang)
                if not text:
                    continue
                out = folder / "audio" / lang / f"{step['id']}.mp3"
                if out.exists():
                    skipped += 1
                    continue
                for attempt in range(8):
                    try:
                        azure_tts.say(str(out), voice, LOCALE[lang], text)
                        made += 1
                        break
                    except urllib.error.HTTPError as e:
                        if e.code in (429, 500, 502, 503, 504):
                            time.sleep(min(60, 5 * (attempt + 1)))
                            continue
                        print("FAIL", lesson_id, step["id"], lang, e.code)
                        failed += 1
                        break
                    except Exception as e:  # network hiccup
                        time.sleep(5)
                        if attempt == 7:
                            print("FAIL", lesson_id, step["id"], lang, e)
                            failed += 1
print(f"made {made}, skipped {skipped}, failed {failed}")
