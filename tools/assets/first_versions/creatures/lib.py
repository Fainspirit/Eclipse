from PIL import Image
import math, os
OUT='<scratch>/art_creatures/'
INK=(42,26,48)
class L(dict):
    """sparse layer: (x,y)->rgb"""
    def put(s,x,y,c): s[(int(x),int(y))]=c
    def over(s,o): s.update(o); return s
    def under(s,o):
        for k,v in o.items(): s.setdefault(k,v)
        return s
    def outline(s,c=INK):
        r=L()
        for (x,y) in list(s):
            for d in((1,0),(-1,0),(0,1),(0,-1)):
                k=(x+d[0],y+d[1])
                if k not in s: r[k]=c
        s.update(r); return s
    def shift(s,dx,dy): return L({(x+dx,y+dy):v for(x,y),v in s.items()})
    def mirror(s,ax2): return L({(ax2-x,y):v for(x,y),v in s.items()})
    def clip(s,m): return L({k:v for k,v in s.items() if k in m})
def stamp(rows,x,y,pal):
    r=L()
    for j,row in enumerate(rows):
        for i,ch in enumerate(row):
            if ch in pal: r[(x+i,y+j)]=pal[ch]
    return r
def line(a,b,c):
    r=L();x0,y0=map(round,a);x1,y1=map(round,b);n=max(abs(x1-x0),abs(y1-y0),1)
    for i in range(n+1): r[(math.floor(x0+(x1-x0)*i/n+.5),math.floor(y0+(y1-y0)*i/n+.5))]=c
    return r
def poly(P):
    m=set();ys=[p[1] for p in P]
    for y in range(math.floor(min(ys)),math.ceil(max(ys))+1):
        xs=[]
        for i in range(len(P)):
            (x0,y0),(x1,y1)=P[i],P[(i+1)%len(P)]
            if (y0<=y)!=(y1<=y): xs.append(x0+(y-y0)*(x1-x0)/(y1-y0))
        xs.sort()
        for a,b in zip(xs[::2],xs[1::2]):
            for x in range(math.ceil(a-.01),math.floor(b+.01)+1): m.add((x,y))
    return m
def ell(cx,cy,rx,ry):
    return {(x,y) for x in range(int(cx-rx)-1,int(cx+rx)+2) for y in range(int(cy-ry)-1,int(cy+ry)+2) if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1}
def save(rows,w,h,name):
    W=len(rows[0])*w;im=Image.new('RGBA',(W,len(rows)*h),(0,0,0,0));clipped=0
    for r,row in enumerate(rows):
        for c,l in enumerate(row):
            for (x,y),v in l.items():
                if 0<=x<w and 0<=y<h: im.putpixel((c*w+x,r*h+y),v+(255,))
                else: clipped+=1
    p=OUT+name;os.makedirs(os.path.dirname(p),exist_ok=True);im.save(p)
    if clipped:print(name,'clipped',clipped)
