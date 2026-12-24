"""Every animation of the 32 px girl, one sheet each: rows down, up, right"""
import os
from parts32 import *
import parts32 as p, curl
from PIL import ImageDraw,ImageFont
from view_check import check
W,HT,PAD=56,48,4; OUT='player32'; os.makedirs(OUT,exist_ok=True)
TAU=2*math.pi
def limb(P,q=0,r0=1.85,r1=1.4,flat=None):
    """an arm of any length: sleeve, cuff, hand. flat: the hand is held flat, 'v' upright or 'h' level"""
    n=60; pts=[bez(P,i/n) for i in range(n+1)]; L=[0]
    for a,b in zip(pts,pts[1:]): L.append(L[-1]+math.dist(a,b))
    E=L[-1]
    def c(t,a,u,s):
        if s>E-2.3: return K[min(3,(0 if a>.35 else 1 if a>-.35 else 2)+q)]
        if s>E-4: return G[1 if a>-.3 else 2]
        return T[min(4,(1 if a>.35 else 2 if a>-.4 else 3)+q)]
    l=tube(P,r0,r1,c); x,y=map(r,P[-1])
    if flat=='v':
        for j in range(-2,2): l[x+1,y+j]=K[1+(j>0)]
    if flat=='h':
        for j in range(-2,2): l[x+j,y-1]=K[0 if j<0 else 1]
    return l
def palm(x,y):
    """an open hand toward us: four fingers up, thumb inward"""
    l={}
    for j,w in enumerate(('0111','0121','01112','.111')):
        for i,c in enumerate(w):
            if c!='.': l[x+i,y+j]=K[int(c)]
    return l
# ------------------------------------------------------------ from behind
DOME=[4,7,8,9,9,10,10,10,10,10,10,10,10,10,10,10,10] # half widths from y 9
TIPS=[23,25,26,25,26,27,28,27,29,30,30,29,28,29,27,26,25,26,25,23] # x 14 to 33
def head_up(lag=0,lift=0):
    F=g.Fig()
    h=g.horn([(17,10.2),(13.2,9.4),(12.2,6),(12.8,2.6)]); F.put(h,O)
    F.put({q:(I[min(3,I.index(c)+(q[0]>33))] if c!=I[0] else I[1]) for q,c in mir(h).items()},O)
    l={}
    for x in range(14,34):
        for y in range(9,TIPS[x-14]+1):
            i=y-9; hw=DOME[min(16,i)]
            if not 24-hw<=x<=23+hw: continue
            u=(x-23.5)/10; v=u*.8+(y-13)/11
            k=0 if v<-.35 else 1 if v<.55 else 2 if v<1.5 else 3
            e=TIPS[x-14]-y
            if e<2: k=min(4,k+1)
            l[x,y]=H[k]
    # strands fall from the crown
    for x1,y1,w in((15.6,24,0),(18.4,26,0),(21.6,28,0),(25.4,28,0),(29,27,0),(31.6,24,0)):
        P=[(23.4+(x1-23.5)*.12,9.5),(23.5+(x1-23.5)*.95,11.5),(x1+.4,20),(x1,y1)]
        for i in range(13+int(x1)%3*4,61):
            a=bez(P,i/60); a=(r(a[0]),r(a[1]))
            if a in l: l[a]=H[2 if H.index(l[a])<2 else 3] if i<54 else H[min(4,max(3,H.index(l[a])+1))]
    for a in((17,13),(18,13),(19,12),(18,14),(21,12),(26,12),(27,12),(27,13)): l[a]=H[0]
    F.put(l,HL); return hair(F,lag,lift,'up')
def hair(F,lag,lift,d):
    """moves the loose ends: lag to the side, lift up into the air"""
    if not lag and not lift: return F
    N=g.Fig(); top={'down':25,'up':21,'right':24}[d]
    for (x,y),c in sorted(F.items(),key=lambda i:i[0][1]):
        loose=y>top and (d!='down' or x<=16 or x>=31) and (d!='right' or x<22)
        dx=dy=0
        if loose:
            v=(y-top)/7; s=(-1 if x<24 else 1) if d!='right' else -1
            dx=r(lag*v+s*lift*.75*v); dy=-r(lift*v*.7)
        q=(x+dx,y+dy)
        if loose and q in N and dy: continue
        N[q]=c; N.line.discard(q)
        if (x,y) in F.line: N.line.add(q)
    return N
def heads(d,blink,lag,lift):
    if d=='up': return head_up(lag,lift)
    return hair(p.head_right(blink,0) if d=='right' else g.head_down(blink,0),lag,lift,d)
WU=[(20.8,25.4),(10.4,18.2),(2.4,14.6),(4.8,19.4),(3.2,23.4),(7.2,22.8),(8.8,27),(13.8,25),(20.8,27.8)]
WD=[(17,28),(9,21.5),(1.5,18),(4.3,23.5),(2.2,28),(6.3,27.7),(7.5,33),(11.5,30.5),(17,33)]
WR=[(22,29),(12.5,22),(6,17.5),(8.3,23.5),(7.2,28),(11,28.2),(12,33),(16,31.5),(21,34)]
def frame(d,bob=0,hb=None,hx=0,bx=0,legs=((0,0,'flat'),(0,0,'flat')),arms=None,behind=(),front=(),over=(),sw=0,wf=0,spread=0,
          tail=None,tdy=0,skirt=None,blink=False,lag=0,lift=0,feet=(0,0),leg_dy=0):
    """legs: her right one (nearest, seen from the right) and the other. arms: 'hang' or None.
    behind, front, over: other arms, drawn before the body, after it, or after the head"""
    hb=bob if hb is None else hb; F=g.Fig(); t=p.tail(d,**(tail or dict(PH=0))); c=p.cloth(d,**(skirt or {}))
    def put(l,line=O,dy=bob): F.put(l,line,bx,dy)
    def wings():
        if d=='right': put(g.wing([(x-spread*(22-x)/16*.5,y) for x,y in WR],wf,21)); return
        P=WU if d=='up' else WD; q=[(x-spread*(17-x)/16*.6 if x<17 else x,y) for x,y in P]; root=P[0][0]
        put(g.wing(q,wf,17)); put(mir(g.wing(q,wf,17,True)))
    if d!='right':
        if d=='down': put(t,O,bob+tdy); wings()
        L=legs if d=='down' else legs[::-1]
        for i,x in((0,18),(1,26)):
            l=g.leg_down(x+feet[i],L[i][1])
            if d=='up': l={q:(B[1] if v==B[0] and q[0]!=x+feet[i] else v) for q,v in l.items()}
            F.put(l,O,0,leg_dy)
        s=sw if d=='down' else -sw; A=[]; U=[] # the lower half of the arms lies over the skirt
        if arms=='hang' or arms in(0,1):
            for i in(0,1):
                if arms in(0,1) and i!=arms: continue
                a=p.arm_down(s if i==0 else -s)
                U.append(mir(a) if i else a); A.append(mir({q:(T[min(4,T.index(v)+1)] if v in T and q[0]==14 else v) for q,v in a.items()}) if i else a)
        for a in A: put(a,TL)
        for a in behind: put(a,TL)
        put(c,TL)
        for a in U: put({q:v for q,v in a.items() if q[1]>29},TL)
        for a in front: put(a,TL)
    else:
        put(t,O,bob+tdy); n,f=legs
        F.put(g.leg_right(f[0]+feet[1],f[1],f[2],True),O,0,leg_dy)
        if arms=='hang' or arms==1: put(p.arm_right(-sw,True))
        for a in behind: put(a)
        F.put(g.leg_right(n[0]+feet[0],n[1],n[2]),O,0,leg_dy)
        put(c,TL); wings()
        if arms=='hang' or arms==0: put(p.arm_right(sw),TL)
        for a in front: put(a,TL)
    h=heads(d,blink,lag,lift)
    for (x,y),v in h.items(): F[x+hx,y+hb]=v; F.line.discard((x+hx,y+hb))
    F.line|={(x+hx,y+hb) for x,y in h.line}
    if d=='up': wings(); put(t,RL,bob+tdy)
    for a in over: put(a,TL)
    return F
# ------------------------------------------------------------ the animations
SN=lambda k,n=8:math.sin(TAU*k/n)
CS=lambda k,n=8:math.cos(TAU*k/n)
HEMW=[(0,1),(1,0),(2,-1),(1,0),(0,1),(-1,1),(0,0),(1,1)] # the side walk: back and front end of the hem
HEMW=[(0,1),(1,0),(2,0),(1,1),(0,2),(0,1),(1,0),(1,0)]
def walk_parts(d,k):
    a,b=g.step(k/8),g.step(k/8+.5); lag=TAU*(k-1)/8
    if d=='right':
        L=((r(a[0]*6),a[1],a[2]),(r(b[0]*6),b[1],b[2])); S=dict(ab=HEMW[k],fold=math.sin(lag))
    else:
        L=(a,b); q=1 if d=='down' else -1; S=dict(swing=q*3.3*math.sin(lag),fold=q*math.sin(lag))
    return dict(bob=g.BOB[k],legs=L,wf=SN(k)*2.4+.6,skirt=S,tail=dict(PH=TAU*k/8,amp=2.9,late=2.2,curl=0))
def idle_parts(d,k):
    lag=SN(k-1)
    S=dict(swing=.45*lag,wide=.62*SN(k),fold=lag,breath=.35*SN(k)) if d=='right' else dict(swing=.9*lag,wide=.62*SN(k),fold=lag,breath=.35*SN(k))
    return dict(bob=0,hb=[0,0,0,1,1,1,0,0][k],wf=SN(k)*1.8,skirt=S,tail=dict(PH=TAU*k/8))
def walk_sw(d,k): return r(-CS(k)*2) if d!='right' else -CS(k)*4
def idle(d,k,blink=False): return frame(d,arms='hang',blink=blink,**idle_parts(d,k))
def walk(d,k): return frame(d,arms='hang',sw=walk_sw(d,k),**walk_parts(d,k))
def raised(d,y=0):
    """both arms up, hands level with the top of her hair"""
    if d=='right': return dict(front=[limb([(26,29.4),(35.4,31),(37.4,24),(35.6,10.4+y)],flat='h')],behind=[limb([(24,20),(24,14),(25,8.6+y)],1)])
    a=[(16,29),(7.4,27.4),(7.6,18),(10,10.4+y)]; a=limb(a,flat='h')
    return dict(behind=[a,mir(a)])
def carry_idle(d,k):
    q=idle_parts(d,k); q['hb']=0; return frame(d,**raised(d),**q)
def carry_walk(d,k): # head and hands stay still, for what she carries
    q=walk_parts(d,k); q['bob']=0; return frame(d,lag=(-.9*SN(k) if d!='right' else -.6+.6*SN(k)),**raised(d),**q)
def push(d,k):
    q=walk_parts(d,k); q['tail']['amp']=2; b=q['bob']
    if d=='right': return frame(d,hx=3,bx=1,behind=[limb([(27,28),(33,30),(37.4,27.4)],1,flat='v')],front=[limb([(25.4,29.4),(31,33),(36.4,31.4)],flat='v')],**q)
    if d=='down': a=limb([(16.2,28.8),(12.4,34),(18.4,33.4)],r0=1.9,r1=1.6); a.update(palm(17,29)); return frame(d,hb=b+2,front=[a,mir(a)],**q)
    a=limb([(16,28.6),(7.6,28),(9.2,15.4)],flat='h'); return frame(d,hb=b-1 if b else 0,over=[a,mir(a)],**q)
SWORD=dict(right=(-34,1,27,45,53),down=(56,91,117,135,143),up=(-124,-89,-63,-45,-37)) # where the game's sword points
def grip(d,k,q,bx=0,far=11.5):
    """where the hand holds it: the sword turns around (24,29) of the working picture"""
    a=math.radians(SWORD[d][k]); return (24+far*math.cos(a)-bx,29+far*math.sin(a)-q['bob'])
def swing(d,k):
    sk=[-1.5,-.4,1.8,2.4,1][k]; ln=[-1,0,1,1,0][k]
    q=dict(bob=[0,0,1,1,0][k],wf=[-2,1,5,4,1.5][k])
    way=-1 if d=='down' else 1 # down she sweeps to the left of the picture, up to its right
    q.update(lag=way*[.6,.8,-1.2,-1.6,-.6][k],tail=dict(PH=0,amp=[1,2,-2,-3,-1.4][k],late=[-1,-1.2,-1.4,-1.5,-1.2][k],curl=0))
    if d=='right':
        h=grip(d,k,q,ln); el=[(29.4,30),(30,32.4),(29,33.6),(27.6,34),(26.4,34.4)][k]
        return frame(d,bx=ln,hx=ln,legs=((-2,0,'flat'),(4,0,'flat')),arms=1,sw=[-3,-1.6,2,2,0][k],front=[limb([(25.4,29.2),el,h])],skirt=dict(swing=-sk*.6,fold=-sk/2.5),**q)
    sway=dict(swing=way*sk,fold=way*sk/2.5)
    if d=='down':
        h=grip(d,k,q); el=[(19,35),(15.6,34.6),(12.4,33.4),(11,32.6),(10.8,32)][k]
        return frame(d,hx=-ln,arms=1,sw=[1,0,-1,-1,0][k],front=[limb([(16.2,28.8),el,h])],skirt=sway,**q)
    # from behind: she holds it in front of herself, so her hair hides what lies behind it; the hand on the outside is seen
    hair={(x+ln,y) for x,y in heads(d,False,q['lag'],0)}; h=grip(d,k,q,0,11.5 if k==1 else 13)
    L=limb([(16.2,28.8),[(7.6,25.6),(6.4,22.6),(8,22),(10,22),(11,23)][k],h]); R=limb([(30.8,28.8),[(36,22),(40.6,22.6),(39.4,26),(40,27),(40,28)][k],h])
    hide=lambda l: {p:v for p,v in l.items() if p not in hair or p[1]>25}
    if k==0: over=[hide(R),L]
    elif k==1: over=[hide(L),hide(R)]
    else: over=[hide(L),R]
    return frame(d,hx=ln,arms=None,over=over,skirt=sway,**q)
def cast(d,k):
    q=dict(bob=[1,2,0,0,0][k],hb=[1,3,0,0,0][k],wf=[-1,-4,5,6.5,3][k],spread=[0,-3,3,4,1][k],blink=k==1,lift=[0,0,1.6,2.4,1.2][k],
      tail=dict(PH=0,amp=[-.8,-2,2.4,3,1.4][k],late=-1.4,curl=0),skirt=dict(wide=[0,-1,1,2,1][k],lift=[0,-.4,.8,1.2,.5][k]))
    if d=='right':
        N=[[(25.4,29),(25,33),(29.6,33)],[(25.4,29),(25,32.6),(30,30.6)],[(25.6,29),(31,31),(37,26)],[(25.6,29),(32,30.6),(38,24.6)],[(25.6,29),(31,32),(36,29.4)]][k]
        f=[[(27,29),(28,32),(31,31.4)],[(27,29),(28,31),(31.6,29.4)],[(24,28),(18,31),(13.4,25)],[(24,28),(17,30.4),(12.4,23.4)],[(24,28.4),(19,32),(15,29.6)]][k]
        fa=limb(f,1); return frame(d,front=[limb(N)]+([fa] if 0 else []),behind=[fa] if k<2 else [],over=[],**q)
    a=limb([[(16.2,28.8),(13,33),(18,33.6)],[(16.4,28.8),(12.6,32),(20.6,31.4)],[(16.2,29),(11,31),(6.6,25)],[(16.2,29),(10,30.4),(5.4,23.4)],[(16.2,29),(11,31.6),(8,29.6)]][k])
    if d=='up': return frame(d,behind=[a,mir(a)],**q)
    return frame(d,**{('front' if k<2 else 'behind'):[a,mir(a)]},**q)
def fall(d,k):
    s=SN(k,4); c=CS(k,4)
    q=dict(bob=-1,wf=5+2.6*s,spread=1,lift=2.2+.7*c,skirt=dict(wide=1.2+.4*s,lift=1.6+.5*c,fold=s*.6),tail=dict(PH=TAU*k/4,amp=1.8,late=1.6,curl=.5),leg_dy=-1)
    if d=='right':
        return frame(d,legs=((2,1,'heel'),(-3,2,'heel')),front=[limb([(25.4,29),(30,31.4),(35,26.4+c*.8)])],behind=[],**q)
    a=limb([(16.2,29),(10.6,31),(7,24.6+c*.9)]); return frame(d,legs=((0,1,''),(0,2,'')),behind=[a,mir(a)],**q)
def hurt(d,k):
    e=[1,.7,.3][k]
    q=dict(bob=[2,1,1][k],hb=[1,1,1][k],wf=[5,3.6,1.6][k],spread=2*e,blink=True,lift=1.2*e,tail=dict(PH=0,amp=2.8*e,late=-1.4,curl=0))
    if d=='right':
        return frame(d,hx=-r(2*e),bx=-r(1.4*e),legs=((4,0,'toe'),(-2,0,'flat')),front=[limb([(25.4,29),(30,30+2*(1-e)),(34.6-2*(1-e),25.6+5*(1-e))])],behind=[limb([(27,28.6),(31,28.6),(36-2*(1-e),23.4+5*(1-e))],1)],skirt=dict(swing=2*e,fold=e),**q)
    a=limb([(16.2,29),(11,31.4),(6.6+3*(1-e),26+5*(1-e))])
    return frame(d,feet=(-1,1),behind=[a,mir(a)],skirt=dict(wide=1.2*e,lift=.7*e),**q)
def roll(d,k):
    if k in(0,7):
        e=1 if k==0 else .7; b=4 if k==0 else 3
        q=dict(bob=b,tdy=-b+1,hb=b+(3 if k==0 else 1),wf=-4*e,spread=-3,blink=k==0,lift=0 if k==0 else 1,tail=dict(PH=0,amp=-2 if k==0 else 2,late=-1.4,curl=0),skirt=dict(wide=1.4,lift=1))
        if d=='right': return frame(d,hx=2 if k==0 else 0,bx=1 if k==0 else 0,front=[limb([(25.4,29),(27,34),(32,34)])],legs=((-1,0,'flat'),(2,0,'flat')),**q)
        a=limb([(16.2,28.8),(12.4,32.6),(17,35)]); return frame(d,**{'front' if d=='down' else 'behind':[a,mir(a)]},**q)
    return curl.draw(d,*curl.pose(d,k-1))
ANIM=dict(idle=(8,idle,8),blink=(8,lambda d,k:idle(d,k,True),8),walk=(8,walk,9),carry_idle=(8,carry_idle,8),carry_walk=(8,carry_walk,9),push=(8,push,9),
  swing=(5,swing,16),cast=(5,cast,20),roll=(8,roll,32),fall=(4,fall,8),hurt=(3,hurt,10))
def build():
    SH={}
    for n,(c,fn,_) in ANIM.items():
        im=Image.new('RGBA',(W*c,HT*3))
        for j,d in enumerate(('down','up','right')):
            for k in range(c):
                F=fn(d,k); N=g.Fig(); N.update({(x+PAD,y):v for (x,y),v in F.items()}); N.line={(x+PAD,y) for x,y in F.line}
                bad=[a for a in N if not(0<=a[0]<W and 0<=a[1]<HT)]
                if bad: print('outside',n,d,k,(min(a[0] for a in N),max(a[0] for a in N)),(min(a[1] for a in N),max(a[1] for a in N)))
                for x in range(1,W-1): # tiny holes, and edges left open where hair was moved
                    for y in range(1,HT-1):
                        if (x,y) not in N and sum((x+a,y+b) in N for a,b in g.N4)>3: N[x,y]=O
                for q in [q for q in N if q not in N.line and N[q]!=O]:
                    for a,b in g.N4:
                        e=(q[0]+a,q[1]+b)
                        if e not in N: N[e]=O
                g.S=W; im.paste(N.done().crop((0,0,W,HT)),(k*W,j*HT)); g.S=48
        im.save(f'{OUT}/{n}.png'); SH[n]=im
    return SH
if __name__=='__main__':
    import io,contextlib
    SH=build(); BG=(90,156,84,255)
    for n,i in SH.items():
        for j,d in enumerate(('down','up','right')):
            b=io.StringIO()
            with contextlib.redirect_stdout(b): check(n+' '+d,i.crop((0,j*HT,i.width,(j+1)*HT)),W)
            if 'clean' not in b.getvalue(): print(b.getvalue().split('w x h')[0])
    for n,j,f in(('idle',0,'idle_down'),('walk',0,'walk_down'),('idle',2,'idle_right'),('walk',2,'walk_right')):
        print(f,'same as approved',SH[n].crop((0,j*HT,W*8,(j+1)*HT)).tobytes()==Image.open(f'final_{f}.png').tobytes())
    for n,i in SH.items():
        z=4 if i.width<=448 else 3
        o=Image.new('RGBA',i.size,BG); o.alpha_composite(i); o.resize((i.width*z,i.height*z),0).save(f'z_{n}.png')
    Z=Image.new('RGBA',(W*4,HT*4),BG)
    for i,(n,j,k) in enumerate((('idle',1,0),('walk',1,3),('push',1,1),('push',1,5),('push',0,1),('push',0,5),('swing',0,0),('swing',0,1),*(('roll',e,k) for e,k in((0,2),(0,3),(0,5),(0,6),(1,2),(1,4),(1,5),(1,6))))[:16]): Z.alpha_composite(SH[n].crop((k*W,j*HT,k*W+W,j*HT+HT)),(i%4*W,i//4*HT))
    Z.resize((W*28,HT*28),0).save('z_big.png')
    # ---- everything on one page
    F1=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',18); DARK=(36,28,44); NM=('down','up','right')
    z=2; lw=130; w=lw+8*W*z+8; h=len(SH)*(HT*3*z+8)+8; o=Image.new('RGB',(w,h),DARK); q=ImageDraw.Draw(o); q.fontmode='1'; y=8
    for n,i in SH.items():
        c=Image.new('RGBA',i.size,BG); c.alpha_composite(i); o.paste(c.resize((i.width*z,i.height*z),0).convert('RGB'),(lw,y))
        for j,d in enumerate(NM): q.text((10,y+(j*HT+HT//2)*z+(10 if j==0 else 0)),d,(178,167,216),F1,anchor='lm')
        q.text((10,y+14),n,(248,244,255),F1,anchor='lm'); y+=HT*3*z+8
    o.save('player32_all.png')
    # 64 steps of 50 ms: each animation runs at its own speed, short ones wait a moment before they start again
    z=3; cols=4; cw,ch=W*z*3+6,HT*z+30; R_=-(-len(SH)//cols); fr=[]; STEP=50; N=64
    for t in range(N):
        o=Image.new('RGB',(cols*(cw+8)+8,R_*(ch+8)+8),DARK); q=ImageDraw.Draw(o); q.fontmode='1'
        for a,(n,i) in enumerate(SH.items()):
            c,_,fps=ANIM[n]; per={'idle':32,'blink':32,'carry_idle':32,'walk':16,'carry_walk':16,'push':16,'fall':8}.get(n)
            if per: k=(t%per)*c//per
            else:
                run={'swing':5,'cast':5,'roll':8,'hurt':6}[n]; u=t%16; k=u*c//run if u<run else -1
            x,y=8+a%cols*(cw+8),8+a//cols*(ch+8); q.text((x+4,y+13),n,(248,244,255),F1,anchor='lm')
            for j in range(3):
                src=SH[n] if k>=0 else SH['idle']; kk=max(k,0); f=Image.new('RGBA',(W,HT),BG); f.alpha_composite(src.crop((kk*W,j*HT,kk*W+W,j*HT+HT)))
                o.paste(f.resize((W*z,HT*z),0).convert('RGB'),(x+j*(W*z+3),y+28))
        fr.append(o)
    cs=set()
    for f in fr: cs|={c for _,c in f.getcolors(1<<21)}
    cs=sorted(cs); print('colors',len(cs),fr[0].size); assert len(cs)<=256
    P=Image.new('P',(1,1)); P.putpalette([v for c in cs for v in c]+[0]*(768-3*len(cs)))
    q=[f.quantize(palette=P,dither=0) for f in fr]; q[0].save('player32_all.gif',save_all=True,append_images=q[1:],duration=STEP,loop=0,optimize=False)
    i=SH['idle']
    for j,d in enumerate(NM): b=i.crop((0,j*HT,W,j*HT+HT)).getbbox(); print(d,'first idle frame',b)
