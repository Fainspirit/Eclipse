"""Parts of the 32 px girl, from final.py: bell skirt, waving tail, sleeves"""
import math
import girl32 as g
from girl32 import T,G,K,R,H,I,M,B,O,TL,HL,KL,RL,r,bez,tube,poly,seg,rows,mir,Image
FRONT=[3,4,5,5,5,5,5,5,5,7,8,9,9,9,9]
SIDE=[(24,28),(23,29),(22,29),(21,30),(21,30),(21,29),(21,29),(22,28),(22,28),(20,29),(18,30),(17,31),(16,31),(16,31),(16,31)]
WAIST,HEM=33,39.4
def sleeve(P,ra,rb,puff=0):
    def c(t,a,u,s):
        if t>.8: return K[0 if a>.35 else 1 if a>-.35 else 2]
        if t>.66: return G[1 if a>-.3 else 2]
        k=1 if a>.35 else 2 if a>-.4 else 3
        if puff and .4<t<.5: k=min(4,k+1)
        return T[k]
    l=tube(P,ra,rb,c)
    if puff: # a round puff on the shoulder
        x0,y0=P[0]
        for y in range(int(y0)-4,int(y0)+5):
            for x in range(int(x0)-4,int(x0)+5):
                d=math.hypot(x-x0,y-y0-.6)
                if d<=puff:
                    q=-(x-x0+y-y0-.6)/puff
                    l[x,y]=T[0 if q>.95 else 1 if q>.25 else 2 if q>-.6 else 3]
    return l

def cloth(d,swing=0,wide=0,fold=0,breath=0,lift=0,ab=None):
    """ab: how far the left and right end of the hem are moved. lift: how much the air raises it"""
    side=d=='right'; back=d=='up'; l={}; low={}
    for i in range(17):
        y=25+i; j=min(i,14); a,b=SIDE[j] if side else (24-FRONT[j],23+FRONT[j])
        v=min(1,max(0,y-WAIST)/(5 if side else 4))**1.1
        a,b=(r(a+(swing-wide)*v),r(b+(swing+wide)*v)) if not ab else (a+r(ab[0]*v),b+r(ab[1]*v)); c=(a+b)/2; w=(b-a+1)/2
        for x in range(a,b+1):
            u=(x-c)/w
            if y>34:
                tilt=-.4*swing*u if not side else -.45*swing*u
                if y>HEM-(1.4 if side else 3.1)*u*u*(1+lift*.35)+tilt+breath-lift: continue
            fx=fold*.62*w # the traveling fold
            if side:
                k=3 if u<-.55 else 2 if u<.35 else 1
                if y>34: k=3 if u<-.75 else 2 if u<.1 else 1
            else:
                k=1 if u<-.5 else 2 if u<.62 else 3
                d=2.5+max(0,y-34)*.22 if not back else -1; p=abs(x-c)
                if back: k=min(k,2) if p>1 else 3 if x>c else k
                elif p<=d: k=3 if p>d-1 else 0 if x<c and y<37 else 1
            if y>34:
                n=r(x-c-fx*v)
                if n==0: k=3
                elif n==-1 and (side or p>d): k=max(0,k-1)
            if y==34: k=min(4,k+1)
            l[x,y]=T[k]; low[x]=(y,u)
    for x in list(low): # no single pixels sticking out at the hem's ends
        if (x,low[x][0]-1) not in l: del l[x,low.pop(x)[0]]
    for x,(y,u) in low.items():
        l[x,y]=T[4] if (u<.5 if side else u>-.6) else T[3]
        if (x,y-1) in l: l[x,y-1]=G[1] if (u>-.6 if side else u<.45) else G[2]
    a,b=SIDE[7] if side else (24-FRONT[7],23+FRONT[7])
    for x in range(a,b+1):
        u=(x-a)/(b-a)
        l[x,32]=(G[2] if u<.25 else G[1]) if side else (G[0] if u<.2 else G[1] if u<.8 else G[2])
        l[x,33]=(G[3] if u<.3 else G[2]) if side else (G[2] if u<.8 else G[3])
    if back: pass
    elif side:
        l[b,32]=G[0]
        for x in range(24,29): l[x,25]=K[2]
        for x in(24,25,26,27): l[x,26]=G[1]
        l[28,26]=K[2]; l[28,27]=G[1]
    else:
        for x in range(22,26):
            for y in(31,32,33,34): l[x,y]=G[0] if y==31 or x==22 else G[2] if y==34 or x==25 else G[3]
        for p in((21,25),(22,25),(23,25),(24,25),(25,25),(26,25),(21,26),(22,26),(23,26),(24,26),(25,26),(26,26),(22,27),(23,27),(24,27),(25,27),(23,28),(24,28)): l[p]=K[2]
        for p in((20,26),(21,27),(22,28),(25,28),(26,27),(27,26),(23,29)): l[p]=G[1]
        l[24,29]=G[2]
    return l
TAILS={'down':[(31,39),(39,42.5),(44.6,37.5),(45.4,29.5)],'right':[(21,38),(8,43),(3,37.5),(2.6,29.5)],'up':[(25.6,35),(34,39),(43.5,42.5),(45.6,28.5)]}
def tail(d,PH,amp=1.5,late=1.6,curl=.7,P=None,r0=3.6):
    """a wave runs from the base to the tip, which comes last and moves most"""
    side=d=='right'; n=90; P=P or TAILS[d]; r0,amp=(2.2,amp*.75) if d=='up' else (r0,amp)
    pts=[bez(P,i/n) for i in range(n+1)]; L=[0]
    for a,b in zip(pts,pts[1:]): L.append(L[-1]+math.dist(a,b))
    q=[]
    for i,(x,y) in enumerate(pts):
        t=i/n; a,b=pts[max(0,i-1)],pts[min(n,i+1)]; tx,ty=b[0]-a[0],b[1]-a[1]; m=math.hypot(tx,ty)
        d=amp*t**1.4*math.sin(PH-late*t)+curl*t**5*math.sin(PH-late-.8)
        if side: d=-d
        q.append((x-ty/m*d,y+tx/m*d))
    l={}
    for y in range(0,48):
        for x in range(-8,56):
            e,i=min(((x-a)**2+(y-b)**2,i) for i,(a,b) in enumerate(q))
            t=i/n; rad=r0+(.9-r0)*t**1.15
            if e<=rad*rad:
                a,b=q[max(0,i-1)],q[min(n,i+1)]; tx,ty=b[0]-a[0],b[1]-a[1]; m=math.hypot(tx,ty)
                ox,oy=(x-q[i][0])/rad,(y-q[i][1])/rad; s=-(ox+oy)*.72; u=(ox*ty-oy*tx)/m
                k=1 if s>.35 else 2 if s>-.25 else 3 if s>-.8 else 4
                if L[i]%3.4<1 and abs(u)<.55 and .08<t<.88: k=min(4,k+1)
                l[x,y]=R[max(0,k-1) if t>.93 else k]
    return l
def arm_down(dy,far=False): return sleeve([(16.2,28.4),(16.2,31),(13.8,34+dy)],1.9,1.3)
def arm_right(sw,far=False):
    x0=28.5 if far else 25.5
    l=sleeve([(x0,28.4),(x0-.2+sw*.25,31.2),(x0+sw,34.2-abs(sw)*.22)],1.9,1.35)
    if far: l={p:next((q[min(len(q)-1,q.index(c)+1)] for q in(T,G,K) if c in q),c) for p,c in l.items()}
    return l
head=g.head_right
def head_right(*a):
    F=head(*a)
    for p in((21,26),(22,26)): F[p]=g.KL; F.line.add(p) # the jaw's outline, once hidden by the tunic
    return F
head=g.head_right
def head_right(*a):
    F=head(*a)
    for p in((21,26),(22,26)): F[p]=g.KL; F.line.add(p) # the jaw's outline, once hidden by the tunic
    return F
