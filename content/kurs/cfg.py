"""📗 کیژ پەرتووک؟  KURS=de (بنەڕەت) | en   ·   ED=uk | us (تنێ بۆ ئینگلیزی: {بریتانی~ئەمریکی})"""
import os, re
LANG = os.environ.get("KURS", "de")
ED = os.environ.get("ED", "uk")
EN = LANG == "en"
HERE = os.path.dirname(os.path.abspath(__file__)) + "/"
SRC = HERE + ("en/src/" if EN else "src/")
WORK = HERE + (f"en/work_{ED}/" if EN else "")   # fit.json، pages.json، img، buch.pdf
os.makedirs(WORK, exist_ok=True)
URL = "https://asp-poya.com/?b=" + ("e" if EN else "")
TITLE = "English with Poya" if EN else "Deutsch mit Poya"


def pick(s, ed=None):
    """{uk~us} ➔ یێ پەرتووکا نوکە"""
    return re.sub(r"\{([^{}~]*)~([^{}~]*)\}", lambda m: m[1] if (ed or ED) == "uk" else m[2], s) if EN else s
