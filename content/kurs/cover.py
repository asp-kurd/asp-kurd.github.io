"""📕 بەرگێ پەرتووکان: زنجیرەیەکا ئێکگرتی — هەر ئاستەک رەنگ، دەم و دیمەنێ خۆ هەیە. cover(lang, level, ed) ➔ HTML/SVG (1760×2500 = 176×250 mm)"""
import math, os, random
H = os.path.dirname(os.path.abspath(__file__)) + '/art/'
W, HH = 1760, 2500
STUFEN = ['A1', 'A1.5', 'A2', 'A2.5', 'B1', 'B1.5']
SZ = {'A1.5': 'A2', 'A2.5': 'A1', 'B1.5': 'B1'}  # دیمەنێ هەر نیڤا دووێ (جهەکێ کوردستانێ)
# ئەسمان (سەر، ناڤ، ئاسۆ) · چیا دوور/ناڤ/نێزیک · ئەرد دوور/نێزیک · تیشک · نڤیسینا دووێ · رەنگێ پەنەیێ
P = {
 'A1': dict(sky=('#7a1236', '#e2491c', '#ffc65a'), m=('#e8743a', '#b8432f', '#7d2438'), g=('#5f8f2f', '#2f6a2a', '#17461f'), ray='#fff1b8', acc='#ffe27a', ink='#5a1026'),
 'A2': dict(sky=('#06357f', '#0f86d6', '#a9ecf5'), m=('#7fc4e6', '#3f8fc4', '#1d5f97'), g=('#1fa58f', '#0f7a78', '#064f5b'), ray='#ffffff', acc='#ffe27a', ink='#06306b'),
 'A1.5': dict(sky=('#064b3f', '#1f9d78', '#e9f7a6'), m=('#8fd0a4', '#4aa37f', '#1f6f5c'), g=('#7db53a', '#3b8a3a', '#17532f'), ray='#fffbd0', acc='#ffe27a', ink='#04352b'),
 'A2.5': dict(sky=('#5b1550', '#e0467a', '#ffc79a'), m=('#f08a86', '#b84f7a', '#6f2a5e'), g=('#8a9a3a', '#4f6d2e', '#22391f'), ray='#ffe6d0', acc='#ffe27a', ink='#4d0f3a'),
 'B1.5': dict(sky=('#04122e', '#0f3f7d', '#37b0b5'), m=('#2d6f9e', '#1c4a7c', '#0f2b52'), g=('#0d2c50', '#081c38', '#040d1e'), ray='#bff6ff', acc='#ffd45e', ink='#04122e'),
 'B1': dict(sky=('#140636', '#4a1590', '#e0559f'), m=('#8a3aa6', '#5a2390', '#341468'), g=('#2a1160', '#1b0a45', '#0e0529'), ray='#f7b8ff', acc='#ffd45e', ink='#2a0c5c'),
}
SLOGAN = {'A1': {'de': 'ئەلمانی ژ سفرێ هەتا ئەزموونێ', 'en': 'ئینگلیزی ژ سفرێ هەتا ئەزموونێ'}}


def lin(i, *st, x2=0, y2=1):
    n = len(st) - 1
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="{x2}" y2="{y2}">' + ''.join(f'<stop offset="{k/n:.3f}" stop-color="{c}"/>' for k, c in enumerate(st)) + '</linearGradient>'


def rad(i, c, o=1, mid=None):
    return f'<radialGradient id="{i}"><stop offset="0" stop-color="{c}" stop-opacity="{o}"/>' + (f'<stop offset=".45" stop-color="{c}" stop-opacity="{mid}"/>' if mid else '') + f'<stop offset="1" stop-color="{c}" stop-opacity="0"/></radialGradient>'


def ridge(y, amp, n, seed, fill, snow=None):
    """چیایێن کوردستانێ: رێزەکا چیایان ب لایێ رۆن و بەفرێ"""
    r = random.Random(seed); pts = []; x = -120; w = (W + 240) / n
    pk = []
    for i in range(n):
        h = amp * r.uniform(.55, 1); px = x + w * r.uniform(.4, .6)
        pk.append((px, y - h, x, x + w, h)); pts += [(x, y - amp * r.uniform(.05, .22)), (px - w * .2, y - h * .62), (px, y - h), (px + w * .13, y - h * .7), (px + w * .26, y - h * .52)]; x += w
    pts.append((W + 120, y - amp * .1))
    s = f'<path fill="{fill}" d="M-120 {HH}L' + 'L'.join(f'{a:.0f} {b:.0f}' for a, b in pts) + f'L{W+120} {HH}Z"/>'
    for px, py, a, b, h in pk:
        s += f'<path fill="#000" opacity=".1" d="M{px:.0f} {py:.0f}L{px+w*.13:.0f} {py+h*.3:.0f}L{px+w*.26:.0f} {py+h*.48:.0f}L{px+w*.3:.0f} {y+200}L{px-w*.02:.0f} {y+200}L{px+w*.05:.0f} {py+h*.5:.0f}L{px-w*.03:.0f} {py+h*.28:.0f}Z"/>'
        if snow: s += f'<path fill="{snow}" opacity=".92" d="M{px:.0f} {py:.0f}L{px+w*.075:.0f} {py+h*.17:.0f}L{px+w*.04:.0f} {py+h*.15:.0f}L{px+w*.015:.0f} {py+h*.23:.0f}L{px-w*.025:.0f} {py+h*.15:.0f}L{px-w*.06:.0f} {py+h*.21:.0f}L{px-w*.085:.0f} {py+h*.165:.0f}Z"/>'
    return s


def rc(x, y, w, h, f, o=''): return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{f}" {o}/>'
def poly(f, *p, o=''): return f'<path fill="{f}" {o} d="M' + 'L'.join(f'{x:.1f} {y:.1f}' for x, y in p) + 'Z"/>'


# ─── جهێن ناڤدار (سەرەتا: x ناڤەڕاست، y ئەرد) — c = رەنگێ رۆن، d = تاری، w = پەنجەر ───
def tor(x, y, c, d, w):  # Brandenburger Tor
    s = rc(x-330, y-22, 660, 22, d) + rc(x-310, y-40, 620, 18, c)
    for k in range(6):
        a = x - 290 + k * 104; s += rc(a, y-270, 60, 230, c) + rc(a+38, y-270, 22, 230, d) + rc(a-8, y-286, 76, 18, c) + rc(a-8, y-52, 76, 14, c) + ''.join(rc(a+10+j*13, y-262, 3, 206, d, 'opacity=".45"') for j in range(3))
    s += rc(x-318, y-322, 636, 38, c) + rc(x-332, y-338, 664, 18, d) + rc(x-250, y-392, 500, 54, c) + ''.join(rc(x-236+j*48, y-382, 32, 34, d, 'opacity=".5"') for j in range(10)) + rc(x-262, y-404, 524, 14, d) + rc(x-120, y-430, 240, 28, c)
    # Quadriga
    s += f'<g fill="{d}">' + ''.join(f'<path transform="translate({x-104+j*46} {y-430})" d="M0 0L4-34C2-52 14-60 26-62L34-86L44-84L52-70L46-64L42-66L38-44C40-34 34-30 32-28L36 0L29 0L24-26L12-26L7 0Z"/>' for j in range(4)) + f'<path d="M{x+74} {y-430}q4-40 34-40l0 40zM{x+82} {y-470}l6-46a11 11 0 1 1 14 0l8 46z"/><path d="M{x+97} {y-430}m-3-150h5v90h-5z"/><circle cx="{x+97}" cy="{y-584}" r="13" fill="none" stroke="{d}" stroke-width="5"/></g>'
    return s


def dom(x, y, c, d, w):  # Kölner Dom
    s = rc(x-150, y-330, 640, 330, c) + poly(d, (x+90, y-330), (x+130, y-440), (x+470, y-440), (x+490, y-330)) + ''.join(poly(d, (x+172+j*54, y-60), (x+172+j*54, y-240), (x+186+j*54, y-268), (x+200+j*54, y-240), (x+200+j*54, y-60)) for j in range(6)) + ''.join(poly(c, (x+146+j*54, y-300), (x+154+j*54, y-370), (x+162+j*54, y-300)) for j in range(7))
    s += poly(d, (x+286, y-440), (x+300, y-620), (x+314, y-440))
    for a in (x-160, x+20):
        s += rc(a, y-560, 130, 560, c) + rc(a+92, y-560, 38, 560, d, 'opacity=".5"') + poly(c, (a+6, y-556), (a+65, y-880), (a+124, y-556)) + poly(d, (a+65, y-880), (a+124, y-556), (a+84, y-556), o='opacity=".5"')
        s += ''.join(poly(c, (a+k, y-540), (a+k+9, y-650), (a+k+18, y-540)) for k in (-10, 112)) + ''.join(poly(w, (a+30+j*40, y-300-q), (a+30+j*40, y-420-q), (a+44+j*40, y-452-q), (a+58+j*40, y-420-q), (a+58+j*40, y-300-q)) for j in range(2) for q in (0, -200)) + rc(a-6, y-262, 142, 12, d) + rc(a-6, y-480, 142, 12, d) + rc(a+61, y-912, 8, 40, c) + rc(a+51, y-900, 28, 7, c)
    s += poly(d, (x-30, y), (x-30, y-150), (x-5, y-200), (x+20, y-150), (x+20, y)) + poly(c, (x-34, y-330), (x-5, y-420), (x+24, y-330)) + f'<circle cx="{x-5}" cy="{y-290}" r="26" fill="{w}"/>'
    return s


def berlin(x, y, c, d, w):  # Berlin: Fernsehturm + Häuser
    r = random.Random(5); s = ''
    for a, b, h in ((-420, 130, 300), (-300, 90, 430), (-215, 120, 250), (90, 110, 330), (195, 90, 470), (280, 150, 280), (425, 100, 380), (520, 120, 240)): s += tower(x+a, y, b, h, c, d, w, r)
    s += poly(c, (x-40, y), (x-13, y-640), (x+13, y-640), (x+40, y)) + poly(d, (x+6, y-640), (x+13, y-640), (x+40, y), (x+16, y), o='opacity=".6"') + f'<circle cx="{x}" cy="{y-690}" r="66" fill="{c}"/><path d="M{x+10} {y-755}a66 66 0 0 1 0 130a90 90 0 0 0 0-130z" fill="{d}" opacity=".6"/>' + rc(x-66, y-700, 132, 9, w) + rc(x-64, y-682, 128, 7, w, 'opacity=".7"') + rc(x-14, y-800, 28, 50, c) + rc(x-8, y-900, 16, 100, d) + rc(x-5, y-1010, 10, 112, '#ff5a6e') + rc(x-3, y-1060, 6, 52, '#fff')
    return s


def tower(x, y, b, h, c, d, w, r, top=0):
    s = rc(x, y-h, b, h, c) + rc(x+b*.68, y-h, b*.32, h, d, 'opacity=".55"') + rc(x-3, y-h-8, b+6, 9, d)
    n = max(2, int(b // 26)); g = b / n
    for i in range(n):
        for j in range(int(h // 34)):
            if r.random() < .62: s += rc(x+i*g+g*.26, y-h+18+j*34, g*.48, 17, w, f'opacity="{r.choice((1,.85,.6))}"')
    return s


def ben(x, y, c, d, w):  # Big Ben + Parliament
    s = rc(x+60, y-230, 560, 230, c) + ''.join(poly(d, (x+92+j*52, y-20), (x+92+j*52, y-150), (x+106+j*52, y-178), (x+120+j*52, y-150), (x+120+j*52, y-20)) for j in range(10)) + ''.join(rc(x+80+j*52, y-262, 9, 40, c) + poly(c, (x+77+j*52, y-260), (x+84.5+j*52, y-292), (x+92+j*52, y-260)) for j in range(11)) + rc(x+60, y-238, 560, 10, d)
    s += rc(x+430, y-420, 120, 420, c) + rc(x+516, y-420, 34, 420, d, 'opacity=".5"') + ''.join(poly(c, (x+a, y-415), (x+a+10, y-480), (x+a+20, y-415)) for a in (424, 536)) + ''.join(rc(x+450+j*32, y-380, 14, 110, w) for j in range(3))
    s += rc(x-75, y-700, 150, 700, c) + rc(x+34, y-700, 41, 700, d, 'opacity=".5"') + ''.join(rc(x-54+j*38, y-520+q, 14, 150, d) for j in range(4) for q in (0, 190, 370)) + rc(x-86, y-712, 172, 16, d) + rc(x-86, y-556, 172, 14, d)
    s += f'<circle cx="{x}" cy="{y-630}" r="60" fill="{d}"/><circle cx="{x}" cy="{y-630}" r="52" fill="{w}"/>' + ''.join(f'<path d="M{x} {y-677}v11" stroke="{d}" stroke-width="5" transform="rotate({q*30} {x} {y-630})"/>' for q in range(12)) + f'<path d="M{x} {y-630}L{x-20} {y-652}M{x} {y-630}L{x+26} {y-662}" stroke="{d}" stroke-width="7" stroke-linecap="round"/><circle cx="{x}" cy="{y-630}" r="6" fill="{d}"/>'
    s += rc(x-68, y-778, 136, 66, c) + ''.join(poly(d, (x-58+j*32, y-716), (x-58+j*32, y-752), (x-48+j*32, y-768), (x-38+j*32, y-752), (x-38+j*32, y-716)) for j in range(4)) + poly(d, (x-78, y-778), (x-34, y-868), (x+34, y-868), (x+78, y-778)) + rc(x-28, y-900, 56, 34, c) + poly(d, (x-34, y-900), (x, y-1010), (x+34, y-900)) + rc(x-3, y-1046, 6, 42, d)
    return s


def bridge(x, y, c, d, w):  # Tower Bridge
    s = f'<path d="M{x-780} {y-150}Q{x-520} {y-150} {x-235} {y-420}M{x+780} {y-150}Q{x+520} {y-150} {x+235} {y-420}" fill="none" stroke="#dff6ff" stroke-width="15"/>' + ''.join(f'<path d="M{x+q*(270+k*62):.0f} {y-150}V{y-150-245*(1-k/7.6)**1.75:.0f}" stroke="#dff6ff" stroke-width="6"/>' for q in (-1, 1) for k in range(7))
    s += rc(x-800, y-150, 1600, 30, d) + rc(x-800, y-156, 1600, 9, '#dff6ff') + rc(x-150, y-440, 300, 26, '#dff6ff') + rc(x-150, y-392, 300, 14, '#dff6ff') + ''.join(f'<path d="M{x-145+j*42} {y-392}l21-24l21 24" fill="none" stroke="#dff6ff" stroke-width="5"/>' for j in range(7))
    for a in (x-235, x+125):
        s += rc(a-26, y-120, 162, 220, d) + rc(a, y-500, 110, 380, c) + rc(a+72, y-500, 38, 380, d, 'opacity=".5"') + ''.join(poly(w, (a+18+j*46, y-r_), (a+18+j*46, y-r_-52), (a+31+j*46, y-r_-68), (a+44+j*46, y-r_-52), (a+44+j*46, y-r_)) for j in range(2) for r_ in (390, 290, 190)) + rc(a-8, y-508, 126, 14, d) + rc(a-8, y-372, 126, 9, d) + rc(a-8, y-272, 126, 9, d)
        s += poly(d, (a+4, y-506), (a+40, y-640), (a+70, y-640), (a+106, y-506)) + rc(a+52, y-680, 6, 44, w) + ''.join(rc(a+k, y-540, 18, 60, c) + poly(d, (a+k-3, y-540), (a+k+9, y-596), (a+k+21, y-540)) for k in (-10, 102))
    return s


def london(x, y, c, d, w):  # London Eye + Shard
    r = random.Random(8); s = ''
    for a, b, h in ((330, 120, 260), (455, 90, 380), (550, 130, 300), (-520, 120, 280), (-400, 100, 210)): s += tower(x+a, y, b, h, c, d, w, r)
    s += poly(c, (x+150, y), (x+232, y-820), (x+244, y-760), (x+252, y-850), (x+340, y)) + poly(d, (x+252, y-850), (x+340, y), (x+262, y), o='opacity=".55"') + ''.join(rc(x+246-(k*.092+6), y-790+k, (k*.092+6)*1.05, 7, w, f'opacity="{.35+.5*((k//44)%3==0)}"') for k in range(60, 780, 44))
    cx, cy, R = x-150, y-370, 300
    s += f'<g stroke="{w}" fill="none"><circle cx="{cx}" cy="{cy}" r="{R}" stroke-width="13"/><circle cx="{cx}" cy="{cy}" r="{R-24}" stroke-width="4"/>' + ''.join(f'<path d="M{cx} {cy}L{cx+R*math.cos(k*math.pi/12):.0f} {cy+R*math.sin(k*math.pi/12):.0f}" stroke-width="2.5" opacity=".8"/>' for k in range(24)) + '</g>' + ''.join(f'<circle cx="{cx+(R+17)*math.cos(k*math.pi/12):.0f}" cy="{cy+(R+17)*math.sin(k*math.pi/12):.0f}" r="14" fill="{"#ff5a9e" if k%2 else "#fff"}"/>' for k in range(24)) + f'<path d="M{cx} {cy}L{cx-130} {y}M{cx} {cy}L{cx+130} {y}" stroke="{w}" stroke-width="16"/><circle cx="{cx}" cy="{cy}" r="22" fill="#fff"/>'
    return s


def capitol(x, y, c, d, w):  # US Capitol
    s = rc(x-520, y-190, 1040, 190, c) + ''.join(rc(x-500+j*46, y-150, 16, 110, d, 'opacity=".55"') for j in range(22)) + rc(x-532, y-206, 1064, 18, d) + rc(x-540, y-22, 1080, 22, d)
    s += rc(x-190, y-250, 380, 250, c) + poly(c, (x-210, y-250), (x, y-322), (x+210, y-250)) + poly(d, (x-150, y-262), (x, y-306), (x+150, y-262), o='opacity=".5"') + ''.join(rc(x-170+j*46, y-232, 24, 200, c) + rc(x-170+j*46+24, y-232, 18, 200, d, 'opacity=".6"') for j in range(8)) + rc(x-206, y-248, 412, 14, d)
    s += rc(x-150, y-360, 300, 60, c) + rc(x-134, y-480, 268, 126, c) + ''.join(rc(x-122+j*28, y-468, 12, 100, d, 'opacity=".65"') for j in range(9)) + rc(x-158, y-372, 316, 13, d) + rc(x-146, y-492, 292, 14, d) + rc(x-118, y-530, 236, 40, c)
    s += f'<path d="M{x-116} {y-528}C{x-112} {y-640} {x-60} {y-700} {x} {y-706}C{x+60} {y-700} {x+112} {y-640} {x+116} {y-528}Z" fill="{c}"/><path d="M{x+30} {y-528}C{x+40} {y-640} {x+24} {y-690} {x} {y-706}C{x+60} {y-700} {x+112} {y-640} {x+116} {y-528}Z" fill="{d}" opacity=".45"/>' + ''.join(f'<path d="M{x+k} {y-530}Q{x+k*.95} {y-640} {x+k*.2} {y-700}" fill="none" stroke="{d}" stroke-width="4" opacity=".6"/>' for k in (-78, -40, 0, 40, 78))
    s += rc(x-28, y-770, 56, 68, c) + ''.join(rc(x-21+j*16, y-762, 7, 52, d) for j in range(3)) + rc(x-36, y-778, 72, 11, d) + f'<path d="M{x-20} {y-778}q20-40 40 0z" fill="{c}"/><path d="M{x-9} {y-790}l3-50a9 9 0 1 1 12 0l3 50z" fill="{d}"/>'
    s += f'<path d="M{x-330} {y-206}v-150" stroke="{d}" stroke-width="7"/>' + usflag(x-327, y-356, 130)
    return s


def usflag(x, y, w):
    h = w * .58
    return ''.join(rc(x, y+k*h/7, w, h/7, '#e0243b' if k % 2 == 0 else '#fff') for k in range(7)) + rc(x, y, w*.44, h*4/7, '#1d3f94') + ''.join(f'<circle cx="{x+w*(.07+.1*i):.1f}" cy="{y+h*(.09+.13*j):.1f}" r="{w*.017:.1f}" fill="#fff"/>' for i in range(4) for j in range(4))


def golden(x, y, c, d, w):  # Golden Gate
    c, d = '#e8532c', '#a5301a'; s = ''
    T = (x-330, x+330); top = y-760; dk = y-190
    q = lambda a, b, lo: f'M{a} {top+14}Q{(a+b)/2} {lo} {b} {top+14}'
    s += f'<path d="{q(T[0], T[1], dk+360)}M{T[0]} {top+14}Q{T[0]-250} {dk-60} {x-900} {dk-20}M{T[1]} {top+14}Q{T[1]+250} {dk-60} {x+900} {dk-20}" fill="none" stroke="{c}" stroke-width="13"/>'
    for k in range(1, 16):
        t = k/16; yy = (1-t)**2*(top+14)+2*t*(1-t)*(dk+360)+t*t*(top+14); xx = T[0]+t*660
        if yy < dk: s += f'<path d="M{xx:.0f} {yy:.0f}V{dk}" stroke="{c}" stroke-width="4"/>'
    for sg, t0 in ((-1, T[0]), (1, T[1])):
        for k in range(1, 12):
            t = k/12; yy = (1-t)**2*(top+14)+2*t*(1-t)*(dk-60)+t*t*(dk-20); xx = (1-t)**2*t0+2*t*(1-t)*(t0+sg*250)+t*t*(x+sg*900)
            s += f'<path d="M{xx:.0f} {yy:.0f}V{dk}" stroke="{c}" stroke-width="4"/>'
    s += rc(x-920, dk, 1840, 26, c) + rc(x-920, dk+26, 1840, 16, d) + ''.join(f'<path d="M{x-900+j*60} {dk+42}l30 26l30-26" stroke="{d}" stroke-width="6" fill="none"/>' for j in range(30))
    for a in T:
        for k in (-46, 20): s += rc(a+k, top, 26, y-top, c) + rc(a+k+17, top, 9, y-top, d)
        s += ''.join(rc(a-46, top+q_, 92, 40-q_*.02, c) + rc(a-46, top+q_+30, 92, 9, d) for q_ in (6, 150, 300, 440)) + rc(a-70, y-60, 140, 200, d)
    return s


def york(x, y, c, d, w):  # New York
    r = random.Random(11); s = ''
    for a, b, h in ((-560, 120, 330), (-430, 90, 520), (-330, 130, 380), (130, 120, 420), (260, 90, 610), (360, 140, 340), (510, 110, 480), (630, 120, 300)): s += tower(x+a, y, b, h, c, d, w, r)
    for b, h0, h1 in ((210, 0, 400), (170, 400, 620), (126, 620, 760), (80, 760, 820), (48, 820, 870)): s += tower(x-60-b/2, y-h0, b, h1-h0, c, d, w, r)
    s += poly(d, (x-72, y-878), (x-62, y-960), (x-58, y-960), (x-48, y-878)) + rc(x-63, y-1040, 6, 84, '#fff')
    s += poly(c, (x+295, y-610), (x+305, y-740), (x+315, y-610))
    return s


def mirror(s, y, op): return f'<g transform="translate(0 {2*y}) scale(1 -1)" opacity="{op}">{s}</g>'


def delal(x, y, c, d, w):  # Pira Delal (Zaxo)
    top = lambda a: y - 205 - 265 * math.exp(-(a / 330) ** 2) 
    xs = range(-1100, 1101, 20); s = ''
    arc = lambda a, r_, h: f'M{x+a-r_} {y+30}V{y-h+r_}A{r_} {r_} 0 0 1 {x+a+r_} {y-h+r_}V{y+30}Z'
    holes = arc(0, 235, 372) + arc(-400, 98, 182) + arc(400, 98, 182) + arc(-640, 70, 142) + arc(640, 70, 142) + arc(-830, 52, 118) + arc(830, 52, 118)
    body = 'M' + 'L'.join(f'{x+a} {top(a):.0f}' for a in xs) + f'L{x+1100} {y+30}L{x-1100} {y+30}Z'
    r = random.Random(3); st = ''
    for k in range(230):
        a = r.uniform(-920, 900); b = r.uniform(top(a) + 26, y + 10); st += f'<rect x="{x+a:.0f}" y="{b:.0f}" width="{r.uniform(22,52):.0f}" height="{r.uniform(11,17):.0f}" rx="3" fill="{d}" opacity="{r.uniform(.12,.34):.2f}"/>'
    s = f'<clipPath id="dlc"><path clip-rule="evenodd" d="{body}{holes}"/></clipPath><g clip-path="url(#dlc)"><path d="{body}" fill="{c}"/>{st}' + ''.join(f'<circle cx="{x+a}" cy="{y-h+q}" r="{q+15}" fill="none" stroke="{d}" stroke-width="22" stroke-dasharray="15 5" opacity=".55"/>' for a, q, h in ((0, 235, 372), (-400, 98, 182), (400, 98, 182), (-640, 70, 142), (640, 70, 142))) + f'<rect x="{x-1100}" y="{y-60}" width="2200" height="90" fill="{d}" opacity=".28"/></g>'
    s += '<path d="M' + 'L'.join(f'{x+a} {top(a)-3:.0f}' for a in xs) + f'" fill="none" stroke="{w}" stroke-width="15" stroke-linejoin="round"/>' + '<path d="M' + 'L'.join(f'{x+a} {top(a)+12:.0f}' for a in xs) + f'" fill="none" stroke="{d}" stroke-width="8" opacity=".6"/>'
    return s


def kflag(x, y, w):
    h = w * .62
    return ''.join(rc(x, y + k * h / 3, w, h / 3 + .6, q) for k, q in enumerate(('#ee2324', '#fff', '#278e43'))) + ''.join(f'<path d="M{x+w/2:.1f} {y+h/2:.1f}l{w*.17*math.cos(a):.1f} {w*.17*math.sin(a):.1f}" stroke="#ffb81c" stroke-width="{w*.028:.1f}"/>' for a in (k * 2 * math.pi / 21 for k in range(21))) + f'<circle cx="{x+w/2}" cy="{y+h/2}" r="{w*.1:.1f}" fill="#ffb81c"/>'


def kela(x, y, c, d, w):  # Kela Hewlêrê
    r = random.Random(21); s = f'<path d="M{x-800} {y+20}C{x-700} {y-60} {x-640} {y-200} {x-560} {y-262}H{x+560}C{x+640} {y-200} {x+700} {y-60} {x+800} {y+20}Z" fill="url(#hil)"/>'
    s += ''.join(f'<path d="M{x+a} {y-250}q{b} 120 {b*2.1:.0f} 250" stroke="{d}" stroke-width="5" fill="none" opacity=".16"/>' for a, b in ((-430, -60), (-250, -32), (-90, -10), (90, 12), (270, 34), (440, 62)))
    a = -590
    while a < 570:
        b = r.choice((92, 108, 124, 140)); h = r.choice((150, 172, 190, 212)); b = min(b, 592 - a); f_ = r.choice((c, c, '#e9b98a', '#d99b6c'))
        s += rc(x+a, y-250-h, b, h+6, f_) + rc(x+a+b-14, y-250-h, 14, h+6, d, 'opacity=".28"') + rc(x+a-3, y-250-h-9, b+6, 10, d, 'opacity=".75"')
        n = max(1, int(b // 38)); g_ = b / n
        for i in range(n):
            for j in range(int((h - 40) // 62)):
                X = x+a+i*g_+g_/2; Y = y-250-h+30+j*62; s += f'<path d="M{X-9:.0f} {Y+34:.0f}v-24a9 9 0 0 1 18 0v24z" fill="{w if r.random()<.55 else d}" opacity=".9"/>'
        a += b
    s += rc(x-105, y-500, 210, 262, c) + rc(x-118, y-514, 236, 18, d) + ''.join(rc(x-112+k*33, y-532, 20, 20, c) for k in range(7)) + f'<path d="M{x-58} {y-238}v-150a58 58 0 0 1 116 0v150z" fill="{d}"/><path d="M{x-42} {y-238}v-144a42 42 0 0 1 84 0v144z" fill="#3a1220"/><path d="M{x-42} {y-300}h84v62h-84z" fill="{w}" opacity=".35"/>' + rc(x-80, y-474, 160, 12, d, 'opacity=".5"')
    s += f'<path d="M{x-424} {y-430}v-170h7v170z" fill="{d}"/>' + kflag(x-417, y-600, 128)
    s += f'<path d="M{x-46} {y-240}C{x-60} {y-150} {x-150} {y-60} {x-210} {y+20}H{x-60}C{x-10} {y-60} {x+36} {y-150} {x+46} {y-240}Z" fill="{w}" opacity=".55"/>'
    return s


def amedi(x, y, c, d, w):  # Amêdî: باژێڕێ ل سەر چیای
    r = random.Random(12); s = f'<path d="M{x-860} {y+30}C{x-760} {y-60} {x-700} {y-120} {x-640} {y-300}L{x-600} {y-392}L{x+590} {y-392}L{x+640} {y-290}C{x+700} {y-120} {x+780} {y-50} {x+880} {y+30}Z" fill="{d}"/>'
    s += ''.join(rc(x+a, y-392, 23, r.uniform(120, 235), 'url(#clf)', f'opacity="{r.uniform(.35, 1):.2f}"') for a in range(-598, 588, 22)) + rc(x-600, y-394, 1190, 9, w, 'opacity=".35"')
    for row, (yy, n, hh) in enumerate(((y-385, 12, 150), (y-372, 14, 105))):
        a = -575 + row * 22
        while a < 520:
            b = r.choice((64, 78, 92)); h = hh * r.uniform(.62, 1); f_ = ('#2b6a99', '#3a7fae')[row] if r.random() < .5 else ('#245a86', '#326f9c')[row]
            s += rc(x+a, yy-h, b, h, f_) + rc(x+a-3, yy-h-6, b+6, 8, d)
            for i in range(int(b // 26)):
                for j in range(int(h // 40)):
                    if r.random() < .7: s += rc(x+a+8+i*26, yy-h+14+j*36, 12, 17, w, f'opacity="{r.choice((1,.85,.6))}"')
            a += b + r.choice((2, 2, 14))
    s += rc(x-430, y-690, 46, 310, '#4f93bd') + rc(x-400, y-690, 16, 310, d, 'opacity=".45"') + ''.join(f'<path d="M{x-430} {y-660+k*48}h46" stroke="{d}" stroke-width="5" opacity=".55"/>' for k in range(6)) + rc(x-440, y-706, 66, 18, w) + rc(x-424, y-748, 34, 44, '#4f93bd') + f'<path d="M{x-428} {y-748}q21-54 42 0z" fill="{w}"/>'
    s += f'<path d="M{x-520} {y+30}C{x-420} {y-60} {x-560} {y-120} {x-440} {y-200}S{x-300} {y-280} {x-330} {y-380}" fill="none" stroke="{w}" stroke-width="8" stroke-dasharray="3 20" stroke-linecap="round" opacity=".9"/>'
    return s


BAU = {('de', 'A1'): (tor, 470, '#ffe9b8', '#b5702f', '#7a2d1c', .95), ('de', 'A2'): (dom, 330, '#2f5c8f', '#173a66', '#ffe9a0', .92), ('de', 'B1'): (berlin, 330, '#5b2f9e', '#2b1160', '#ffd86b', 1),
       ('uk', 'A1'): (ben, 270, '#f3c27a', '#9c5424', '#fff6d8', .95), ('uk', 'A2'): (bridge, 700, '#dcd3bd', '#5a6f8d', '#24476f', .92), ('uk', 'B1'): (london, 560, '#5b2f9e', '#2b1160', '#ffd86b', .92),
       ('us', 'A1'): (capitol, 500, '#fff3dc', '#c39063', '#7a2d1c', .84), ('us', 'A2'): (golden, 790, '', '', '', .82), ('us', 'B1'): (york, 330, '#5b2f9e', '#2b1160', '#ffd86b', 1.02)}
for _k in ('de', 'uk', 'us'):
    BAU[(_k, 'A1.5')] = (delal, 760, '#e8cf9a', '#8a6a3c', '#fff3cf', .92); BAU[(_k, 'A2.5')] = (kela, 590, '#f4cfa0', '#8d4a3f', '#fff0c4', .8); BAU[(_k, 'B1.5')] = (amedi, 640, '#2f6c98', '#0c2a4d', '#ffd86b', .84)


def flag(k, x, y, r):
    """ئالایەکا گرۆڤر"""
    if k == 'de': f = ''.join(rc(x-r, y-r+i*2*r/3, 2*r, 2*r/3+1, q) for i, q in enumerate(('#111', '#e0121b', '#ffce00')))
    elif k == 'uk': f = rc(x-r, y-r, 2*r, 2*r, '#0b2a7a') + f'<path d="M{x-r} {y-r}L{x+r} {y+r}M{x+r} {y-r}L{x-r} {y+r}" stroke="#fff" stroke-width="{r*.42}"/><path d="M{x-r} {y-r}L{x+r} {y+r}M{x+r} {y-r}L{x-r} {y+r}" stroke="#d3122f" stroke-width="{r*.15}"/><path d="M{x} {y-r}V{y+r}M{x-r} {y}H{x+r}" stroke="#fff" stroke-width="{r*.62}"/><path d="M{x} {y-r}V{y+r}M{x-r} {y}H{x+r}" stroke="#d3122f" stroke-width="{r*.36}"/>'
    else: f = usflag(x-r, y-r, 2*r/.58)
    return f'<clipPath id="fl"><circle cx="{x}" cy="{y}" r="{r}"/></clipPath><g clip-path="url(#fl)">{f}</g><circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="#fff" stroke-width="7"/>'


def logo(x, y, s, rim='#ffd25c'):
    """لۆگویێ ئەپی (ASP، رۆژ و پەرتووکا ئالایێ) ب ڤێکتەر: x,y = گۆشە، s = مەزناهی"""
    d = open(H + 'asp.path').read(); k = s / 512; r_ = 114
    pts = []
    for i in range(21):
        a = -math.pi/2 + (i-10) * 2*math.pi/21; b = math.pi/21
        pts += [(256+110*math.cos(a), 282+110*math.sin(a)), (256+66*math.cos(a+b), 282+66*math.sin(a+b))]
    sun = 'M' + 'L'.join(f'{u:.1f} {v:.1f}' for u, v in pts) + 'Z'
    top = 'M95 272Q175 248 256 280Q337 248 417 272'
    bk = lambda y0, y1, f: f'<path fill="{f}" d="M95 {y0}{"Q175 "+str(y0-24)+" 256 "+str(y0+8)+"Q337 "+str(y0-24)+" 417 "+str(y0) if y0==272 else "H417"}V{y1}H95Z"/>'
    return f'''<g transform="translate({x} {y}) scale({k:.4f})"><rect x="-9" y="-9" width="530" height="530" rx="{r_+9}" fill="url(#rim)"/><rect width="512" height="512" rx="{r_}" fill="url(#ic)"/><rect x="5" y="5" width="502" height="502" rx="{r_-5}" fill="none" stroke="#fff" stroke-opacity=".12" stroke-width="3"/>
<g transform="translate(116.5 45) scale(.704)"><path d="{d}" transform="translate(0 5)" fill="#000" opacity=".35"/><path d="{d}" fill="url(#gold)" stroke="#8a4d06" stroke-width="2.2"/></g>
<path d="{sun}" fill="url(#sung)"/><circle cx="256" cy="282" r="50" fill="#14242e"/><circle cx="256" cy="282" r="47" fill="url(#gold2)"/>
<g><path d="M95 400Q175 378 256 410Q337 378 417 400V411Q337 390 256 421Q175 390 95 411Z" fill="#f4ead2"/><clipPath id="bkc"><path d="{top}V400Q337 379 256 410Q175 379 95 400Z"/></clipPath><g clip-path="url(#bkc)">{rc(90,240,332,66,'#ee2324')}{rc(90,305,332,45,'#fff')}{rc(90,349,332,70,'#278e43')}<path d="M256 270h26v150h-26z" fill="#000" opacity=".07"/></g><path d="M256 280V420" stroke="#000" stroke-opacity=".35" stroke-width="2.4"/></g></g>'''


def stufen(lv, y, p):
    """پێنگاڤێن ئاستان: یێ نوکە دبریسکیت"""
    s = ''; xs = [270, 680, 1080, 1480]; n = STUFEN.index(lv); a0 = min(max(n - 1, 0), 2); ST = STUFEN[a0:a0 + 4]; n -= a0
    s += '<path d="' + ''.join(f'M{xs[i]+(200 if i==n else 138)} {y-18*i-8}L{xs[i+1]-(196 if i+1==n else 134)} {y-18*i-14}' for i in range(3)) + '" stroke="#fff" stroke-opacity=".55" stroke-width="7" stroke-dasharray="4 22" stroke-linecap="round" fill="none"/>'
    for i, (t, x) in enumerate(zip(ST, xs)):
        yy = y - 18 * i
        if i == n:
            s += f'<ellipse cx="{x}" cy="{yy}" rx="330" ry="250" fill="url(#glow)"/><rect x="{x-182}" y="{yy-114}" width="364" height="228" rx="66" fill="{p["ink"]}" opacity=".35" transform="translate(0 14)"/><rect x="{x-182}" y="{yy-114}" width="364" height="228" rx="66" fill="url(#lit)" stroke="#fff" stroke-width="9"/><path d="M{x-150} {yy-60}q0-36 40-36h220q40 0 40 36q-150 34-300 0z" fill="#fff" opacity=".4"/><text x="{x}" y="{yy+57}" text-anchor="middle" font-family="Rb" font-weight="900" font-size="{164 if len(t)<3 else 150}" letter-spacing="{0 if len(t)<3 else -5}" fill="{p["ink"]}">{t}</text>'
        else: s += f'<rect x="{x-120}" y="{yy-72}" width="240" height="144" rx="44" fill="{p["ink"]}" fill-opacity=".62" stroke="#fff" stroke-opacity=".6" stroke-width="5"/><text x="{x}" y="{yy+34}" text-anchor="middle" font-family="Rb" font-weight="900" font-size="{96 if len(t)<3 else 88}" fill="#fff" fill-opacity=".72">{t}</text>'
    return s


def svg(lang, lv, ed, slogan, pills):
    st = lv; lv = SZ.get(lv, lv); half = st != lv
    p = P[st]; key = 'de' if lang == 'de' else ed; r = random.Random(st); cx, cy = 880, 1215; hz = 2010
    o = f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 {W} {HH}" style="position:absolute;inset:0;width:100%;height:100%;direction:ltr"><defs>' + lin('sky', p['sky'][0], p['sky'][1], p['sky'][2]) + rad('halo', p['ray'], .95, .35) + rad('glow', '#ffe9a0', .85, .4) + lin('lit', '#fff6c9', '#ffd24a', '#f5a30c') + lin('gold', '#ffe58c', '#ffc72e', '#d8930c') + lin('gold2', '#ffe37a', '#ffc02a') + lin('rim', '#fff0b0', '#f2b12c', '#b8730d', '#ffe08a', x2=1) + lin('ic', '#1a3748', '#0e1c26') + '<radialGradient id="sung" gradientUnits="userSpaceOnUse" cx="256" cy="282" r="110"><stop offset=".55" stop-color="#ea9200"/><stop offset=".72" stop-color="#fdb515"/><stop offset="1" stop-color="#ffe27c"/></radialGradient>' + lin('g1', p['g'][0], p['g'][1]) + lin('g2', p['g'][1], p['g'][2]) + '<linearGradient id="dk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".55"/></linearGradient>' + (lin('wat', '#a8ecd2', '#2fae9a', '#075c57') if half else lin('wat', '#8fe3ee', '#1f9fc4', '#08537f')) + '<linearGradient id="clf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4d93bf"/><stop offset="1" stop-color="#2f6c98" stop-opacity="0"/></linearGradient>' + lin('hil', '#c98f5a', '#7d5132', '#4a3a22') + '</defs>'
    o += f'<rect width="{W}" height="{hz+60}" fill="url(#sky)"/>'
    if lv == 'B1':
        o += ''.join(f'<circle cx="{r.uniform(0,W):.0f}" cy="{r.uniform(0,1500)**1.0:.0f}" r="{r.choice((2,2.5,3,4,6))}" fill="#fff" opacity="{r.uniform(.35,1):.2f}"/>' for _ in range(170))
        o += ''.join(f'<path d="M{x} {y-s_}Q{x} {y} {x+s_} {y}Q{x} {y} {x} {y+s_}Q{x} {y} {x-s_} {y}Q{x} {y} {x} {y-s_}Z" fill="#fff"/>' for x, y, s_ in ((190, 960, 34), (1610, 1220, 42), (1420, 640, 22), (330, 1130, 24), (120, 1300, 18)))
        for q, (c_, w_, op) in enumerate((('#39e6c3', 120, .22), ('#7ef0ff', 70, .2), ('#ff8ae2', 90, .22))): o += f'<path d="M-60 {1240+q*70}C360 {980+q*90} 620 {1460+q*20} 1020 {1180+q*60}S1620 {1080+q*40} 1840 {900+q*110}" fill="none" stroke="{c_}" stroke-width="{w_}" opacity="{op}"/>'
        o += f'<circle cx="1500" cy="1010" r="210" fill="url(#halo)" opacity=".5"/><path d="M1540 920a96 96 0 1 0 62 128a78 78 0 0 1-62-128z" fill="#fff4cf"/>'
    rays = ''.join(f'<path d="M{cx} {cy}L{cx+2600*math.cos(a-.062):.0f} {cy+2600*math.sin(a-.062):.0f}L{cx+2600*math.cos(a+.062):.0f} {cy+2600*math.sin(a+.062):.0f}Z"/>' for a in (-math.pi/2 + k*2*math.pi/21 for k in range(21)))
    o += f'<clipPath id="skc"><rect width="{W}" height="{hz}"/></clipPath><g clip-path="url(#skc)"><g fill="{p["ray"]}" opacity="{dict(A1=.17,A2=.13,B1=.07)[lv]}">{rays}</g><circle cx="{cx}" cy="{cy}" r="900" fill="url(#halo)" opacity="{dict(A1=.85,A2=.6,B1=.55)[lv]}"/></g>'
    if lv in ('A1', 'A2'):
        def cloud(x, y, s_, op): return f'<g transform="translate({x} {y}) scale({s_})" fill="#fff" opacity="{op}"><path d="M0 0c-40 0-60-50-20-70c0-60 80-80 110-36c40-50 130-30 134 30c60-6 80 76 16 76z"/></g>'
        o += ''.join(cloud(*q) for q in (((40, 1010, 1.0, .4), (1340, 1000, 1.15, .4), (1490, 1330, .8, .4)) if lv == 'A1' else ((-110, 980, 1.05, .92), (1300, 930, 1.0, .92), (1500, 1400, .95, .85))))
        birds = ((1330, 1230, 1), (1420, 1290, .7), (1290, 1330, .8)) if lv == 'A1' else ()
        o += ''.join(f'<path d="M{x} {y}q{26*q}-{26*q} {44*q} 0q{18*q}-{26*q} {44*q} 0" fill="none" stroke="{p["ink"]}" stroke-width="{8*q}" stroke-linecap="round"/>' for x, y, q in birds)
    if lv == 'A2' and not half:  # بالۆنێن هەوایی ب رەنگێن کوردستانێ
        for x, y, s_, c1, c2 in ((255, 1090, 1.05, '#ee2324', '#fff'), (1500, 1160, .85, '#ffb81c', '#fff')):
            o += f'<g transform="translate({x} {y}) scale({s_})"><path d="M0-130C95-130 120-55 105 0C92 46 45 88 22 118H-22C-45 88-92 46-105 0C-120-55-95-130 0-130Z" fill="{c1}"/><path d="M0-130C45-130 56-55 50 0C44 46 20 88 10 118H-10C-20 88-44 46-50 0C-56-55-45-130 0-130Z" fill="{c2}"/><path d="M0-130C16-130 20-55 18 0C16 46 7 88 4 118H-4C-7 88-16 46-18 0C-20-55-16-130 0-130Z" fill="{"#278e43" if c1=="#ee2324" else c1}"/><path d="M-20 118L-13 150M20 118L13 150" stroke="#5b3a1a" stroke-width="4"/><rect x="-18" y="150" width="36" height="28" rx="5" fill="#8a5a2a"/></g>'
    sn = {'A1': '#ffe6c2', 'A2': '#ffffff', 'B1': '#f2d3ff', 'A2.5': '#ffe3dc', 'B1.5': '#dff4ff'}.get(st, '#ffffff')
    o += ridge(hz-40, 560, 4, st+'x', p['m'][0], sn) + ridge(hz+10, 400, 5, st+'y', p['m'][1], sn if lv != 'A1' else None)
    f, bx, c, d, w, bs = BAU[(key, st)]; ff = f; f = lambda x, y, *a: f'<g transform="translate({x} {y}) scale({bs})">{ff(0, 0, *a)}</g>'
    if lv == 'A2':
        o += f'<path d="M0 {hz-10}Q220 {hz-90} 460 {hz-14}T{W} {hz-40}V{hz+60}H0Z" fill="url(#g1)"/>'
        o += f'<rect y="{hz+18}" width="{W}" height="{HH-hz}" fill="url(#wat)"/>'
        if half: o += mirror(f(bx, hz+100, c, d, w).replace('dlc', 'dlm'), hz+118, .22) + f(bx, hz+100, c, d, w)
        elif key == 'de': o += f(bx, hz+22, c, d, w) + ''.join(tower(a, hz+22, b, h, q, '#173a66', '#ffe9a0', r) + poly('#c9553a', (a-8, hz+22-h), (a+b/2, hz-40-h), (a+b+8, hz+22-h)) for a, b, h, q in ((40, 92, 190, '#e9b35f'), (140, 84, 230, '#e57f55'), (232, 78, 180, '#f2d38b'), (980, 90, 200, '#e57f55'), (1078, 96, 240, '#f2d38b'), (1182, 84, 190, '#7fb3a0'), (1274, 100, 230, '#e9b35f')))
        else: o += f(bx, hz+90, c, d, w)
        o += ''.join(f'<path d="M{(a:=r.uniform(-60,W-60)):.0f} {(b:=r.uniform(hz+50,HH-60)):.0f}h{r.uniform(60,260)*(b-hz+120)/420:.0f}" stroke="#fff" stroke-width="{3+(b-hz)/70:.1f}" stroke-linecap="round" opacity="{r.uniform(.25,.7):.2f}"/>' for _ in range(46))
        o += f'<g transform="translate(230 2240) scale(.95)"><path d="M-150 0H150L110 62H-112Z" fill="#7a3f1d"/><path d="M-150 0H150L144 12H-144Z" fill="#ffd25c"/><path d="M0-4V-250" stroke="#5b3a1a" stroke-width="9"/><path d="M12-244Q130-150 128-22H12Z" fill="#fff"/><path d="M-10-214Q-106-130-100-22H-10Z" fill="#ffd25c"/><path d="M12-160H100Q117-120 123-90H12Z" fill="#ee2324"/><path d="M12-90H123Q128-56 128-22H12Z" fill="#278e43"/></g>'
        o += f'<path d="M{W} 2180C1500 2190 1290 2260 1140 2330S900 2440 760 {HH}H{W}Z" fill="url(#g1)"/><path d="M{W} 2260C1560 2270 1380 2330 1260 2400S1100 2470 1060 {HH}H{W}Z" fill="url(#g2)"/>'
    else:
        o += f'<path d="M0 {hz-20}Q300 {hz-110} 700 {hz-30}T{W} {hz-70}V{HH}H0Z" fill="url(#g1)"/>'
        gy = hz + 40
        o += f(bx, gy, c, d, w)
        if lv == 'A1':
            o += f'<path d="M0 {gy-14}Q420 {gy-60} 900 {gy+6}T{W} {gy-20}V{HH}H0Z" fill="url(#g1)"/>'
            o += f'<path d="M640 {gy-6}C760 {gy+60} 420 {gy+110} 520 {gy+200}S980 {gy+330} 700 {HH}H1180C1270 {gy+330} 700 {gy+230} 660 {gy+170}S830 {gy+60} 690 {gy-6}Z" fill="#ffe3a3"/>'
            for x, y, s_ in ((60, gy+40, 1.1), (150, gy+80, .8), (1640, gy+20, 1.2), (1540, gy+60, .85), (1190, gy+30, .7)): o += f'<g transform="translate({x} {y}) scale({s_})"><rect x="-8" y="-30" width="16" height="50" fill="#6b3b1c"/><path d="M0-190C50-150 62-60 0-22C-62-60-50-150 0-190Z" fill="#2c6b2a"/><path d="M0-190C50-150 62-60 0-22C26-70 22-140 0-190Z" fill="#1c4c1f"/></g>'
            for _ in range(46):
                x, y = r.uniform(0, 560), r.uniform(gy+190, HH-130); s_ = (y-gy)/330
                if x > 420 and y < gy+260: continue
                o += f'<g transform="translate({x:.0f} {y:.0f}) scale({s_:.2f})"><path d="M0 0v44" stroke="#1d5a24" stroke-width="5"/><circle cx="-9" cy="-4" r="13" fill="#e8202c"/><circle cx="9" cy="-4" r="13" fill="#ff3b3b"/><circle cy="-13" r="13" fill="#ff5a48"/><circle cy="-3" r="6" fill="#33121a"/></g>'
        else:
            o += f'<path d="M0 {gy-10}Q500 {gy-40} 900 {gy}T{W} {gy-16}V{HH}H0Z" fill="url(#g1)"/><path d="M0 {gy+120}Q300 {gy+60} 640 {gy+150}T1240 {gy+190}L{W} {gy+90}V{HH}H0Z" fill="url(#g2)"/>'
            for _ in range(60):
                x, y = r.uniform(0, W), r.uniform(gy+6, gy+110); o += f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r.uniform(3,7):.1f}" fill="#ffd86b" opacity="{r.uniform(.4,1):.2f}"/>'
            for x, y, s_ in ((70, gy+170, 1.5), (190, gy+150, 1.1), (300, gy+185, 1.35), (430, gy+190, .95), (1700, gy+140, 1.4)): o += f'<g transform="translate({x} {y}) scale({s_})" fill="#0e0529"><path d="M0-210L44-120H22L60-50H30L74 30H-74L-30-50H-60L-22-120H-44Z"/><rect x="-9" y="30" width="18" height="36"/></g>'
    o += f'<rect y="{HH-520}" width="{W}" height="520" fill="url(#dk)" opacity="{dict(A1=.6,A2=.8,B1=1)[lv]}"/>'
    # Piko
    from PIL import Image
    pf = H + f'piko_{st.lower()}.webp'; pw, ph = Image.open(pf).size; hh = dict(A1=590, A2=640, B1=600)[lv] if not half else 610; ww = pw*hh/ph; px = dict(A1=1330, A2=1330, B1=1380)[lv]; py = dict(A1=2300, A2=2270, B1=2300)[lv]
    o += (f'<ellipse cx="{px}" cy="{py-8}" rx="{ww*.32:.0f}" ry="26" fill="#000" opacity=".35"/>' if lv != 'A2' else '') + f'<image href="{pf}" xlink:href="{pf}" x="{px-ww/2:.0f}" y="{py-hh}" width="{ww:.0f}" height="{hh}"/>'
    # لۆگۆ
    s_ = 640; o += f'<rect x="{cx-s_/2-6}" y="{cy-s_/2+26}" width="{s_+12}" height="{s_+12}" rx="170" fill="{p["ink"]}" opacity=".38"/>' + logo(cx-s_/2, cy-s_/2, s_)
    o += stufen(st, 706, p)
    # ناڤ
    a, b = ('Deutsch', 'mit ASP') if lang == 'de' else ('English', 'with ASP')
    fs = 214 if lang == 'de' else 206
    t = f'<text x="{cx}" y="300" text-anchor="middle" font-family="Rb" font-weight="900" font-size="{fs}" letter-spacing="-4">{{}}</text>'
    o += f'<g transform="translate(0 9)" fill="{p["ink"]}" opacity=".45">' + t.format(f'{a} {b}') + '</g>' + f'<g fill="#fff">' + t.format(f'{a} <tspan fill="{p["acc"]}">{b}</tspan>') + '</g>'
    o += f'<text x="{cx}" y="445" text-anchor="middle" font-family="Sa" font-weight="700" font-size="{min(92, 3500/len(slogan)):.0f}" fill="#fff" direction="rtl">{slogan}</text>'
    o += '</svg>'
    fl = f'<svg viewBox="0 0 100 100" style="width:8mm;height:8mm;margin:-1.4mm -2.4mm -1.4mm 2mm;vertical-align:middle">{flag(key, 50, 50, 44)}</svg>'
    return o + '<div class="bd">' + ''.join(f'<span>{fl if i == 0 else ""}{t_}</span>' for i, t_ in enumerate(pills)) + '</div>'


def cover(lang, lv, ed, slogan, pills): return f'<div class="full cover c{lv[:2]}{"h" if len(lv)>2 else ""}">{svg(lang, lv, ed, slogan, pills)}</div>'


def back(lv):
    p = P[lv]
    return f'<div class="full back" style="background:linear-gradient({p["sky"][0]},{p["sky"][1]} 62%,{p["sky"][2]} 130%)">'


OEFFNEN = '''<div class="box info oeff"><b class="t">کتێبا خۆ د ئەپی دا ڤەکە</b><b>١.</b> ب کامیرا مۆبایلێ <bdi class="g">QR</bdi> ـا هەر وانەیەکێ سکان بکە. <b>٢.</b> ل «کتێبا من ڤەکە» بدە و ئەو ئیمەیل و پاسۆرد بنڤیسە یێن دەمێ کڕینێ بۆ تە هاتینە دان. <b>٣.</b> ناڤ و دەنگێ خۆ هەلبژێرە، و دەستپێبکە! ئەگەر تە بڤێت، ئەپی دانە سەر شاشا مۆبایلا خۆ، دێ ساناهیتر بیت.</div>'''
CSS = '''.back .g,.back b{color:#fff!important}.how.eng{margin:1.4mm 0}.how.eng div{padding:2mm 3mm;line-height:1.5}.how.eng img{height:12.5mm}.oeff b:not(.t){color:#1E63D0;font-family:Sa;margin-right:1mm}.cover{background:#111;color:#fff}.cover .bd{position:absolute;bottom:8mm;left:0;right:0;display:flex;justify-content:center;gap:3.4mm;direction:rtl}.cover .bd span{display:flex;align-items:center;background:#00000085;border:.5mm solid #FFD25C;border-radius:9mm;padding:1.6mm 5mm;font:700 12.5pt/1.5 Sa;color:#fff}'''
if __name__ == '__main__':
    import sys
    sys.path.insert(0, H + '..')
    from css import css
    from playwright.sync_api import sync_playwright
    out = sys.argv[1]
    with sync_playwright() as q:
        b = q.chromium.launch(channel='chrome', args=['--no-sandbox', '--allow-file-access-from-files']); pg = b.new_page(viewport=dict(width=665, height=945), device_scale_factor=float(sys.argv[2]) if len(sys.argv) > 2 else 1.4)
        for lang, lv, ed in [(l, v, e) for v in (sys.argv[3].split(',') if len(sys.argv) > 3 else STUFEN) for l, e in (('de', 'de'), ('en', 'uk'), ('en', 'us'))]:
            z = 'ئەلمانی' if lang == 'de' else 'ئینگلیزی'
            ed_ = {'de': 'ئەلمانی', 'uk': 'بریتانی', 'us': 'ئەمریکی'}[ed]
            open('/tmp/cov.html', 'w').write(f'<meta charset="utf-8"><style>{css()}{CSS}body{{margin:0}}</style>' + cover(lang, lv, ed, f'{z} ب کوردییا بادینی', [ed_, 'وانە ١–٢٠' if len(lv) < 3 else 'وانە ٢١–٤٠', 'دەنگ و راهێنان د ئەپی دا']))
            pg.goto('file:///tmp/cov.html'); pg.evaluate('document.fonts.ready'); pg.wait_for_timeout(200); pg.locator('.cover').screenshot(path=f'{out}/c_{ed}_{lv.lower()}.png')
        b.close()
