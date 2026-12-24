"""Shared drawing toolkit of the three lands. Everything is an RGBA uint8 array [y,x]."""
from PIL import Image
import numpy as np, math, random
P='<project>/assets/art/'
OUT='<scratch>/art_lands/'
T=32
CAVE=np.array(Image.open(P+'cave_tiles.png').convert('RGBA'))
def H(s): return tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,)
def R(s): return np.array([H(x) for x in s.split()],np.uint8)
def new(w,h): return np.zeros((h,w,4),np.uint8)
def cave(x,y,w=1,h=1): return CAVE[y*T:(y+h)*T,x*T:(x+w)*T].copy()
def grid(w,h): return np.meshgrid(np.arange(w),np.arange(h))
def is_col(a,cols):
    m=np.zeros(a.shape[:2],bool)
    for c in cols.split(): m|=(a==np.array(H(c),np.uint8)).all(2)
    return m
def remap(a,d):
    o=a.copy()
    for k,v in d.items(): o[is_col(a,k)]=H(v)
    return o
def over(dst,src,x=0,y=0):
    "paste where src is solid; soft parts are blended"
    h,w=src.shape[:2]; H0,W0=dst.shape[:2]
    sx0,sy0=max(0,-x),max(0,-y); sx1,sy1=min(w,W0-x),min(h,H0-y)
    if sx1<=sx0 or sy1<=sy0: return dst
    s=src[sy0:sy1,sx0:sx1].astype(float); d=dst[y+sy0:y+sy1,x+sx0:x+sx1]; e=d.astype(float)
    a=s[...,3:]/255; b=e[...,3:]/255; o=a+b*(1-a)
    c=(s[...,:3]*a+e[...,:3]*b*(1-a))/np.maximum(o,1e-6)
    d[...,:3]=np.round(c); d[...,3:]=np.round(o*255); return dst
# --- noise and cells, all of them wrap around
def noise(w,h,cw,ch,seed):
    g=np.random.default_rng(seed).random((max(1,h//ch),max(1,w//cw))); gh,gw=g.shape
    x,y=grid(w,h); fx=x*gw/w; fy=y*gh/h; x0=fx.astype(int); y0=fy.astype(int)
    s=lambda t:t*t*(3-2*t); tx=s(fx-x0); ty=s(fy-y0); G=lambda a,b:g[b%gh,a%gw]
    return (G(x0,y0)*(1-tx)+G(x0+1,y0)*tx)*(1-ty)+(G(x0,y0+1)*(1-tx)+G(x0+1,y0+1)*tx)*ty
def jitter(w,h,nx,ny,seed,j=.32,brick=True):
    r=random.Random(seed); o=[]
    for b in range(ny):
        for a in range(nx): o.append(((a+.5+(.5*(b%2) if brick else 0)+r.uniform(-j,j))*w/nx%w,(b+.5+r.uniform(-j,j))*h/ny%h))
    return o
def cells(w,h,pts,warp=0,seed=0,sx=1,sy=1):
    x,y=grid(w,h); x=x.astype(float); y=y.astype(float)
    if warp: x+=(noise(w,h,8,8,seed)-.5)*warp; y+=(noise(w,h,8,8,seed+1)-.5)*warp
    D=[]
    for px,py in pts:
        dx=np.abs(x-px)%w; dx=np.minimum(dx,w-dx); dy=np.abs(y-py)%h; dy=np.minimum(dy,h-dy); D.append(np.hypot(dx*sx,dy*sy))
    D=np.array(D); i=D.argsort(0); f=np.take_along_axis(D,i[:2],0)
    return f[0],f[1],i[0]
def roll(m,dx,dy): return np.roll(np.roll(m,dx,1),dy,0)   # value of the pixel at (x-dx,y-dy)
def borders(ids):
    "pixels whose right or lower neighbor is another cell"
    return (ids!=roll(ids,-1,0))|(ids!=roll(ids,0,-1))
def pick(ramp,i): return ramp[np.clip(i,0,len(ramp)-1).astype(int)]
L=np.array((-.5,-.68,.54))
def rocks(w,h,pts,rx,ry,seed,rz=9,lo=1.2,k=3.1,mx=5):
    """convex rocks that touch each other: tone per pixel (0 in the gaps), id"""
    X,Y=grid(w,h); best=np.full((h,w),-1e9); tone=np.zeros((h,w),int); ids=np.full((h,w),-1); r=random.Random(seed)
    for n,(cx,cy) in enumerate(pts):
        a,b=rx*r.uniform(.85,1.2),ry*r.uniform(.85,1.2); pl=[]; a0=r.random()*6.28
        for ring,z0,z1,kk in((7,.15,.35,1),(5,.8,1.4,.95)):
            for i in range(ring):
                t=a0+ring+6.283*(i+r.uniform(-.25,.25))/ring; pl.append((math.cos(t),math.sin(t),r.uniform(z0,z1),kk))
        pl.append((r.uniform(-.15,.15),r.uniform(-.15,.15),1,.93))
        dx=(X+.5-cx+w/2)%w-w/2; dy=(Y+.5-cy+h/2)%h-h/2; hi=None
        for q in pl:
            v=np.array(q[:3]); v/=np.linalg.norm(v); d=math.sqrt((v[0]*a)**2+(v[1]*b)**2+(v[2]*rz)**2)*q[3]
            z=(d-v[0]*dx-v[1]*dy)/v[2]; t=int(np.clip(lo+k*max(float(v@L),-.2),1,mx))
            if hi is None: hi=z; tt=np.full((h,w),t)
            else: m=z<hi; hi=np.where(m,z,hi); tt=np.where(m,t,tt)
        m=hi>best; best=np.where(m,hi,best); tone=np.where(m,tt,tone); ids=np.where(m,n,ids)
    gap=borders(ids); lit=((ids!=roll(ids,1,0))|(ids!=roll(ids,0,1)))|roll(gap,1,0)|roll(gap,0,1)
    tone=np.where(lit&(tone>1),tone+1,tone); tone[gap]=0
    return tone,ids
# --- tiles
def tiled(a,x,y,w=1,h=1):
    "the part of a repeating pattern under tiles x, y"
    H0,W0=a.shape[:2]; ys=(np.arange(h*T)+y*T)%H0; xs=(np.arange(w*T)+x*T)%W0
    return a[ys][:,xs].copy()
def hole_dist(solid,n=8):
    "steps to the nearest see-through pixel; past the border of the tile it goes on as at the border"
    d=np.where(solid,99,0); d=np.pad(d,1,mode='edge')
    for i in range(n):
        d=np.pad(d[1:-1,1:-1],1,mode='edge')
        m=np.minimum.reduce([d[:-2,1:-1],d[2:,1:-1],d[1:-1,:-2],d[1:-1,2:]])+1; d[1:-1,1:-1]=np.minimum(d[1:-1,1:-1],m)
    return d[1:-1,1:-1]
def per_tile(alpha,f):
    o=np.zeros(alpha.shape,int)
    for y in range(0,alpha.shape[0],T):
        for x in range(0,alpha.shape[1],T): o[y:y+T,x:x+T]=f(alpha[y:y+T,x:x+T])
    return o
def ends(art,mask,out,shade=None,tint=(16,10,24)):
    "cut a pattern to the outline of the cave's ends, with an outline and its shadow kept"
    solid=mask[...,3]==255; o=np.where(solid[...,None],art,0).astype(np.uint8)
    soft=(mask[...,3]>0)&~solid; o[soft]=mask[soft]; o[soft,:3]=tint
    d=per_tile(solid,hole_dist); x=grid(art.shape[1],art.shape[0])[0]%T
    if shade is not None: m=solid&(d>1)&(d<=4)&(x>=16); o[m]=shade(o[m])
    o[solid&(d==1)]=out; return o
# --- sprites
class C:
    def __init__(s,w,h): s.a=new(w,h); s.w,s.h=w,h
    def px(s,x,y,c):
        x,y=int(round(x)),int(round(y))
        if 0<=x<s.w and 0<=y<s.h: s.a[y,x]=c if len(c)==4 else H(c) if isinstance(c,str) else (*c,255)
    def rect(s,x0,y0,x1,y1,c):
        for y in range(y0,y1+1):
            for x in range(x0,x1+1): s.px(x,y,c)
    def line(s,x0,y0,x1,y1,c,t=1):
        n=int(max(abs(x1-x0),abs(y1-y0),1))
        for i in range(n+1):
            for q in range(t): s.px(x0+(x1-x0)*i/n+q-(t-1)//2,y0+(y1-y0)*i/n,c)
    def poly(s,pts,c):
        from PIL import ImageDraw
        m=Image.new('L',(s.w,s.h)); ImageDraw.Draw(m).polygon([(round(a),round(b)) for a,b in pts],fill=255); s.a[np.array(m)>0]=c
    def art(s,x,y,rows,pal):
        for j,r in enumerate(rows.strip('\n').split('\n')):
            for i,ch in enumerate(r):
                if ch in pal: s.px(x+i,y+j,H(pal[ch]))
    def outline(s,c):
        "around the shape, on empty pixels"
        a=np.pad(s.a[...,3]==255,1); n=(a[:-2,1:-1]|a[2:,1:-1]|a[1:-1,:-2]|a[1:-1,2:])&~a[1:-1,1:-1]; s.a[n]=c; return s
    def shadow(s,cx,cy,rx,ry,al=100,tint=(16,10,24)):
        X,Y=grid(s.w,s.h); m=((X+.5-cx)/rx)**2+((Y+.5-cy)/ry)**2<=1; m&=s.a[...,3]==0; s.a[m]=(*tint,al); return s
def save(a,n): Image.fromarray(a).save(OUT+n)
def smooth(w,h,sigma,seed):
    "soft patches without a visible grid, spread evenly over 0 to 1; wraps around"
    a=np.fft.fft2(np.random.default_rng(seed).standard_normal((h,w))); fx=np.fft.fftfreq(w)[None]; fy=np.fft.fftfreq(h)[:,None]
    b=np.real(np.fft.ifft2(a*np.exp(-2*(math.pi*sigma)**2*(fx*fx+fy*fy)))); return b.ravel().argsort().argsort().reshape(h,w)/(w*h-1)
