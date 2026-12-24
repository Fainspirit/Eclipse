from sheet import *; from types import SimpleNamespace as NS
O=H('232447'); SHADE=(22,28,74)
FL=R('9fb4d8 aec1e0 bacbe6 c5d4ec d3dff3 e6eefb')
RK=R('20244a 323d66 465580 5f729c 7c90b6 9db0d0 c2d1e8'); TOP=R('1e2446 27305a 303b66 3b4875 4d5d8c 7f94bf')
SN=R('6f86ba 9db4dc c6d7f0 e4eefb fbfdff')
def floor():
    w,h=256,128; X,Y=grid(w,h); r=random.Random(3); n=noise(w,h,64,32,5)*.65+noise(w,h,32,16,6)*.35; t=np.full((h,w),2)
    up=n>.56; t[up]=3; crest=up&~roll(up,0,1); t[crest]=4                      # drifts, lit on top
    low=(~up)&roll(up,0,-1); t[~up&(roll(up,0,1)|roll(up,0,2))]=1; g=~up&roll(up,0,3)&((X+Y)%2==0); t[g]=1
    n2=noise(w,h,64,32,15)
    for x,y,l in [(r.randrange(w),r.randrange(h),r.randint(9,20)) for _ in range(26)]:   # wind marks
        for q in range(l):
            yy=(y+round(math.sin(q/l*math.pi)*-2))%h; xx=(x+q)%w; t[yy,xx]=1 if 1<q<l-2 else 2; t[(yy+1)%h,xx]=4 if 2<q<l-3 else t[(yy+1)%h,xx]
    for _ in range(38):
        x,y=r.randrange(w),r.randrange(h); t[y,x]=5
        if r.random()<.2: t[y,(x+1)%w]=t[y,x-1]=t[(y+1)%h,x]=t[y-1,x]=4
    return pick(FL,t)
def stones(w,h,nx,ny,rx,ry,seed,snow=2.5):
    t,i=rocks(w,h,jitter(w,h,nx,ny,seed,.26),rx,ry,seed,rz=8); n=noise(w,h,8,8,seed+3); a=pick(RK,t); s=np.zeros((h,w),bool); g=t==0
    r=random.Random(seed); has=np.array([r.random()<.75 for _ in range(99)])[i]
    for d in(1,2,3): s|=roll(g,0,d)&(i!=roll(i,0,d+1))&has&(n*1.6+snow-1.9>d-1)
    s&=~g; a[s]=SN[3]; edge=s&~roll(s,0,-1)&~g; a[edge]=SN[1]; a[s&~roll(s,1,0)&~edge]=SN[4]
    m=(n>.8)&~g&~s&(t>2); a[m]=RK[5]; return a
def heap(a,y0,seed):
    "snow blown against the foot"
    h,w=a.shape[:2]; n=noise(w,h,16,h,seed)[0]; m=noise(w,h,8,h,seed+1)[0]
    for x in range(w):
        y=round(y0-3*n[x]-1.5*m[x])
        for yy in range(y,h): a[yy,x]=SN[4] if yy==y else SN[3] if yy<y+2 else SN[2] if yy<h-2 else SN[1]
        a[y-1,x]=RK[0]; a[h-1,x]=SN[0]
    return a
def front(): return heap(stones(128,64,9,5,10,8,21),62,5)
def cliff():
    a=stones(128,32,10,3,8.5,7,33,2.1); return a
def foot(a): return heap(a,31,9)
def top():
    w,h=128,64; t,i=rocks(w,h,jitter(w,h,7,4,8,.3),12,11,8,rz=5,lo=.8,k=1.9,mx=3); g=t==0; a=pick(TOP,t); n=smooth(w,h,4.5,31)*.75+smooth(w,h,1.3,32)*.25
    s=n>.7; a[s]=H('5e709f'); lo=s&~roll(s,0,-1); a[s&~roll(s,0,1)]=H('8397c4'); a[lo]=H('46557f'); return a
def lip():
    a=new(128,16); n=noise(128,8,8,8,44)[0]; r=random.Random(9); ice={}; x=2
    while x<124: ice[x]=r.choice((3,4,6,7)); x+=r.choice((4,5,6,9,13))
    for x in range(128):
        d=round(4+2.6*n[x])
        for y in range(d+1): a[y,x]=SN[4] if y<=1 else SN[3] if y<d-1 else SN[2] if y==d-1 else SN[1]
        a[d+1,x]=SN[0]
    IC=R('5a7cb8 8fc4ea d6f2ff')
    for x,l in ice.items():
        d=round(4+2.6*n[x])
        for y in range(d,min(15,d+l+1)):
            a[y,x]=IC[2] if y<d+l-1 else IC[1]
            if y<d+l//2+1: a[y,(x+1)%128]=IC[1]; a[y,(x+2)%128]=IC[0] if l>4 else a[y,(x+2)%128]
    return a
def rim(o,sol,rm,d,X,Y):
    o[sol&(rm|(d<=4))]=SN[3]; o[sol&(d==1)]=SN[0]; o[sol&(d==2)]=SN[4]; w=(X*5//7)%3==0; o[sol&(d==5)&~rm]=SN[1]; o[sol&(d==5)&w&~rm]=SN[3]; o[sol&(d==6)&~rm]=TOP[0]
def water():
    W=R('1a3662 1d3b69 26497c 3a66a0 86bce4 e2f3fd'); o=[]; m=smooth(32,32,3.5,4)>.82
    for f in range(4):
        t=np.full((32,32),1); t[m]=0
        for i,(x,y,l) in enumerate(((2,5,6),(18,2,7),(10,13,5),(24,18,6),(4,22,7),(16,28,6),(27,9,4))):
            for q in range(l): t[(y+(0 if q in(0,l-1) else 1))%32,(x+q+(f+i)%4//2)%32]=2 if i%3 else 3
        for i,(x,y) in enumerate(((13,6),(28,25),(6,17))):
            if (f+i)%4<2: t[y,x:x+3]=4
        for i,(x,y) in enumerate(((21,12),)):   # bits of ice that bob
            y+=(f+i*2)%4//2; t[y,x:x+3]=5; t[y+1,x:x+4]=5; t[y+2,x+1:x+4]=4; t[y+3,x+1:x+4]=0
        o.append(pick(W,t))
    return o
def crevasse(): 
    "faces of ice: tone 0 to 5"
    r=random.Random(6); X,Y=grid(32,32); t=np.zeros((32,32),int); xs=[0,6,11,19,25,32]
    for i in range(5):
        x0,x1=xs[i],xs[i+1]; k=x0+(x1-x0)*.45
        for x in range(x0,x1): t[:,x]=(3 if x<k else 2) if x!=x0 else 4
        y=r.randint(3,18); t[y,x0:x1]=1; t[y+1,x0:x1]=4
    return t
def pit():
    _,_,i=cells(32,32,jitter(32,32,3,2,5,.3),0,0,1,.6); g=borders(i); t=np.array([1,2,1,3,2,1])[i]; t=np.where((roll(g,1,0)|roll(g,0,1))&~g,t+1,t); return pick(R('0c1130 0e1536 111a40 15204c 1a2858'),t)
def pit_top():
    X,Y=grid(32,32); t=crevasse(); RA=[R('2f5f98 4274ac 5c94c6 7db8dd b4e0f2'),R('214a80 2c5a92 3b70aa 4f8cc2 7cb8dd'),R('1a3666 214274 2a5088 366399 4c80b4'),R('14264e 182e5a 1e3868 254478 30548a'),R('0c1130 0f1638 121b42 16224e 1a2a5a')]
    a=new(32,32); z=(Y+((X+Y)%2)*2+(X//5%2)*2)//6
    for k in range(5): m=np.clip(z-0,0,4)==k; a[m]=pick(RA[k],t)[m]
    return a
def bank(o,a,m,sol,depth,k,kind):
    side_bank(o,a,m,SN[4],SN[2],SN[1],H('4a669c'))
    for y,x in zip(*np.nonzero(m&(depth<20))):
        d=depth[y,x]; n=np.count_nonzero(depth[:,x]<20); s=max(3,round(n*.55+.8*math.sin(x*math.pi/4)))
        c=SN[4] if d<=1 else SN[3] if d<s-1 else SN[1] if d==s-1 else RK[1] if d==s else RK[3] if (x%8)<4 else RK[2]
        if kind!='water' and d>s: c=H('5c94c6') if x%8<4 else H('3b70aa')
        if d==n-1 and d>=s: c=H('86bce4') if kind=='water' and x%5<3 else H('26497c')
        if d>s and x%8==2 and d<n-1: c=H('d6f2ff')
        o[y,x]=c
def weak():
    f1,f2,i=cells(32,32,jitter(32,32,4,4,17,.3),3,2); g=borders(i); W4=R('7387b4 8ea2cb a2b5d9 c6d4ec'); r=random.Random(1)
    tn=np.array([r.choice((1,2,2)) for _ in range(20)])[i]; e=(roll(g,1,0)|roll(g,0,1))&~g; a=pick(W4,np.where(e,3,tn)); a[(roll(g,-1,0)|roll(g,0,-1))&~g&~e]=W4[0]; a[g]=H('2c3c70'); a[g&(noise(32,32,8,8,3)>.6)]=H('1a2450'); return a
def ice(a): return remap(a,{'a8dcec':'74c4e2','c0e8f4':'8ed4ec','94cce2':'5fb0d6','8ccade':'5aaad2','78b8d4':'4690c4','5c9cc4':'3474ac','d4f4fc':'c0f0fa','f0fcff':'f4feff'})
def ledge(a): return remap(a,{'c0ac9c':'fbfdff','574a54':'8098c8','b89c80':'e4eefb','d8b890':'fbfdff','b08c70':'e4eefb','6c5048':'9db4dc','2c2030':'5f729c'})
def bridge(a):
    a=remap(a,{'9a6c40':'8a7480','b48450':'a48e94','8a5e38':'74606f','3c2830':'2c2648','d8c090':'fbfdff','8a6c4c':'8ea4d0','6a4630':'54466a','cc9c64':'c4b0b0','b89a68':'d3dff3'})
    n=noise(160,64,8,8,3); w=is_col(a,'8a7480')|is_col(a,'a48e94')|is_col(a,'74606f')|is_col(a,'c4b0b0'); s=w&(smooth(160,64,1.6,3)>.95); a[s]=SN[3]; a[s&~roll(s,0,-1)]=SN[1]; return a
def stairs(a):
    o=remap(a,{'ceac80':'8c9ec2','a08468':'6a7da8','7c6458':'4d5d8c','e4c898':'eaf2fc','5e4848':'3b4875','3c2c38':'20244a','574a54':'8098c8','1c4638':'24405e','2f7a4a':'3a7884','48a058':'6cb0ae','7ccf6a':'d8f4f2'})
    # snow left at the sides of the steps
    e=is_col(o,'eaf2fc'); X,Y=grid(96,64); n=noise(96,64,8,8,4)
    for d in(1,2): m=roll(e,0,d)&is_col(o,'8c9ec2')&(n>.35+.2*d)&(X<64); o[m]=SN[3 if d==1 else 2]
    return o
def puddle(): return remap(cave(7,13),{'3a7098':'26497c','4c86ac':'3a66a0','28527c':'1d3b69','8cc8d8':'e2f3fd','5c9cbc':'86bce4','4c4049':'e4eefb','2c2636':'7f95c4'})
def details():
    a=new(256,32); r=random.Random(8); D='9db2d8'; Q='e6eefb'
    for i in range(8):
        c=C(32,32)
        if i==0:   # tracks of a bird
            for q in range(4):
                x,y=5+q*6,(20-q*3 if i==0 else 9+q*3)+(q%2)*3
                for a1,b in((0,0),(1,-1),(2,0),(1,1),(1,0),(1,2)): c.px(x+a1,y+b,D)
                c.px(x+1,y+3,Q)
        elif i==3:      # paws of a hare
            for x,y in((6,8),(14,14),(21,21)): c.rect(x,y,x+1,y+2,D); c.rect(x+4,y,x+5,y+2,D); c.px(x+2,y+5,D); c.px(x+3,y+4,D); c.rect(x,y+3,x+1,y+3,Q); c.rect(x+4,y+3,x+5,y+3,Q)
        elif i%2:       # little heaps
            for _ in range(2):
                x,y=r.randint(4,18),r.randint(6,24); l=r.randint(5,8); c.rect(x+1,y,x+l-1,y,'f6faff'); c.rect(x,y+1,x+l,y+1,Q); c.rect(x+1,y+2,x+l,y+2,D)
        else:           # pebbles with snow
            for _ in range(3):
                x,y=r.randint(4,25),r.randint(4,25); c.rect(x,y,x+2,y,'f6faff'); c.rect(x,y+1,x+2,y+1,'7c90b6'); c.px(x+3,y+1,'5f729c'); c.rect(x+1,y+2,x+3,y+2,D)
        a[:,i*32:i*32+32]=c.a
    return a
def decor():
    P1=dict(o='232447',w='fbfdff',s='dbe6f8',b='a9bee2',d='7f97c8',g='2c5a5c',h='4a8a78',i='84bc98',r='8e2448',R='d83a50',p='ff8c84',t='4a3448',u='7c5a58',v='ae8a78',a='3a5ca4',c='5fa4dc',e='9cdcf4',f='e4fbff',k='323d66',l='465580',m='5f729c',n='7c90b6',q='9db0d0',y='f4d468')
    def A(x,y,rows,sh=None):
        c=C(32,32); c.art(x,y,rows,P1)
        if sh: c.shadow(*sh,al=80,tint=SHADE)
        return c.a
    drops=A(6,5,"""
....ooo.............
...ohhho............
..oho.oho...oo......
.owwo..oh..ohho.....
owwsbo.oho.oh.oo....
owsbbo..oh.oh.owwo..
obwybo..oh.ohowwsbo.
.oboo...oi.ohowsbbo.
..o..oo.oi.oh.obybo.
....ohho.oioh..ooo..
...oho.oooioho......
..owwo..ohioiho.oo..
.owwsbo.ohiohhoohio.
.owsbbo.oghohooihgo.
..obyo..oghoghihgo..
...oo...oogogghgo...
.........ogoggoo....""",(16,21,8,2))
    berries=A(5,4,"""
......ooo....ooo......
.....osRpo..oRpo......
.....orRRo..orRo.ooo..
.oo...orro.oooo.oRpo..
oRpo...oouoto...orRo..
orRo..ooo.ouo..ootoo..
.oootoouoouo.oouoRpo..
...oouo.ouoo.ouo.orRo.
.oooo.ouotouoooo..oo..
oRpwo..oouuuouo.......
orRRo...ouuoooooo.....
.orro.oootuouooRpo....
..oo.oRpootuo.orRo....
.....orRo.tuo..oo.....
......oo.wtuww........
.......wwwwswwww......
......bssssssssbb.....""",(16,20,9,2))
    crystal=A(5,3,"""
..........oo..........
.........ofeo.........
........offeco........
........offeco........
...oo...ofeeco........
..ofeo..ofecco........
..ofeco.ofeccao.......
..offecoofeccao..oo...
...ofeccofeccao.ofeo..
...offecofeccaoofeco..
....ofeccfeccaofecao..
.oo.ofeccfeccaofecao..
ofeoofeccfecaofeccao..
ofecoofecfecaofecao...
.ofecofecfecaofecao...
.owecccwcfecacccaowo..
owwwswwwwwcwwswwwwwbo.
.bbssssbbsssssbbbssb..""",(16,21,11,2))
    rock=A(5,8,"""
......ooooooo.........
....oowwwwwwwoo.......
...owwwwwwwwwwso......
..owwwwwwwwwwwssbo....
..owwwwswwwwsswsbo....
.owwwsbqsswsbqsbmlo...
.osbqqnqbsbqnnbmmlko..
.oqqnnnnqbnnnmmmllko..
oqqnnnnnnnnmmmmmllkooo
oqnnnnmnnmmmmmmlllkoso
ownnnmmmmmmmmlllllkwwb
wwwbmmmmmwwllllwwwwwsb
.bbwwwwwwwwwwwwwwssbb.""",(16,20.5,11,2))
    twig=A(5,9,"""
..oo..............oo..
..ouo....oo......ovo..
...ouo..ovo.....ouo...
....ouoouwo...oouwo...
.....ouuwo..oouwwo....
......ouuooouwwuo.....
.oooo..otuuuuuoo......
ovuwwooouuutoo........
.oouuuuuuoooouo.......
..btttuoobbb.ouo......
...bbbbb.....bouo.....
..............bobb....""")
    tuft=A(6,8,"""
..o......o.....o....
.oso..o.ofo...oeo...
.ose.oeooeo..oeo.o..
..oeoofoohi.oioooeo.
o.oeiofoohioihoeio..
eo.ohioeohioihohio..
oeoohioiohiohooho...
.oioohohohhohgohoo..
..oihohohhgohohiieo.
..oohohghhghohggoo..
...ogohghgghgggo....
...wwgwggwggwwwww...
..bsswwsswwsswwssb..
...bbbssbbbsssbbb...""")
    return [drops,berries,crystal,rock,twig,tuft]
def shade(p): return (p*np.array([.72,.75,.86,1])).astype(np.uint8)
def land(): return NS(floor=floor(),top=top(),front=front(),cliff=cliff(),lip=lip(),rim=rim,line=O,shade=shade,tint=SHADE,foot=foot,water=water(),pit=pit(),pit_top=pit_top(),bank=bank,weak=weak(),weak_line=H('8ea2cb'),ice=ice,ledge=ledge,bridge=bridge,stairs=stairs,details=details,decor=decor,puddle=puddle)
