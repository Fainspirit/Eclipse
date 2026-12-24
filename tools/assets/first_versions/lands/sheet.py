"""Puts a land together from its materials. A land gives:
floor 256x128, top 128x64, front 128x64, cliff 128x32, lip 128x16 (all repeating), water [4] 32x32, pit, pit_top 32x32,
weak 32x32, and small functions and palettes; see the lands."""
from kit import *
SHORE='a89890 74646a 4c4049 2c2636 574a54'
RIM='b08c68 8e6c54 6c5048 4c3840 574a54'
SOFT=lambda a:(a[...,3]>0)&(a[...,3]<255)
def tint(a,t):
    m=SOFT(a); a[m,:3]=t; return a
def put(s,a,x,y): s[y*T:y*T+a.shape[0],x*T:x*T+a.shape[1]]=a
def bank_masks(k):
    "which pixels of a shape are the shore, and how deep they lie under its upper edge (99: a side or the front)"
    a=cave(k,15); m=is_col(a,SHORE); sol=a[...,3]==255; depth=np.full((T,T),99)
    for x in range(T):
        ys=np.nonzero(sol[:18,x])[0]
        if len(ys)==0 or k==0: continue
        y0=ys[0]; n=0
        while y0+n<T and m[y0+n,x]: n+=1
        if 4<=n<=14: depth[y0:y0+n,x]=np.arange(n)
    return a,m,sol,depth
def shapes(base,bank,kind):
    "five tiles of ground that lies lower, in the outlines of the cave"
    out=[]
    for k in range(5):
        a,m,sol,depth=bank_masks(k); o=np.where(sol[...,None],base,0).astype(np.uint8)
        if m.any(): bank(o,a,m,sol,depth,k,kind)
        out.append(o)
    return np.concatenate(out,1)
def side_bank(o,a,m,light,mid,dark,line):
    for c,v in zip(('a89890','574a54','74646a','4c4049','2c2636'),(light,mid,mid,dark,line)): o[m&is_col(a,c)]=v
def build(L):
    s=new(256,928); X,Y=grid(128,64)
    put(s,L.floor,0,0)
    put(s,L.top,0,4)
    for x,y in((0,6),(4,6),(0,8),(4,8)):
        c=cave(x,y,4,2); sol=c[...,3]==255; rim=is_col(c,RIM); d=per_tile(sol,hole_dist)
        o=np.where(sol[...,None],tiled(L.top,x,y,4,2),0).astype(np.uint8); L.rim(o,sol,rim,d,X,Y); put(s,o,x,y)
    fr=L.front.copy(); over(fr,L.lip[:16]); put(s,fr,0,10)
    put(s,ends(fr,cave(4,10,4,2),L.line,L.shade,L.tint),4,10)
    low=np.concatenate([L.front[:8],L.front[40:]]); over(low,L.lip[:16]); put(s,low,0,27)
    put(s,ends(low,cave(4,27,4,1),L.line,L.shade,L.tint),4,27)
    put(s,L.cliff,4,4); put(s,ends(L.cliff,cave(4,5,4,1),L.line,L.shade,L.tint),4,5)
    feet=L.foot(L.cliff.copy()); put(s,feet,0,28); put(s,ends(feet,cave(0,13,4,1),L.line,L.shade,L.tint),0,13)
    lip=new(128,32); over(lip,L.lip); put(s,lip,0,12)
    c=cave(4,12,4,1); sol=c[...,3]==255; x=X[:32]%T; e=lip.copy(); e[~(sol|((x>=6)&(x<=25)))]=0
    a=np.pad(e[...,3]==255,1); edge=(e[...,3]==255)&~(a[1:-1,:-2]&a[1:-1,2:])&((x<8)|(x>23)); e[edge]=L.line; put(s,e,4,12)
    for t in((4,13),(5,13),(6,13)): put(s,tint(cave(*t),L.tint),*t)
    put(s,L.puddle(),7,13)
    put(s,L.details(),0,14)
    for f in range(4): put(s,shapes(L.water[f],L.bank,'water'),0,15+f)
    put(s,shapes(L.pit,L.bank,'pit'),0,19); put(s,shapes(L.pit_top,L.bank,'pit_top'),0,20)
    put(s,L.ice(cave(0,21,6,2)),0,21)
    c=cave(0,23,5,1); w=c[...,3]==255; o=np.where(w[...,None],np.concatenate([L.weak]*5,1),0).astype(np.uint8)
    o[per_tile(w,hole_dist)==1]=L.weak_line; put(s,o,0,23)
    put(s,L.ledge(cave(0,24,5,1)),0,24)
    put(s,L.bridge(cave(0,25,5,2)),0,25)
    put(s,L.stairs(cave(5,15,3,2)),5,15)
    for t,d in zip([(5,17),(6,17),(7,17),(5,18),(6,18),(7,18)],L.decor()): put(s,d,*t)
    return s
def strata(w,h,seed,seq,wob,joint,ramp,relief=1.0,cw=16,minh=4,maxh=9):
    "layers of stone lying on each other, worn into buttresses"
    r=random.Random(seed); X,Y=grid(w,h); hs=[]
    while sum(hs)<h: hs.append(r.randint(minh,maxh))
    hs[-1]-=sum(hs)-h
    if hs[-1]<3: hs[-2]+=hs[-1]; hs.pop()
    ys=np.cumsum([0]+hs)[:-1]; lines=[(y+np.round((noise(w,8,16,8,seed+i*7+1)[0]-.5)*wob)).astype(int) for i,y in enumerate(ys)]
    band=np.zeros((h,w),int); first=np.zeros((h,w),bool); last=first.copy()
    for x in range(w):
        for i in range(len(hs)):
            a=lines[i][x]; b=lines[(i+1)%len(hs)][x]+(h if i==len(hs)-1 else 0)
            for y in range(a,b): band[y%h,x]=i
            first[a%h,x]=True; last[(b-1)%h,x]=True
    b=noise(w,h,cw,h,seed+91)+.35*(noise(w,h,8,8,seed+92)-.5); slope=(roll(b,-2,0)-roll(b,2,0))
    t=np.array([seq[i%len(seq)] for i in range(len(hs))])[band].astype(float)+np.round(slope*9*relief).clip(-1,1)
    t[first]+=1; t[last]-=1.5
    for i in range(len(hs)):
        x=r.randint(0,joint)
        while x<w-3:
            t[(band==i)&(X==x)&~first]-=2; t[(band==i)&(X==x+1)]+=1; x+=r.randint(joint//2,joint*3//2)
    return pick(ramp,np.floor(t+.01)),band,t
