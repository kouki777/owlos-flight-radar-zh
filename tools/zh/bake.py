# bakes core/zh_fonts.c: ZH12 (the whole set, 1 bit), ZH10 and ZH14 / ZH28 (only the characters the texts use)
import re,glob,sys
from fontTools.ttLib import TTFont
from PIL import Image,ImageDraw,ImageFont
import os
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/'; F=os.path.join(os.path.dirname(os.path.abspath(__file__)),'fonts')+'/'
NOTO=F+'nc/Sans/SubsetOTF/SC/NotoSansSC-Medium.otf'
def is_zh(c): return c>=0x2E80 or 0x3B1<=c<=0x3C9 or c in (0x2191,0x2193,0x2190,0x2192)
used=set()
for f in glob.glob(R+'core/*.c')+glob.glob(R+'core/*.h')+glob.glob(R+'firmware/main/*.[ch]'):
    if 'zh_fonts' in f: continue
    used|={ord(c) for c in open(f,encoding='utf8').read() if is_zh(ord(c))}
extra="东京都大阪府北海道神奈川千叶埼玉爱知兵库福冈横滨名古屋札幌神户涉谷新宿品川目黑世田谷港区中央台东墨田江杉并丰岛练马足立葛饰板桥荒市町村县日本中国台湾香港澳门韩国美国上海广州深圳杭州成都南京武汉西安重庆天津苏州省"
used|={ord(c) for c in extra}
full=set(used)
for a in range(0xA1,0xF8):
    for b in range(0xA1,0xFF):
        try:
            c=ord(bytes([a,b]).decode('gb2312'))
            if a<0xAA and not (0x3000<=c<0x3100 or c>=0xFF00): continue
            full.add(c)
        except Exception: pass
for a in range(0x21,0x75):
    for b in range(0x21,0x7f):
        try:
            c=ord(bytes([a|0x80,b|0x80]).decode('euc_jp'))
            if is_zh(c): full.add(c)
        except Exception: pass
full={c for c in full if 0x2E80<=c<=0xFFFF or c in used}
GREEK={}
def one(font,cm,c,n,dy=0):                 # 1 bit cell n x n
    im=Image.new('1',(n,n),0); d=ImageDraw.Draw(im); d.fontmode='1'
    d.text((0,dy),chr(c),font=font,fill=1)
    return im
def bits(im):
    out=[];n=im.width;v=0;k=0
    for y in range(im.height):
        for x in range(n):
            v=v<<1|(1 if im.getpixel((x,y)) else 0);k+=1
            if k==8: out.append(v);v=0;k=0
    if k: out.append(v<<(8-k))
    return out
def pixel(n,chars):
    ttf=F+f'fp{n}.ttf'; font=ImageFont.truetype(ttf,n); cm=set(TTFont(ttf).getBestCmap())
    noto=ImageFont.truetype(NOTO,n)
    # the pixel font's em box sits at the top of its line
    top=min(font.getbbox(chr(c))[1] for c in list(chars&cm)[:3000])
    bot=max(font.getbbox(chr(c))[3] for c in list(chars&cm)[:3000] if c<0xFF00)
    print(n,'ink rows',top,bot,'missing',len(chars-cm),'of',len(chars))
    dy=n-bot
    cps=[];data=[]
    for c in sorted(chars):
        if 0x3B1<=c<=0x3C9:
            if n not in GREEK:
                g=TTFont(F+f'p{n}/package/files/fusion-pixel-{n}px-proportional-sc-greek-400-normal.woff2'); g.flavor=None; g.save(F+f'fp{n}g.ttf'); GREEK[n]=ImageFont.truetype(F+f'fp{n}g.ttf',n)
            im=one(GREEK[n],cm,c,n,dy)
        elif c in cm: im=one(font,cm,c,n,dy)
        else:
            g=Image.new('L',(n,n),0); ImageDraw.Draw(g).text((0,-int(n*0.32)+0),chr(c),font=noto,fill=255); im=g.point(lambda v:255 if v>110 else 0).convert('1')
        cps.append(c);data+=bits(im)
    return cps,data
def smooth(n,chars,dy,weight=NOTO):
    font=ImageFont.truetype(weight,n); cps=[];data=[]
    for c in sorted(chars):
        g=Image.new('L',(n,n),0); ImageDraw.Draw(g).text((0,dy),chr(c),font=font,fill=255)
        cps.append(c); px=[min(15,(p*17+128)//255) for p in g.get_flattened_data()]; px=[min(15,p) for p in px]
        for y in range(n):
            row=px[y*n:(y+1)*n]+([0] if n&1 else [])
            data+=[row[i]<<4|row[i+1] for i in range(0,len(row),2)]
    return cps,data
def emit(out,name,cps,data,n,bpp):
    out.append(f'static const uint16_t {name}_CP[] = {{\n'+'\n'.join(','.join(map(str,cps[i:i+24]))+',' for i in range(0,len(cps),24))+'\n};')
    out.append(f'static const uint8_t {name}_BITS[] = {{\n'+'\n'.join(','.join(map(str,data[i:i+40]))+',' for i in range(0,len(data),40))+'\n};')
    out.append(f'const zh_face_t {name} = {{ {name}_CP, {name}_BITS, {len(cps)}, {n}, {bpp} }};\n')
    print(name,len(cps),len(data)+2*len(cps),'bytes')
out=['/* zh_fonts.c - Chinese glyphs, written by tools/zh/bake.py. ZH10 and ZH12: Fusion Pixel Font (SIL OFL 1.1). ZH14 and ZH28: Noto Sans SC (SIL OFL 1.1) */\n#include "font.h"\n']
big={ord(c) for c in open(R+'tools/zh/big.txt',encoding='utf8').read() if is_zh(ord(c))}
c,d=pixel(10,used); emit(out,'ZH10',c,d,10,1)
c,d=pixel(12,full); emit(out,'ZH12',c,d,12,1)
c,d=smooth(14,used,-4); emit(out,'ZH14',c,d,14,4)
c,d=smooth(26,big,-7); emit(out,'ZH26',c,d,26,4)
open(R+'core/zh_fonts.c','w').write('\n'.join(out))
