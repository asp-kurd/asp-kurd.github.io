"""↔️ لاتینی د ناڤ رستا کوردی دا: پارچەکرن دا رێزا راست بۆ چەپ دروست بمینیت (PDF و ئەپ)"""
import re
_lab=re.compile(r'(\x01?[+\-–]?[^\W\d_][\w\-/ ]{0,21}\x01?)(: )(?=[„(\x01]*(?:[A-ZÄÖÜ]|der |die |das |ein ))')
def cuts(s):
    """پارچەیا لاتینی ل جهێ کەوانەیا بێ جووت و «پەیڤ: نموونە» دابەش بکە ➔ رێزا راست بۆ چەپ دروست دمینیت"""
    m=re.match(r'(\x01?\([^()]*\)\x01?)( ➔ )(?=\S)',s) or re.match(r'(.*?\w)(\.\x01? )(?=\d{4} = )',s)
    if m: return [m[1],m[2],*cuts(s[m.end():])]
    m=_lab.match(s)
    if m: return [m[1],': ',*cuts(s[m.end():])]
    if s.count('\x01')%2:
        m=re.match(r'([^\x01]{1,30}\x01)(: )(?=\S)',s) or re.match(r'([^\x01:]{1,30})(: )(?=\x01)',s)
        if m: return [m[1],m[2],*cuts(s[m.end():])]
    m=re.match(r'([a-z]{1,3})(\. )(?=[a-z])',s)
    if m: return [m[1],m[2],*cuts(s[m.end():])]
    m=re.search(r'(?<=[\w\x01])(\.\x01? )(?=\x01?[a-zäöüß]+\x01?$)',s)   # «… worden. geworden»
    if m: return [*cuts(s[:m.start()]),m[1],s[m.end():]]
    op=[]
    for i,c in enumerate(s):
        if c=='(': op.append(i)
        elif c==')':
            if op: op.pop()
            else:
                k=re.match(r'\)(?:\x01)?[:.,]? ?(?:[➔=] ?)?',s[i:]).end()
                return [s[:i],s[i:i+k],*(cuts(s[i+k:]) if s[i+k:] else [])] if s[i+k:].strip('\x01 .') else [s[:i],s[i:]]
    if op and op[0]>0: return [s[:op[0]].rstrip(' '),s[len(s[:op[0]].rstrip(' ')):op[0]+1],*cuts(s[op[0]+1:])]
    return [s]
