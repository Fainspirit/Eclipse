"""The tree sheets, 384x128: four trees of 96x96, below them four bushes and the floor of a deep forest.
Plain on purpose: few tones, simple clumps, about the detail of the first trees.png."""
import sys; from kit import *
def near(m): q=np.pad(m,1); return q[:-2,1:-1],q[2:,1:-1],q[1:-1,:-2],q[1:-1,2:]
def inner(m): a,b,c,d=near(m); return m&a&b&c&d
def outer(m): a,b,c,d=near(m); return (a|b|c|d)&~m
def low_edge(m): a,b,c,d=near(m); return m&~(b&d)
def leaves(w,h,clumps,center,ramp,seed,step=(14,7.5),size=(9.8,6.6)):
    """a crown of clumps (x,y,rx,ry), the upper ones in front; each is made of tufts that lie like shingles.
    ramp: outline, line between tufts, then four tones"""
    X,Y=grid(w,h); X=X+.5; Y=Y+.5; r=random.Random(seed); cx,cy,cw,ch=center; sol=np.zeros((h,w),bool); tone=np.zeros((h,w),int)
    for ux,uy,ax,ay in sorted(clumps,key=lambda c:-c[1]-c[3]*.5):
        tufts=[]; yy=-ay+size[1]*.8 if step else 99
        while yy<=ay-size[1]*.75:
            half=max(0,ax*math.sqrt(max(0,1-(yy/ay)**2))-size[0]*.55); n=max(1,round(2*half/step[0]))
            for i in range(n): tufts.append((ux+((i+.5)/n*2-1)*half+r.uniform(-1.5,1.5),uy+yy+r.uniform(-1.2,1.2),r.uniform(.9,1.12)))
            yy+=step[1]
        for tx,ty,q in [(ux,uy,0)]+sorted(tufts,key=lambda t:-t[1]):   # the first fills the clump
            nx=(X-tx)/(size[0]*q or ax*.86); ny=(Y-ty)/(size[1]*q or ay*.9); m=nx*nx+np.abs(ny)**2.3<=1
            far=-.32*(tx-cx)/cw-.8*(ty-cy)/ch-.18*(tx-ux)/ax-.42*(ty-uy)/ay
            t=np.digitize(far-.2*nx-.3*ny,(-.5,.16,.74))+2; tone=np.where(m,t,tone); e=low_edge(m)&(ny>-.1); tone[e]=np.minimum(t[e]-1,2 if far>.1 else 1); sol|=m
    a=new(w,h); a[sol]=pick(ramp,np.maximum(tone,1))[sol]; a[sol&~inner(sol)]=ramp[0]; return a,sol,tone
def sprinkle(a,sol,tone,ramp,seed,n,color=None):
    "a few single leaves"
    r=random.Random(seed); ins=np.argwhere(inner(inner(sol))&(tone>1)&(tone<5))
    for _ in range(n):
        y,x=ins[r.randrange(len(ins))]; c=color if color is not None else ramp[min(5,tone[y,x]+1)]
        a[y,x-1]=c; a[y-1,x]=c; a[y-1,x+1]=c
def trunk(c,ramp,seed,half=11,top=62,ring=False):
    "ramp: outline and four tones. The foot stands on y 92"
    r=random.Random(seed); X,Y=grid(96,96); f=np.clip((Y-74)/18,0,1); hw=half+5.5*f**2.6; u=(X+.5-48)/hw; ph=r.uniform(-.25,.25); wave=np.cos((u+ph)*math.pi*2.4)
    m=(np.abs(u)<=1)&(Y>=top)&(Y<=90.6+1.4*wave-3*np.abs(u)**3); n=noise(96,96,3,12,seed+4); v=u+(n-.5)*.5
    v=u+np.where(Y%6==0,.5,0) if ring else v+np.where((wave<-.85)&(Y>83),.7,0)
    t=4-np.digitize(v,(-.52,.08,.6)); t=np.where(Y<76,np.maximum(1,t-1),t); t=np.where(Y<73,1,t); c.a[m]=pick(ramp,t)[m]; c.a[m&~inner(m)]=ramp[0]
def broad(k):
    "clumps of the crown of tree k"
    r=random.Random(70+k); j=lambda x,y,a,b:(x+r.uniform(-1.5,1.5),y+r.uniform(-1.5,1.5),a,b)
    return [j(*c) for c in [
     [(48,18,25,16),(24,28,21,16),(72,27,21,16),(20,46,17,14),(76,46,17,14),(48,40,25,18),(34,56,19,13),(63,56,19,13)],
     [(38,18,23,15),(65,20,21,15),(20,33,18,15),(77,36,16,16),(48,36,24,17),(22,51,18,13),(73,53,19,13),(47,57,21,13)],
     [(56,18,24,15),(30,21,20,15),(75,32,18,16),(18,38,16,15),(47,38,24,17),(75,51,17,13),(29,55,20,13),(56,57,20,12)],
     [(47,18,22,15),(23,24,18,15),(72,23,19,15),(79,41,14,14),(17,43,15,14),(35,41,21,16),(62,40,21,16),(48,58,22,12),(26,57,14,10),(72,57,14,10)]][k]]
def bush(ramp,k,dy=0):
    "nine round tufts"
    r=random.Random(k+3); p=[(11,23),(21,23),(16,24),(7.5,17),(24.5,17),(16,18),(10.5,11),(21.5,11),(16,8.5)]
    return leaves(32,32,[(x+r.uniform(-1,1),y+dy+r.uniform(-1,1),7.6,6.4) for x,y in p],(16,15,15,13),ramp,k,None)
def floor(ramp,seed=5):
    n=smooth(32,32,3,seed); return pick(ramp,np.where(n>.72,2,np.where(n<.25,0,1)))
def big(s,c,k,tint,al): c.shadow(48,88,35.5,7.5,al,tint); s[:96,k*96:k*96+96]=c.a
def small(s,c,k,tint,al): c.shadow(16,27,15,4.6,al,tint); s[96:,k*32:k*32+32]=c.a
def leafy(ramp,bark,tint,ground,ember=None):
    s=new(384,128)
    for k in range(4):
        c=C(96,96); trunk(c,bark,k); a,m,t=leaves(96,96,broad(k),(48,36,47,35),ramp,k+3); sprinkle(a,m,t,ramp,k,4)
        if ember is not None: sprinkle(a,m,t,ramp,k+50,5,ember)
        over(c.a,a); big(s,c,k,tint,110); c=C(32,32); a,m,t=bush(ramp,k)
        if ember is not None: sprinkle(a,m,t,ramp,k+50,1,ember)
        over(c.a,a); small(s,c,k,tint,110)
    s[96:,128:160]=floor(ground); return s
def field(): return leafy(R('16303a 1c4a48 246450 2f8250 4fa64e 86cc56'),R('33202c 553640 7c4c40 a46c48 c8925c'),(28,64,48),R('142c38 17343c 1a3c42'))
def volcano(): return leafy(R('1a1120 2e1a28 45293a 5e3a45 7e5455 a07a72'),R('1a1120 2b1f2f 3f3040 57444f 7a666a'),(20,8,18),R('1d141f 241a26 2b202c'),H('d8582a'))
def winter():
    NE=R('1a2648 1f3f58 2a5c6c 3e7f86'); SN=R('8fa6d0 c6d7f0 e4eefb fbfdff'); BK=R('2a2140 443454 624c62 846a78 a89098'); T0=(22,28,74); s=new(384,128); X,Y=grid(96,96)
    for k in range(4):
        c=C(96,96); r=random.Random(k*5+2); trunk(c,BK,k,half=10); body=np.zeros((96,96),bool)
        for base,half,rise in((70,47,31),(54,39,28),(38,28,23),(22,17,21)):   # skirts of branches, the upper ones in front
            base+=r.uniform(-1,1); n=round(half/7); u=(X+.5-48-r.uniform(-1,1))/half; au=np.clip(np.abs(u),0,1); lobe=np.abs(np.sin((u*n/2+k*.3)*math.pi))
            low=base-9*au**2-5*(1-lobe)**1.5; high=base-rise+rise*.72*au**1.25; m=(np.abs(u)<=1)&(Y<=low)&(Y>=high)&(low-high>4.5)
            c.a[m]=pick(NE,np.where(u<.25,3,2))[m]; c.a[m&(Y>low-2.5)]=NE[1]; c.a[m&(lobe<.16)&(Y>low-7)]=NE[1]
            deep=high+(low-high)*.62+2*lobe; q=m&(Y<deep); c.a[q]=pick(SN,np.where(u<.05,3,np.where(u<.5,2,1)))[q]; c.a[q&(Y>deep-2)]=SN[0]; c.a[low_edge(m)&(Y>low-2)]=NE[0]; body|=m
        c.a[body&~inner(body)]=NE[0]; big(s,c,k,T0,85)
        c=C(32,32); a,m,t=bush(NE[[0,1,2,2,3,3]],k,1); x,y=grid(32,32); top=np.where(m.any(0),m.argmax(0),40); d=y-top[None]; w=8+1.6*np.sin(x*.8+k); q=inner(m)&(d<w); a[q]=SN[3]; a[q&(x>18)]=SN[2]; a[q&(d>w-2)]=SN[0]
        over(c.a,a); small(s,c,k,T0,85)
    s[96:,128:160]=floor(R('1c2850 222f5a 2a3a68')); return s
def frond(c,x0,y0,ang,ln,droop,wd,G,dark):
    "a palm leaf: a bent rib with leaflets on both sides"
    X,Y=grid(96,96); X=X+.5; Y=Y+.5; ca,sa=math.cos(ang),math.sin(ang); ex=x0+ca*ln; ey=y0+sa*ln*.62+droop; mx=x0+ca*ln*.55; my=y0+sa*ln*.37-ln*.16
    best=np.full(X.shape,99.); S=np.zeros(X.shape); V=np.zeros(X.shape)
    for i in range(49):
        t=i/48; px=(1-t)**2*x0+2*t*(1-t)*mx+t*t*ex; py=(1-t)**2*y0+2*t*(1-t)*my+t*t*ey; tx=(1-t)*(mx-x0)+t*(ex-mx); ty=(1-t)*(my-y0)+t*(ey-my); q=math.hypot(tx,ty) or 1
        d=np.hypot(X-px,Y-py); m=d<best; best=np.where(m,d,best); S=np.where(m,t,S); V=np.where(m,((Y-py)*tx-(X-px)*ty)/q*(1 if tx>=0 else -1),V)
    w=wd*np.sin(np.clip(S*.9+.1,0,1)*math.pi)**.55; notch=(S*ln-best*.8)%5<1.2; m=(best<=w)&~(notch&(best>w*.6))
    lit=-.45*ca-.33*sa; t=np.where(V<0,3,2)+(lit>.12)-(lit<-.3)-dark; o=outer(m)&(V>-.5)&(c.a[...,3]==255)
    c.a[m]=pick(G,np.clip(t,1,5))[m]; c.a[o]=G[1 if not dark else 0]; return m
def desert():
    G=R('1c3440 235248 2f7450 529a50 86bc58 86bc58'); BK=R('4a2038 6e3a3e 945640 bc7e50 e0b070'); T0=(48,18,48); s=new(384,128); X,Y=grid(96,96)
    for k in range(4):
        c=C(96,96); r=random.Random(k*7+3); trunk(c,BK,k,half=9,ring=True); body=((X+.5-48)/37)**2+((Y+.5-41)/24)**2<=1; c.a[body]=G[0]; cx,cy=48+r.uniform(-1.5,1.5),26; j=lambda:r.uniform(-.1,.1)
        for i in range(7): body=body|frond(c,cx,cy,math.pi*(1+(i+.5)/7)+j(),43,18 if 0<i<6 else 24,8,G,1)
        for i in sorted(range(6),key=lambda i:abs(i-2.5),reverse=True): a=math.pi*(i+.5)/6+j(); body=body|frond(c,cx,cy,a,41,13+7*math.sin(a),8.5,G,0)
        for a in (1.5,1.2,1.8,.95,.05,.72,.28,.5): body=body|frond(c,cx,cy-2,math.pi*a+j(),25,7,6.5,G,0)
        e=outer(body); c.a[e]=G[0]; big(s,c,k,T0,100)
    AG=R('1c3440 2a5a58 3f8272 62aa8a 98d0a0'); X,Y=grid(32,32); X=X+.5; Y=Y+.5
    for k in range(4):
        c=C(32,32)
        if k%2==0:   # agave: stiff leaves out of one middle
            lv=[(math.pi*(1+i/8),14) for i in range(9)]+[(math.pi*q,l) for q,l in((.12,13),(.88,13),(.3,10.5),(.7,10.5),(.5,9))]
            for a,l in sorted(lv,key=lambda z:math.sin(z[0])):
                a+=(k-1)*.03; up=math.sin(a)<0; ex=math.cos(a)*l; ey=math.sin(a)*l*(1.2 if up else .85); q=math.hypot(ex,ey); t=((X-16)*ex+(Y-18)*ey)/q/q; v=((Y-18)*ex-(X-16)*ey)/q
                m=(t>=0)&(t<=1)&(np.abs(v)<=3.4*np.clip(1-t,0,1)**.6*np.clip(t*2+.6,0,1)+.35); c.a[outer(m)]=AG[0]; g=v if ex>=0 else -v; c.a[m]=pick(AG,np.where(g<0,4,2) if ex<2 else np.where(g<0,3,2))[m]
            m=np.hypot(X-16,(Y-18)*1.2)<3; c.a[m]=AG[2]; c.a[m&(X<16.5)&(Y<18.5)]=AG[4]
        else:        # round cacti
            for x,y,rr in(((16,17,12.5),) if k==1 else ((11,16,9.5),(22,20,8.2))):
                rx=(X-x)/rr; ry=(Y-y)/(rr*.88); m=rx*rx+ry*ry<=1; rib=np.arcsin(np.clip(rx/np.sqrt(np.maximum(1-ry*ry*.8,.05)),-1,1))/math.pi*(7 if rr>10 else 5)
                t=np.digitize(-.5*rx-.7*ry,(-.35,.1,.5))+1; t=np.where(rib%1<.28,np.maximum(1,t-1),t); c.a[m]=pick(AG,t)[m]; c.a[m&~inner(m)]=AG[0]
        small(s,c,k,T0,100)
    s[96:,128:160]=floor(R('2c2036 35263a 3e2e40')); return s
MAP=["##############","##############","##############","####......####","###........###","###........###","####......####","#####....#####","#####....#####","##..........##","#...........##","#....####....#","#....####....#","..............","##..........##"]
def forest(land):
    t=np.array(Image.open((P if land=='field' else OUT)+land+'_tiles.png').convert('RGBA')); tr=np.array(Image.open(OUT+land+'_trees.png')); h,w=len(MAP),len(MAP[0]); im=new(w*T,h*T)
    W=lambda x,y: MAP[min(max(y,0),h-1)][min(max(x,0),w-1)]=='#'
    pl=np.array(Image.open(P+'player/idle.png').convert('RGBA'))[:48,:56]; th=[]; cover=set(); sq=[(i,j) for i in(0,1) for j in(0,1)]
    for y in range(h):
        for x in range(w): im[y*T:y*T+T,x*T:x*T+T]=tr[96:,128:160] if all(W(x+i,y+j) for i in(-1,0,1) for j in(-1,0,1)) else t[y%4*T:y%4*T+T,x%8*T:x%8*T+T]
    for y in range(0,h+3):
        for x in range(-1-(y%2),w+1,2):
            if all(W(x+i,y-j) for i,j in sq): k=(x*7+y*3)//2%4; cover|={(x+i,y-j) for i,j in sq}; th.append((y*T+T,x*T-16,y*T+T-92,tr[:96,k*96:k*96+96]))
    for y in range(h):
        for x in range(w):
            if W(x,y) and (x,y) not in cover: k=(x+y)%4; th.append((y*T+T-1,x*T,y*T,tr[96:,k*32:k*32+32]))
    th+=[(q,x,q-46,pl) for x,q in((190,182),(196,346),(172,430),(318,318))]
    for _,x,y,s in sorted(th,key=lambda z:z[0]): over(im,s,x,y)
    i=Image.fromarray(im); i.resize((i.width*2,i.height*2),0).save(OUT+f'src/forest_{land}_2x.png')
if __name__=='__main__':
    for n in sys.argv[1:]:
        a=globals()[n](); save(a,n+'_trees.png'); forest(n); z=Image.new('RGBA',(384,128),tuple(int(v) for v in np.array(Image.open((P if n=='field' else OUT)+n+'_tiles.png').convert('RGBA'))[3,3])); z.alpha_composite(Image.fromarray(a)); z.resize((1536,512),0).save(OUT+f'src/trees_{n}.png')
