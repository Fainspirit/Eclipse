from sheet import *; from types import SimpleNamespace as NS
O=H('24162a'); SHADE=(20,8,18)
FL=R('5c4a50 6e5d5c 7b6965 836f69 8f7b72 a38f82')
BA=R('1a1120 2b1f2f 3f3040 57444f 725b60 937977 b59a8e'); TOP=R('17101d 211823 2b202c 352836 44343f')
MG=R('5a1a30 a52f2c e3602a fb9d3c ffdf80')
CR=R('6b4a48 a0704f cfa06a ecd29a f8efcf')  # crust of minerals
def floor():
    w,h=256,128; f1,f2,i=cells(w,h,jitter(w,h,7,4,3),14,5); n=noise(w,h,32,32,8); m=noise(w,h,16,16,9); X,Y=grid(w,h)
    t=np.full((h,w),2); r=random.Random(2); up=np.array([r.random()<.3 for _ in range(99)])[i]; t[up]=3
    ash=n>.7; t[ash]=3; t[(n>.67)&~ash&((X+Y)%2==0)]=3
    crack=borders(i)&(m>.42); lit=(roll(crack,1,0)|roll(crack,0,1))&~crack
    for cx,cy in((52,40),(178,92),(214,22)):  # ropes of old lava, in few places
        dx=(X-cx+128)%256-128; dy=(Y-cy+64)%128-64; d=np.hypot(dx*.75,dy+6)+(noise(w,h,8,8,cx)-.5)*4; z=(np.abs(dx)<17-np.abs(dy)*.5)&(dy>0)&(dy<18)
        t[z&(np.floor(d)%5==0)]=1; t[z&(np.floor(d)%5==1)&(m>.4)]=4
    t[lit&(m>.5)]=4; t[crack]=1; t[crack&roll(crack,1,0)&roll(crack,-1,0)&(m>.6)]=0
    for _ in range(46):
        x,y=r.randrange(w),r.randrange(h); t[y,x]=r.choice((1,4))
        if r.random()<.5: t[y,(x+1)%w]=1
    return pick(FL,t)
def columns(w,h,seed,lo,hi,tiers,veins=()):
    "columns of basalt with three faces. veins: which gaps glow, from where to where"
    r=random.Random(seed); t=np.full((h,w),0); xs=[0]; mag=np.zeros((h,w),int)
    while w-xs[-1]>hi+lo: xs.append(xs[-1]+r.randint(lo,hi))
    xs.append(w)
    for i in range(len(xs)-1):
        x0,x1=xs[i],xs[i+1]; W=x1-x0; a=max(2,round(W*.28)); b=max(3,round(W*.34)); base=r.choice((3,3,4,3)); off=r.randrange(tiers)
        cuts=[]; y=off
        while y<h+off-tiers//2: cuts.append(y%h); y+=r.randint(tiers*2//3,tiers*4//3)
        for x in range(x0+1,x1):
            q=x-x0; tone=base+1 if q<=a else base if q<W-b else base-1
            if q==1: tone=base
            if q==a+1: tone=base+1
            for y in range(h): t[y,x]=tone-(1 if (y*7+x*3+seed)%23==0 else 0)
        for c in cuts:
            for x in range(x0+1,x1):
                q=x-x0; s=1 if q<=a else 0 if q>=W-b else 2  # bent like the edge of a hexagon
                y=(c+s)%h; t[y,x]=1; t[(y+1)%h,x]=min(6,t[(y+1)%h,x]+1)
        if i in veins:
            k,l=veins[i]; x=x0; step=k+r.randint(6,9); way=1  # it jumps along the cracks
            for y in range(k,l):
                e=min(y-k,l-1-y); mag[y,x]=1 if e<2 else 2 if e<4 else 4 if (y*5+i)%11==0 else 3
                if e>=4: mag[y,x+1]=max(mag[y,x+1],1 if (y//3)%2 else 2)
                if y==step:
                    n=2
                    for q in range(1,n+1): mag[y,x+way*q]=3
                    x+=way*n; step=y+r.randint(9,14)
    return t,mag
def front():
    w,h=128,64; t,mag=columns(w,h,11,9,15,20,{2:(10,40),7:(20,46)}); r=random.Random(4); x=2
    while x<w-6:  # broken stumps stand before it
        W=r.randint(8,12); y=r.randint(47,55); a=W//3
        for q in range(W):
            X=(x+q)%w; s=0 if a<=q<W-a else 1
            for yy in range(y+s-1,h):
                e=yy-(y+s); t[yy,X]=0 if e<0 or q in(0,W-1) else 5 if e<2 else 4 if e==2 else (4 if q<=a else 3 if q<W-a else 2); mag[yy,X]=0
            if q not in(0,W-1): t[y+s,X]=6 if q<W*2//3 else 5
        x+=W+r.choice((0,0,3,7))
    t[59:]-=1; t[62:]=np.minimum(t[62:],1); a=pick(BA,t); a[mag>0]=pick(MG,mag)[mag>0]; return a
def cliff():
    CL=R('241928 3a2b36 55424a 71595a 8d726c ab8f82 c6ab97'); t,mag=columns(128,32,23,8,13,15,{6:(6,25)})
    a=pick(CL,t); a[mag>0]=pick(MG,mag)[mag>0]; return a
def foot(a):
    a[29:]=(a[29:]*.72).astype(np.uint8); a[...,3]=255; a[31]=H('2b1f2f'); return a
def top():
    w,h=128,64; f1,f2,i=cells(w,h,jitter(w,h,8,5,7,.16),2,3); g=borders(i); r=random.Random(3)
    tn=np.array([r.choice((1,2,2,3)) for _ in range(99)])[i]; e=(roll(g,1,0)|roll(g,0,1))&~g; t=np.where(e,tn+1,tn); t[g]=0
    a=pick(TOP,t); n=noise(w,h,16,16,21); a[g&(n>.74)]=H('7a2a30'); a[g&(n>.82)]=H('c9502c'); return a
def lip(seed=5):
    "hardened lava that ran over the edge: round tongues"
    a=new(128,16); r=random.Random(seed); x=0; C4=R('24162a 4a3640 6d5558 937b76 bba294')
    while x<128:
        W=r.choice((7,8,9,10,11,12)); W=W if 128-x-W>=7 else 128-x; D=r.choice((5,6,7,8,9)) if W<11 else r.choice((6,7))
        for q in range(W):
            u=(q+.5)/W*2-1; y1=round((D-3)*math.sqrt(max(0,1-u*u))+3)
            for y in range(y1+1):
                k=4 if y==0 else 3 if y<=2 or (u<-.1 and y<y1-2) else 2 if u<.5 else 1
                if y>=y1-1 or (q==0 and y>1): k=1
                a[y,x+q]=C4[0 if y==y1 else k]
            if D>7 and abs(u)<.35: a[y1-1,x+q]=H('d8562c')
        x+=W
    return a
def rim(o,sol,rm,d,X,Y):
    C3=R('4a3640 937b76 6d5558'); o[sol&(rm|(d<=3))]=C3[2]; o[sol&(d==1)]=C3[0]; o[sol&(d==2)]=C3[1]; o[sol&(d==4)&~rm]=H('120c18')
def water():
    X,Y=grid(32,32); W=R('1d4450 275e69 2b6570 418590 7fc0b8 d6f0dc'); o=[]
    for f in range(4):
        t=np.full((32,32),2); t[smooth(32,32,3.5,4)>.8]=1
        for i,(x,y,l) in enumerate(((3,6,5),(19,3,6),(11,14,5),(25,17,5),(5,24,6),(17,27,5))):
            for q in range(l): t[(y+(0 if q in(0,l-1) else 1))%32,(x+q+(f+i)%4//2)%32]=0 if i%2 else 3
        for sx,sy,p in((8,20,0),(24,9,2)):  # a wisp of steam that comes, rises and fades
            k=(f+p)%4; rows=(' ##',' # ','#  ','#  ',' ## ','   #','  # ',' #  ')
            for y,a in enumerate(rows):
                for x,ch in enumerate(a):
                    if ch=='#' and (k!=0 or y>4) and (k!=3 or y<4): t[(sy+y-k)%32,(sx+x)%32]=4 if k==1 and x==1 else 3
        for x,y,p in((15,9,0),(28,26,2),(3,14,1)):  # bubbles
            k=(f+p)%4
            if k<2: t[y,x]=4
            if k==1: t[y,x+1]=4; t[y-1,x]=5
            if k==2:
                for a,b in((0,-1),(1,-1),(-1,0),(2,0),(0,1),(1,1)): t[(y+b)%32,(x+a)%32]=4
        o.append(pick(W,t))
    return o
def pit():
    f1,f2,i=cells(32,32,[(6,7),(21,4),(29,15),(13,18),(3,25),(22,27)],7,2); e=f2-f1; t=np.zeros((32,32),int); P7=R('260e1e 3a1426 5e1c2a 9a2e2a d8582a ffa844 ffe28c')
    n=noise(32,32,8,8,12); t[e<5]=1; t[e<3.6]=2; t[e<2.4]=3; t[(e<1.5)]=4; t[(e<1.2)&(n>.5)]=5; t[(e<.7)&(n>.72)]=6; return pick(P7,t)
def pit_top():
    t,_=columns(32,32,31,7,10,13); D=R('140b18 1e1220 2e1a28 43262e 5c3432 7a4438'); X,Y=grid(32,32); low=pit()
    a=pick(D,t-1); g=pick(R('140b18 34142a 5c2230 8c362e c2562e e88a40'),t); up=(Y>=17)|((Y>=13)&((X+Y)%2==0)); a[up]=g[up]
    s=26+np.round(np.sin(X*math.pi/8)*1.2); a[Y>=s]=low[Y>=s]; a[Y==s]=H('ffb650'); return a
def bank(o,a,m,sol,depth,k,kind):
    if kind=='water': side_bank(o,a,m,H('ecd29a'),H('cfa06a'),H('8a5a50'),H('1d3a48'))
    else: side_bank(o,a,m,H('a8908a'),H('7a615f'),H('57444f'),H('24162a'))
    for y,x in zip(*np.nonzero(m&(depth<20))):
        d=depth[y,x]; w=(x*5%7)//3; n=np.count_nonzero(depth[:,x]<20)
        if kind=='water':
            c=CR[4] if d==0 else CR[3] if d<=2+w//2 else CR[2] if d<=4 else H('b06a48') if d<n-2 else H('f8efcf') if d==n-2 else H('418590')
            if d==4+w: c=CR[1]
        else:
            q=x%8; c=BA[6] if d==0 else BA[5] if d==1 else BA[4] if q<3 else BA[3] if q<6 else BA[1 if q==7 else 2]
            if d==n-1: c=BA[1]
        o[y,x]=c
    if kind=='pit' and k:  # the lava lies deep, its edges in the dark
        near=sol&~m&(hole_dist(sol&~m,9)<4); o[near]=(o[near]*np.array([.62,.5,.6,1])).astype(np.uint8); o[near,3]=255
def weak():
    f1,f2,i=cells(32,32,jitter(32,32,4,4,17,.28),3,2); g=borders(i); W4=R('55434a 665257 78625f 8f7770'); r=random.Random(1)
    tn=np.array([r.choice((1,2,2)) for _ in range(20)])[i]; e=(roll(g,1,0)|roll(g,0,1))&~g; a=pick(W4,np.where(e,3,tn)); a[(roll(g,-1,0)|roll(g,0,-1))&~g&~e]=W4[0]
    n=noise(32,32,16,16,8); a[g]=H('34182a'); a[g&(n>.42)]=H('6e2430'); a[g&(n>.55)]=H('a83c2e'); a[g&(n>.72)]=H('dc6a34'); return a
def ice(a): return remap(a,{'a8dcec':'a4dcdc','c0e8f4':'bce8e4','94cce2':'8cc8cc','8ccade':'86c4c8','78b8d4':'6cacb4','5c9cc4':'4a8c98','d4f4fc':'d4f6ee','f0fcff':'f2fdf6'})
def ledge(a): return remap(a,{'c0ac9c':'b59a8e','574a54':'4a3640','b89c80':'937b76','d8b890':'bba294','b08c70':'937b76','6c5048':'4a3640','2c2030':'24162a'})
def bridge(a):
    a=remap(a,{'9a6c40':'6b4744','b48450':'86594c','8a5e38':'593a3e','3c2830':'24162a','d8c090':'a39390','8a6c4c':'5a4a56','6a4630':'432c36','cc9c64':'a8745a','b89a68':'7d6c72'})
    a[is_col(a,'593a3e')&(noise(160,64,8,8,3)>.8)]=H('b8482e'); return a
def stairs(a): return remap(a,{'ceac80':'84706c','a08468':'665258','7c6458':'4b3a46','e4c898':'ab968a','5e4848':'3a2b38','3c2c38':'24162a','574a54':'4a3640','1c4638':'3a1830','2f7a4a':'5c4a34','48a058':'8a7a3c','7ccf6a':'c8b458'})
def puddle(): return remap(cave(7,13),{'3a7098':'2b6570','4c86ac':'418590','28527c':'235460','8cc8d8':'d6f0dc','5c9cbc':'7fc0b8','4c4049':'cfa06a','2c2636':'6b4a48'})
def details():
    a=new(256,32); r=random.Random(8)
    for i in range(8):
        c=C(32,32)
        for _ in range(2+i%3):
            x,y=r.randint(4,26),r.randint(4,26); c.rect(x,y,x+1,y,'9a857a'); c.px(x+2,y,'5c4a50'); c.rect(x,y+1,x+2,y+1,'5c4a50')
        if i%2==0:
            x,y=r.randint(6,14),r.randint(8,20)
            for q in range(r.randint(8,13)): c.px(x+q,y,'5c4a50'); c.px(x+q,y+1,'8f7b72'); y+=r.choice((-1,0,1,1)) if q%2 else 0
        if i in(1,4,6): x,y=r.randint(6,24),r.randint(6,24); c.px(x,y,'e3602a'); c.px(x+1,y,'a52f2c'); c.px(x,y+1,'a52f2c'); c.px(x+1,y+1,'5c4a50')
        a[:,i*32:i*32+32]=c.a
    return a
def decor():
    P1=dict(o='24162a',a='6a1f34',b='a8342f',c='dc5a2c',d='f58a34',e='ffc256',f='fff0b0',s='4a3440',t='6e4a4a',g='1a1120',h='2b1f2f',i='4a3a58',j='7a68a0',k='c4b8e4',w='f0e2c4',x='c4a890',y='8a6c68',r='725b60',q='937977',z='b59a8e',v='57444f')
    def A(x,y,rows,sh=None):
        c=C(32,32); c.art(x,y,rows,P1)
        if sh: c.shadow(*sh,tint=SHADE)
        return c.a
    flower=A(6,4,"""
....oo..............
...odeo.....oo......
.ooodfdoo..oedo.....
odeocfcodo.odfdo....
ocdceeecdo..ocdo....
.oocdfdco....os.....
..ocdcbdo....ot.....
...obocbo....os.....
....o.so.....ot.....
......ts....ts......
......os...ot.......
...oo.ot..os........
..obco.sost.oo......
...obcooto.ocbo.....
....oobtooobco......
......otobao........
......ostoo.........
.....ooooo..........""",(15,21.5,7,2))
    shards=A(6,4,"""
.........oo.........
........okjo........
........okjho.......
.......okkjho.......
.......okjiho.......
.......okjiho.......
..oo..okkjihgo......
..okoookjjihgo......
..okjhokjiihgo.oo...
.okkjhokjiihgookjo..
.okjihokjiihgokjho..
.okjihojjiihgokjho..
okkjihojiiihgojiho..
okjiihgojiihgojihgo.
ojjiihgojihhgoiihgo.
ojiihhgoiihggoihhgo.
.oohhgoohhggooohgoo.
...ooo..oooo...oo...""",(16,21,10,2.6))
    vent=A(5,8,"""
.......ooooooo........
.....oozzqqqqqoo......
....oqzoooooooqro.....
....oqobbcccboqvo.....
....orobcdedcorvo.....
...oqrzobcccorrvvo....
...oqrqqooooorvvvo....
..oqqrrrqcrrvvvvvho...
..oqrrrrrbvcvvvvhho...
.oqqrrrvrbvbvvvvvhho..
.oqrrrrvvrvbvvvhvhho..
oqqrrrvvvvvvvvvhhhhho.
orrrvvvvvvvvvhhhhhhho.
.ooooooooooooooooooo..""",(16,21.5,12,2.6))
    bones=A(6,8,"""
...oooooo...........
..owwwwwxo..........
.owwwwwwxxo.........
.owoowwoxxo..oo.oo..
.oxgoxogoxo.owwowxo.
.owoowwooxo.oxwwwxo.
..owwowxxo...oxwyo..
..oxoxoxyo..oowxyo..
..owowowyo.owwxyo...
...ooooooooowxyo....
..oowwwwwwwxxxxo....
.owwxoooooooowxxo...
.oxxyo......oxyo....
..ooo........oo.....""")
    stump=A(5,5,"""
....oo.....oo.........
....ovo...orvo........
.....orvo.orho........
......orvoorho..oo....
.......orrvrvo.orvo...
.......oqrvrvoorvo....
.......oqrvvvrrvo.....
.......oqrvvvhoo......
.......oqrdvvho.......
.......oqrecvho.......
.......oqrvchho.......
......ooqrvdhhoo......
.....oqrrrvcvhhho.....
....oqrooqrvvoohho....
.....oo..oooo...o.....""",(16,19.5,10,2.4))
    rock=A(6,11,"""
.....oooooo.........
...oozzqqqroo.......
..ozzqqqrrrrvo......
.ozzqqqrrrrvvho.....
.ozqqqrrrvrvvho.ooo.
oqqqqrrdrrvvvhoozqro
oqqrrrrcdrvvhhozqrvo
oqrrrrvrcvvhhhoqrvho
orrvvvvvvhhhhoorvhho
.oooooooooooo.ooooo.""",(16,20.5,11,2.2))
    return [flower,shards,vent,bones,rock,stump]
def shade(p): return (p*np.array([.72,.68,.76,1])).astype(np.uint8)
def land(): return NS(floor=floor(),top=top(),front=front(),cliff=cliff(),lip=lip(),rim=rim,line=O,shade=shade,tint=SHADE,foot=foot,water=water(),pit=pit(),pit_top=pit_top(),bank=bank,weak=weak(),weak_line=H('4a3640'),ice=ice,ledge=ledge,bridge=bridge,stairs=stairs,details=details,decor=decor,puddle=puddle)
