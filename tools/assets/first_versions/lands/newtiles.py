"""Adds what people built to every land's sheet, below what is there: row 29 path, 30 paving, 31 to 39 castle walls, 40 to 48 houses"""
import random,math; from PIL import Image
T=32; ROWS=50
h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,)
# path: light, middle, dark. stone: lightest to darkest and the outline. roof the same. plaster: light, dark; wood
L=dict(
 field=dict(path='d8b888 c8a470 a88458',stone='e4e0d8 c8c4c0 a8a4a8 84808c 5c5868 342c40',roof='e08060 c45c4c 9c4044 742f3c 34202c',plaster='f0e0c0 d4bc98',wood='7c5040 583640'),
 cave=dict(path='8c7c78 7c6c6c 5c4e58',stone='c0b8b8 a09898 807880 605a68 443e50 261e30',roof='a07868 805c58 64464c 48323e 261c28',plaster='c8b4a0 a08c80',wood='64463e 46303a'),
 volcano=dict(path='a08c80 8c7870 66545a',stone='a09498 807478 645a62 4c424e 362c3a 1e1624',roof='c06048 98443c 703038 4c2230 24141e',plaster='bca89c 94807c',wood='54383a 3a2630'),
 winter=dict(path='b8b4c8 a09cb8 7c7c9c',stone='f0f4fc d0dcf0 a8b8d8 8090b8 58648c 2c3054',roof='f4f8ff d4e0f4 7890c0 506498 2a3058',plaster='dcd4dc b0a8c0',wood='6c5060 483850'),
 desert=dict(path='c8a070 b48c60 94704c',stone='f8e4bc e4c898 c8a478 a07c60 74544e 40283a',roof='5cb0a8 409090 307078 28545f 1c2c3c',plaster='f4dcb0 d8b488',wood='8c5844 60383c'))
def build(n):
    c={k:[h(v) for v in s.split()] for k,s in L[n].items()}; src=Image.open(f'assets/art/{n}_tiles.png').convert('RGBA').crop((0,0,256,928))
    im=Image.new('RGBA',(256,ROWS*T)); im.paste(src,(0,0)); rnd=random.Random(5)
    noise=[[rnd.random() for _ in range(256)] for _ in range(256)]
    st,ro,pl,wo,pa=c['stone'],c['roof'],c['plaster'],c['wood'],c['path']
    def edge(shape,x,y): # pixels from the edge of a quarter, by Shape: full, across, upright, outer, inner
        dx=min(x,31-x); dy=min(y,31-y)
        if shape==0: return 99
        if shape==1: return dy
        if shape==2: return dx
        if shape==3:
            if dx<7 and dy<7: return 7-math.hypot(7-dx,7-dy)
            return min(dx,dy)
        return max(dx,dy) if max(dx,dy)>=5 or 1 else 0
    for s in range(5):
        for y in range(T):
            for x in range(T):
                # path: worn earth with an uneven, soft edge
                e=edge(s,x,y); wob=1.6+1.5*math.sin((x+y*2)*math.tau/32*2)+(noise[y][x%4]>.6)
                if s==4: e-=2
                if e>=wob:
                    k=2 if e<wob+1.3 else 0 if noise[y//2][x//3]>.93 else 1
                    if k==1 and noise[y//2+40][x//2]>.965: k=2
                    im.putpixel((s*T+x,29*T+y),pa[k])
                # paving: square slabs, set in rows
                e=edge(s,x,y) if s!=3 else min(min(x,31-x),min(y,31-y))
                if s==4: e-=1
                if e>=1:
                    r=y//16; xx=(x+8*r)%16; yy=y%16
                    k=2 if xx==15 or yy==15 else 0 if (xx==0 or yy==0) else 1
                    mix=lambda a,b,f:tuple(round(u*(1-f)+v*f) for u,v in zip(a,b))
                    q=st[2] if k==2 else mix(st[0],(255,255,255,255),.25) if k==0 else mix(st[0],st[1],.25 if noise[y//16+9][((x+8*r)%32)//16]>.5 else .5)
                    if e<2: q=st[3]
                    im.putpixel((s*T+x,30*T+y),q)
    # planks: a wooden floor, row 49
    WD=[tuple(min(255,int(v*f)) for v in wo[0][:3])+(255,) for f in (1.75,1.6,1.42)]
    for s in range(5):
        for y in range(T):
            for x in range(T):
                if s!=4 and edge(s,x,y)<0: continue
                r=y//8; q=WD[0] if noise[r+60][s*0+((x+r*11)//32)]>.5 else WD[1]
                if y%8==7: q=wo[0]
                elif (x+r*11)%32==0: q=wo[0]
                elif y%8==0: q=WD[0]
                elif noise[y+90][x//5]>.86: q=WD[2]
                im.putpixel((s*T+x,49*T+y),q)
    # --- wall tops: 4 x 2 tiles of each shape, laid out like the rocks'
    tops=[(0,0),(0,2),(4,2),(0,4),(4,4)]
    for s,(tx,ty) in enumerate(tops):
        for y in range(64):
            for x in range(128):
                lx,ly=x%32,y%32; e=edge(s,lx,ly) if s!=3 else min(min(lx,31-lx),min(ly,31-ly))
                # castle: a walkway between battlements
                r=y//8; xx=(x+8*(r%2))%16; k=3 if y%8==7 or xx==15 else 2
                q=st[k]
                along=ly if s==2 or (s in(3,4) and min(lx,31-lx)<min(ly,31-ly)) else lx
                if e<1: q=st[5]
                elif e<7:
                    gap=(along%16) in range(11,16)
                    q=st[3] if gap else st[0] if e<2 or along%16==0 else st[1]
                    if not gap and along%16==10: q=st[3]
                    if gap and along%16==11: q=st[4]
                elif e<8: q=st[4]
                im.putpixel((tx*T+x,(31+ty)*T+y),q)
                # house: rows of shingles, with a ridge around
                r=y//6 if 0 else (y%64)//8; xx=(x+4*(r%2))%8; yy=y%8
                q=ro[1]
                if yy==7: q=ro[3]
                elif yy==6 and xx in(0,7): q=ro[3]
                elif yy>4 or xx==7: q=ro[2]
                elif yy==0 and xx<6: q=ro[0] if noise[r][(x//8)%16]>.45 else ro[1]
                if e<1: q=ro[4]
                elif e<4: q=ro[0] if e<2 else ro[2] if e<3 else ro[3]
                im.putpixel((tx*T+x,(40+ty)*T+y),q)
    # --- fronts: 4 columns of two tiles, then the same with ends, and a row for walls one cell deep
    def castle(x,y,H):
        r=y//8; xx=(x+(8 if r%2 else 0))%16; yy=y%8
        q=st[2] if noise[r+3][((x+(8 if r%2 else 0))//16)%8]>.35 else st[1]
        if yy==7 or xx==15: q=st[4]
        elif yy==0 or xx==0: q=st[1] if q==st[2] else st[0]
        if y<3: q=st[0] if y<2 else st[1]
        elif y==3: q=st[5]
        elif y<6: q=st[3]
        if y>=H-6: q={st[0]:st[2],st[1]:st[3],st[2]:st[3]}.get(q,q)
        if y>=H-1: q=st[5]
        return q
    def house(x,y,H):
        col=(x//32)%4; lx=x%32
        if H==64:
            if y<7: # the eaves
                q=ro[1] if (x+(4 if y>3 else 0))%8<6 else ro[3]
                return ro[4] if y==6 else ro[2] if y>=4 and q==ro[1] else q
            if y<10: return pl[1]
            if y in(10,11): return wo[0] if y==10 else wo[1]
        q=pl[0]
        if (x*7+y*3)%53==0: q=pl[1]
        if lx in(0,1) and col in(0,3): return wo[lx]
        b=y-(H-32)
        if col==1 and 7<=lx<=24 and b>=4 and H==64: # the door
            if lx in(7,24) or b==4: return wo[1]
            if lx in(8,23) or b==5: return st[1]
            if lx==20 and b in(18,19): return st[0]
            return wo[0] if (lx-9)%5 else wo[1]
        if col in(0,2) and 8<=lx<=23 and -2<=b<=12: # a window
            if lx in(8,23) or b in(-2,12): return wo[1]
            if lx in(15,16) or b==5: return wo[0]
            return h('fce49c') if (lx+b)%9<6 else h('f0c070')
        if b>=26: q=st[2] if (x//8+b//3)%2 else st[3]
        if b==25: q=wo[1]
        if y>=H-1: q=st[5]
        return q
    for base,fn in((31,castle),(40,house)):
        for y in range(64):
            for x in range(256):
                q=fn(x%128,y,64); lx=x%32
                if x>=128 and lx in(0,31): q=st[5] if fn is castle else ro[4] if y<7 else wo[1]
                elif x>=128 and lx==1: q=st[0] if fn is castle and y%8!=7 and y>5 else q
                elif x>=128 and lx in(29,30) and y>5 and fn is castle: q=st[4]
                im.putpixel((x,(base+6)*T+y),q)
        for y in range(32):
            for x in range(256):
                q=fn(x%128,y,32); lx=x%32
                if x>=128 and lx in(0,31): q=st[5] if fn is castle else wo[1]
                im.putpixel((x,(base+8)*T+y),q)
    im.save(f'assets/art/{n}_tiles.png'); return im
if __name__=='__main__':
    import sys
    o=Image.new('RGBA',(1280,21*T),(255,0,255,255))
    for i,n in enumerate(L):
        p=build(n); o.alpha_composite(p.crop((0,29*T,256,49*T)),(i*256,0))
    o.save(sys.argv[1]+'/newtiles.png')
