import numpy as np, math, os, random
from PIL import Image
OUT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/'
ART='<project>/assets/art/'
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
R=lambda s:[H(c) for c in s.split()]
O=H('2a1a30'); CLEAR=(0,0,0,0)
STEEL=R('2c2844 464c6a 666f90 8c98b4 b8c6d6 f0f6fa')
STONE=R('40364c 5e5468 7e748a 9e96a6 c2bcc4')
GOLD=R('6a3434 a05c2c d8923c f4c860 fff0b8')
COPPER=R('4c2234 84403c b8603c e48c54 fccc94')
RED=R('4c1832 7c2042 ae3050 d84858 ee6468 ff9c90 ffe0d0')
IVORY=R('8c5840 b48448 e0bc78 fce8b0 fff6d4')
GREEN=R('1c4030 246450 2f8a50 56b04e 92d85c d8f48c')
BROWN=R('4a2a34 6a4038 8c5840 b48448 dcac68')
AMBER=R('8c3c30 c8642c f09a38 fcd058 fff0a4 ffffff')
SPARK=R('c8782c f4c44c fff0a4 ffffff')
class C:
    def __init__(s,w,h): s.w,s.h=w,h; s.a=np.zeros((h,w,4),np.uint8)
    def p(s,x,y,c):
        if 0<=x<s.w and 0<=y<s.h and c is not None: s.a[y,x]=c
    def g(s,x,y): return tuple(int(v) for v in s.a[y,x]) if 0<=x<s.w and 0<=y<s.h else CLEAR
    def r(s,x0,y0,x1,y1,c):            # inclusive
        for y in range(y0,y1+1):
            for x in range(x0,x1+1): s.p(x,y,c)
    def art(s,x0,y0,rows,pal):
        for y,row in enumerate(rows):
            for x,ch in enumerate(row):
                if ch in pal: s.p(x0+x,y0+y,pal[ch])
    def blit(s,o,x0,y0):
        for y in range(o.h):
            for x in range(o.w):
                if o.a[y,x,3]: s.p(x+x0,y+y0,tuple(int(v) for v in o.a[y,x]))
    def line(s,x0,y0,x1,y1,c):
        n=max(abs(x1-x0),abs(y1-y0),1)
        for i in range(n+1): s.p(round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n),c)
    def outline(s,c=O,inside=False):
        m=s.a[...,3]>0
        for y in range(s.h):
            for x in range(s.w):
                if not m[y,x] and any(0<=x+a<s.w and 0<=y+b<s.h and m[y+b,x+a] for a,b in((1,0),(-1,0),(0,1),(0,-1))): s.p(x,y,c)
    def img(s): return Image.fromarray(s.a,'RGBA')
def strip(frames):
    w,h=frames[0].w,frames[0].h; S=C(w*len(frames),h)
    for i,f in enumerate(frames): S.a[:,i*w:(i+1)*w]=f.a
    return S
def save(c,name):
    os.makedirs(os.path.dirname(OUT+name),exist_ok=True); Image.fromarray(c.a,'RGBA').save(OUT+name)
def mask(w,h,f,k=4):
    m=np.zeros((h*k,w*k),bool)
    for y in range(h*k):
        for x in range(w*k): m[y,x]=f((x+.5)/k,(y+.5)/k)
    return m
def inflate(c,f,ramp,depth=5.,light=(-.55,-.65,.55),lo=-.25,hi=1.,smooth=0,k=4):
    """Shade a shape as if it were puffed up; returns its pixel mask"""
    w,h=c.w,c.h; m=mask(w,h,f,k)
    ys,xs=np.nonzero(~np.pad(m,1)); 
    pm=np.pad(m,1); edge=[(y,x) for y,x in zip(ys,xs) if pm[max(y-1,0):y+2,max(x-1,0):x+2].any()]
    E=np.array(edge,float); Z=np.zeros((h,w)); M=np.zeros((h,w),bool)
    for y in range(h):
        for x in range(w):
            if m[y*k:(y+1)*k,x*k:(x+1)*k].mean()>=.5:
                M[y,x]=True
                d=np.sqrt(((E-np.array([y*k+k/2+.5,x*k+k/2+.5]))**2).sum(1).min())/k
                t=min(1,d/depth); Z[y,x]=depth*math.sqrt(1-(1-t)**2)
    for _ in range(smooth):
        q=np.pad(Z,1); n=np.pad(M.astype(float),1); num=sum(q[1+b:h+1+b,1+a:w+1+a] for a in(-1,0,1) for b in(-1,0,1)); den=9
        Z=np.where(M,num/den,0)
    P=np.pad(Z,1); L=np.array(light)/np.linalg.norm(light)
    for y in range(h):
        for x in range(w):
            if M[y,x]:
                gx=(P[y+1,x+2]-P[y+1,x])/2; gy=(P[y+2,x+1]-P[y,x+1])/2
                n=np.array([-gx,-gy,1.]); n/=np.linalg.norm(n); v=float(n@L)
                i=int((v-lo)/(hi-lo)*len(ramp)); c.p(x,y,ramp[max(0,min(len(ramp)-1,i))])
    return M
