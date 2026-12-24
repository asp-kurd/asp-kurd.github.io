"""خواندنا ئینگلیزی ب پیتێن کوردی (بادینی). IPA ژ espeak-ng ➔ پیتێن کوردی. UK = en-gb، US = en-us.
ئەنجام د en/laut_<ed>.json دا دهێتە پاراستن دا بێ espeak ژی کار بکەت."""
import atexit, json, re
from pathlib import Path
import cfg

F = Path(cfg.HERE) / f"en/laut_{cfg.ED}.json"
C = json.loads(F.read_text()) if F.exists() else {}
_new = False
NAMES = {"mr.": "میستەر", "safin": "سەفین", "avin": "ئاڤین", "poya": "پۆیا", "poya's": "پۆیاز", "dilin": "دلین", "dilhin": "دلهین", "huda": "هودا", "metin": "مەتین", "zana": "زانا", "samad": "سەمەد", "bnar": "بنار",
         "hamid": "حەمید", "koçer": "کۆچەر", "duhok": "دهۆک", "erbil": "ئێربیل", "zakho": "زاخۆ", "akre": "ئاکرێ", "kurdistan": "کوردیستان"}
# پەیڤێن بچووک، یان یێن espeak دروست نابێژیت
FIX = {"excuse": "ئیکسکیووز", "hundred": "هەندرەد", "a": "ئە", "an": "ئەن", "the": "ذە", "of": "ئۆڤ", "to": "تو", "i": "ئای", "and": "ئەند", "hi": "های", "bye": "بای", "oh": "ئۆ", "mr": "میستەر", "mrs": "میسیز", "ms": "میز", "one": "وەن", "for": "فۆر" if cfg.ED == "us" else "فۆ",
       "eighteen": "ئێیتین", "x": "ئێکس", "taxi": "تاکسی"}
MAP = [("aɪə", "ایە"), ("aɪɚ", "ایەر"), ("aʊə", "اوە"), ("aʊɚ", "اوەر"), ("tʃ", "چ"), ("dʒ", "ج"), ("eɪ", "ێی"), ("aɪ", "ای"), ("aʊ", "او"), ("ɔɪ", "ۆی"), ("əʊ", "ۆ"), ("oʊ", "ۆ"), ("iə", "یە"), ("ɪə", "یە"), ("eə", "ێە"), ("ʊə", "ووە"),
       ("juː", "یوو"), ("iː", "ی"), ("uː", "وو"), ("ɑː", "ا"), ("ɔː", "ۆ"), ("ɜː", "ێر" if cfg.ED == "us" else "ێ"), ("ɚ", "ەر"), ("əl", "ەل"),
       ("ŋk", "نک"), ("ŋɡ", "نگ"), ("ŋ", "نگ"), ("θ", "ث"), ("ð", "ذ"), ("ʃ", "ش"), ("ʒ", "ژ"), ("ɹ", "ر"), ("ɾ", "د"), ("ɡ", "گ"), ("j", "ی"), ("w", "و"), ("v", "ڤ"), ("h", "ه"),
       ("æ", "ا"), ("a", "ا"), ("ʌ", "ە"), ("ɐ", "ە"), ("ə", "ە"), ("ɛ", "ێ"), ("e", "ێ"), ("ɪ", "ی"), ("ᵻ", "ی"), ("i", "ی"), ("ʊ", "و"), ("u", "وو"), ("ɒ", "ۆ"), ("ɔ", "ۆ"), ("o", "ۆ"), ("ʔ", ""), ("n̩", "ن"), ("l̩", "ەل")]
MAP += list(zip("bdfklmnpstz", "بدفکلمنپستز"))
VOW = "اەێیوۆ"
_be = None


def ipa(w):
    global _be
    if _be is None:
        import espeakng_loader
        from phonemizer.backend.espeak.wrapper import EspeakWrapper
        EspeakWrapper.set_library(espeakng_loader.get_library_path()); EspeakWrapper.set_data_path(espeakng_loader.get_data_path())
        from phonemizer.backend import EspeakBackend
        _be = EspeakBackend("en-us" if cfg.ED == "us" else "en-gb", with_stress=False)
    from phonemizer.separator import Separator
    return _be.phonemize([w], separator=Separator(phone="", word=" "), strip=True)[0]


def ku(p):
    o, first = "", None
    p = p.replace("ː ", "ː").replace("ˈ", "").replace("ˌ", "")
    i = 0
    while i < len(p):
        for a, b in MAP:
            if p.startswith(a, i):
                if first is None: first = a[0]
                o += b; i += len(a); break
        else:
            i += 1
    if first and first in "aeiouæɑɒɔəɐɛɜɪʊʌɚᵻ": o = "ئ" + o
    return re.sub("ییی+", "یی", o)


def word(w):
    global _new
    k = w.lower().replace("’", "'")
    if k in NAMES: return NAMES[k]
    if k in FIX: return FIX[k]
    if re.fullmatch(r"[a-z]-?", k) and k != "a": return ""
    if k not in C:
        C[k] = ku(ipa(k)); _new = True
    return C[k]


def laut(t):
    t = re.sub(r"\([^)]*\)", "", t.replace("**", ""))
    if re.search(r"\d|£|\$", t): return ""
    return re.sub(r"\s+", " ", re.sub(r"[A-Za-zÀ-ÿç]+(?:['’][A-Za-z]+)*", lambda m: word(m[0]), t).replace("?", "؟").replace(",", "،").replace("-", " ").replace("–", "–")).strip()


@atexit.register
def _save():
    if _new: F.write_text(json.dumps(dict(sorted(C.items())), ensure_ascii=False, indent=0))
