import sys,os,math; sys.path.insert(0,os.path.dirname(__file__))
from paint import *
from beasts import *
# Enemies of the dungeons, with the frames and rows of beasts.py: down, up, right. Run from the repo root
CHITIN=hexs('1c2c30','2c4a3c','46703c','74983c','b8c45c'); SHELLY=hexs('5a3c30','8c6440','bc9454','e0c070','fce8a4')
BRASS=hexs('5a2e28','8c5428','bc8430','e4b848','fce890'); SCARAB=hexs('18203c','22405c','2c6c80','48a49c','a0e4c8')
GREY=hexs('383450','545070','76728c','9c98ac','c4c2cc'); ROCKY=hexs('3c3854','5c5874','827e96','aaa6b8','d4d2dc')
MUD=hexs('2c1c24','4a3028','6c4c32','90703e','bc9c58'); MIRROR=hexs('44609c','6c94c8','a0c8e8','d4f0f8','ffffff')
SNOWSKIN=hexs('34406c','4c6498','7090bc','a0c0d8','d0e8ec'); ROCKRED=hexs('2a1424','4c1c28','7c2c2c','ac4430','d87040')
COOL=hexs('201c30','34303f','4c4856','6a6674','928e98'); GUARD=hexs('1c2040','2c3460','40508c','6478b4','98acd8')
def flash(b,an,t,a=1.0): return b.p.done(flash=.55 if an=='hurt' and t<.5 else 0,alpha=a)
def eyes(b,d,x,y,c,hurt=False,w=2,gap=3.5):
    if d==1: return
    for s in((-1,1) if d==0 else (1,)):
        ex=x+(s*gap if d==0 else gap)
        b.px(ex-w/2,y,c,w,1 if hurt else 2,True)
def beetle(d,an,t):
    b=B(1); hurt=an=='hurt'; w=t*tau if an=='walk' else 0; bob=abs(sin(w))*.8
    if an=='flip':
        k=sin(t*tau)*2.5
        b.ball(0,8,13,8,CHITIN); b.ball(0,11,11,7,SHELLY)
        for i in range(3): b.limb(-7+i,8+i*3,7-i,8+i*3,.5,.5,[SHELLY[1],SHELLY[1]],edge=False)
        for s in(-1,1):
            for i,h in enumerate((0,1,2)):
                x=s*(3+i*4); ph=k*(1 if (i+(s>0))%2 else -1); b.curve([(x,13),(x+s*3,19+ph*.5),(x+s*2+ph*s,23-i*2+ph)],1.5,.8,MANE)
        hx,hy=(0,3) if d!=2 else (12,7)
        if d!=1: b.ball(hx,hy,5,3.6,CHITIN); b.px(hx-3,hy,LINE,2,1); b.px(hx+1,hy,LINE,2,1)
        return flash(b,an,t)
    def legs():
        for s in(-1,1):
            for i in range(3):
                st=sin(w+i*2+(s>0)*pi)*1.8 if w else 0
                if d==2: x=-8+i*8+s*1.5; b.curve([(x,8+bob),(x+(i-1)*3+st,6 if s<0 else 5),(x+(i-1)*4+st*1.4,1+(s<0)*2)],1.6,1,MANE)
                else: y=6+i*4; b.curve([(s*9,y+3),(s*14,y+3+st*.3),(s*15,y-2+st)],1.7,.9,MANE)
    legs()
    def head(x,y):
        b.ball(x,y,6,5,CHITIN)
        for s in(-1,1): b.curve([(x+s*3,y-2),(x+s*7,y-3),(x+s*5.5,y-7)] if d==0 else [(x+4,y+s*2),(x+8,y+s*3),(x+10,y+s*1)],1.5,.7,BONE)
        eyes(b,d,x,y,(255,176,60),hurt,gap=2.6 if d==0 else 1.5)
    if d==1: head(0,23+bob)
    cx,cy=(0,13+bob) if d!=2 else (-2,12+bob); rx,ry=(12.5,11.5) if d!=2 else (14,9.5)
    b.ball(cx,cy,rx,ry,CHITIN)
    if d!=2: b.limb(cx,cy+ry-2,cx,cy-ry+3,.6,.6,hexs('1c2c30','1c2c30'))
    else: b.limb(cx-10,cy+1,cx+11,cy+2,.6,.6,hexs('1c2c30','1c2c30'))
    thorns=[(-8,6),(0,9.5),(8,6),(-10,-1),(10,-1),(-4,3),(4,3)] if d!=2 else [(-10,4),(-3,8),(5,7),(-7,1),(1,2)]
    for x,y in thorns: b.poly([(cx+x-2.2,cy+y-1),(cx+x+(x*.25 if d!=2 else -2),cy+y+5),(cx+x+2.2,cy+y-1)],BONE)
    if d==0: head(0,8+bob)
    elif d==2: head(12,9+bob)
    return flash(b,an,t)
def sentry(d,an,t):
    b=B(1); hurt=an=='hurt'; w=t*tau if an in('walk','charge') else 0; go=an=='charge'; wind=an=='windup'
    bob=abs(sin(w))*1 if w else 0; y=16+bob-(1.5 if wind else 0); side=d==2
    def key():
        x,yy=(0,y+1) if d==1 else (-10,y+2) if side else (0,y+13)
        sp=cos(t*tau*(3 if wind else 1)); 
        if d==0: return
        b.limb(x,yy,x-(4 if side else 0),yy,1.2,1.2,BRASS)
        for s in(-1,1): b.ball(x-(5 if side else 0)+(0 if side else s*3.6*abs(sp)+s),yy+(s*3.6*abs(sp)+s if side else 0),2.6 if side else 1.2+1.6*abs(sp),1.2+1.6*abs(sp) if side else 3,BRASS)
    if side: key()
    for i,s in enumerate((-1,1)):
        lx=s*4.5 if not side else s*2; sw=sin(w+i*pi)*3
        b.limb(lx,9,lx+(sw if side else 0),3+max(0,sw)*.7,1.6,1.6,STEEL); b.ball(lx+(sw+1 if side else 0),2.2+max(0,sw)*.7,3.2,2,BRASS)
    b.ball(0,y,9 if not side else 8,9,BRASS)
    b.limb(-8 if not side else -7,y-4,8 if not side else 7,y-4,1.2,1.2,STEEL)
    if d==0: b.ball(0,y+1,4,4,BONE); a=t*tau*(4 if wind else 1); b.limb(0,y+1,sin(a)*3,y+1+cos(a)*3,.6,.6,hexs('1b162e','1b162e'),edge=False)
    hy=y+13+(1 if go else 0); hx=2 if side else 0
    b.ball(hx,hy,7,6,STEEL); b.poly([(hx-5,hy+4),(hx,hy+11),(hx+5,hy+4)],BRASS)
    if d!=1:
        c=(255,80,60) if (go or wind) else (255,210,90)
        ex=hx+(3 if side else 0); b.ball(ex,hy,3.4 if not side else 2.6,3.2,VOID)
        if hurt: b.px(ex-2,hy,c,4,1,True)
        else: b.ball(ex+(.5 if side else 0),hy,1.8,1.8,[c,c],edge=False,glow=True)
    def arm(s):
        ax=s*11 if not side else 2
        if go: tip=(ax*.6,y-8) if d==0 else (ax*.6,y+14) if d==1 else (18,y)
        elif wind: tip=(ax*1.2,y+12) if not side else (-8,y+8)
        else: tip=(ax*1.15,y-7) if not side else (9,y-3)
        b.limb(ax*.75,y+4,ax,y,2.2,1.8,STEEL); b.limb(ax,y,*tip,1.8,.6,STEEL,lift=.25); b.ball(ax,y,2.2,2.2,BRASS)
    for s in((-1,1) if not side else (1,)): arm(s)
    if not side: key()
    return flash(b,an,t)
def scarab(d,an,t):
    b=B(1); hurt=an=='hurt'; w=t*tau if an=='walk' else 0; bob=abs(sin(w))*.7
    for s in(-1,1):
        for i in range(3):
            st=sin(w*2+i*2+(s>0)*pi)*1.5 if w else 0
            if d==2: x=-4+i*4; b.curve([(x,6),(x+(i-1)*3+st,5 if s<0 else 4),(x+(i-1)*4+st,1+(s<0)*1.5)],1.2,.8,GOLDR)
            else: y=4+i*4; b.curve([(s*5,y+3),(s*10,y+4),(s*11,y+st)],1.3,.8,GOLDR)
    def head(x,y):
        b.ball(x,y,5,3.8,GOLDR)
        for s in(-1,1): b.limb(x+(s*2 if d!=2 else 3),y+(-2 if d==0 else 2 if d==1 else s*1.5),x+(s*4 if d!=2 else 7),y+(-5 if d==0 else 5 if d==1 else s*3),1,.6,GOLDR)
        eyes(b,d,x,y,(255,70,50),hurt,gap=2.2 if d==0 else 1.5)
    if d==1: head(0,18+bob)
    cy=10+bob
    if d==2: b.ball(-1,cy,9.5,7,SCARAB); b.limb(-8,cy+2,6,cy+3,.5,.5,hexs('18203c','18203c')); b.px(-4,cy+4,(200,255,230),3,1)
    else: b.ball(0,cy,8.5,9,SCARAB); b.limb(0,cy+7,0,cy-7,.6,.6,hexs('18203c','18203c')); b.px(-5,cy+4,(200,255,230),2,2); b.ball(0,cy+(8 if d==0 else -8)*0,0.1,0.1,SCARAB,edge=False)
    if d==0: head(0,6+bob)
    elif d==2: head(9,8+bob)
    if d!=2: b.ball(0,cy+(3 if d==0 else 0),2.2,2.2,GOLDR)
    return flash(b,an,t)
def gargoyle(d,an,t):
    b=B(1); hurt=an=='hurt'; stone=an=='statue'; leap=an=='leap'; wind=an=='windup'
    R=GREY if stone else ROCKY; side=d==2
    up=0 if stone else (5 if leap else sin(t*tau)*.8)
    y=13+up-(2 if wind else 0); flap=sin(t*tau*(2 if leap else 1))*3 if not stone else -4
    for s in(-1,1):
        if side:
            x=-3+s*1.5; tip=(-15-s,y+16+flap+s*2); pts=[(x,y+6),(x-4,y+14+flap*.5),tip,(x-10,y+7+flap*.4),(x-12,y+2),(x-6,y+3),(x-5,y-3)]
        else:
            sp=11 if stone else 17; pts=[(s*5,y+6),(s*11,y+15+flap*.6),(s*sp+s*3,y+14+flap),(s*sp,y+5+flap*.5),(s*(sp+2),y-1+flap*.3),(s*11,y+2),(s*7,y-3)]
        if d!=1: b.poly(pts,R)
        if side and s<0: continue
    if stone: b.poly([(-12,0),(12,0),(10,5),(-10,5)],GREY)
    for s in(-1,1):
        lx=s*6 if not side else s*2
        b.ball(lx,y-6+(3 if leap else 0),4.4,4,R); b.ball(lx+(2 if side else 0),max(2.2,y-10+(2 if leap else 0))+(3 if stone else 0),3.6,2.2,R)
    b.curve([(-6 if side else 3,y-4),(-13 if side else 10,y-8),(-15 if side else 13,y-2+sin(t*tau)*(0 if stone else 2))],2,1,R)
    b.ball(0,y,8,8.6,R)
    hy=y+11-(2 if wind else 0); hx=3 if side else 0
    b.ball(hx,hy,7,6.4,R)
    for s in(-1,1): b.curve([(hx+s*4,hy+3),(hx+s*8,hy+6),(hx+s*(7 if not side else 5),hy+11)],2,.6,BONE if not stone else GREY)
    if d!=1:
        ex=hx+(3 if side else 0)
        b.ball(ex,hy-2.6,3.8 if not side else 3,2.4,R)
        for s in((-1,1) if not side else (0,)):
            if stone: b.px(ex+s*3-1,hy+1,LINE,2,1)
            else: b.px(ex+s*3-1,hy+1,(255,170,50) if not hurt else (255,110,110),2,2 if not hurt else 1,True)
        if leap or wind: b.px(ex-2,hy-3,VOID[0],4,2)
        else: b.px(ex-2,hy-3,LINE,4,1)
    if d==1:
        for s in(-1,1):
            sp=11 if stone else 16; b.poly([(s*3,y+6),(s*10,y+15+flap*.6),(s*sp+s*3,y+14+flap),(s*sp,y+4+flap*.5),(s*(sp+1),y-2),(s*9,y+1),(s*3,y-3)],R)
    if not side:
        for s in(-1,1):
            if d==0: b.limb(s*6,y+3,s*(5 if not leap else 10),y-6 if not leap else y-4,2.4,1.8,R); b.ball(s*(5 if not leap else 10),(y-7 if not leap else y-5),2.4,2,R)
    else: b.limb(2,y+2,9 if not leap else 14,y-6 if not leap else y,2.4,1.8,R); b.ball(9 if not leap else 14,y-6 if not leap else y,2.4,2,R)
    if stone: b.px(-3,y+3,GREY[0],1,5); b.px(-2,y+2,GREY[0],2,1)
    return flash(b,an,t)
def mire(d,an,t):
    b=B(1); hurt=an=='hurt'; cast=an=='cast'; sink=t if an=='sink' else 0
    b.ball(0,3,13,4.4,MUD)
    b.ball(0,3.4,9,2.6,hexs('1e3a3c','2e5a44','48804a'),edge=False)
    if sink<.85:
        drop=sink*30; sw=0 if cast else sin(t*tau)*2.5 if an!='sink' else 0; lean={0:0,1:0,2:3}[d]
        def P(x,y): return (x,max(3,y-drop))
        wx,wy=sw+lean+(5 if cast and d==2 else 0),19+(-2 if cast else 0)
        b.curve([P(0,3),P(-sw*.5,11),P(wx,wy)],5.5,3.6,MUD)
        if wy-drop>2:
            b.ball(*P(wx,wy+3),5.5,5,MUD)
            for i,a in enumerate((-.95,-.32,.32,.95)):
                curl=sin(t*tau+i)*.18 if not cast else .0; L=10-abs(a)*2+(2 if cast else 0); a2=a*(1.35 if cast else 1)+curl+(.5 if d==2 else 0)
                m=(wx+sin(a2)*6,wy+4+cos(a2)*6); e=(wx+sin(a2*.8)*L+(1 if d!=2 else 3),wy+4+cos(a2*.8)*L)
                b.curve([P(wx,wy+4),P(*m),P(*e)],2.2,1,MUD)
            side=-1 if d!=1 else 1
            b.curve([P(wx+side*3,wy+1),P(wx+side*8,wy+3),P(wx+side*9,wy+7+(2 if cast else 0))],2.2,.9,MUD)
            if d!=1:
                ex=wx+(1 if d==2 else 0); b.ball(*P(ex,wy+3),3,2.6,VOID)
                if wy+3-drop>3:
                    if hurt: b.px(ex-2,wy+3-drop,(255,130,130),4,1,True)
                    else: b.px(ex-1,wy+4-drop,(190,255,90),2,2,True)
            if cast and t>.4: b.ball(*P(wx+(4 if d==2 else 0),wy+15),3.4,3.2,MUD)
    for i in range(6): x=-11+i*4.4; b.ball(x,2+sin(i*2.1+t*tau)*.8,2.6,1.8,MUD)
    if an=='sink' and t>.2:
        for s in(-1,1): b.ball(s*(6+t*6),7-t*3,1.6,1.6,MUD)
    return flash(b,an,t)
def frost(d,an,t,cracked=False):
    b=B(1); hurt=an=='hurt'; w=t*tau if an=='walk' else 0; bob=abs(sin(w))*.8 if w else sin(t*tau)*.3
    for s in(-1,1):
        for i in(0,1):
            st=sin(w+i*pi+(s>0)*pi)*2 if w else 0
            x=(-8+i*14+s) if d==2 else s*(9+i*2); y=2+(s<0 and d==2)*1.5+i*(0 if d==2 else 4)
            b.limb(x*.8,y+6,x+(st if d==2 else 0),y+max(0,st)*.8,3,2.6,SNOWSKIN)
    def head(x,y):
        b.ball(x,y,6,5.4,SNOWSKIN); eyes(b,d,x,y,LINE,hurt,gap=2.8 if d==0 else 2)
        if d!=1: b.px(x-(1 if d==0 else -4),y-3,LINE,3,1)
    if d==1: head(0,23+bob)
    cx,cy=(0,14+bob) if d!=2 else (-3,14+bob); rx,ry=(13,11) if d!=2 else (12.5,11)
    b.ball(cx,cy-3,rx+1,ry-4,SNOWSKIN)
    b.ball(cx,cy,rx,ry,MIRROR)
    k=rx/13
    b.poly([(cx-6*k,cy+5),(cx,cy+9),(cx+6*k,cy+5),(cx+4*k,cy-2),(cx-4*k,cy-2)],MIRROR,shade=.75)
    for p,q in [((-6,5),(-11,2)),((6,5),(11,2)),((0,9),(0,11)),((-4,-2),(-8,-6)),((4,-2),(8,-6))]:
        b.limb(cx+p[0]*k,cy+p[1],cx+q[0]*k,cy+q[1],.5,.5,hexs('6c94c8','6c94c8'),edge=False)
    g=int(t*6)%6; b.px(cx-7*k+g,cy+6-g*.5,(255,255,255),2,2,True); b.px(cx-8*k+g,cy+3-g*.5,(255,255,255),1,1)
    if cracked:
        dark=hexs('1b162e','1b162e')
        for pts in [[(1,11),(-2,6),(2,2),(-1,-3),(3,-8)],[(-2,6),(-8,4),(-11,-1)],[(2,2),(7,3),(11,0)]]:
            b.curve([(cx+x*k,cy+y) for x,y in pts],.9,.6,dark,edge=False)
        b.poly([(cx-1,cy+2),(cx+4,cy+1),(cx+2,cy-3)],hexs('a83450','d05058'))
    if d==0: head(0,7+bob)
    elif d==2: head(11,10+bob)
    return flash(b,an,t)
def crab(d,an,t,cooled=False):
    b=B(1); hurt=an=='hurt'; w=t*tau if an=='walk' else 0; bob=abs(sin(w))*.8 if w else (0 if cooled else sin(t*tau)*.5)
    R=COOL if cooled else ROCKRED
    for s in(-1,1):
        for i in range(3):
            st=sin(w+i*2+(s>0)*pi)*2 if w else 0
            if d==2: x=-7+i*6; b.curve([(x,9),(x+(i-1)*3+st,11 if s<0 else 8),(x+(i-1)*5+st,1+(s<0)*3)],2,1,R)
            else: y=3+i*3; b.curve([(s*9,y+5),(s*(13+i*2),y+6-i),(s*(15+i*2.5),y-2+st)],1.8,.8,R)
    def claw(x,y,s,big=1):
        o=0 if cooled else max(0,sin(t*tau+s))*1.5
        b.limb(x*.6,y-1,x,y,2.2,2.4,R); b.ball(x,y+1,4.6*big,4*big,R)
        b.poly([(x-3*big,y+3),(x-2*big-o,y+9*big),(x,y+4)],R); b.poly([(x+3*big,y+3),(x+2*big+o,y+9*big),(x,y+4)],R)
    if d==1:
        for s in(-1,1): claw(s*13,17+bob,s)
    if d==2: claw(9,17+bob,-1,.8)
    cy=12+bob; rx=12.5 if d!=2 else 11.5
    b.ball(0,cy,rx,9.5,R)
    for x,y,r in [(-6,5,4),(3,6,4.6),(7,1,3.2),(-2,2,3.4)]: b.ball(x,cy+y,r,r*.75,R)
    cracks=[[(-10,0),(-6,2),(-4,-1),(0,1)],[(0,1),(3,-2),(8,-1),(11,2)],[(-4,-1),(-3,-6)],[(0,1),(1,8),(-2,9)],[(3,-2),(4,-6)]]
    for pts in cracks:
        for p,q in zip(pts,pts[1:]):
            c=VOID[1] if cooled else (255,196,60) if sin(t*tau+p[0])<.3 else (255,240,150)
            for i in range(6): u=i/6; b.px(p[0]+(q[0]-p[0])*u,cy+p[1]+(q[1]-p[1])*u,c,1,1,not cooled)
    if d==0:
        for s in(-1,1):
            b.limb(s*3,cy+6,s*5,cy+13,1.1,1,R); b.ball(s*5,cy+13,2.8,2.8,R)
            if hurt or cooled: b.px(s*5-1.5,cy+13,LINE,3,1)
            else: b.px(s*5-1,cy+14,(255,240,150),2,2,True)
        for s in(-1,1): claw(s*14,13+bob,s,1.05)
    elif d==2:
        b.ball(9,cy+2,2.2,2.2,VOID); b.px(9,cy+2,(190,190,205) if cooled or hurt else (255,240,150),2,1 if cooled or hurt else 2,not cooled)
        claw(13,6+bob,1,1.1)
    if cooled:
        for x,y in [(-7,7),(5,9),(9,3),(-2,10)]: b.px(x,cy+y,(150,200,240),2,1)
        if int(t*4)%2: b.ball(-4,cy+15,2,1.6,SMOKE,edge=False); b.ball(5,cy+17,1.4,1.2,SMOKE,edge=False)
    return flash(b,an,t)
def warden(d,an,t):
    b=B(1); hurt=an=='hurt'; w=t*tau if an=='walk' else 0; bob=abs(sin(w))*1.2 if w else sin(t*tau)*.3; side=d==2
    for i,s in enumerate((-1,1)):
        lx=s*4 if not side else s*1.5; sw=sin(w+i*pi)*3
        b.limb(lx,8,lx+(sw if side else 0),2+max(0,sw)*.7,2.8,3.2,MANE)
    y=16+bob
    b.poly([(-9,y+8),(9,y+8),(12 if not side else 8,3),(-12 if not side else -9,3)],GUARD)
    b.ball(0,y+4,10 if not side else 7.5,8,GUARD); b.limb(-9 if not side else -6,y-1,9 if not side else 6,y-1,1.6,1.6,MANE)
    if d==0: b.px(-1.5,y-2,GOLDR[3],3,3)
    hy=y+15; hx=1 if side else 0
    b.ball(hx,hy,6.4,6.6,STEEL)
    if d!=1:
        ex=hx+(3 if side else 0); b.poly([(ex-4,hy+1.5),(ex+4,hy+1.5),(ex+3.5,hy-4),(ex-3.5,hy-4)] if not side else [(ex-2,hy+1.5),(ex+3,hy+1.5),(ex+3,hy-3),(ex-2,hy-3)],VOID)
        for s in((-1,1) if not side else (0,)): b.px(ex+s*2.4-1,hy-1,(255,224,100),2,1.4,True)
    b.ball(hx,hy+4,9 if not side else 8,3.2,GUARD); b.ball(hx,hy+7,5.4,3.8,GUARD); b.px(hx-1,hy+7,GOLDR[4],2,2)
    lamp=sin(w)*1.5 if w else sin(t*tau)*.8
    lx,ly=(-13,11) if d==0 else (13,11) if d==1 else (11,13)
    b.limb((-8 if d==0 else 8 if d==1 else 2),y+4,lx,ly+7+bob,2.4,1.8,GUARD)
    if d!=1:
        b.ball(lx+lamp,ly+bob,3.6,4.2,GOLDR); b.ball(lx+lamp,ly+bob,2,2.6,hexs('fff0a8','ffffff'),edge=False,glow=True)
    else: b.ball(lx+lamp,ly+bob,3.4,4,GOLDR)
    b.limb(lx+lamp-2,ly+bob+4,lx+lamp+2,ly+bob+4,1,1,STEEL)
    if not side: b.limb(-lx*.65,y+5,-lx,y-3,2.4,2,GUARD); b.limb(-lx,y+9,-lx,2,1,1,BROWN); b.ball(-lx,y+10,2.2,2.6,STEEL)
    return flash(b,an,t)
CRACKED=lambda d,an,t: frost(d,an,t,True)
COOLED=lambda d,an,t: crab(d,an,t,True)
# name: animations as (painter, animation it paints, frames)
def set_of(fn,**an): return {a:(fn,a,n) for a,n in an.items()}
D={'thorn_beetle':set_of(beetle,idle=6,walk=6,flip=6,hurt=4),'sentry':set_of(sentry,idle=8,walk=6,windup=4,charge=4,hurt=4),
 'scarab':set_of(scarab,idle=6,walk=6,hurt=4),'gargoyle':set_of(gargoyle,idle=6,statue=1,windup=4,leap=4,hurt=4),
 'mire_hand':set_of(mire,idle=8,cast=4,sink=6,hurt=4),
 'frost_shell':{**set_of(frost,idle=6,walk=6,hurt=4),'idle_cracked':(CRACKED,'idle',6),'walk_cracked':(CRACKED,'walk',6),'hurt_cracked':(CRACKED,'hurt',4)},
 'magma_crab':{**set_of(crab,idle=6,walk=6,hurt=4),'idle_cooled':(COOLED,'idle',6),'walk_cooled':(COOLED,'walk',6),'hurt_cooled':(COOLED,'hurt',4)},
 'warden':set_of(warden,idle=6,walk=6)}
def sheets(name):
    o={a:strip([[fn(d,an,i/n) for i in range(n)] for d in range(3)]) for a,(fn,an,n) in D[name].items()}
    if name!='warden':
        fn=D[name]['hurt'][0]
        o['die']=strip([[fn(d,'hurt',0),fn(d,'hurt',.6)]+[puff(48,48,24,26,i/6) for i in range(6)] for d in range(3)])
    return o
def shot(paint): # square frames, pointing right
    def frame(i):
        p=Pic(16,16); paint(p,i); return p.done()
    return strip([[frame(i) for i in range(4)]])
def mud(p,i):
    p.ball(9,8,5,4.5,MUD); p.ball(4,8+(i%2)*2-1,2.2,2,MUD); p.ball(2,8-(i%2)*2+1,1.2,1.2,MUD)
def mirror(p,i):
    p.poly([(15,8),(8,4),(2,8),(8,12)],MIRROR); p.poly([(13,8),(8,6),(5,8)],MIRROR,shade=.95); p.px(4+i*2,7,(255,255,255),2,2)
if __name__=='__main__':
    for n in sys.argv[1:] or list(D):
        os.makedirs('assets/art/'+n,exist_ok=True)
        for a,im in sheets(n).items(): im.save(f'assets/art/{n}/{a}.png')
    mud_art,mirror_art=shot(mud),shot(mirror)
    mud_art.save('assets/art/shots/mud.png'); mirror_art.save('assets/art/shots/mirror.png')
