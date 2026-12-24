from lib import *
G=GOLD; S=STEEL
def lit(c,x0,y0,x1,y1,ramp,i):   # bevelled plate
    c.r(x0,y0,x1,y1,ramp[i]); c.r(x0,y0,x1,y0,ramp[i+1]); c.r(x0,y0,x0,y1,ramp[i+1]); c.r(x0,y1,x1,y1,ramp[i-1]); c.r(x1,y0+1,x1,y1,ramp[i-1])
def stud(c,x,y): c.p(x,y,G[4]);c.p(x+1,y,G[3]);c.p(x,y+1,G[2]);c.p(x+1,y+1,G[0])
# ---------------------------------------------------------------- gate
HEAD="""
.oo.......
o54o......
o54o......
o543o.....
o5443o..oo
.o5443oo34
.oo4433o45
..oo333345
.o44o34445
o4435o4445
.oo33oo445
..oxeeoo45
..ooxeeo45
...o333445
...o234435
....o23435
....o23434
....o2o344
....o33344
.....oo333
.......ooo""".split()
def head(c,cx,y0):     # cx: left of the two middle columns
    pal={str(i+1):G[i] for i in range(5)}; pal.update(o=O,e=RED[3],x=RED[2])
    dark={str(i+1):G[max(0,i-1)] for i in range(5)}; dark.update(o=O,e=RED[3],x=RED[2])
    iv={str(i+1):IVORY[i] for i in range(5)}; ivd={str(i+1):IVORY[max(0,i-1)] for i in range(5)}
    for y,row in enumerate(HEAD):
        for x,ch in enumerate(row):
            if ch=='.': continue
            horn = y<6 and x<6
            c.p(cx-9+x,y0+y,iv[ch] if horn and ch in iv else pal[ch])
            c.p(cx+10-x,y0+y,ivd[ch] if horn and ch in ivd else dark[ch])
def scales(c,x0,y0,x1,y1):  # overlapping steel scales, 6 wide and 4 high
    T=["o4433o","o3332o","3o22o3","33oo32"]
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            r,yy=divmod(y-y0,4); xx=(x-x0+(3 if r%2 else 0))%6
            t=int(["044330","043320","304203","330033"][yy][xx]); 
            sh=(x>x0+(x1-x0)*.7)+(y>y0+27)*0
            c.p(x,y,S[0] if t==0 else S[max(1,t-1-sh)])
def gate():
    c=C(32,80)
    c.r(0,0,31,79,O)
    # top, 32 deep
    lit(c,1,1,30,30,S,3)
    for x0,y0 in((1,1),(17,1),(1,16),(17,16)): pass
    c.r(4,4,27,27,S[1]); c.r(4,4,27,4,S[0]); c.r(4,4,4,27,S[0]); c.r(5,27,27,27,S[4]); c.r(27,5,27,27,S[4])
    # a row of spine plates down the middle of the top
    lit(c,6,6,25,25,S,2)
    c.r(7,7,24,24,S[2])
    P=["......oo......","....oo54oo....","..oo554433oo..","oo5544443322oo","o544oooo33221o","oo44o54e o221o"]
    for i in range(9):           # gold diamond with an amber stone
        for y in(15-(8-i),16+(8-i)):
            for x in range(15-i,17+i):
                e=x in(15-i,16+i) or i==0
                left=x<16; up=y<16
                t=3 if up and left else 2 if up or left else 1
                c.p(x,y,O if e else G[t] if (x in(16-i,17-i,14+i,15+i)) else S[1])
    for y in range(12,20):
        for x in range(12,20):
            d=math.hypot(x-15.5,y-15.5)
            if d<4.3: c.p(x,y,O if d>3.3 else RED[max(1,min(5,int(3.4-(x-15.5)*.5-(y-15.5)*.6)))])
    c.p(14,14,RED[6])
    for x,y in((2,2),(28,2),(2,28),(28,28)): stud(c,x,y)
    c.r(1,30,30,30,S[4]); c.r(1,31,30,31,S[5]); c.p(1,31,S[4]); c.r(26,31,30,31,S[4])
    # front, 48 high
    c.r(1,32,30,78,S[2]); 
    c.r(1,32,30,32,S[1])
    for x0 in(1,27):              # posts
        for i,t in enumerate((4,3,2,1)): c.r(x0+i,33,x0+i,75,S[t] if x0==1 else S[max(1,t-1)])
    c.r(5,33,26,75,O)
    scales(c,6,34,25,74)
    c.r(6,34,25,34,S[0])
    for x in(1,27):
        for y in(33,47,61):
            c.r(x,y,x+3,y,O); c.r(x,y+1,x+3,y+3,G[2]); c.r(x,y+1,x+3,y+1,G[4 if x==1 else 3]); c.r(x,y+3,x+3,y+3,G[1]); c.r(x,y+4,x+3,y+4,O)
            if x>1: c.p(x+3,y+2,G[1])
    head(c,15,37)
    # ring in the jaw
    for y in range(56,71):
        for x in range(8,24):
            d=math.hypot((x-15.5),(y-62.)*1.08)
            if d<7.6 and not(y<58 and 12<x<19):
                if d>6.6 or 3.6<d<4.6: c.p(x,y,O)
                elif d>=4.6: c.p(x,y,G[max(0,min(4,int(2.6-(x-15.5)*.17-(y-62)*.22)))])
    # foot
    c.r(1,74,30,74,O); c.r(1,75,30,78,S[2]); c.r(1,75,30,75,S[4]); c.r(1,78,30,78,S[1])
    for x in(4,10,20,26): c.p(x,76,S[5]);c.p(x+1,77,S[0]);c.p(x,77,S[3])
    c.p(30,75,S[3])
    return c
def dust(c,k,y=79):
    rnd=random.Random(k*7+3)
    for x0 in (2,8,15,22,28):
        x=x0+rnd.randint(-2,2); r=rnd.choice((1,1,2)); u=rnd.randint(0,2)
        for a in range(-r,r+1):
            for b in range(-r,r+1):
                if a*a+b*b<=r*r: c.p(x+a,y-u+b-r+1,STONE[4] if a+b<0 else STONE[3] if b<r else STONE[2])
def gate_open(base):
    fs=[]
    for i,s in enumerate((4,11,18,26,34,41,47,48)):
        c=C(32,80)
        c.a[s:79]=base.a[:79-s]; c.r(0,79,31,79,O)
        if i<6: dust(c,i)
        if i==7:                 # level with the floor and falling away into the dark
            c.a[:]=0; c.r(4,54,27,79-3,O); c.r(5,57,26,75,H('1c1428')); c.r(5,75,26,75,S[0])
            for q in range(5):
                for x in(15-q,16+q):
                    for y in(66-(4-q),66+(4-q)): c.p(x,y,S[1] if y<66 else S[0])
            for x,y in((4,54),(27,54),(4,76),(27,76)): c.p(x,y,CLEAR)
        if i==6: c.r(0,79,31,79,O)
        fs.append(c)
    return strip(fs)
# ---------------------------------------------------------------- machine
BOLT=["......WW","....WWW.","...WWW..","..WWWY..",".WWWWWWY","WWWWWYY.","...WYY..","..WYY...",".WYY....",".YY.....","YY......"]
def gear(c,cx,cy,ro,ri,n,phase,ramp):
    for y in range(int(cy-ro-1),int(cy+ro+2)):
        for x in range(int(cx-ro-1),int(cx+ro+2)):
            dx,dy=x+.5-cx,y+.5-cy; d=math.hypot(dx,dy); a=math.atan2(dy,dx)
            tooth=((a/(2*math.pi)*n-phase)%1)<.52
            if d<(ro if tooth else ro-2) and d>=ri:
                v=2.3-(dx*.5+dy*.6)/ro*1.7
                c.p(x,y,ramp[max(0,min(len(ramp)-1,int(v)))])
def machine(k=None):
    c=C(32,80); on=k is not None
    c.r(0,16,31,79,O)
    # top plate
    lit(c,1,17,30,46,S,3); c.r(4,20,27,43,S[2]); c.r(4,20,27,20,S[0]); c.r(4,20,4,43,S[1]); c.r(5,43,27,43,S[4]); c.r(27,21,27,43,S[4])
    for i in range(3): c.r(5,24+i*7,26,24+i*7,S[1])
    for x,y in((2,18),(28,18),(2,44),(28,44)): stud(c,x,y)
    c.r(1,46,30,46,S[4]);c.r(1,47,30,47,S[5]);c.r(24,47,30,47,S[4])
    # front
    c.r(1,48,30,78,S[2]); c.r(1,48,30,48,S[0]); c.r(1,49,1,75,S[4]); c.r(2,49,2,75,S[3]); c.r(29,49,30,75,S[1])
    # pipes to the sides of the dial
    for x in(3,26):
        c.r(x,49,x+2,75,O)
        for j,y in enumerate(range(50,74,4)):
            glow=on and (j-k)%4==0; warm=on and (j-k)%4==1
            c.r(x,y,x+2,y+2,AMBER[3] if glow else AMBER[1] if warm else COPPER[2])
            c.r(x,y,x+2,y,AMBER[5] if glow else AMBER[3] if warm else COPPER[4 if x<9 else 3])
            c.r(x,y+2,x+2,y+2,AMBER[2] if glow else AMBER[0] if warm else COPPER[1])
    cx,cy=16,62
    c.r(6,49,25,75,S[1]); c.r(6,49,25,49,S[0]); 
    g=C(32,80); gear(g,cx,cy,11.6,6,12,(k or 0)/8,GOLD); g.outline(); 
    g.a[:49]=0; g.a[76:]=0; c.blit(g,0,0)
    for y in range(48,76):
        for x in range(4,28):
            d=math.hypot(x+.5-cx,y+.5-cy)
            if d<8: 
                glass=H('241c3c') if not on else (H('6c3438') if d<6.6 and k%2==0 else H('4c2840'))
                c.p(x,y,O if d>=7 else glass)
    pal={'o':None,'W':AMBER[4] if on else S[3],'Y':AMBER[3] if on else S[2]}
    if on and k%2==0: pal['W']=AMBER[5];pal['Y']=AMBER[4]
    c.art(12,57,BOLT,pal)
    if not on:
        for x,y in((10,60),(11,58),(12,57),(10,59),(11,57)): c.p(x,y,S[2])
    # foot
    c.r(1,75,30,75,O); c.r(1,76,30,78,S[2]); c.r(1,76,30,76,S[4]); c.r(1,78,30,78,S[1])
    for x in(3,9,21,27): c.p(x,77,S[5]);c.p(x+1,77,S[0])
    # coil, standing on the top
    t=C(32,80)
    def disc(cy,rx,h,ramp,i0=0):    # a round slab seen from above at an angle
        ry=rx*.36
        for y in range(80):
            for x in range(32):
                u=(x+.5-16)/rx
                if abs(u)<=1:
                    e=ry*math.sqrt(1-u*u)
                    if cy-e<=y+.5<=cy+e: t.p(x,y,ramp[min(len(ramp)-1,3+i0+(u+ (y+.5-cy)/ry*.4<-.35))])
                    elif cy<y+.5<=cy+e+h: t.p(x,y,ramp[max(0,min(len(ramp)-1,int(2.5+i0-u*1.9+(1 if -.75<u<-.35 else 0))))])
    disc(37.5,10.5,3,S)
    t.outline(); 
    for j in range(6):                       # windings, from the bottom
        rx=8.4-j*.72; y=35.5-j*3.1
        tt=t; t=C(32,80)
        heat=on and (j-k*.75)%6<1.5
        disc(y,rx,2.3,AMBER[0:5] if heat else COPPER,0)
        t.outline(); tt.blit(t,0,0); t=tt
    b=C(32,80)
    b.r(14,15,17,18,S[2]); b.r(14,15,14,18,S[4]); b.r(17,15,17,18,S[1]); b.outline()
    inflate(b,lambda x,y:(x-16)**2+(y-11)**2<5.6**2,(AMBER[1:6] if on else S),5.6)
    b.outline()
    if not on: b.p(13,8,S[5]);b.p(14,8,S[5]);b.p(13,9,S[5])
    t.blit(b,0,0); c.blit(t,0,0)
    if on:
        rnd=random.Random([11,5,23,42,8,31,77,64][k])
        ends=[(3,20),(28,21),(3,44),(28,44)]
        two=[(0,3),(1,),(2,1),(0,),(3,1),(2,0),(3,),(1,2)][k]
        for e in two:
            ex,ey=ends[e]; sx,sy=(11 if ex<16 else 20),(9 if ey<30 else 13)
            pts=[(sx,sy)]; n=5
            for i in range(1,n):
                f=i/n; bow=math.sin(f*math.pi)*(-6 if ey<30 else 0); side=math.sin(f*math.pi)*(-5 if ex<16 else 5)*(ey>30)
                j=2 if i%2 else -2
                pts.append((max(1,min(30,round(sx+(ex-sx)*f+side+j*rnd.choice((.5,1))))),max(2,round(sy+(ey-sy)*f+bow+j*rnd.choice((.3,1))))))
            pts.append((ex,ey))
            for a,bb in zip(pts,pts[1:]): 
                c.line(a[0],a[1]+1,bb[0],bb[1]+1,SPARK[1])
            for a,bb in zip(pts,pts[1:]): c.line(*a,*bb,SPARK[3])
            for a,bcol in(((ex,ey),3),((ex-1,ey),1),((ex+1,ey),1),((ex,ey-1),1),((ex,ey+1),1)): c.p(*a,SPARK[bcol])
    return c
# ---------------------------------------------------------------- pressure plate
def plate(on):
    c=C(28,30); T=STONE
    c.r(0,2,27,29,O); c.r(1,3,26,28,T[2])
    c.r(1,3,26,3,T[4]); c.r(1,3,1,28,T[3]); c.r(1,28,26,28,T[0]); c.r(26,4,26,28,T[1])
    for x,y in((0,2),(27,2),(0,29),(27,29)): c.p(x,y,CLEAR)
    for x in(9,18): c.r(x,3,x,5,T[0]); c.p(x+1,3,T[4]); c.p(x+1,4,T[3])
    for x in(12,20): c.r(x,26,x,28,T[0]); c.p(x+1,26,T[3])
    for y in(10,20): c.r(1,y,3,y,T[0]); c.r(1,y+1,3,y+1,T[4])
    for y in(13,22): c.r(24,y,26,y,T[0]); c.r(24,y+1,26,y+1,T[3])
    for x,y in((5,4),(14,4),(2,15),(22,27),(7,27),(25,8)): c.p(x,y,T[1])
    c.r(4,6,23,25,O)
    y0=8 if on else 4
    def up(y): return y+y0-4
    if on:
        c.r(5,7,22,24,H('4a2a34')); 
        ramp=GOLD
    x0,x1=5,22
    top,bot=(9,24) if on else (4,20)
    if not on:
        c.r(4,3,23,24,O); c.r(5,21,22,23,G[1]); c.r(5,21,22,21,G[2]); c.r(5,23,22,23,G[0]); c.r(5,21,5,23,G[2])
    c.r(5,top,22,bot,G[2])
    c.r(5,top,22,top,G[4] if not on else G[1]); c.r(5,top,5,bot,G[3] if not on else G[1]); c.r(22,top+1,22,bot,G[1]); c.r(6,bot,22,bot,G[1] if not on else G[3])
    if not on: c.r(5,20,22,20,G[3]); c.p(5,4,H('ffffff')); c.p(6,4,H('ffffff'))
    # emblem: the sun behind the moon
    ex,ey=14,(12 if not on else 17)
    if on: c.r(6,10,21,23,H('b86c30'))
    for y in range(top+1,bot):
        for x in range(6,22):
            dx,dy=x+.5-ex,y+.5-ey; d=math.hypot(dx,dy); ax,ay=abs(dx),abs(dy)
            ray=5.6<d<7.9 and (min(ax,ay)<1 or (abs(ax-ay)<.6 and d<7.2))
            if on:
                if d<3.7: c.p(x,y,O if d<3 or dx+dy<0 else G[0])
                elif d<5.2: c.p(x,y,AMBER[5] if dx+dy<1 else AMBER[4])
                elif ray: c.p(x,y,AMBER[3])
            else:
                if d<5.2:
                    moon=math.hypot(dx-1.4,dy-1.4)<3.7
                    c.p(x,y,G[1] if moon else G[4] if dx+dy<1 else G[3])
                    if moon and math.hypot(dx-.4,dy-.4)>3.6: c.p(x,y,G[0])
                elif ray: c.p(x,y,G[0] if min(ax,ay)<1 else G[1])
    if on:
        c.r(5,7,22,8,O); c.r(5,9,22,9,G[0]); c.r(5,25,22,25,AMBER[2]); c.r(4,8,4,25,AMBER[1]);c.r(23,8,23,25,AMBER[1]); c.r(5,25,22,25,AMBER[2])
    return c
# ---------------------------------------------------------------- torch
def stand(on):
    c=C(16,64)
    W={}                            # half width by row
    for y,w in {30:6.6,31:6.6,32:6,33:6,34:5,35:4,36:3}.items(): W[y]=w
    for y in range(37,56): W[y]=2
    for y in (38,39): W[y]=3
    for y in range(40,54): W[y]=2
    for y,w in W.items():
        for x in range(16):
            u=(x+.5-8)/w
            if abs(u)<1:
                i=4 if -.72<u<-.35 else 3 if u<.05 else 2 if u<.55 else 1
                if 40<=y<54: i=(4,3,2,1)[x-6]; i=max(0,i-(2 if (y+x)%4==0 else 0))   # twisted iron
                c.p(x,y,S[i])
    for x in range(5,11): c.p(x,38,G[[4,4,3,2,2,1][x-5]]);c.p(x,39,G[[3,2,2,1,1,0][x-5]])
    # clawed foot
    F=["...o4321o...","..o443221o..",".o44o32o21o.","o54oo32oo21o","o4o.o21o.o1o","ooo.o21o.ooo",".....oo....."]
    pal={str(i):S[i] for i in range(6)}; pal['o']=O
    c.outline()
    c.art(2,54,["....4321....","..o443221o..",".o4433221 1o".replace(' ',''),"o44oo32oo21o"],pal)
    c.art(1,56,["..o44332211o..",".o443o32o221o.","o544oo32oo211o","o54o.o32o.o21o",".oo..o21o..oo.","......oo......"],pal)
    # bowl rim
    for y in range(24,31):
        for x in range(16):
            u=(x+.5-8)/7; v=(y+.5-27.3)/3.4; d=u*u+v*v
            if d<=1.0: c.p(x,y,S[5] if (u<-.1 and v<.3) else S[4] if u<.45 else S[3])
            u2=(x+.5-8)/5.2; v2=(y+.5-27.)/2.1
            if u2*u2+v2*v2<=1: c.p(x,y,O)
    c.r(2,31,13,31,G[2]); c.r(2,31,6,31,G[4]); c.r(11,31,13,31,G[1])
    for x,y,h in((4,26,1),(6,25,2),(8,26,1),(9,25,2),(11,26,1),(5,27,2),(7,27,1),(10,27,2)):
        c.p(x,y,(AMBER[3] if on else STONE[h])); c.p(x+1,y,(AMBER[2] if on else STONE[h-1]))
    c.outline()
    return c
def flame(k,n=8):
    ph=2*math.pi*k/n; w,h=16,64
    F=np.zeros((h,w))
    tips=[(0,0,20.5,6.2,1.),(-4.2,2.1,12.5,2.7,.85),(4.3,4.4,14,2.6,.85)]
    for y in range(h):
        for x in range(w):
            best=0
            for x0,p,ht,wd,s in tips:
                H1=ht+2.2*math.sin(ph+p)
                q=(29.5-(y+.5))/H1            # 0 at the bottom, 1 at the tip
                if -.12<q<1:
                    cxx=8+x0*(1-q*.35)+ (0.3+2.6*q)*q*math.sin(ph-q*4.2+p)
                    wide=wd*(math.sqrt(max(0,1-((q-.2)/.32)**2)) if q<.2 else 1)*( (1-((q-.2)/.8))**.85 if q>=.2 else 1)
                    if wide>0:
                        d=abs(x+.5-cxx)/wide
                        if d<1: best=max(best,(1-d**1.5)*(1-q*.8)*s+.04)
            # a lick that comes off the tip and dies
            f=((k+2)/n)%1; yy=12-f*9; xx=8+2.6*math.sin(2*math.pi*f*.5+2.2); r=2.2*math.sin(math.pi*min(1,f+.12))+.2
            dd=math.hypot(x+.5-xx-(yy-y)*.25,(y+.5-yy)*(.45 if y<yy else .9))/r
            if f<.8 and dd<1: best=max(best,.36-.25*dd)
            F[y,x]=best
    for y in range(h):
        for x in range(w):
            u=(x+.5-8)/5.6
            if y>26 and (abs(u)>=1 or y+.5>27+2.6*math.sqrt(1-u*u)): F[y,x]=0
            elif y>26 and F[y,x]>0: F[y,x]=max(F[y,x],.6)
    c=C(w,h)
    cols=[H('c8303c'),H('f05c2c'),H('ff9c34'),H('fcd058'),H('fff4b8')]
    for y in range(h):
        for x in range(w):
            v=F[y,x]
            if v>0: c.p(x,y,cols[0 if v<.2 else 1 if v<.38 else 2 if v<.58 else 3 if v<.77 else 4])
    return c
def torch_on(k):
    c=stand(True); f=flame(k); c.blit(f,0,0)
    # rim in front of the fire, lit warm
    for x in range(16):
        u=(x+.5-8)/7
        for y in range(28,31):
            v=(y+.5-27.3)/3.4
            u2=(x+.5-8)/5.2; v2=(y+.5-27.)/2.1
            if u*u+v*v<=1 and u2*u2+v2*v2>1 and y+.5>27: c.p(x,y,AMBER[4] if abs(u)<.45 else AMBER[3] if u<0 else IVORY[2])
    return c
if __name__=='__main__':
    g=gate(); save(g,'placeholder_gate/closed.png'); save(gate_open(g),'placeholder_gate/open.png')
    save(machine(),'placeholder_machine/off.png'); save(strip([machine(k) for k in range(8)]),'placeholder_machine/on.png')
    save(plate(0),'placeholder_pressure_plate/off.png'); save(plate(1),'placeholder_pressure_plate/on.png')
    save(stand(False),'placeholder_torch/off.png'); save(strip([torch_on(k) for k in range(8)]),'placeholder_torch/on.png')
