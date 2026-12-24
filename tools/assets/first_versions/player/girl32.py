import math
from PIL import Image
S=48; O='#2a1a30'
# five tones each, light to dark
H=['#ffffff','#f1edff','#d6ceee','#b2a7d8','#8a7db6']
K=['#ffe9d2','#fcd8b8','#eeb696','#c98470']
T=['#a6eee0','#66c8c4','#38a0a8','#2a7c90','#1c566e']
G=['#fff0a4','#f4c44c','#cc8c34','#8a5a2c']
R=['#ff9c90','#ee6468','#d84858','#ae3050','#7c2042']
M=['#fbc094','#f4a070','#de7c5c','#b4544e']
B=['#b67c50','#8c5840','#6a4038','#4a2a34']
I=['#fff6d4','#fce8b0','#e0bc78','#b48448']
TL,HL,KL,RL='#17384c','#5c4f86','#7c4448','#4c1832' # softer lines inside the figure
r=lambda v:int(math.floor(v+.5))
N4=((1,0),(-1,0),(0,1),(0,-1))
class Fig(dict):
    def __init__(s): s.line=set()
    def put(s,l,line=O,dx=0,dy=0):
        l={(x+dx,y+dy):c for (x,y),c in l.items()}
        if line:
            for (x,y) in l:
                for a,b in N4:
                    p=(x+a,y+b)
                    if p not in l: s[p]=line; s.line.add(p)
        s.update(l); s.line-=set(l)
    def done(s):
        for p in s.line:
            if any((p[0]+a,p[1]+b) not in s for a,b in N4): s[p]=O
        im=Image.new('RGBA',(S,S))
        for (x,y),c in s.items():
            if 0<=x<S and 0<=y<S: im.putpixel((x,y),tuple(int(c[i:i+2],16) for i in(1,3,5))+(255,))
            else: s.clip=True
        return im
def bez(P,t):
    P=list(P)
    while len(P)>1: P=[((1-t)*a[0]+t*b[0],(1-t)*a[1]+t*b[1]) for a,b in zip(P,P[1:])]
    return P[0]
def tube(P,r0,r1,fn,n=80,pw=1):
    """a tapering shape along a curve. fn(t, light -1..1, across -1..1, distance along) gives the color"""
    pts=[bez(P,i/n) for i in range(n+1)]; L=[0]
    for a,b in zip(pts,pts[1:]): L.append(L[-1]+math.dist(a,b))
    d={}
    xs=[p[0] for p in pts]; ys=[p[1] for p in pts]; m=int(max(r0,r1))+2
    for y in range(int(min(ys))-m,int(max(ys))+m+1):
        for x in range(int(min(xs))-m,int(max(xs))+m+1):
            q,i=min(((x-px)**2+(y-py)**2,i) for i,(px,py) in enumerate(pts))
            t=i/n; rad=r0+(r1-r0)*t**pw
            if q<=rad*rad:
                a,b=pts[max(0,i-1)],pts[min(n,i+1)]; tx,ty=b[0]-a[0],b[1]-a[1]; l=math.hypot(tx,ty) or 1
                ox,oy=(x-pts[i][0])/rad,(y-pts[i][1])/rad
                d[x,y]=fn(t,-(ox+oy)*.72,(ox*ty-oy*tx)/l,L[i])
    return d
def inside(P,x,y):
    c=False
    for (a,b),(e,f) in zip(P,P[1:]+P[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
def poly(P,fn):
    P=[(a+.01,b+.013) for a,b in P]
    return {(x,y):fn(x,y) for y in range(70) for x in range(-12,S+12) if inside(P,x,y)}
def seg(a,b):
    n=max(abs(r(b[0])-r(a[0])),abs(r(b[1])-r(a[1])),1)
    return [(r(a[0]+(b[0]-a[0])*i/n),r(a[1]+(b[1]-a[1])*i/n)) for i in range(n+1)]
def rows(y0,spans,fn): return {(x,y0+i):fn(x,y0+i,a,b) for i,(a,b) in enumerate(spans) for x in range(a,b+1)}
def mir(l): return {(47-x,y):c for (x,y),c in l.items()}

# ------------------------------------------------------------ parts of both views
def tail(P):
    def c(t,l,u,s):
        k=1 if l>.35 else 2 if l>-.25 else 3 if l>-.8 else 4
        if s%3.4<1 and abs(u)<.55 and .08<t<.88: k=min(4,k+1) # scales
        if t>.93: k=max(0,k-1)
        return R[k]
    return tube(P,3.6,.9,c,pw=1.15)
def horn(P):
    def c(t,l,u,s):
        k=0 if l>.3 else 1 if l>-.4 else 2
        if t<.72 and s%2.6<.95: k=min(3,k+1) # ridges
        return I[k]
    return tube(P,1.75,.7,c)
def wing(P,f,root,flip=False):
    """P: root, wrist, tip, dip, finger 2, dip, finger 3, dip, root below"""
    sg=1
    P=[(x,y-f*min(1.25,abs(x-root)/12)) for x,y in P]
    w=P[1]
    def c(x,y):
        d=y-(w[1]+4)
        return M[0] if d<0 else M[1] if d<5 else M[2]
    l=poly(P,c)
    if flip: l={p:(M[2] if v==M[1] and p[1]>w[1]+7 else v) for p,v in l.items()}
    for q in(P[4],P[6]):
        for p in seg(w,q):
            if p in l: l[p]=M[3]
    for a,b in((P[0],w),(w,P[2])): # the arm of the wing
        for x,y in seg(a,b): l[x,y]=R[1]; l[x,y+1]=R[3]
    for p in seg(w,P[2])[-2:]: l[p]=R[0]
    l[r(w[0]),r(w[1])]=R[0]
    return l
def eye(x,y,closed=False,side=0):
    """x: left of the iris. side: which way the outer corner is"""
    d={}
    if closed:
        for i in range(-1,4): d[x+i,y+3]=O
        d[x-1 if side<0 else x+3,y+2]=O; d[x+3 if side<0 else x-1,y+3]=KL
        return d
    for i in range(3): d[x+i,y]=O
    o=x-1 if side<0 else x+3
    d[o,y]=O; d[o,y+1]=O                    # lash
    A=[['#ffffff','#5a2418','#5a2418'],['#e07028',O,'#a8441c'],['#f49030','#8a3418','#e07028'],['#ffd060','#ffc048','#f49030']]
    for j,w in enumerate(A):
        for i,c in enumerate(w): d[x+i,y+1+j]=c
    for j in(2,3): d[o,y+j]='#fff8f4'
    d[x+1,y+5]=K[2]
    return d

# ------------------------------------------------------------ facing down
DOME=[4,7,8,9,9,10,10,10,10,10,10,10,10,10,10,9,8]
BANG=[24,22,19,17,16,17,18,18,17,15,16,17,18,17,15,16,17,19,22,24]
def head_down(blink=False,lag=0):
    F=Fig()
    def hc(x,y,a,b):
        return H[4] if y>21 else H[3]
    F.put(rows(9,[(24-h,23+h) for h in DOME],hc))
    # face
    def fc(x,y,a,b):
        if y>=25: return K[2]
        return K[2] if x>=b-(1 if y>20 else 0) else K[1] if x>a+4 or y>22 else K[0]
    F.put(rows(15,[(16,31)]*8+[(17,30),(18,29),(20,27)],fc),None)
    # locks at the sides, the tips hang behind the movement
    for m in(0,1):
        l={}
        for y in range(18,30):
            a,b=(13,15) if y<26 else (13,15) if y<28 else (14,15)
            dx=lag if y>26 else 0
            for x in range(a,b+1): l[x+dx,y]=(H[1] if x==13 else H[2] if x==14 else H[3]) if not m else (H[3] if x==13 else H[2] if x<15 else H[1])
            if y>=27: 
                for x in range(a,b+1): l[x+dx,y]=H[3]
        l={p:c for p,c in l.items()}
        F.put(mir(l) if m else l,HL)
    # hair on top, with a fringe
    cap={}
    for i,h in enumerate(DOME):
        y=9+i
        for x in range(24-h,24+h):
            if y<=BANG[x-14]:
                v=(x-23.5)/10+(y-13)/9
                k=0 if v<-.05 else 1 if v<.95 else 2 if v<1.7 else 3
                if y==BANG[x-14]: k=min(4,max(3,k+1))
                elif y==BANG[x-14]-1: k=max(2,k)
                cap[x,y]=H[k]
    for P in([(22,10),(19,11),(18,16)],[(23,9),(23,12),(23,15)],[(25,10),(28,11),(28,15)],[(20,10),(16,12),(15,20)],[(27,10),(31,12),(32,20)]):
        for i in range(6,31):
            p=bez(P,i/30); p=(r(p[0]),r(p[1]))
            if p in cap: cap[p]=H[2] if i<18 and cap[p] in H[:2] else H[3]
    for x,y in((16,13),(17,13),(20,13),(21,13),(20,14),(25,12),(26,12),(26,13),(30,14)): cap[x,y]=H[0]
    F.put(cap,None)
    for x in range(16,32): # the fringe's shadow
        p=(x,BANG[x-14]+1)
        if F.get(p) in K: F[p]=K[2]
    # features
    F.update(eye(18,18,blink,-1)); F.update(eye(27,18,blink,1))
    for x in(17,18,29,30): F[x,24 if x in(18,29) else 23]='#f8a49c'
    F[23,24]=F[24,24]='#c4705f'
    for m in(0,1):
        h=horn([(16,9.6),(13.2,9.2),(12.2,6),(12.8,2.6)])
        if m: h={p:(I[min(3,I.index(c)+(p[0]>33))] if c!=I[0] else I[1]) for p,c in mir(h).items()}
        F.put(h)
    return F
def body_down():
    SP=[(20,27),(19,28),(18,29),(18,29),(18,29),(18,29),(18,29),(18,29),(18,29),(18,29),(17,30),(17,30),(16,31),(16,31),(16,31)] # y 25 to 39
    def c(x,y,a,b):
        u=(x-23.5)/(b-23.5)
        k=1 if u<-.55 else 2 if u<.45 else 3
        if 21<=x<=26:
            if x in(21,26): return T[3] if y<32 or x==21 else T[4]
            return T[0] if x<24 and y<37 else T[1]
        if y>33:
            if x in(18,28): k=3+(y>36)
            if x in(19,): k=1
            if x==29: k=2
        if y in(27,28) and x in(29,): k=4
        if y==34: k=min(4,k+1)
        return T[k]
    l=rows(25,SP,c)
    for x in range(18,30): l[x,32]=G[0] if x<21 else G[1] if x<27 else G[2]; l[x,33]=G[2] if x<27 else G[3]
    for x in range(22,26):
        for y in(31,32,33,34): l[x,y]=G[0] if y==31 or x==22 else G[2] if y==34 or x==25 else G[3]
    for x in range(16,32): # hem with trim
        l[x,38]=G[1] if x<27 else G[2]; l[x,39]=T[4] if x>19 else T[3]
    # collar
    for x,y in((20,26),(21,27),(22,28),(25,28),(26,27),(27,26)): l[x,y]=G[1]
    for x,y in((21,26),(22,26),(23,26),(24,26),(25,26),(26,26),(22,27),(23,27),(24,27),(25,27),(23,28),(24,28)): l[x,y]=K[2]
    l[23,29]=G[1]; l[24,29]=G[2]
    return l
def arm_down(dy,far=False):
    l={}
    for y in range(27,34):
        for x in range(14,17):
            k=1 if x==14 else 2 if x==15 else 3
            if y==27 and x==14: continue
            if y==30: k=min(4,k+1)
            l[x,y]=T[k]
    for x in(14,15,16): l[x,32]=G[1] if x<16 else G[2]; l[x,33]=K[1] if x<16 else K[2]
    l[14,34]=K[0]; l[15,34]=K[1]; l[16,34]=K[2]; l[14,35]=K[1]; l[15,35]=K[3]
    l={(x,y+(dy if y>30 else r(dy/2))):c for (x,y),c in l.items()}
    # fill a gap left by stretching
    for x in(14,15,16):
        for y in range(29,33):
            if (x,y) not in l: l[x,y]=T[1 if x==14 else 2 if x==15 else 3]
    return l
def leg_down(x,lift,fwd=0,right=False):
    """x: left of four pixels. fwd: 1 when the foot is in front, and so lower and larger"""
    l={}; y=45-lift
    for yy in range(36,y-4):
        for i in range(4): l[x+i,yy]=K[2] if yy<41 or i==3 else K[1]
    for yy in range(y-5,y+1):
        for i in range(4):
            k=0 if i==0 else 1 if i<3 else 2
            if yy>=y-1: k+=1
            l[x+i,yy]=B[k]
    for i in range(4): l[x+i,y-5]='#e0b484' if i<2 else '#c09060'; l[x+i,y-4]=B[2]
    l[x+1,y-1]=B[0]; l[x+1,y-2]=B[0] # shine on the toes
    for i in range(4): l[x+i,y]=B[3] if not lift else B[2]
    return l
def frame_down(bob=0,hb=None,lifts=(0,0),sw=(0,0),wf=0,ts=0,blink=False,lag=0):
    hb=bob if hb is None else hb
    F=Fig()
    F.put(tail([(31,39),(39,42.5),(41.5+ts*.5,35),(43+ts,26)]),O,0,bob)
    W=[(17,28),(9,21.5),(1.5,18),(4.3,23.5),(2.2,28),(6.3,27.7),(7.5,33),(11.5,30.5),(17,33)]
    w=wing(W,wf,17); F.put(w,O,0,bob); F.put(mir(wing(W,wf,17,True)),O,0,bob)
    for i,x in((0,18),(1,26)): F.put(leg_down(x,lifts[i]),O)
    for i in(0,1):
        a=arm_down(sw[i]); F.put(mir({p:(T[min(4,T.index(c)+1)] if c in T and p[0]==14 else c) for p,c in a.items()}) if i else a,TL,0,bob)
    F.put(body_down(),TL,0,bob)
    for i in(0,1): # hands and sleeves lie over the skirt's sides
        a={p:c for p,c in arm_down(sw[i]).items() if p[1]>29}
        F.put(mir(a) if i else a,TL,0,bob)
    h=head_down(blink,lag)
    for p in h: F[p[0],p[1]+hb]=h[p]; F.line.discard((p[0],p[1]+hb))
    F.line|={(x,y+hb) for x,y in h.line}
    return F

# ------------------------------------------------------------ facing right
HEADR=[(20,27),(17,29),(15,31),(14,32),(14,32),(13,33),(13,33),(13,33),(13,33),(13,33),(13,33),(13,33)]
FB=[16,16,17,18,18,17,16,17,18,17,15,16,17,16] # lower end of the fringe, x 20 to 33
def head_right(blink=False,lag=0):
    F=Fig()
    # hair down her back
    HB=[(13,22),(13,22),(13,22),(13,22),(13,22),(13,22),(13,21),(13,21),(14,21),(14,20),(15,20),(15,19),(16,18),(17,17)] # y 18 to 31
    l={}
    for i,(a,b) in enumerate(HB):
        y=18+i; dx=0 if y<24 else r(lag*(y-23)/7)
        for x in range(a,b+1):
            k=2 if x<a+2 else 1 if x<17 else 2 if x<20 else 3
            if y>25: k+=1
            if x==a: k=3
            l[x+dx,y]=H[min(4,k)]
        for x in((15,19) if y<27 else (17,)):
            if a<=x<=b: l[x+dx,y]=H[min(4,2+(y>22)+(y>26))]
    F.put(l,O)
    # face
    FR=[(20,33)]*3+[(20,32)]*3+[(20,33),(20,33),(21,32),(21,32),(23,30)] # y 15 to 25
    def fc(x,y,a,b):
        if y==25 or (y==24 and x<27): return K[2]
        return K[2] if x<23 else K[1] if x<30 or y>21 else K[0]
    F.put(rows(15,FR,fc))
    for x in(21,22): F.pop((x,26),0)
    # hair on top
    cap={}
    for i,(a,b) in enumerate(HEADR):
        y=8+i
        for x in range(a,b+1):
            lim=FB[x-20] if x>=20 else 21
            if y<=lim:
                v=(x-22)/13+(y-12)/9
                k=0 if v<.1 else 1 if v<.95 else 2
                if x<15: k=max(k,1+(y>12)+(y>16))
                if x>=20 and y>=lim-1: k=3 if y==lim else max(2,k)
                cap[x,y]=H[k]
    for P in([(21,9),(24,11),(26,16)],[(22,9),(28,10),(30,15)],[(19,10),(20,13),(20,17)],[(18,10),(16,14),(17,21)]):
        for i in range(5,31):
            p=bez(P,i/30); p=(r(p[0]),r(p[1]))
            if p in cap: cap[p]=H[2] if i<18 else H[3]
    for x,y in((17,12),(18,12),(22,13),(23,13),(22,12),(27,12),(28,12),(28,13),(31,13)): cap[x,y]=H[0]
    F.put(cap,None)
    for p in cap: # outline of the crown
        for a,b in N4:
            q=(p[0]+a,p[1]+b)
            if q not in F: F[q]=O; F.line.add(q)
    for x in range(20,34):
        p=(x,FB[x-20]+1)
        if F.get(p) in K: F[p]=K[2]
    # lock before the ear, then the ear
    e={(17,18):K[0],(18,18):K[1],(18,19):K[0],(19,19):K[2],(20,19):K[1],(19,20):K[0],(20,20):K[2],(21,20):K[1],(20,21):K[1],(21,21):K[2],(21,19):K[1],(21,22):K[2]}
    F.put(e,KL)
    for p in((17,17),(18,17),(16,18)): F[p]=H[3]
    for y in range(17,25): F[23,y]=H[2 if y<21 else 3]
    for y in range(17,23): F[22,y]=H[1 if y<20 else 2]
    for x in range(19,22): F[x,18]=H[2]; F[x,17]=H[1]
    F[19,18]=H[3]
    # features
    x=28
    if blink:
        for i in range(-1,3): F[x+i,21]=O
        F[x-1,20]=O
    else:
        for i in range(-1,3): F[x+i,18]=O
        F[x-1,19]='#fff8f4'; F[x-1,20]='#fff8f4'
        A=[['#ffffff','#5a2418','#5a2418'],['#e07028',O,'#a8441c'],['#f49030','#8a3418','#e07028'],['#ffd060','#ffc048','#f49030']]
        for j,w in enumerate(A):
            for i,c in enumerate(w): F[x+i,19+j]=c
    F[27,23]=F[28,23]='#f8a49c'; F[27,22]='#f8a49c'
    F[31,24]=F[30,24]='#c4705f'
    F.put(horn([(18.6,9.4),(15,9.6),(12.6,7.4),(12.2,3)]))
    return F
def body_right():
    SP=[(23,28),(22,29),(21,30),(21,30),(21,30),(21,30),(21,30),(21,30),(21,30),(20,30),(19,30),(18,31),(17,31),(16,31),(16,31)] # y 25 to 39
    def c(x,y,a,b):
        k=3 if x<a+2 else 2 if x<26 else 1
        if y<33 and x>=28: k=0 if x<30 else 1
        if y>33:
            if x in(20,25): k=3+(y>36 and x==20)
            if x in(26,27) : k=1
            if x>28: k=0 if x==29 else 1
        if y==34: k=min(4,k+1)
        return T[k]
    l=rows(25,SP,c)
    for x in range(21,31): l[x,32]=G[2] if x<23 else G[1] if x<28 else G[0]; l[x,33]=G[3] if x<24 else G[2]
    for y in(31,32,33,34): l[29,y]=G[0]; l[30,y]=G[2]
    for x in range(16,32): l[x,38]=G[2] if x<19 else G[1]; l[x,39]=T[4] if x<27 else T[3]
    for x in range(23,29): l[x,25]=K[2]
    for x in(24,25,26,27,28): l[x,26]=G[1]
    l[29,27]=G[1]; l[29,26]=K[2]
    return l
def leg_right(fx,lift,phase,far=False):
    """fx: ankle from the hip. phase: 'flat', 'toe' up or 'heel' up"""
    q=lambda p,k: p[min(len(p)-1,k+(1 if far else 0))]
    hip=(23.5,36); ank=(23.5+fx,41.5-lift); mid=((hip[0]+ank[0])/2+(1.2 if lift else .3),(hip[1]+ank[1])/2)
    l=tube([hip,mid,ank],2.1,1.9,lambda t,a,u,s:q(K,1 if a>-.3 else 2))
    ax=r(ank[0]-1.5); y=45-lift
    for yy in range(y-5,y+1):
        for i in range(4): l[ax+i,yy]=q(B,1 if i>1 else 2)
    for i in range(4): l[ax+i,y-5]='#e0b484' if i>1 and not far else '#c09060' if not far else '#94683e'; l[ax+i,y-4]=q(B,2)
    for i in(4,5): l[ax+i,y-1]=q(B,0); l[ax+i,y]=q(B,1)
    l[ax+4,y-2]=q(B,0); l[ax+6,y]=q(B,1)
    for i in range(7): l[ax+i,y]=q(B,2 if i<3 else 2)
    if phase=='flat':
        for i in range(6): l[ax+i,y]=B[3]
    if phase=='toe':
        l[ax+6,y-1]=q(B,1); l[ax+5,y-2]=q(B,0); l.pop((ax+6,y)); l[ax+6,y-2]=q(B,0); l.pop((ax+5,y)); l.pop((ax+4,y))
    if phase=='heel':
        l.pop((ax,y)); l.pop((ax+1,y))
    return l
def arm_right(sw,far=False):
    q=lambda p,k: p[min(len(p)-1,k+(1 if far else 0))]
    x0=26 if not far else 29
    hand=(x0-.5+sw,34.2-abs(sw)*.22); P=[(x0-.5,28.2),(x0-.7+sw*.25,31.2),hand]
    def c(t,a,u,s):
        if t>.76: return q(K,0 if a>.3 else 1 if a>-.4 else 2)
        if t>.62: return q(G,1 if a>-.3 else 2)
        return q(T,1 if a>.35 else 2 if a>-.45 else 3)
    return tube(P,1.75,1.55,c)
def frame_right(bob=0,hb=None,near=(0,0,'flat'),far=(0,0,'flat'),sw=0,wf=0,ts=0,blink=False,lag=0):
    hb=bob if hb is None else hb
    F=Fig()
    F.put(tail([(21,38),(8,43),(4.5-ts*.4,36),(4-ts*.6,27)]),O,0,bob)
    F.put(leg_right(*far,True),O)
    F.put(arm_right(-sw,True),O,0,bob)
    F.put(leg_right(*near),O)
    F.put(body_right(),TL,0,bob)
    W=[(22,29),(12.5,22),(6,17.5),(8.3,23.5),(7.2,28),(11,28.2),(12,33),(16,31.5),(21,34)]
    F.put(wing(W,wf,21),O,0,bob)
    F.put(arm_right(sw),TL,0,bob)
    h=head_right(blink,lag)
    for p in h: F[p[0],p[1]+hb]=h[p]; F.line.discard((p[0],p[1]+hb))
    F.line|={(x,y+hb) for x,y in h.line}
    return F

# ------------------------------------------------------------ motion: the 16 px timing, with the steps between
BOB=[2,1,0,1,2,1,0,1]
def step(p):
    p%=1
    if p<.5: return 1-4*p,0,'toe' if p==0 else 'flat'
    return -1+4*(p-.5),[0,2,3,1][int((p-.5)*8+.01)],'heel' if p<.7 else 'flat'
def walk(d,k):
    a,b=step(k/8),step(k/8+.5); s=math.sin(2*math.pi*k/8); c=math.cos(2*math.pi*k/8)
    lag=[0,0,0,0,0,0,0,0][k]
    if d=='down': return frame_down(BOB[k],None,(a[1],b[1]),(r(-c*2),r(c*2)),s*2.4+.6,-(1+c)*1.4,lag=lag)
    return frame_right(BOB[k],None,(r(a[0]*6),a[1],a[2]),(r(b[0]*6),b[1],b[2]),-c*4,s*2.4+.6,(1+c)*1.4,lag=-1 if k%4 in(2,3) else 0)
def idle(d,k,blink=False):
    b=[0,0,0,1,1,1,0,0][k]; s=math.sin(2*math.pi*k/8); c=math.cos(2*math.pi*k/8)
    fn=frame_down if d=='down' else frame_right
    return fn(0,b,wf=s*1.8,ts=(-1 if d=='down' else 1)*(1-c)*1.6,blink=blink)
def sheet(fs):
    im=Image.new('RGBA',(S*len(fs),S))
    for i,f in enumerate(fs):
        im.paste(f.done(),(i*S,0))
        if hasattr(f,'clip'): print('clipped',i)
    return im
SH={'idle_down':sheet([idle('down',k) for k in range(8)]),'walk_down':sheet([walk('down',k) for k in range(8)]),'walk_right':sheet([walk('right',k) for k in range(8)])}
if __name__=='__main__':
    for n,i in SH.items(): i.save(n+'.png')
    o=Image.new('RGBA',(192,96),(90,156,84,255))
    for j,n in enumerate(('walk_down','walk_right')): o.alpha_composite(SH[n].crop((0,0,192,48)),(0,48*j))
    o.resize((192*8,96*8),0).save('g.png')
    o=Image.new('RGBA',(384,144),(90,156,84,255))
    for j,n in enumerate(SH): o.alpha_composite(SH[n],(0,48*j))
    o.resize((384*4,144*4),0).save('all.png')
