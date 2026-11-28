"""Azure Speech (text to speech) helper for Hayalo narration. Reads the key from
%USERPROFILE%\\.hayalo\\azure-speech.env and never prints it.

usage:
  python azure_tts.py voices                 -> voices that speak our languages
  python azure_tts.py say OUT.mp3 VOICE LANG TEXT [RATE] [PITCH]
"""
import json
import os
import pathlib
import sys
import urllib.request
from xml.sax.saxutils import escape

sys.stdout.reconfigure(encoding="utf-8")
ENV = pathlib.Path(os.environ["USERPROFILE"]) / ".hayalo" / "azure-speech.env"


def config():
    values = {}
    for raw in ENV.read_text(encoding="utf-8-sig").splitlines():
        if "=" in raw:
            k, v = raw.split("=", 1)
            values[k.strip()] = v.strip()
    return values["AZURE_SPEECH_KEY"], values["AZURE_SPEECH_REGION"]


def request(url, data=None, headers=None):
    key, _ = config()
    h = {"Ocp-Apim-Subscription-Key": key, "User-Agent": "hayalo-narration"}
    h.update(headers or {})
    req = urllib.request.Request(url, data=data, headers=h)
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


def voices():
    _, region = config()
    data = json.loads(request(f"https://{region}.tts.speech.microsoft.com/cognitiveservices/voices/list"))
    ours = {"tr-TR", "en-US", "en-GB", "it-IT", "pl-PL", "id-ID", "ja-JP", "ko-KR", "ar-SA", "ar-EG"}
    for v in data:
        secondary = set(v.get("SecondaryLocaleList") or [])
        if v["Locale"] == "tr-TR" or ("tr-TR" in secondary):
            tag = v.get("VoiceTag", {})
            print(f"{v['ShortName']:42} {v['Gender']:7} {v['Locale']} "
                  f"styles={v.get('StyleList', [])} multi={'tr-TR' in secondary} "
                  f"age={tag.get('VoicePersonalities', '')}")
    print("--- child-like voices in our locales:")
    for v in data:
        name = v["ShortName"]
        if v["Locale"] in ours and ("Child" in json.dumps(v) or "Ana" in name):
            print(" ", name, v["Gender"], v["Locale"])
    print("total voices:", len(data))


def say(out, voice, lang, text, rate="0%", pitch="0%", style=""):
    _, region = config()
    body = f'<prosody rate="{rate}" pitch="{pitch}">{escape(text)}</prosody>'
    body = body.replace("|", '<break time="700ms"/>')
    if style:
        body = f'<mstts:express-as style="{style}">{body}</mstts:express-as>'
    ssml = (
        f'<speak version="1.0" xml:lang="{lang}" xmlns="http://www.w3.org/2001/10/synthesis" '
        f'xmlns:mstts="https://www.w3.org/2001/mstts">'
        f'<voice name="{voice}"><lang xml:lang="{lang}">{body}</lang></voice></speak>'
    )
    audio = request(
        f"https://{region}.tts.speech.microsoft.com/cognitiveservices/v1",
        data=ssml.encode("utf-8"),
        headers={
            "Content-Type": "application/ssml+xml",
            "X-Microsoft-OutputFormat": "audio-24khz-48kbitrate-mono-mp3",
        },
    )
    pathlib.Path(out).parent.mkdir(parents=True, exist_ok=True)
    pathlib.Path(out).write_bytes(audio)
    if __name__ == "__main__":
        print("wrote", out, len(audio), "bytes")


if __name__ == "__main__":
    if sys.argv[1] == "voices":
        voices()
    elif sys.argv[1] == "say":
        say(*sys.argv[2:])
