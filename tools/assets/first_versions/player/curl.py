"""She curled up, for the roll: a small model of balls, turned and drawn with hard pixels. f forward, u up, s to her left"""
from parts32 import *
H2=H[1:]+[H[4]]
def model(open_=0):
    """open_: 0 is a tight ball, 1 a deep crouch"""
    L=[]
    def move(f,u,s,grp):
        if grp in('hair','face','horn'): return f-1.5*open_,u+4.6*open_,s
        if grp[:4]=='boot': return f-3.5*open_,u-3.4*open_,s
        if grp[:4]=='wing': return f-1*open_,u+2*open_,s*(1+.35*open_)
        if grp=='skirt': return f-1*open_,u-1.4*open_,s
        return f,u,s
    def ball(f,u,s,rad,ramp,grp,flat=None): L.append((*move(f,u,s,grp),rad,ramp,grp,flat))
    def tb(P,r0,r1,ramp,grp,n=16,marks=None):
        for i in range(n+1):
            t=i/n; q=[tuple(p) for p in P]
            while len(q)>1: q=[tuple((1-t)*a+t*b for a,b in zip(x,y)) for x,y in zip(q,q[1:])]
            fl=marks(t) if marks else None
            ball(*q[0],r0+(r1-r0)*t,fl or ramp,grp)
    ball(-2,0,0,8.4,T,'body'); ball(1,-4.5,0,7.6,T,'skirt')
    for i in range(48): # hem
        a=2*math.pi*i/48; x,y=7.6*math.cos(a),7.6*math.sin(a)
        ball(4.6-.6*y*.9,-6.2-.8*y*.75,x,1.0,[G[0],G[1],G[1],G[2]],'skirt')
    ball(2.6,4.6,0,9.4,H,'hair')
    ball(6.2,1.4,0,7.6,[K[0],K[1],K[1],K[2]],'face')
    for s in(-1,1): # closed eyes, blush, fringe
        for e,du in((2.4,.7),(3.4,0),(4.5,-.2),(5.6,0),(6.6,.8)): ball(6.2+math.sqrt(57.8-e*e),1.4+du,s*e,.95,[O]*4,'face')
        ball(6+math.sqrt(57.8-25),-1.4,s*5,1.2,['#f8a49c']*4,'face')
        for q,e in((1.3,5.2),(3.9,4.4),(6.2,5)): tb([(6,13,s*q*.6),(13-q*.25,9.6,s*q*.9),(14.2-q*.42,e,s*q)],2.1,1,H2 if q==3.9 else H,'hair',12)
        tb([(3,10,s*8),(6,5,s*9),(6.5,-1,s*7.6)],2,.8,H2,'hair',12)
        tb([(3,12.6,s*6),(2.4,16.4,s*8.6),(4.4,19,s*8.2)],2.1,.9,I,'horn')
        tb([(-1,2,s*8),(5,-1,s*9.6),(9.5,-4.5,s*5)],2.2,1.9,T,'arm',14,lambda t:[K[0],K[1],K[1],K[2]] if t>.85 else [G[0],G[1],G[1],G[2]] if t>.74 else None)
        tb([(3,-6,s*3.2),(8,-6,s*3.4),(9,-9.5,s*3.4)],2.9,2.9,B,'boot'+str(s),12)
        ball(11,-10,s*3.4,2.6,B,'boot'+str(s))
        A,C,D=(-7,3,s*4),(-10,6.5,s*13),(-11.5,-5,s*10) # folded wing
        for i in range(15):
            for j in range(15-i):
                a,b=i/14,j/14; c=1-a-b
                ball(*(c*x+a*y+b*z for x,y,z in zip(A,C,D)),.9,[M[0],M[1],M[1],M[2]],'wing'+str(s))
        tb([A,C],1.2,.9,R,'wing'+str(s))
        tb([C,D],.8,.8,[M[2],M[2],M[3],M[3]],'wing'+str(s))
    for i,q in enumerate((-7.4,-5,-2.5,0,2.5,5,7.4)): e=q*q*.075; tb([(-1,11.6-e,q),(-8.6+e*.6,10.6-e,q*1.05),(-10.6+e*.7,3.4+e*.5-(i%2)*1.8,q*.95)],2.9,.8,H2 if i%2 else H,'hair',20)
    tb([(-8.5,-4,0),(-7,-15.5,3+4*open_),(9-9*open_,-16.5+3*open_,6+6*open_),(14-14*open_,-5+4*open_,5+9*open_)],3.3,1,R,'tail',40)
    return L
def draw(d,th,open_=0,cx=23.5,cy=32,z_=1.04):
    """d: where she goes. th: how far she has turned, in radians"""
    z={}; c,s_=math.cos(th),math.sin(th); Lt=(-.5,-.62,.6)
    for f,u,s,rad,ramp,grp,_ in model(open_):
        f,u,s=f*z_,u*z_,s*z_; rad*=z_*1.02
        f,u=f*c+u*s_,-f*s_+u*c
        X,Y,Z=(f,-u,-s) if d=='right' else (s,-u,f) if d=='down' else (-s,-u,-f)
        X+=cx; Y+=cy
        for y in range(int(Y-rad)-1,int(Y+rad)+2):
            for x in range(int(X-rad)-1,int(X+rad)+2):
                e=rad*rad-(x-X)**2-(y-Y)**2
                if e<0: continue
                h=Z+math.sqrt(e)
                if (x,y) in z and z[x,y][0]>=h: continue
                n=((x-X)*Lt[0]+(y-Y)*Lt[1]+math.sqrt(e)*Lt[2])/rad
                k=0 if n>.86 else 1 if n>.45 else 2 if n>.05 else 3
                if len(ramp)==5: k=min(4,k+(1 if ramp is not H and n<.9 else 0)) if ramp is not T else [1,2,2,3][k]
                z[x,y]=(h,ramp[min(k,len(ramp)-1)],grp)
    F=g.Fig(); F.update({p:v[1] for p,v in z.items()})
    LN=dict(body=TL,skirt=TL,arm=TL,hair=HL,face=KL,horn='#8c6848',tail=RL,wing=RL,boot='#33202c')
    for (x,y),(h,_,q) in z.items(): # a soft line where one part lies in front of another
        for a,b in((1,0),(0,1),(-1,0),(0,-1)):
            o=z.get((x+a,y+b))
            if o and o[2]!=q and o[0]>h+1.6: F[x,y]=LN[q.rstrip('-1')]; break
    low=max(y for _,y in z); dy=45-low
    G2=g.Fig(); G2.put({(x,y+dy):v for (x,y),v in F.items()},O); return G2
# how far she has turned in each frame. Never with only the top of her head toward us
TURN=dict(right=(24,84,146,208,270,338),down=(18,46,122,190,254,336),up=(24,92,152,206,304,342))
OPEN=(.75,.15,0,0,.15,.75)
def pose(d,k): return math.radians(TURN[d][k]),OPEN[k]
if __name__=='__main__':
    o=Image.new('RGBA',(56*6,48*3),(90,156,84,255))
    for j,d in enumerate(('down','up','right')):
        for k in range(6):
            F=draw(d,*pose(d,k),cx=27.5); g.S=56; o.alpha_composite(F.done().crop((0,0,56,48)),(56*k,48*j)); g.S=48
    o.resize((56*6*5,48*15),0).save('z_curl.png')
