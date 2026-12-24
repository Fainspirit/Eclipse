from PIL import Image
import math, random, os
OUT='<scratch>/art_objects/'
def H(s): return tuple(int(s[i:i+2],16) for i in(0,2,4))
def R(s): return [H(x) for x in s.split()]
O=H('2a1a30')
STONE=R('33304e 4a5270 62748a 859aa6 aabfbe d6e4d2')
GRAY=R('3c304c 575066 77727e 9c9896 c2bfae e8e4cc')
EARTH=R('3c2638 5a3e42 7c5848 a47c56 caa26c ecd09a')
WOOD=R('4a2438 743a34 a25a38 c88040 e6ae58 f8da88')
IRON=R('2c2a48 434868 5e6a8a 8494ac b0c0ca e6f2ec')
GOLD=R('6c3030 ac622c dc9a34 f8cc58 fff0a4 ffffe4')
ARC=R('3a2a70 5846a0 7e6cca a498e8 ccccfa f8f8ff')
MOSS=R('1c4a48 2f8250 4fa64e 86cc56')
CY=R('3a6cb4 5cb4e0 a0ecf4 f4ffff')
class C:
    def __init__(s,w,h): s.W,s.H=w,h; s.im=Image.new('RGBA',(w,h),(0,0,0,0)); s.p=s.im.load()
    def px(s,x,y,c,a=255):
        if 0<=x<s.W and 0<=y<s.H: s.p[x,y]=(*c[:3],a)
    def pts(s,c,l):
        for x,y in l: s.px(x,y,c)
    def rect(s,x0,y0,x1,y1,c,a=255):
        for y in range(y0,y1+1):
            for x in range(x0,x1+1): s.px(x,y,c,a)
    def h(s,x0,x1,y,c): s.rect(x0,y,x1,y,c)
    def v(s,x,y0,y1,c): s.rect(x,y0,x,y1,c)
    def frame(s,x0,y0,x1,y1,tl,br):
        s.h(x0,x1,y1,br); s.v(x1,y0,y1,br); s.h(x0,x1-1,y0,tl); s.v(x0,y0,y1-1,tl)
    def line(s,x0,y0,x1,y1,c):
        n=max(abs(x1-x0),abs(y1-y0),1)
        for i in range(n+1): s.px(round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n),c)
    def cut(s,l):
        for x,y in l:
            if 0<=x<s.W and 0<=y<s.H: s.p[x,y]=(0,0,0,0)
    def solid(s,x,y): return 0<=x<s.W and 0<=y<s.H and s.p[x,y][3]>0
    def art(s,x,y,rows,pal):
        for j,r in enumerate(rows):
            for i,ch in enumerate(r):
                if ch in pal: s.px(x+i,y+j,pal[ch])
    def inline(s,c=O):
        "outline on the outermost pixels of the shape"
        e=[(x,y) for y in range(s.H) for x in range(s.W) if s.solid(x,y) and not all(s.solid(x+a,y+b) for a,b in((1,0),(-1,0),(0,1),(0,-1)))]
        s.pts(c,e)
    def outline(s,c=O):
        e=[(x,y) for y in range(s.H) for x in range(s.W) if not s.solid(x,y) and any(s.solid(x+a,y+b) for a,b in((1,0),(-1,0),(0,1),(0,-1)))]
        s.pts(c,e)
    def paste(s,o,x,y): s.im.alpha_composite(o.im if isinstance(o,C) else o,(x,y)); s.p=s.im.load()
    def save(s,n): save(s.im,n)
def save(im,n):
    f=OUT+n+'.png'; os.makedirs(os.path.dirname(f),exist_ok=True); im.save(f)
def strip(fs,n):
    im=Image.new('RGBA',(sum(f.W for f in fs),fs[0].H));x=0
    for f in fs: im.paste(f.im,(x,0));x+=f.W
    save(im,n)
L=(-.50,-.68,.54)
def norm(v): m=math.sqrt(sum(a*a for a in v)); return tuple(a/m for a in v)
def tone(n,lo=0.5,k=2.9,mx=5): 
    d=sum(a*b for a,b in zip(n,L)); return max(1,min(mx,int(lo+1+k*max(d,-.2))))
class Rock:
    "convex rock: planes touching an ellipsoid; returns height and facet at a point"
    def __init__(s,cx,cy,rx,ry,rz,seed,sides=8,mid=5,flat=.95,jit=.25,front=(0,0)):
        r=random.Random(seed); s.b=(cx,cy); s.pl=[]
        def add(n,k=1.0):
            n=norm(n); d=math.sqrt((n[0]*rx)**2+(n[1]*ry)**2+(n[2]*rz)**2)*k; s.pl.append((n,d))
        a0=r.random()*6.28
        for i in range(sides):
            a=a0+6.283*(i+r.uniform(-jit,jit))/sides; add((math.cos(a),math.sin(a),r.uniform(.12,.3)))
        for i in range(mid):
            a=a0+1+6.283*(i+r.uniform(-jit,jit))/mid; z=r.uniform(.75,1.3); add((math.cos(a),math.sin(a),z),.96)
        add((front[0]+r.uniform(-.12,.12),front[1]+r.uniform(-.12,.12),1),flat)
        s.t=[tone(n) for n,_ in s.pl]
    def at(s,x,y):
        x-=s.b[0]; y-=s.b[1]
        return min(((d-n[0]*x-n[1]*y)/n[2],i) for i,(n,d) in enumerate(s.pl))
def rocks(w,h,rs,ramp,ground=0,wrap=None):
    "map of (rock, facet, tone); highlight on facet edges facing the light"
    m={}
    for y in range(-1,h+1):
        for x in range(-1,w+1):
            b=max((r.at(x+.5,y+.5)+(k,) for k,r in enumerate(rs)),key=lambda q:q[0])
            if b[0]>ground: m[x,y]=(b[2],b[1],rs[b[2]].t[b[1]])
    return m
def paint(c,m,ramp,ox=0,oy=0,gap=None,rim=True):
    for (x,y),(k,f,t) in m.items():
        if not(0<=x+ox<c.W and 0<=y+oy<c.H): continue
        ul=[m.get((x-1,y)),m.get((x,y-1))]; dr=[m.get((x+1,y)),m.get((x,y+1))]
        q=t
        if any(n is None or n[0]!=k for n in dr): q=0 if gap else max(1,t-1)
        elif rim and any(n is not None and n[0]==k and n[1]!=f and n[2]>t for n in dr): q=t
        elif rim and any(n is not None and n[0]==k and n[1]!=f and n[2]<t for n in dr): q=min(5,t+1)
        elif any(n is None or n[0]!=k for n in ul): q=min(5,t+1)
        c.px(x+ox,y+oy,ramp[q])
