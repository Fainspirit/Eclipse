from sheet import *; from types import SimpleNamespace as NS
O=H('3a1a34'); SHADE=(48,18,48)
FL=R('cbb28c d8c29c e0cda9 e7d7b6 efe3c8 f8f0dc')
SS=R('4a2038 6e2e3e 94433f b75c44 d27f54 e6a673 f6d3a0'); CS=R('5a2a3c 82404a a65a4c c57a58 dc9c6e edbf90 f9e0b8')
TOP=R('40203a 542a40 643446 74404a 875050')
def floor():
    w,h=256,128; X,Y=grid(w,h); r=random.Random(3); a=noise(w,h,64,32,5); b=noise(w,h,32,32,6); n=noise(w,h,64,32,11)*.6+noise(w,h,32,16,12)*.4
    ph=(Y*16/h+X*3/w+a*2.2+b*.9)%1; on=n+noise(w,h,16,8,14)*.16; t=np.full((h,w),2); t[(n>.55)]=3; t[(n>.52)&(n<=.55)&((X+Y)%2==0)]=3
    strong=on>.60; c=(ph<.13); t[strong&c]=1; t[strong&(ph>=.13)&(ph<.26)]=4; t[(on>.5)&~strong&c]=np.minimum(t[(on>.5)&~strong&c],2); t[(on>.5)&~strong&(ph>=.13)&(ph<.24)]=3
    for _ in range(50):
        x,y=r.randrange(w),r.randrange(h); t[y,x]=r.choice((0,1,1,5))
    return pick(FL,t)
SEQ=[4,3,2,4,3,5,2,3]
def front():
    a,b,t=strata(128,64,12,SEQ,3,46,SS,1.1,16,4,9); r=random.Random(5); n=noise(128,64,16,64,3)[0]
    a[57:60]=pick(SS,t-1)[57:60]
    x=4
    while x<118:   # blocks that broke off
        W=r.randint(6,12); H0=r.randint(4,8); y=61
        for q in range(W):
            e=1 if q in(0,W-1) else 0
            for yy in range(y-H0+e,y+1): a[yy,x+q]=SS[0] if q in(0,W-1) or yy==y-H0+e else SS[6] if yy==y-H0+1 else SS[5] if q<=W//3 else SS[4] if q<W*2//3 else SS[3]
        x+=W+r.choice((2,9,14,19))
    return sand(a,63,7)
def sand(a,y0,seed):
    "sand blown against the foot"
    h,w=a.shape[:2]; n=noise(w,h,16,h,seed)[0]
    for x in range(w):
        y=min(h-2,round(y0-4*n[x]))
        for yy in range(y,h): a[yy,x]=FL[4] if yy==y else FL[2] if yy<h-1 else FL[0]
        a[y-1,x]=SS[0]
    a[h-1]=H('a87f6c'); return a
def cliff(): return strata(128,32,31,[3,4,2,5,3],3,34,CS,1.1,16,5,8)[0]
def foot(a): return sand(a,32,9)
def top():
    w,h=128,64; n=smooth(w,h,7,5); k=np.floor(n*7).astype(int); e=(k<roll(k,0,1))|(k<roll(k,1,0)); lit=(k>roll(k,0,1))|(k>roll(k,1,0))
    t=np.where(k%2==0,2,1); t[k>=5]=2; t[lit]=t[lit]+1; t[e]=0; r=random.Random(2)
    for _ in range(26): x,y=r.randrange(w),r.randrange(h); t[y,x]=0; t[y-1,x]=3
    return pick(TOP,t)
def lip():
    "slabs of pale sandstone"
    a=new(128,16); r=random.Random(8); x=0; S6=R('5a2a3c 9c5f52 c98f6c e2b385 f2d3a4 fcecc8')
    while x<128:
        W=r.choice((9,11,13,16,18)); W=W if 128-x-W>=9 else 128-x; D=r.choice((5,6,6,7))
        for q in range(W):
            e=1 if q in(0,W-1) else 0
            for y in range(D+2-e):
                a[y,x+q]=S6[5] if y==0 else S6[4] if y==1 else S6[1] if q==W-1 or y==D-e else S6[0] if y>=D+1-e else S6[4] if q==0 else S6[3] if y<4 else S6[2]
        if W>11: q=r.randint(3,W-5); a[3,x+q]=a[4,x+q+1]=a[3,x+q-1]=S6[1]
        for y in range(2): a[y,x]=S6[2] if x else S6[2]
        x+=W
    return a
def rim(o,sol,rm,d,X,Y):
    o[sol&(rm|(d<=3))]=H('d69c74'); o[sol&(d==1)]=H('9c5f52'); o[sol&(d==2)]=H('f2d3a4'); o[sol&(d==4)&~rm]=H('32162e')
def water():
    W=R('1f8a94 2b9ea2 35a9a9 52beb6 9ce4d0 ecfcec'); o=[]; base=[(5,6),(17,3),(27,11),(10,17),(21,20),(3,27),(15,29),(28,28)]
    for f in range(4):
        p=[((x+1.6*math.cos(f*math.pi/2+i*2)),(y+1.6*math.sin(f*math.pi/2+i*2))) for i,(x,y) in enumerate(base)]
        f1,f2,_=cells(32,32,p); t=np.full((32,32),1); e=f2-f1; n=noise(32,32,8,8,3); t[(e<1.5)&(n>.3)]=2; t[(e<1.0)&(n>.62)]=3
        for i,(x,y) in enumerate(((7,12),(23,25),(25,5))):
            k=(f+i)%4
            if k in(1,2): t[y,x:x+3]=4
            if k==1: t[y,x+1]=5
        o.append(pick(W,t))
    return o
def pit():
    t=np.zeros((32,32),int); X,Y=grid(32,32); row=Y//8; x=(X+row%2*8)%16; t[:]=1; t[(Y%8==0)|(x==0)]=0; t[((Y%8==1)|(x==1))&(t>0)]=2; t[noise(32,32,8,8,4)>.6]=0
    return pick(R('160a1c 1d0e22 261328'),t)
def pit_top():
    a,b,t=strata(32,32,17,[4,3,2,4],2,12,SS,.8,16,5,7); X,Y=grid(32,32); low=pit(); k=(Y+((X+Y)%2)*2)//7
    D=[1,.72,.5,.34]; 
    for i,f in enumerate(D):
        m=k==i; a[m]=(a[m]*np.array([f,f*.95,min(1,f*1.15),1])).astype(np.uint8)
    m=k>=4; a[m]=low[m]
    for x,l in((21,17),(22,24),(23,21)):   # sand that runs down
        for y in range(l): a[y,x]=R('f0d8a8 dcb888 b88a68 8a5c50 5a3440 3a1c34')[min(5,y//5+(1 if (y*3+x)%7==0 else 0))]
    a[...,3]=255; return a
def bank(o,a,m,sol,depth,k,kind):
    if kind=='water': side_bank(o,a,m,FL[5],FL[3],H('c09a72'),H('1f7a88'))
    else: side_bank(o,a,m,H('fcecc8'),H('d69c74'),H('94433f'),H('4a2038'))
    X=0
    for y,x in zip(*np.nonzero(m&(depth<20))):
        d=depth[y,x]; n=np.count_nonzero(depth[:,x]<20)
        if kind=='water':
            c=FL[5] if d==0 else FL[4] if d<=n*.35 else FL[2] if d<=n*.6 else H('c09a72') if d<n-2 else H('ecfcec') if d==n-2 else H('5cc6ba')
            blade={0:4,1:2,3:5,4:3,5:1,9:2,10:4,11:3,17:3,18:5,19:2,21:4,22:2,27:3,28:5,30:2}.get(x,0)   # short grass
            if blade and d<=blade: c=H('8fae54') if d==0 else H('6a9650') if d<blade else H('47744c')
        else: c=H('fcecc8') if d==0 else H('edbf90') if d<=1 else SS[1] if d==2 else SS[4] if d<=n*.6 else SS[1] if x%9==3 else SS[3] if d<n-1 else SS[1]
        o[y,x]=c
def weak():
    f1,f2,i=cells(32,32,jitter(32,32,4,4,17,.3),3,2); g=borders(i); W4=R('a87d62 bd9474 caa380 e6cba2'); r=random.Random(1)
    tn=np.array([r.choice((1,2,2)) for _ in range(20)])[i]; e=(roll(g,1,0)|roll(g,0,1))&~g; a=pick(W4,np.where(e,3,tn)); a[(roll(g,-1,0)|roll(g,0,-1))&~g&~e]=W4[0]; a[g]=H('5a2f3e'); a[g&(noise(32,32,8,8,3)>.6)]=H('34182e'); return a
def ice(a): return remap(a,{'a8dcec':'a8e2e6','c0e8f4':'c0eeee','94cce2':'90d2d8','8ccade':'8accd4','78b8d4':'6cb8c4','5c9cc4':'4aa0b0','d4f4fc':'d8f8f4','f0fcff':'fafffa'})
def ledge(a): return remap(a,{'c0ac9c':'f8e4ba','574a54':'a8745c','b89c80':'e2b385','d8b890':'fcecc8','b08c70':'e2b385','6c5048':'9c5f52','2c2030':'5a2a3c'})
def bridge(a): return remap(a,{'9a6c40':'b88e64','b48450':'cfa87a','8a5e38':'a2764f','3c2830':'4a2638','d8c090':'f2e2b8','8a6c4c':'a8804f','6a4630':'7c4e42','cc9c64':'e4c698','b89a68':'d6bc84'})
def stairs(a): return remap(a,{'ceac80':'dca678','a08468':'b97a5a','7c6458':'94523f','e4c898':'f9e0b8','5e4848':'6e2e3e','3c2c38':'4a2038','574a54':'a8745c','1c4638':'3c3a3a','2f7a4a':'55703c','48a058':'86a04a','7ccf6a':'c4cc74'})
def puddle(): return remap(cave(7,13),{'3a7098':'2b9ea2','4c86ac':'38aeac','28527c':'1f8a94','8cc8d8':'ecfcec','5c9cbc':'9ce4d0','4c4049':'c09a72','2c2636':'a07858'})
def details():
    a=new(256,32); r=random.Random(12)
    for i in range(8):
        c=C(32,32)
        if i%2==0:
            for _ in range(2):    # marks of the wind
                x,y,l=r.randint(3,14),r.randint(5,25),r.randint(9,14)
                for q in range(l): yy=y-round(math.sin(q/l*math.pi)*2); c.px(x+q,yy,'c4a981'); c.px(x+q,yy+1,'f4ead0')
        if i in(1,3,4,6):
            for _ in range(3): x,y=r.randint(4,25),r.randint(4,25); c.rect(x,y,x+1,y,'f0d0a4'); c.px(x+2,y,'b8805f'); c.rect(x,y+1,x+2,y+1,'b8805f')
        if i in(5,7):
            x,y=r.randint(8,20),r.randint(12,22)
            for dx,dy in((-3,-3),(-2,-2),(-1,-1),(0,0),(0,-1),(0,-2),(1,-4),(1,-3),(2,-1),(3,-2),(4,-3)): c.px(x+dx,y+dy,'9c9450' if dy>-3 else 'c0b468')
            c.rect(x-1,y+1,x+2,y+1,'b89a72')
        a[:,i*32:i*32+32]=c.a
    return a
def decor():
    P1=dict(o='3a1a34',a='1f4a48',b='2f7254',c='56a05c',d='94cc70',e='dcf0a4',r='a82858',p='e84878',q='ff94a0',y='ffd868',w='fff6de',x='e4cfa8',z='b08c74',s='7a4a4c',g='6e6238',h='a08c48',i='ccb868',j='ecdc94',k='82404a',l='a65a4c',m='c57a58',n='dc9c6e',t='edbf90',u='2a7c88',v='3cacac')
    def A(x,y,rows,sh=None):
        c=C(32,32); c.art(x,y,rows,P1)
        if sh: c.shadow(*sh,tint=SHADE)
        return c.a
    cactus=A(6,3,"""
.......oqqo.........
.......opyqo........
......ooprooo.......
......odccbbo.......
.....oedcdbabo......
.....odccebabo......
.oo..odccdbabo......
odco.oecdcbebo.oo...
odcboodccdbabooqpo..
oecboodccebabooddo..
.occboecdcbabodcbo..
.odcbbdccdbebdecbo..
..obccdccdbabcbbo...
...ooodccebabbao....
.....oecdcbaboo.....
.....odccdbebo......
.....odccdbabo......
.....occbbbabo......
......oooooooo......""",(16,20.5,8,2.4))
    flower=A(6,5,"""
.....oo...oo........
....oqqo.oqqo.......
....oqppoqppo.......
..ooorppyppro.......
.oqqqpryyyrppoo.....
.oqpppyywyypppqo....
..orppryyyrppqqo....
...oorppyppproo.....
....oqpporqpo.......
....oqro.orqo..oo...
.....oo.boooo.oqqo..
..ooo..obo...oqpyqo.
.odcbo.obo...orpppo.
..odcbbobo.oo.orro..
...oobcbbooddoobo...
.....oobbbdcbobo....
.......obbbbbboo....
........oooooo......""",(16,21.5,8,2))
    skull=A(5,7,"""
.oo................oo.
oxwo..............owxo
owxo..............oxwo
oxwwo..oooooooo..owwxo
.oxwwoowwwwwwwxoowwxo.
..oxwwwwwwwwwwwxwwxo..
...oowwwwwwwwwwxxoo...
....owwwwwwwwwwxzo....
....owoowwwwoowxzo....
....oxosowwososxzo....
....owxoowwooxxxzo....
.....owwwwwwwxxzo.....
......owwwwwxxzo......
......owowwowxzo......
.......owwwwxzo.......
........oooooo........""",(16,22.5,9,2))
    grass=A(6,7,"""
...j......i.....j...
...ij....ji....ji...
....i.j..i..j.ji..j.
.j..hi.i.ih.ij.i.ji.
..i..h.hiih.ih.hji..
..hi.hhohihhih.hi...
i..hhohhhigihhhih.jj
.ihohhohhighgihhoji.
..ohhghgihghghghho..
...ohghgghghgghgo...
....ogghggggghgo....
.....oogggggoo......
.......ooooo........""",(16,19.5,9,1.8))
    pebbles=A(6,12,"""
.....ooooo..........
...oottttnoo........
..ottttnnnmmo.......
.otttnnnnmmmlo......
.otnnnnmmmmllo.ooo..
.onnnmmmmmlllkotnno.
.ommmmmllllkkoonmmlo
..oolllkkkkoo.ommlko
....ooooooo....oooo.""",(16,20,11,2))
    jar=A(6,8,"""
......ooooo.........
.....otnnmlo........
.....oosssoo........
......onmlo.........
....oontnmloo.......
...ottnnnmmllo......
..otuvuvuvuvukoo....
..otnunununuoo......
.ottnnnnmmmo........
.otnnnnmmmo...oo....
.ouuvuuvuo..oonlo...
.onnnnnmmmo.otnmlo..
.onnnnmmmllootuvuko.
..onnmmmlllkoomllko.
...ommmlllkko.oooo..
....ooooooooo.......""",(15,22.5,10,2.2))
    return [cactus,flower,skull,grass,pebbles,jar]
def shade(p): return (p*np.array([.76,.68,.8,1])).astype(np.uint8)
def land(): return NS(floor=floor(),top=top(),front=front(),cliff=cliff(),lip=lip(),rim=rim,line=O,shade=shade,tint=SHADE,foot=foot,water=water(),pit=pit(),pit_top=pit_top(),bank=bank,weak=weak(),weak_line=H('a87d62'),ice=ice,ledge=ledge,bridge=bridge,stairs=stairs,details=details,decor=decor,puddle=puddle)
