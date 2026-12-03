import os
from PIL import Image, ImageDraw, ImageFont
S = 2  # supersampling para ficar nítido
FD = os.environ.get("FONT_DIR", "/usr/share/fonts/truetype/dejavu/")  # pasta das fontes DejaVu
OUT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))  # docs/img
def F(size, bold=False, mono=False, italic=False):
    name = "DejaVuSansMono" if mono else "DejaVuSans"
    if bold: name += "-Bold"
    elif italic and not mono: name += "-Oblique"
    return ImageFont.truetype(FD + name + ".ttf", int(size * S))
NAVY=(30,41,100); BLUE=(79,70,229); ORANGE=(224,112,62); GREEN=(30,150,86)
PURPLE=(124,84,230); TEAL=(12,150,168); GRAY=(88,92,112); LIGHT=(246,247,252); LINE=(150,155,180); WHITE=(255,255,255); RED=(200,60,70)
class Canvas:
    def __init__(s, w, h, bg=LIGHT):
        s.w, s.h = w, h
        s.im = Image.new("RGB", (w*S, h*S), bg); s.d = ImageDraw.Draw(s.im)
    def rr(s, box, r=10, fill=None, outline=None, width=2):
        x0,y0,x1,y1 = [v*S for v in box]
        s.d.rounded_rectangle((x0,y0,x1,y1), radius=r*S, fill=fill, outline=outline, width=width*S//1 if width else 0)
    def t(s, xy, text, font, fill=NAVY, anchor="la"):
        s.d.text((xy[0]*S, xy[1]*S), text, font=font, fill=fill, anchor=anchor)
    def tw(s, text, font): return s.d.textlength(text, font=font)/S
    def ln(s, p0, p1, fill=LINE, width=2):
        s.d.line((p0[0]*S,p0[1]*S,p1[0]*S,p1[1]*S), fill=fill, width=width*S)
    def arrow(s, p0, p1, fill=GRAY, width=3, head=10):
        import math
        s.ln(p0,p1,fill,width)
        a = math.atan2(p1[1]-p0[1], p1[0]-p0[0])
        for da in (2.6, -2.6):
            q = (p1[0]+head*math.cos(a+da), p1[1]+head*math.sin(a+da))
            s.ln(p1,q,fill,width)
    def folder(s, x, y, color):
        s.rr((x,y+4,x+22,y+22), 3, fill=color); s.rr((x,y,x+10,y+7), 2, fill=color)
    def file(s, x, y, color):
        s.rr((x+2,y,x+18,y+22), 3, fill=WHITE, outline=color, width=2)
        for i in (7,12,17): s.ln((x+6,y+i),(x+14,y+i),color,1)
    def chip(s, x, y, text, color, size=13):
        f = F(size, bold=True); w = s.tw(text, f)+22
        s.rr((x,y,x+w,y+26), 6, fill=color); s.t((x+11,y+13), text, f, WHITE, "lm"); return w
    def header(s, title, sub):
        s.t((48,34), title, F(30,bold=True), NAVY)
        s.t((48,76), sub, F(15), GRAY)
        s.rr((48,104,s.w-48,108), 2, fill=BLUE)
    def footer(s, text="David-Nascimento/qa-automation-kit"):
        s.rr((0,s.h-44,s.w,s.h), 0, fill=NAVY)
        s.t((48,s.h-22), text, F(14,bold=True), WHITE, "lm")
    def save(s, path):
        s.im.resize((s.w*S//1, s.h*S//1)).save(path, optimize=True)
