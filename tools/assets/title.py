import numpy as np
from PIL import Image, ImageDraw
rng=np.random.default_rng(4)
W,H=480,360
def hx(s): return np.array([int(s[i:i+2],16) for i in(0,2,4)],float)
Y,X=np.mgrid[0:H,0:W].astype(float)
B=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.47
bay=np.tile(B,(H//4,W//4))
def ramp(v,cols,d=1.0):
    n=len(cols); i=np.clip(np.floor(np.clip(v,0,1)*(n-1)+.5+bay*d),0,n-1).astype(int); return np.array([hx(c) for c in cols])[i]
cx,cy,R=240,104,50
dist=np.hypot(X-cx,Y-cy); ang=np.arctan2(Y-cy,X-cx)
# sky: dark above, a last glow at the horizon
v=np.clip((Y-60)/250,0,1)**1.6
im=ramp(v,['0c0a1e','141030','201644','34205c','542c6c','843c70','b85868','e88c60'])
# corona with streamers
st=1+.32*np.cos(ang*2+.4)**2+.16*np.sin(ang*7+1)+.1*np.sin(ang*13+2)+.07*np.sin(ang*29)
g=np.clip(1-(dist-R)/(70*st),0,1)
c=ramp(g**1.5,['201644','34205c','5a3474','904c80','d07c74','f4b46c','fce4a0','fffbe8'],1.0)
m=(g>.10)&(dist>R)
a=np.clip((g-.06)*2.4,0,1)
im=np.where((m&(a+bay*.9>.5))[...,None],c,im)
# stars
for i in range(170):
    x,y=rng.integers(0,W),int(rng.integers(0,235)*rng.random()**.5)
    if np.hypot(x-cx,y-cy)<R+62: continue
    k=['6858a0','9c8cc8','e4dcf8','ffffff'][rng.integers(0,4)]; im[y,x]=hx(k)
    if i%16==0:
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            if 0<=x+dx<W and 0<=y+dy<H: im[y+dy,x+dx]=hx('6858a0')
# moon
im[dist<R+2.2]=hx('fffbe8'); im[dist<R]=hx('0a0818')
sh=(dist<R)&(np.hypot(X-cx+7,Y-cy+7)>R-3)&(X+Y>cx+cy); im[sh]=hx('16122c')
ox,oy=cx+36,cy-36; dd=np.hypot(X-ox,Y-oy); im[dd<5]=hx('ffffff')
for k in range(1,17):
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)): 
        w=2 if k<8 else 1
        im[oy+dy*k:oy+dy*k+w,ox+dx*k:ox+dx*k+w]=hx('fffbe8' if k<11 else 'fce4a0')
def ridge(base,amp,seed,fr): 
    r=np.random.default_rng(seed); x=np.arange(W); y=np.zeros(W)
    for o in range(5): y+=np.interp(x*fr*2**o/W,np.arange(200),r.random(200))*amp/1.8**o
    return base-y
def fill(y,col,rim=None):
    for x in range(W):
        t=max(0,int(y[x])); im[t:,x]=hx(col)
        if rim: im[t,x]=hx(rim)
fill(ridge(262,46,3,7),'4a2a62','a85870')
fill(ridge(282,38,8,6),'321e4e','74406c')
# castle on the middle hill, windows lit
img=Image.fromarray(im.astype('uint8')); d=ImageDraw.Draw(img)
def tower(x,w,t,b,roof):
    x+=28
    d.rectangle((x,t,x+w,b),fill='#221640')
    if roof: d.polygon([(x-2,t),(x+w+2,t),(x+w/2,t-roof)],fill='#221640')
    else:
        for q in range(x,x+w,4): d.rectangle((q,t-3,q+1,t),fill='#221640')
for a in((352,10,222,290,16),(366,30,240,290,0),(372,8,214,290,18),(388,11,208,290,20),(402,14,236,290,0),(414,9,226,290,14)): tower(*a)
for x,y in((q+28,z) for q,z in((356,232),(376,224),(376,238),(392,220),(393,234),(418,236),(382,250),(406,248))): d.rectangle((x,y,x+1,y+2),fill='#f4b46c')
im=np.array(img).astype(float)
fill(ridge(298,26,12,5),'1c1238','4a2a62')
# firs in front
def firs(base,col,seed,n,hi):
    r=np.random.default_rng(seed)
    for i in range(n):
        x=int(r.integers(0,W)); 
        h=int(r.integers(hi//2,hi)*(0.45+0.75*abs(x-240)/240)); b=base
        for y in range(h):
            w=int((y%9)*.45+y*.24)+0
            im[max(0,b-h+y),max(0,x-w):x+w+1]=hx(col)
    im[base-1:,:]=hx(col)
firs(330,'140e2c',5,60,50); firs(352,'0c0a1e',9,46,62)
img=Image.fromarray(im.astype('uint8'))
# logo
S4=1
def letter(ch):
    w,h=42,44; L=Image.new('L',(w,h),0); e=ImageDraw.Draw(L); p=lambda *q:e.polygon(q,fill=255)
    bar=lambda x0,y0,x1,y1:e.rectangle((x0,y0,x1,y1),fill=255)
    if ch in 'EL':
        bar(6,2,14,42); p((2,0),(18,0),(15,4),(5,4)); 
        p((4,38),(34,38),(39,30),(37,44),(2,44))
        if ch=='E': p((4,0),(36,0),(38,13),(33,6),(4,6)); p((12,19),(27,19),(30,14),(30,30),(27,25),(12,25))
        else: p((2,0),(19,0),(15,4),(5,4))
    if ch=='C': e.ellipse((1,-1,41,45),fill=255); e.ellipse((11,5,47,39),fill=0); p((33,2),(39,2),(39,15)); p((33,42),(39,42),(39,29)); 
    if ch=='I': bar(16,2,25,42); p((11,0),(30,0),(26,4),(15,4)); p((11,44),(30,44),(26,40),(15,40))
    if ch=='P': bar(6,2,14,42); p((2,0),(18,0),(15,4),(5,4)); p((1,44),(20,44),(15,40),(5,40)); e.ellipse((8,0,39,27),fill=255); e.rectangle((6,0,18,26),fill=255); e.ellipse((14,6,30,21),fill=0); e.rectangle((15,6,21,21),fill=0); bar(6,2,14,42)
    if ch=='S':
        e.ellipse((4,0,36,26),fill=255); e.ellipse((5,18,38,44),fill=255); e.ellipse((13,6,33,20),fill=0); e.ellipse((8,24,29,38),fill=0)
        e.rectangle((22,11,40,18),fill=0); e.rectangle((0,26,20,33),fill=0); p((11,15),(20,17),(34,24),(33,31),(20,27),(9,22)); p((31,1),(36,1),(36,13)); p((9,43),(4,43),(4,30)); 
    return np.array(L)>127
adv={'E':42,'C':44,'L':41,'I':32,'P':43,'S':42}; off={'I':-5}
word='ECLIPSE'; tot=sum(adv[c] for c in word)+0; M=np.zeros((H,W),bool); x=(W-tot)//2+2; top=172
for ch in word:
    a=letter(ch); xx=x+off.get(ch,0); M[top:top+44,xx:xx+42]|=a; x+=adv[ch]
def grow(m,n):
    for _ in range(n): m=m|np.roll(m,1,0)|np.roll(m,-1,0)|np.roll(m,1,1)|np.roll(m,-1,1)
    return m
im=np.array(img).astype(float)
o=grow(M,3); s=np.roll(o,3,0); im[s|o]=hx('0a0818'); im[grow(M,1)]=hx('5a2438')
t=(Y-top)/44
col=ramp(t,['fffbe8','fce4a0','f4c85c','dc9c3c','b06c30','8c4430'],.9); im[M]=col[M]
hl=M&~np.roll(M,1,0); im[hl]=hx('ffffff'); lo=M&~np.roll(M,-1,0); im[lo]=hx('742c34')
Image.fromarray(im.astype('uint8')).save('assets/art/ui/title.png')
