"""✅ چاککرنا وەرگێڕانێن کاران (بادینی) — پێداچوونا دووێ.
RULES: ل هەمی دەقان · FIX: کلیل = <کار>_<w/p/d><ژمارە> · DOUBT: یێن دڤێت مامۆستا پشتڕاست بکەت"""
import re

TITLES = {"hausmeister": "چاکسازی و وەستا", "arztpraxis": "نۆژدار و کلینیک", "altenpflege": "چاڤدێریا پیران", "lager": "کۆگە و پاکێت"}

RULES = [
    ("هیڤیە", "هیڤییە"), ("هەستا", "وەستا"), ("زۆر باش", "گەلەک باش"), ("کیڤەیە", "کیڤە یە"), ("کیڤەنە", "کیڤە نە"), ("چیە؟", "چییە؟"),
    ("دەست پێ دک", "دەستپێدک"), ("دەست پێ ب", "دەستپێب"), ("ئارێشە", "ئاریشە"), ("ڕەفک", "رەف"), ("ئێڤاری باش", "ئێڤار باش"), ("گلۆپێن هاتووچوونێ", "گلۆپا هاتوچۆیێ"),
]

FIX = {
    "supermarkt_w5": "نیشانا بهایی", "supermarkt_w18": "رێکخستنا کەلوپەلان ل سەر رەفان", "supermarkt_w19": "بهایێ وێ بوون",
    "supermarkt_p0": "ئەرێ ئەز دشێم هاریکاریا هەوە بکەم؟", "supermarkt_p5": "ئەز برنجی ل کیڤە ببینم؟",
    "hausmeister_w3": "گلۆپ / چرا", "hausmeister_w5": "گەرمکەر", "hausmeister_w15": "چاککرن", "hausmeister_w19": "دلۆپ کرن",
    "hausmeister_w20": "ب دەنگ", "hausmeister_w22": "ب لەز (گرنگ)", "hausmeister_w24": "ب ئێمناهی",
    "hausmeister_p0": "گەرمکەر خەراب بوویە.", "hausmeister_p1": "ئەز نوکە ڤێ چاک دکەم.", "hausmeister_p9": "ئەڤە گەلەک ب لەزە.",
    "hausmeister_d0": "سپێدە باش! گەرمکەرا من خەراب بوویە.", "hausmeister_p11": "زبل دچیتە د سەتلێ مەزن دا.",
    "krankenhaus_w8": "حالەتێ بلەز", "krankenhaus_w11": "پێ (لاق)", "krankenhaus_w17": "پال دان",
    "krankenhaus_p1": "ئەرێ ئێشەک ل هەوە هەیە؟", "krankenhaus_p5": "کیڤە دئێشیت؟", "krankenhaus_p7": "نۆژدار نوکە دهێت.",
    "krankenhaus_d4": "نە، هەمی تشت باشە. نۆژدار نوکە دهێت.", "krankenhaus_p11": "ئەگەر تشتەک پێدڤی بوو، ل زەنگێ بدەن.",
    "arztpraxis_w0": "نۆژدار", "arztpraxis_w13": "دەمێ دیتنا نۆژداری", "arztpraxis_w14": "هنارتن بۆ نۆژدارەکێ دی", "arztpraxis_w15": "پشکنین کرن",
    "arztpraxis_w21": "خراب", "arztpraxis_p10": "هیڤییە جلکێن سەرێ لەشی ژ بەر خۆ بکەن.",
    "arztpraxis_d1": "نە، بەلێ سەرێ من گەلەک دئێشیت.", "arztpraxis_d5": "دڤێت ئەز چەند چاڤەڕێ بکەم؟", "arztpraxis_d0": "رۆژ باش! ئەرێ هەوە ژڤان هەیە؟",
    "kita_w17": "گرین", "kita_w18": "هاتن و بردن (زارۆکی)", "kita_w20": "خۆش (ب کەنی)", "kita_w21": "بێ دەنگ (هێدی)",
    "kita_p9": "زارۆکێ هەوە ئەڤرۆ باش خوارن خوار.", "kita_p10": "زارۆکێ هەوە تا هەیە. هیڤییە وەرن و ببەن.",
    "kita_d0": "رۆژ باش! هوین بابێ بناری نە، وەسا نینە؟", "kita_d3": "ئەرێ وی خوارن ژی خوار؟",
    "altenpflege_w1": "کورسیا ب تایە (ویلچێر)", "altenpflege_w7": "ڤەخوارن (کار)", "altenpflege_w14": "ڤەخوارنەک", "altenpflege_w17": "خوارن (کار)",
    "altenpflege_w18": "بۆ کەسەکی خواندن", "altenpflege_p6": "ئەرێ هەوە سارە؟", "altenpflege_p9": "کچا هەوە ئەڤرۆ دێ هێتە سەرەدانا هەوە.",
    "altenpflege_d4": "ئاریشە نینە. ئەز هاریکاریا هەوە دکەم دا رابن.", "altenpflege_d3": "بەلێ، ب دلخۆشی. بەلێ پێشی چایەکێ، هیڤییە.",
    "restaurant_w3": "تەبەق (دەوری)", "restaurant_w11": "شرینیا پشتی خوارنێ", "restaurant_w18": "کۆمکرنا تەبەقان", "restaurant_w19": "ب تام بوون",
    "restaurant_w20": "ب تام", "restaurant_d5": "باشە، پا ئەم دوو ماسیان دخوازین.", "restaurant_d4": "ئەڤرۆ ماسی گەلەک ب تامە.",
    "lager_w13": "رێڤەبەر (سەرکار)", "lager_w22": "ل دەمێ خۆ", "lager_p2": "دەواما من دەمژمێر شەش دەستپێدکەت.", "lager_p8": "نوکە پشوویا مە یە.",
    "lager_p11": "تو دشێی هاریکاریا من بکەی؟", "lager_d4": "ل رەفا C، ل سەرێ سەری.", "lager_d5": "باشە، تێگەهشتم!",
    "reinigung_w0": "گێسک", "reinigung_w17": "شویشتنا ئامانان", "reinigung_p10": "هیڤییە پێ ل سەر نەدانن!", "reinigung_p11": "ئەرێ ئەز دشێم ل ڤێرێ پاقژ بکەم؟",
    "friseur_p8": "ئەرێ ئاڤ زێدە گەرمە؟", "friseur_p10": "بەرێ خۆ بدەنە نەینکێ.", "friseur_p9": "ئەرێ ئەز ریهێ ژی بتراشم؟", "friseur_w18": "ریهـ تراشین",
    "fahrer_w7": "مۆلەتا لێخوڕینێ", "fahrer_w14": "چوارڕێیان", "fahrer_w18": "زڤڕین بۆ لایەکی", "fahrer_p6": "ئەو نە ل مالە.",
    "fahrer_p7": "ئەرێ ئەز دشێم پاکێتێ ل نک جیرانی بهێلم؟", "fahrer_p9": "ل چوارڕێیانێ بزڤڕنە لایێ راستێ.", "fahrer_p11": "ئەز ل کیڤە دشێم ترومبێلێ راگرم؟",
    "bau_p4": "تو دشێی هاریکاریا من بکەی؟", "bau_p9": "ئەڤە بۆ ئێک کەسی زێدە گرانە.", "bau_d5": "هەلبەت، مامۆستا!",
    "baeckerei_w5": "پێژان (د فڕنێ دا)", "baeckerei_w22": "هشک و کرتەکرت", "baeckerei_p6": "ئەرێ دخوازن بهێتە پارچەکرن؟", "baeckerei_d2": "ئەرێ دخوازن نان بهێتە پارچەکرن؟",
    "baeckerei_p2": "نان گەلەک یێ تازەیە.",
    "werkstatt_w7": "گلۆپ (رۆناهی)", "werkstatt_w12": "تەخمینا بهایی", "werkstatt_w23": "بکارهاتی (دەستێ دووێ)", "werkstatt_p9": "ئەز تەخمینا بهایی بۆ هەوە چێدکەم.",
    "werkstatt_d1": "دەمێ ئەز بریکێ دگرم، ترومبێلا من دەنگێن نەئاسایی ددەت.", "werkstatt_d2": "ئەز دێ سەحکەمێ. بریک کەڤن بووینە.", "werkstatt_d5": "باشە، پا هەتا سوبەهی.",
}

# ❓ ل ڤێرێ ئەز ١٠٠٪ پشتڕاست نینم — ل شاشا «پشکنینا وەرگێڕانێ» ل پێشیێ دیار دبن
DOUBT = {
    "supermarkt_w19", "supermarkt_w8", "hausmeister_w1", "hausmeister_w6", "hausmeister_p5", "hausmeister_w24", "krankenhaus_w13", "krankenhaus_w17", "krankenhaus_p9",
    "arztpraxis_w9", "arztpraxis_w23", "arztpraxis_p10", "kita_w2", "kita_w18", "altenpflege_w1", "altenpflege_w0", "altenpflege_w24",
    "restaurant_w21", "restaurant_p8", "restaurant_p10", "restaurant_w19", "lager_w2", "lager_w15", "reinigung_w10", "reinigung_w22", "reinigung_p10",
    "friseur_w8", "friseur_w14", "friseur_w12", "fahrer_w9", "fahrer_w14", "fahrer_w18", "bau_w1", "bau_w3", "bau_w10", "bau_w13", "bau_d5",
    "baeckerei_w5", "baeckerei_w11", "baeckerei_w12", "baeckerei_w22", "werkstatt_w6", "werkstatt_w9", "werkstatt_w12", "werkstatt_w13",
}


def fix(job, key, ku):
    ku = FIX.get(f"{job}_{key}", ku)
    for a, b in RULES:
        ku = ku.replace(a, b)
    # ل دەستپێکا پەیڤێ «ر» وەکی هەمی ئەپێ (رۆژ، راست، رێ)
    return re.sub(r"(^|[\s«(])ڕ", r"\1ر", ku)
