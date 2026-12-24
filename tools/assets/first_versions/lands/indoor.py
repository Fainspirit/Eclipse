"""Indoor sets in the layout of the lands: house, castle, palace, temple, ruins, tower, ice cave"""
import sys,math,random; from PIL import Image
S=sys.argv[1]; sys.path.insert(0,S); import newtiles as N
h=N.h; hx=lambda s:[h(v) for v in s.split()]; T=32
cave=Image.open('assets/art/cave_tiles.png').convert('RGBA').crop((0,0,256,928))
rnd=random.Random(9); noise=[[rnd.random() for _ in range(300)] for _ in range(300)]
mix=lambda a,b,f:tuple(round(u*(1-f)+v*f) for u,v in zip(a,b))
# st: six stones, light to dark and outline. fl: floor light, middle, joint. top: the dark over the walls. ac: accents
SETS=dict(
 house=dict(st='f0dcb8 dcc096 b8906c 8c6448 5c3c34 2c1c24',fl='c89868 bc8a5c 966848',top='34242c',ac='c44c4c f4d078 5c8ca8',water=0,p='a08060 886848 644838',ro='c45c4c'),
 castle=dict(st='dcdce8 b4b4c8 8c8ca4 686880 484860 242438',fl='a8a8b8 9c9cae 80809a',top='20203a',ac='b8344c f4c454 4c64b0',water=0,p='9c8c88 847474 645458',ro='5068a8'),
 palace=dict(st='f0ecc8 ccd4a8 98b48c 688c74 44645c 1c3038',fl='c8d0b0 b8c4a4 90a488',top='183038',ac='f0c048 e07848 3c9490',water=0,p='c0a874 a48c60 7c6c50',ro='c89440'),
 temple=dict(st='fce4b0 e8c080 c89458 a06c48 70443c 38202c',fl='dcb880 d0a870 b08858',top='3c2030',ac='3c98a0 d05c3c f4d060',water=0,p='c09058 a87848 805840',ro='3c8c90'),
 ruins=dict(st='c8d0a8 a0ac88 78886c 586c5c 3c4c48 1c2830',fl='848c70 7a8268 5c6854',top='182a2c',ac='6c9c44 98bc54 d8c878',water=1,p='80704c 6c5c40 504434',ro='5c7848'),
 tower=dict(st='f0c898 d09c70 a87054 80504c 583840 281c2c',fl='a08078 947470 74585c',top='2c1c30',ac='e0a040 7c4ca0 d8d0c0',water=0,p='a87c5c 90684c 6c4c40',ro='7c4ca0'),
 ice_cave=dict(st='f0fcff b8e4f8 80b8e0 5484bc 385890 182850',fl='b0d0e8 a4c6e2 88acd0',top='1c2c5c',ac='e8ffff 78d8f0 a08ce0',water=0,p='90a8c8 7c90b8 60709c',ro='5478b8'))
def lum(c): return (c[0]*.3+c[1]*.59+c[2]*.11)/255
def ramp(st,l):
    l=max(0,min(.999,l)); k=(1-l)*5; i=int(k); return mix(st[i],st[min(5,i+1)],round((k-i)*3)/3)
def floor(n,x,y,fl,st,ac):
    if n=='house': # boards
        r=y//8; e=(x+r*76)%256; cut=e%128==0; k=1 if noise[r][e//128]>.5 else 0
        return fl[2] if y%8==7 or cut else mix(fl[k],fl[2],.3) if noise[y+20][x//7]>.93 else fl[k]
    if n=='castle': # big slabs with small stones where they meet
        d=abs((x+16)%32-16)+abs((y+16)%32-16)
        if d<5: return mix(fl[2],ac[2],.25) if d<4 else fl[2]
        if x%32==0 or y%32==0: return mix(fl[1],fl[2],.75)
        return fl[(x//32+y//32)%2]
    if n=='palace': # two greens in turn, a ring now and then
        a,b=x%64-31.5,y%64-31.5; q=math.hypot(a,b)
        if 20<=q<22 or 25<=q<26: return mix(fl[1],fl[2],.6)
        if x%16==0 or y%16==0: return mix(fl[1],fl[2],.5)
        return fl[(x//16+y//16)%2]
    if n=='temple':
        r=y//16; e=(x+16*(r%2))%32
        if y%16==15 or e==31: return fl[2]
        if y%16==0 or e==0: return mix(fl[0],st[0],.35)
        return fl[noise[r+40][((x+16*(r%2))%256)//32]>.5]
    if n=='ruins':
        r=y//32; e=(x+20*r)%256; g=noise[(y//5)%26+60][(x//5)%52]+.5*math.sin(x*math.tau/128)*math.sin(y*math.tau/128)
        if g>1.12: return mix(ac[0],fl[1],.55)
        if y%32==31 or e%32==31: return fl[2]
        if g<.02: return fl[2]
        return fl[noise[r+80][e//32]>.5]
    if n=='tower':
        r=y//8; e=(x+8*(r%2))%16
        return mix(fl[1],fl[2],.7) if y%8==7 or e==15 else fl[noise[r+90][((x+8*(r%2))%256)//16]>.6]
def front(n,x,y,H,st,ac): # 128 wide
    lx=x%32; c=(x//32)%4; b=H-1-y
    if y<4: return [st[0],st[0],st[1],st[5]][y]
    if b==0: return st[5]
    if n=='house':
        if b<14: return st[4] if b in(12,13) and b==12 else st[1] if b==13 else mix(st[3],st[4],.6) if x%8==7 else st[3] if b>3 else st[4]
        if lx<4 and c%2==0: return st[2] if lx<3 else st[4]
        if H==64 and c==1 and 8<=lx<=25 and 18<=y<=38: # a picture
            if lx in(8,25) or y in(18,38): return st[4]
            if lx in(9,24) or y in(19,37): return ac[1]
            return ac[2] if y<30-abs(lx-17)//2 else h('5c9450')
        if H==64 and c==3 and 9<=lx<=22 and 20<=y<=36: # a shelf with jars
            if y in(35,36): return st[3+(y==36)]
            if y>27 and (lx-9)%5<4: return ac[((lx-9)//5)%3] if y>29 else st[4]
        return mix(st[0],st[1],.7 if y<9 else .25)
    if n=='castle' and H==64 and c==1 and 6<=lx<=25 and 8<=y<=50: # a banner
        t=50-abs(lx-15.5)*.6
        if y<11: return ac[1] if y!=10 else st[5]
        if y<=t:
            if lx in(6,25) or y>t-1: return st[5]
            if lx in(8,23): return ac[1]
            return ac[1] if abs(lx-15.5)+abs(y-27)<6 else ac[0] if lx<17 else mix(ac[0],st[5],.25)
    if n=='palace':
        if lx<8 and H==64 and c%2==0:
            return st[5] if lx in(0,7) else st[0] if lx<3 or y<10 or b<6 else st[1] if lx<5 else st[2]
        if H==64 and c%2==1:
            q=math.hypot(lx-15.5,y-28)
            if q<10: return st[5] if q>8.8 else ac[0] if q>6.5 else ac[2] if q>3 else ac[1]
    if n=='temple' and H==64 and 22<=y<=35:
        if y in(22,35): return st[4]
        g=noise[(y-23)//3+120][x//3]; 
        if y in(23,34): return st[2]
        if 4<(x%16)<13: return ac[0] if g>.62 else st[3] if g<.25 else st[1]
        return st[1]
    if n=='tower' and H==64 and c==2 and 13<=lx<=18 and 16<=y<=36: return st[5] if lx in(13,18) or y==16 else mix(ac[1],st[5],.5) if y<26 else h('1c1430')
    if n=='tower' and H==64 and c==0 and 11<=lx<=20 and 20<=y<=40:
        if y>=30 and 14<=lx<=17: return st[4]
        q=abs(lx-15.5)+abs(y-25)*.7
        if q<5: return h('fff0a0') if q<2 else ac[0]
    s=8 if n=='tower' else 16; hh=8 if n in('tower','ruins') else 11 if n=='castle' else 12
    r=(y-4)//hh; e=(x+(s//2)*(r%2))%128; yy=(y-4)%hh
    k=1 if noise[r+130][e//s]>.6 else 2
    q=st[k]
    if yy==hh-1 or e%s==s-1: q=st[4]
    elif yy==0 or e%s==0: q=st[k-1]
    elif yy==hh-2: q=mix(st[k],st[k+1],.6)
    if n=='ruins':
        m=noise[y//4+150][x//4]
        if m>.93-(y<12)*.45: q=ac[0] if (x+y)%3 else ac[1]
        elif m<.02: q=st[5]
    if b<7: q=mix(q,st[5],.3)
    return q
def build(n):
    d=SETS[n]; st,fl,ac=hx(d['st']),hx(d['fl']),hx(d['ac']); top=h(d['top']); im=Image.new('RGBA',(256,928)); p=im.load(); s=cave.load(); own=n!='ice_cave'
    for y in range(928):
        for x in range(256):
            c=s[x,y]; row,col=y//T,x//T; lx,ly=x%T,y%T
            if c[3]==0: continue
            if c[3]<255: p[x,y]=c; continue
            blue=c[2]>c[0]+25 and c[2]>70
            if row in(25,26) or (row==16 and col==7) : p[x,y]=c
            elif row in(15,16) and col in(5,6): p[x,y]=ramp(st,lum(c)*1.05)+()
            elif blue and (row not in(17,18) or col<5):
                p[x,y]=(round(c[0]*.8+20),round(c[1]*1.05),round(c[2]*.72),255) if d['water'] and row<20 else c
            elif row in(17,18) and col>=5: pass
            elif 4<=row<10 and not(col>=4 and row<6): p[x,y]=ramp(st,lum(c)*1.1) if lum(c)>.3 else mix(top,st[4],lum(c)*1.3)
            else: p[x,y]=ramp(st,lum(c)*1.25)
    for y in range(128):
        for x in range(256): p[x,y]=floor(n,x,y,fl,st,ac) if own else mix(fl[0],fl[2],max(0,min(1,(.47-lum(s[x,y]))*6)))
    if own:
        tops=[(0,4),(0,6),(4,6),(0,8),(4,8)]
        for k,(tx,ty) in enumerate(tops):
            for y in range(64):
                for x in range(128):
                    a,b=x%32,y%32; dx,dy=min(a,31-a),min(b,31-b)
                    e=[99,dy,dx,min(dx,dy),max(dx,dy)][k]
                    p[tx*T+x,ty*T+y]=st[5] if e<1 else st[0] if e<3 else st[2] if e<5 else st[5] if e<6 else mix(top,st[4],.12) if (x//16+y//16)%2 else top
        for y in range(64):
            for x in range(256):
                q=front(n,x%128,y,64,st,ac); lx=x%32
                if x>=128: q=st[5] if lx in(0,31) else st[0] if lx==1 and y>3 else q
                p[x,320+y]=q
        for y in range(32):
            for x in range(256):
                q=front(n,x%128,y,32,st,ac); lx=x%32
                if x>=128: q=st[5] if lx in(0,31) else q
                p[x,27*T+y]=q
        for x in range(128): # raised ground: the same stones, one tile high
            for y in range(32):
                q=front(n if n!='house' else 'castle',x,y+8,48,st,ac); p[128+x,128+y]=q; p[x,896+y]=front('castle' if n=='house' else n,x,y+16,49,st,ac)
                lx=x%32; p[128+x,160+y]=st[5] if lx in(0,31) else q; 
                p[x,416+y]=st[5] if lx in(0,31) or y==31 else front('castle' if n=='house' else n,x,y,32 if 0 else 49,st,ac) if y>3 else st[2]
    # flat things that lie around
    def icon(k,fn):
        cx,cy=5+k%3,17+k//3
        for y in range(32):
            for x in range(32):
                q=fn(x-15.5,y-15.5)
                if q: p[cx*T+x,cy*T+y]=q
    dk,lt=mix(fl[1],st[5],.45),mix(fl[0],(255,255,255,255),.45)
    crack=lambda s_:(lambda x,y: dk if abs(y-(4*math.sin(x*.5+s_)+x*.4*(1 if s_ else -1)))<.9 and abs(x)<9 else None)
    icon(0,lambda x,y: None if abs(x)+abs(y)>9 else dk if abs(x)+abs(y)>7.9 else ac[1] if abs(x)+abs(y)<3 else ac[0]) if n in('castle','palace','temple') else icon(0,crack(2))
    icon(1,crack(0)); icon(2,crack(2))
    icon(3,lambda x,y: next((st[5] if math.hypot(x-a,(y-b)*1.2)>r-1 else st[1] if x+y<a+b else st[2] for a,b,r in((-5,3,4),(4,-1,3),(3,6,2.6)) if math.hypot(x-a,(y-b)*1.2)<=r),None))
    icon(4,crack(5))
    icon(5,lambda x,y: next((lt for a,b in((-6,-3),(2,5),(7,-4),(-2,1)) if abs(x-a)+abs(y-b)<1.6),None))
    if n=='ruins': icon(0,lambda x,y: None if math.hypot(x,y*1.6)>9+2*math.sin(x) else ac[0] if (x+y)%3>1 else ac[1])
    im.save(f'assets/art/{n}_tiles.png')
    N.L[n]=dict(path=d['p'],stone=d['st'],roof=' '.join([d['ro']]*2)+' '+' '.join('%02x%02x%02x'%mix(h(d['ro']),h('201828'),f)[:3] for f in(.25,.5,.8)),plaster=' '.join(d['st'].split()[0:2]),wood='7c5040 583640')
    return N.build(n)
o=Image.new('RGBA',(256*7,29*32),(255,0,255,255))
for i,n in enumerate(SETS): o.alpha_composite(build(n).crop((0,0,256,928)),(i*256,0))
o.save(S+'/indoor.png')
