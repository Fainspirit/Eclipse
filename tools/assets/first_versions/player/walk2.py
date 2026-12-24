"""Her walk with a tail that sways from side to side and arms that swing from the shoulder"""
import math,sys
import player32 as q, parts32 as p
from PIL import Image
TAU=q.TAU; REPO='<project>/assets/art/player/'
OLD_PARTS,OLD_DOWN,OLD_RIGHT=q.walk_parts,p.arm_down,p.arm_right
def sway(d,k): # the tip comes later than the middle
    w=TAU*k/8; return math.cos(w-math.pi/8),math.cos(w-math.pi/8-.35)
def tail_path(d,k):
    m,t=sway(d,k)
    if d=='up': return [(23.6,35),(23.6+m*4,40),(23.6+m*14,45-abs(m)*2),(23.6+t*20,44-abs(t)**1.6*12)]
    return [(23.6,37),(23.6+m*8,42),(23.6+m*20,44.5-abs(m)*1.5),(23.6+t*21.5,43.5-abs(t)**1.6*13)]
def walk_parts(d,k):
    a=OLD_PARTS(d,k)
    if d!='right': a['tail']=dict(PH=0,amp=0,curl=0,P=tail_path(d,k))
    return a
UPPER,FORE,PALM=3.6,3.0,1.5
def joints(s): # the angles of upper arm and forearm from hanging down, forward is positive. The elbow only bends forward
    up=math.radians(34*s if s>0 else 38*s); return up,up+math.radians(14+26*max(0,s))
def bones(A,E,Wr,Hd,dark=0):
    """two straight parts of one width each, a cuff and a hand"""
    l={}
    for (a,b,w) in((A,E,1.75),(E,Wr,1.7)):
        L=math.dist(a,b) or 1; ux,uy=(b[0]-a[0])/L,(b[1]-a[1])/L
        for y in range(20,46):
            for x in range(2,46):
                v=(x-a[0])*ux+(y-a[1])*uy; c=-(x-a[0])*uy+(y-a[1])*ux
                e=max(0,-v,v-L)
                if math.hypot(e,c)>w: continue
                lit=-((x-a[0]-ux*v)+(y-a[1]-uy*v)*.6)/w
                k=1 if lit>.35 else 2 if lit>-.45 else 3
                l[x,y]=p.T[min(4,k+dark)]
                if b is Wr and v>L-.7: l[x,y]=p.G[min(3,(1 if lit>-.3 else 2)+dark)]
    hx,hy=q.r(Hd[0]-.5),q.r(Hd[1]-.5) # the hand, three pixels wide without its corners
    for j in range(3):
        for i in range(3):
            if (i,j) in((0,2),(2,2)): continue
            l[hx-1+i+1-0,hy-1+j+1]=p.K[min(3,(0 if i==0 and j<2 else 2 if i==2 or j==2 else 1)+dark)]
    return l
def arm(s,back): # from the front or behind, seen a little from above: what comes toward us is lower in the picture
    f=-s if back else s; u,w=joints(f); z=-.22 if back else .42; inward=(3.6 if back else 1.5)*max(0,f)
    A=(15.5,28.6); E=(14.5,A[1]+UPPER*(math.cos(u)+z*math.sin(u)))
    D=(math.cos(w)+z*math.sin(w)); Wr=(E[0]+inward,E[1]+FORE*D); Hd=(Wr[0]+inward*.4,Wr[1]+PALM*max(.5,D))
    return bones(A,E,Wr,Hd)
def side(s,far):
    u,w=joints(s); A=(27.4 if far else 25.4,28.6); E=(A[0]+UPPER*math.sin(u),A[1]+UPPER*math.cos(u))
    Wr=(E[0]+FORE*math.sin(w),E[1]+FORE*math.cos(w)); Hd=(Wr[0]+PALM*math.sin(w),Wr[1]+PALM*math.cos(w))
    return bones(A,E,Wr,Hd,1 if far else 0)
def walk(d,k):
    s=q.CS(k); w=walk_parts(d,k)
    if d=='right': return q.frame(d,arms=None,front=[side(-s,False)],behind=[side(s,True)],**w)
    if d=='down': s=-s
    near,away=[],[]
    for i,v in((0,s),(1,-s)):
        l=arm(v,d=='up'); (near if v>-.1 else away).append(q.mir(l) if i else l)
    return q.frame(d,arms=None,front=near,behind=away,**w)
def armless(d,k): return q.frame(d,arms=None,**walk_parts(d,k))
if __name__=='__main__':
    q.walk_parts=walk_parts
    q.ANIM=dict(walk=(8,walk,9),carry_walk=(8,q.carry_walk,9),push=(8,q.push,9),armless=(8,armless,9))
    SH=q.build(); w=SH['walk']
    o=Image.new('RGBA',(448,288),(94,150,84,255)); o.alpha_composite(w,(0,0)); o.alpha_composite(SH['carry_walk'],(0,144)); o.crop((0,0,224,144)).resize((1792,1152),0).save('walk_big.png')
