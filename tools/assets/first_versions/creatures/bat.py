from lib import *
N='placeholder_bat/'
HI=(214,186,255);LT=(166,126,240);MD=(122,82,204);SH=(84,54,158);DP=(56,36,112)
R0=(255,240,176);R1=(250,196,92);R2=(218,128,64);R3=(160,78,62)
M0=(255,160,140);M1=(236,98,122);M2=(192,56,112);M3=(136,38,98)
WH=(255,255,255);A0=(255,232,110);A1=(248,164,48);PK=(248,140,160)
def fur(cx,cy,rx,ry,flash=0):
    l=L()
    for (x,y) in ell(cx,cy,rx,ry):
        d=math.hypot((x-cx)/rx+.38,((y-cy)/ry+.48)*.95)
        l[(x,y)]=HI if d<.30 else LT if d<.68 else MD if d<1.12 else SH if d<1.40 else DP
    return l
def curve(a,c,b,n=6):
    return [((1-t)**2*a[0]+2*t*(1-t)*c[0]+t*t*b[0],(1-t)**2*a[1]+2*t*(1-t)*c[1]+t*t*b[1]) for t in [i/n for i in range(n+1)]]
def wing(sx,sy,arm,fan,ln=1.0,back=0,far=0,al=7.0,sq=1.0):
    """right wing. arm: angle of the upper bone (deg, up positive); fan: angles of the 3 fingers"""
    p=lambda o,a,r:(o[0]+r*sq*math.cos(math.radians(a)),o[1]-r*math.sin(math.radians(a)))
    S=(sx,sy);w=p(S,arm,al);T=[p(w,a,r*ln) for a,r in zip(fan,(10.5,10.5,9))]
    root=(sx-1,sy+(3 if back else 5))
    pts=[S,w,T[0]];P=[S,w]
    chain=T+[root];cr=[]
    for i in range(3):
        a,b=chain[i],chain[i+1];m=((a[0]+b[0])/2,(a[1]+b[1])/2);hub=w if i<2 else ((w[0]+S[0])/2,(w[1]+S[1])/2)
        k=(m[0]+(hub[0]-m[0])*.52,m[1]+(hub[1]-m[1])*.52)
        cr.append(curve(a,k,b)); P+=cr[-1][:-1]
    P.append(root)
    l=L();c=[M1,M2,M3] if not back else [M1,M2,M3]
    if far:c=[M2,M3,M3]
    for (x,y) in poly(P):
        # tone by distance along the membrane: light near the bones, dark in the folds
        d=math.hypot(x-w[0],y-w[1])
        l[(x,y)]=c[0]
    for i,(a,b) in enumerate(((T[0],T[1]),(T[1],T[2]),(T[2],root))):
        hub=w if i<2 else S
        for (x,y) in poly([hub,a]+cr[i]+([] if i<2 else [w])):
            # second half of every panel is shaded
            va=(a[0]-w[0],a[1]-w[1]);vb=(b[0]-w[0],b[1]-w[1]);v=(x-w[0],y-w[1])
            aa=abs(va[0]*v[1]-va[1]*v[0])/max(1,math.hypot(*va));bb=abs(vb[0]*v[1]-vb[1]*v[0])/max(1,math.hypot(*vb))
            if (x,y) in l: l[(x,y)]=(c[1] if aa<bb else c[0]) if i<2 else (c[1] if aa>1.8 else c[2])
            if not far and i==0 and math.hypot(*v)>7*ln and aa>=bb and (x,y) in l: l[(x,y)]=M0
    for i in (1,2): l.over(line(w,T[i],M3 if not far else DP))
    b1,b2=(LT,MD) if not far else (SH,DP)
    if back: b1,b2=LT,SH
    l.over(line((S[0],S[1]+1),(w[0],w[1]+1),b2)).over(line(S,w,b1)).over(line(w,T[0],b1))
    l.outline()
    # thumb claw
    x,y=round(w[0]),round(w[1])
    l.over(stamp(["#","c"],x,y-2,{'c':R0,'#':INK}));
    for dx in(-1,1): l.setdefault((x+dx,y-1),INK)
    return l
EAR=["..a....","..ab...",".aabb..",".aabb..",".ahpb..",".ahpbb.","aahqpb.","aahqpbb","aahqppb",".aahqpb","..aahqb"]
def ear(x,y,flip=0,back=0,tilt=0,far=0):
    R=[r[::-1] for r in EAR] if flip else EAR
    if tilt: R=[r for i,r in enumerate(R) if i not in((2,5,8) if tilt>1 else (5,))]
    P={'a':LT,'h':LT,'b':MD,'p':PK,'q':M2}
    if flip:P={'a':SH,'h':SH,'b':MD,'p':PK,'q':M2}
    if back:P={k:(MD if k in'pq' else v) for k,v in P.items()}
    if back:P['q']=SH
    if far:P={'a':SH,'h':SH,'b':DP,'p':M2,'q':M3}
    return stamp(R,x,y+(3 if tilt>1 else 1 if tilt else 0),P).outline()
def ruff(cx,cy,rx,ry,view,grow=0):
    """pale gold collar of tufts, like the ring of light around an eclipsed sun"""
    l=L();n=[150,168,187,206,226,247,270,293,314,334,353,372,390]
    if view==1:n=n[2:-2]
    if view==2:n=[182,202,222,243,264,286,306]
    for i,a in enumerate(n):
        r=math.radians(a);ux,uy=math.cos(r),-math.sin(r)
        k=(3.6 if i%2==0 else 2.4)+grow
        tip=(cx+ux*(rx+k),cy+uy*(ry+k));q=math.radians(a+13),math.radians(a-13)
        base=[(cx+math.cos(t)*(rx-1),cy-math.sin(t)*(ry-1)) for t in q]
        c=R0 if a<215 else R1 if a<300 else R2
        for p in poly([tip]+base): l[p]=c
        l.over(line((cx+ux*rx,cy+uy*ry),tip,c))
    return l.outline()
def feet(xs,y,curl=0):
    l=L()
    for x in xs:l.over(stamp(["sss","c.c","c.c"] if not curl else ["sss","ccc"],x,y,{'c':R0,'s':DP}).outline())
    return l
def eyes(kind,view,x,y):
    P={'#':INK,'y':A0,'o':A1,'w':WH,'p':PK,'m':(110,30,70),'t':M1,'f':(255,250,235),'s':DP}
    l=L()
    if view==0:
        if kind=='open':
            l.over(stamp(["##...........##",".###.......###.",".wy#.......#yw.",".yy#.......#yy.".replace('yy#','y##').replace('#yy','##y'),"..oo.......oo.."],x-7,y-1,P))
        elif kind=='hurt': l.over(stamp(["##.......##",".##.....##.","..##...##..",".##.....##.","##.......##"],x-5,y-1,P))
        elif kind=='dead': l.over(stamp(["#.#.....#.#",".#.......#.","#.#.....#.#"],x-5,y,P))
        if kind=='open': l.over(stamp(["..##.##..",".#f###f#.","..f...f.."],x-4,y+4,P)); l.over(stamp(["ss"],x-1,y+3,P))
        else: l.over(stamp(["#######","#fmmmf#",".#ttt#.","..###.."],x-3,y+4,P))
    elif view==2:
        if kind=='open':l.over(stamp(["##...",".###.",".wy#.",".y##.",".oo.."],x-2,y-1,P)); l.over(stamp(["#....","####.",".f..."],x-0,y+4,P))
        elif kind=='hurt': l.over(stamp(["..##",".##.","##..",".##.","..##"],x-3,y-1,P));l.over(stamp(["#####","#fm##",".##.."],x-1,y+4,P))
        else: l.over(stamp(["#.#",".#.","#.#"],x-1,y,P));l.over(stamp(["#####","#fm##",".##.."],x-1,y+4,P))
    return l
def bat(view,arm,fan,bob=0,kind='open',ln=1.,et=0,sq=0,dx=0,al=7.,curl=0,lean=0):
    o=L();cx=24;cy=20+bob
    if view!=2:
        w=wing(6,-1 if view else 0,arm,fan,ln,view,0,al).shift(cx,cy+1)
        wl=w.mirror(2*cx)
        # lit wing on the left, darker one on the right
        dim={M0:M1,M1:M2,M2:M3,LT:MD,MD:SH}
        w=L({k:dim.get(v,v) for k,v in w.items()})
        b=fur(cx,cy,8.3+sq,7.7-sq)
        e1=ear(cx-9,cy-16+(1 if sq else 0),0,view,et);e2=ear(cx+3,cy-16+(1 if sq else 0),1,view,et)
        if view==0:
            o.over(wl).over(w).over(feet((cx-5,cx+3),cy+8,curl)).over(e1).over(e2)
            body=L(b)
            # cheek tufts, notched silhouette
            for x,y,c in((-9,2,MD),(-9,3,MD),(-8,4,MD),(-10,3,LT),(9,2,SH),(9,3,DP),(8,4,DP),(10,3,SH)): body[(cx+x,cy+y)]=c
            for x,y,c in((-1,-8,LT),(0,-9,LT),(1,-8,MD),(0,-8,LT),(2,-9,MD),(2,-8,MD)): body[(cx+x,cy+y)]=c
            ey=eyes(kind,0,cx,cy-1); body.over(ey.clip(ell(cx,cy,9.5,9)))
            body.over(stamp(['1...2','12.23','.223.'],cx-2,cy-6,{'1':R0,'2':R1,'3':R2}))
            o.over(body.outline())
        else:
            body=L(b)
            for x,y,c in((-1,-8,LT),(0,-9,LT),(1,-8,MD),(0,-8,LT),(2,-9,MD),(2,-8,MD)): body[(cx+x,cy+y)]=c
            o.over(feet((cx-5,cx+3),cy+8,curl)).over(e1).over(e2).over(body.outline())
            # back: spine tufts and wings on top
            o.over(stamp(['1.....2','12...23','122.223','.22223.','..223..'],cx-3,cy-3,{'1':R0,'2':R1,'3':R2}))
            wl2=L({k:v for k,v in wl.items()});o.over(w).over(wl2)
    else:
        cx+=3+dx
        far=wing(0,0,arm,[a+4 for a in fan],ln*.8,0,1,al*.8,.8).mirror(0).shift(cx+1,cy-1)
        near=wing(0,0,arm,fan,ln,0,0,al,.95).mirror(0).shift(cx-3,cy+1)
        rump=fur(cx-6,cy+4,5.4,4.6);tail=stamp(["a...","ab..",".abb","..bb"],cx-14,cy+3,{'a':MD,'b':SH}).outline()
        o.over(far).over(feet((cx-10,cx-5),cy+7,curl)).over(tail).over(rump.outline())
        hx=cx+2;head=fur(hx,cy,7.4+sq,7.2-sq)
        for x,y,c in((8,1,LT),(8,2,MD),(8,3,SH),(9,2,MD),(9,3,SH),(7,4,SH),(8,4,SH)): head[(hx+x,cy+y)]=c
        for x,y,c in((0,-8,LT),(-1,-8,LT),(-1,-9,LT)): head[(hx+x,cy+y)]=c
        o.over(ear(cx+3,cy-16,0,0,max(1,et),1))
        head.over(eyes(kind,2,hx+4,cy-1).clip(set(head)))
        head.outline(); head[(hx+10,cy+1)]=INK; head[(hx+9,cy+1)]=INK
        ne=ear(cx-3,cy-15,0,0,max(1,et));yb=max(y for _,y in ne)
        o.over(head).over(L({k:v for k,v in ne.items() if k[1]<yb}))
        o.over(L({k:v for k,v in near.items() if not(v==INK and k[0]>=cx-2 and k in head and k[1]>cy)}))
    return o
F=[dict(arm=46,fan=(64,24,-14),bob=0),
   dict(arm=30,fan=(36,-2,-40),bob=2,ln=.96),
   dict(arm=12,fan=(8,-28,-66),bob=2,ln=.96,al=6.6),
   dict(arm=-10,fan=(-20,-52,-84),bob=1,ln=.92,al=6.6),
   dict(arm=-30,fan=(-52,-80,-108),bob=0,ln=.95),
   dict(arm=-8,fan=(-72,-98,-122),bob=-1,ln=.85,al=6.3),
   dict(arm=22,fan=(-42,-74,-104),bob=-1,ln=.85,al=6.3),
   dict(arm=50,fan=(18,-24,-62),bob=-1,ln=.88,al=6.5)]
W3=(248,242,255)
def poof(i):
    l=L()
    def cloud(P):
        q=L()
        for (x,y,r) in P:
            for (a,b) in ell(x,y,r,r):
                d=math.hypot(a-x+r*.35,b-y+r*.45)/r
                q[(a,b)]=W3 if d<.62 else HI if d<1.02 else LT if d<1.32 else MD
        l.over(q.outline())
    S={2:[".11.","1112","1223",".33."],1:[".1.","123",".3."]}
    def small(x,y,k): l.over(stamp(S[k],x,y,{'1':W3,'2':HI,'3':LT}).outline())
    def ray(x,y,k):
        l.over(stamp(["..1..","..2..","12221","..2..","..1.."] if k==2 else [".1.","121",".1."],x,y,{'1':R1,'2':R0}).outline() if k==2 else stamp([".1.","121",".1."],x,y,{'1':R1,'2':R0}))
    if i==0: cloud([(24,24,5.2),(18,28,4.6),(30,28,4.6),(20,33,4.2),(28,33,4.2),(24,29,5.2)])
    if i==1:
        cloud([(16,24,3.3),(18,21,2.6)]);cloud([(31,23,3.6),(34,26,2.6)]);cloud([(17,33,3.2),(20,35,2.4)]);cloud([(31,34,3.2)])
        ray(22,26,2)
    if i==2:
        small(11,20,2);small(34,19,2);small(13,32,2);small(33,33,1);small(23,16,1);ray(18,25,1);ray(28,27,1)
    if i==3:
        small(9,17,1);small(37,16,1);small(11,31,1);ray(24,20,1)
    return l
def main():
    save([[bat(v,**f) for f in F] for v in range(3)],48,40,N+'fly.png')
    H=[dict(arm=50,fan=(72,34,-4),bob=1,ln=.95,sq=1,et=2),dict(arm=48,fan=(60,16,-24),bob=2,et=1),dict(arm=26,fan=(30,-12,-52),ln=.95,bob=1,et=1),dict(arm=40,fan=(46,4,-36),bob=0)]
    save([[bat(v,kind='hurt',**f) for f in H] for v in range(3)],48,40,N+'hurt.png')
    D=[dict(arm=50,fan=(72,34,-4),bob=1,ln=.95,sq=1,et=2,kind='hurt'),dict(arm=48,fan=(84,50,14),bob=3,ln=.8,et=1,kind='dead'),dict(arm=46,fan=(92,60,24),bob=6,ln=.75,al=6,kind='dead',curl=1),dict(arm=30,fan=(100,60,20),bob=9,ln=.6,al=6,kind='dead',sq=1,et=2,curl=1)]
    save([[bat(v,**f) for f in D]+[poof(i) for i in range(4)] for v in range(3)],48,40,N+'die.png')
main()
