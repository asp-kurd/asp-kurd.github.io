"""📗 کیژ پەرتووک؟  KURS=de (بنەڕەت) | en   ·   ED=uk | us (تنێ بۆ ئینگلیزی: {بریتانی~ئەمریکی})"""
import os, re
LANG = os.environ.get("KURS", "de")
ED = os.environ.get("ED", "uk")
LEVEL = os.environ.get("LEVEL", "A1")
EN = LANG == "en"
HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
SRC = HERE + (("en/src/" if EN else "src/") if LEVEL == "A1" else f"{LANG}_{LEVEL.lower()}/src/")
WORK = HERE + ((f"en/work_{ED}/" if EN else "") if LEVEL == "A1" else f"{LANG}_{LEVEL.lower()}/work_{ED if EN else 'de'}/")   # fit.json، pages.json، img، buch.pdf
os.makedirs(WORK, exist_ok=True)
CODE = {"deA1": "", "enA1": "e", "deA2": "f", "deB1": "g", "enA2": "h", "enB1": "i"}[LANG + LEVEL]   # هەمان کۆد د kurs.dart دا
URL = "https://asp-poya.com/?b=" + CODE
# 📚 هەر ئاست دوو کتێبن: TEIL=1 (وانێن ١–٢٠) و TEIL=2 (٢١–٤٠، ناڤ: A1.5 …)
TEIL = int(os.environ.get("TEIL", "1"))
VON, BIS = (1, 20) if TEIL == 1 else (21, 40)
STUFE = LEVEL + ("" if TEIL == 1 else ".5")
TITLE = "English with ASP" if EN else "Deutsch mit ASP"


def pick(s, ed=None):
    """{uk~us} ➔ یێ پەرتووکا نوکە"""
    return re.sub(r"\{([^{}~]*)~([^{}~]*)\}", lambda m: m[1] if (ed or ED) == "uk" else m[2], s) if EN else s
