from lib import *
# ---------------------------------------------------------------- sword: same outline, guard and tip as before
def sword():
    c=C(32,18); G=GOLD; S=STEEL
    left=[".........oo",".......oo54o","......o5443o","......o542",".oooooo542","o54rqoq542","o43qpoqTt2","o32pnopZT1","o21npon431",".oooooo321","......o321","......o3321o",".......oo21o",".........oo"]
    blade={5:"o"*16,6:"W"*16+"oo",7:"d"+"w"*14+"WWW"+"oo",8:"d"+"a"*11+"bwwwwwWW"+"o",9:"d"+"b"*11+"ccccccww"+"o",10:"d"+"c"*16+"c"+"oo",11:"d"+"b"*15+"oo",12:"o"*16}
    pal=dict(o=O,r=RED[5],q=RED[3],p=RED[2],n=RED[1],T=H('4cc8c0'),t=H('d0fff0'),Z=H('2a7c90'),W=S[5],w=S[4],c=S[3],b=S[2],a=S[1],d=S[2])
    pal.update({str(i+1):G[i] for i in range(5)})
    for i,row in enumerate(left): c.art(0,i+2,[row],pal)
    for y,row in blade.items(): c.art(10,y,[row],pal)
    return c
# ---------------------------------------------------------------- heart
def hf(cx,cy,s,sy=None):
    sy=sy or s
    def f(x,y):
        X=abs((x-cx)/s); Y=-(y-cy)/sy; t=.32-Y
        if t<0: return ((X-.49)/.52)**2+(t/.52)**2<1
        return t<1.25 and X<1.01*(1-(t/1.25)**1.4)
    return f
def heart(k):
    c=C(20,20); bob=[0,0,-1,-1,-2,-2,-2,-1,-1,0][k]
    cy=10+bob
    inflate(c,hf(10,cy,8.3,7.6),RED[1:6],6,lo=-.3,hi=1.06,smooth=2)
    for x,y in((4,6),(5,5),(5,6),(4,7),(6,5)): c.p(x,y+bob,H('ffffff') if (x,y) in((4,6),(5,5),(5,6)) else RED[6])
    s=[None,None,None,(7,8),(9,9),(12,10),None,None,None,None][k]    # a gleam slides over it while it is up
    if s:
        for d in range(-6,7):
            for e in(0,1):
                x,y=s[0]+d+e,s[1]-d+bob
                if c.g(x,y) in RED[1:6]: c.p(x,y,RED[min(5,RED.index(c.g(x,y))+1)])
    c.outline()
    return c
# ---------------------------------------------------------------- golden scale, turning once
def scale(k):   # a kite shaped scale with a ridge down the middle and growth lines that follow its tip
    c=C(16,20); bob=[1,1,1,0,0,0,0,0,1,1][k]; top=4+bob
    w,side=[(1,0),(1,0),(1,0),(.78,1),(.45,1),(0,0),(.45,-1),(.78,-1),(1,0),(1,0)][k]
    prof=[3,4,4,4,4,4,3,3,2,2,1,0]
    for i,p in enumerate(prof):
        hw=round(p*w); 
        for dx in range(-hw,hw+1):
            u=dx/w if w else 0; r=side*(1 if w>.5 else 0)     # where the ridge is
            t=3 if dx<r else 2                                 # lit and shaded side
            if side<0: t=2 if dx<r else 3
            if dx==r: t=4
            q=i+abs(u-r)*.8
            if w:
                if 4.6<=q<5.5 or 8.1<=q<9: t-=1 if dx!=r else 1
                elif 5.5<=q<6.3 and dx<r: t+=1
                if dx==hw and hw>1: t-=1
                if i==0 and dx<=0: t=4
                if i>=10: t=min(t,2)
            else: t=4 if i<7 else 3 if i<10 else 2
            c.p(7+dx,top+i,GOLD[max(0,min(4,t))])
    c.outline()
    if w==1:
        for x,y in((4,2),(5,1),(4,3)): c.p(x,top+y,H('ffffff'))
    def tw(x,y,r):
        c.p(x,y,H('ffffff'))
        for d in range(1,r+1):
            for a1,b in((d,0),(-d,0),(0,d),(0,-d)): c.p(x+a1,y+b,GOLD[4])
    if k in(9,1): tw(13,4,1)
    if k==0: tw(13,4,2)
    return c
# ---------------------------------------------------------------- dragon heart
WING=[ # left wing, its joint at the right; raised, level, lowered
["oo...........","oroo.........","orRroo.......",".oprRroo.....",".opprRrroo...","oppvpprRrroo.","oppvppprrRrro","opvpppvpprrrR","ovpzppvpppzrr","opooppvzpppzv","oo..ovzzzppzz",".....ozoozzzz","......o..oozz","...........oo"],
[".............",".............","ooooo........","orrrroooo....","oprRRrrrrooo.","oppprRRRrrrro","opvpppprRRrrr","opvppvppprRRr","ovpzpvppvppzr","opzopvzpvpzzv","ooo.ovzpvzzzz",".....ozoovzzz","......o..ozzo","..........oo."],
[".............",".............",".............",".............",".....oooooo..","...oorrrrrroo","..orrrRRRRrrr",".orrRppppRRRr",".orRpppvpppzr","orRppvppvpzzv","orpppvpzvzzzo","orpvpzvzovzo.","opvzoovo.oo..","oozo..o......"]]
HORN=["oo.....","o5o....","o54o...","o54o...","o443o..",".o443o.",".o4433o","..o3322","...oo22","....o22"]
FIRE=[["...22...","..2332..","..2332..","...22..."],["...2....","..232...","..23322.",".234432.",".234432.","..2332.."],["....2...","...232..","..23322.",".2344322",".2455432",".2455432","..24432.","...22..."]]
def dragon(k):
    c=C(40,32); bob=[0,0,-1,-1,-1,-1,-1,0,0,0][k]; G=GOLD
    pose=[0,0,1,2,2,2,1,1,0,0][k]
    cy=16+bob; y=16+bob
    pal=dict(o=O,r=RED[4],R=RED[2],p=H('fbb080'),z=H('e8845c'),v=H('b4544e'))
    pd=dict(o=O,r=RED[3],R=H('8c2844'),p=H('f4a070'),z=H('d46c54'),v=H('a04848'))
    w=WING[pose]
    c.art(1,y-8,w,pal); c.art(26,y-8,[r[::-1] for r in w],pd)
    iv={str(i+1):IVORY[i] for i in range(5)}; iv['o']=O; ivd={str(i+1):IVORY[max(0,i-1)] for i in range(5)}; ivd['o']=O
    c.art(8,y-14,HORN,iv); c.art(25,y-14,[r[::-1] for r in HORN],ivd)
    b=C(40,32)
    inflate(b,hf(20,cy+.6,10.4,10.0),G[1:5],2.4,lo=-.3,hi=1.05); b.outline()
    d=C(40,32); inflate(d,hf(20,cy+.6,7.8,7.5),RED[1:6],6,lo=-.3,hi=1.06,smooth=2)
    d.outline(H('5c2030'))
    lvl=[0,0,1,1,2,2,2,1,1,0][k]       # the fire inside breathes
    fp={'2':H('ff7c48'),'3':AMBER[2],'4':AMBER[3],'5':AMBER[4]}; F=FIRE[lvl]
    d.art(16,y+[5,6,6][lvl]-len(F),F,fp)
    for x,yy in((14,-4),(15,-5),(15,-4)): d.p(x,y+yy,H('ffffff'))
    for x,yy in((14,-3),(16,-5)): d.p(x,y+yy,RED[6])
    b.blit(d,0,0); c.blit(b,0,0)
    c.art(17,y-9,["..oo..",".o54o.","o5432o","o4321o",".o32o.","..oo.."],{'o':O,'5':G[4],'4':G[3],'3':G[2],'2':G[1],'1':G[0]})
    return c
# ---------------------------------------------------------------- seeds
def vine(grown):
    c=C(24,24); g=GREEN
    if not grown:
        def f(x,y): return ((x-12)/6)**2+((y-15.6)/(5.9))**2<1
        inflate(c,f,g[1:5],5.6,lo=-.15,hi=1.02)
        # ribs
        for y in range(10,22):
            for x in range(5,19):
                if c.g(x,y)[3]:
                    v=math.sqrt(max(0,1-((y+.5-15.6)/5.9)**2))
                    for q in(-.45,.35):
                        if abs(x+.5-(12+q*6*v))<.5: c.p(x,y,g[1] if q>0 else g[2])
        for x,y in((9,12),(8,13),(8,14)): c.p(x,y,g[5])
        c.outline()
        # curling tendril and a leaf
        T=C(24,24)
        for x,y in((12,9),(12,8),(13,7),(14,6),(15,5),(16,5),(17,6),(17,7),(16,8),(15,7)): T.p(x,y,g[4] if y<7 else g[3])
        T.outline(); c.blit(T,0,0)
        c.art(5,5,[".oooo..","o554oo.","o5443oo",".o4433o","..ooooo"],{'o':O,'5':g[5],'4':g[4],'3':g[3]})
    else:
        soil(c)
        L={'o':O,'5':g[5],'4':g[4],'3':g[3],'2':g[2]}
        T=C(24,24)
        # a stem winding round itself, its tip curled up
        pts=[(11,20),(11,19),(12,18),(13,17),(14,16),(14,15),(13,14),(12,13),(11,12),(10,11),(10,10),(10,9),(11,8),(12,7),(13,7),(14,8),(14,9),(13,10)]
        for i,(x,y) in enumerate(pts):
            T.p(x,y,g[5] if i>11 else g[4]); T.p(x+1,y,g[3] if i<13 else g[4])
        for x,y in((9,11),(8,10),(7,9),(6,8)): T.p(x,y,g[4])
        T.outline(); c.blit(T,0,0)
        c.art(1,11,["..ooo...",".o555oo.","o55444o.","o4544433","o444333o",".o4332o.","..o32o..","...oo..."],L)
        c.art(15,6,["..oooo..",".o5544o.","o554444o","o4544433"[:7]+"o",".o44332o","..o332o.","...ooo.."],L)
        c.art(16,14,[".ooo..","o554o.","o4433o",".o33o.","..oo.."],L)
        P=dict(o=O,p=H('b478e4'),P=H('e0b0ff'),y=H('fcd058'))
        c.art(2,3,["..oo..",".oPPo.","oPyypo","oPyypo",".oppo.","..oo.."],P)
    return c
def soil(c):
    B=BROWN
    c.art(3,18,["....oooooooooo....","..oo4433333322oo..",".o443333323322221o","o4332333333222211o"[:18],".oo22222221111oo..","...oooooooooooo..."],{'o':O,'4':B[3],'3':B[2],'2':B[1],'1':B[0]})
def acorn(grown):
    c=C(24,24); B=BROWN; A=R('7c3c30 a85a30 d08a3c f0b858 fce8a4')
    if not grown:
        def f(x,y): return ((x-12)/5.4)**2+((y-13.6)/(8.6 if y>13.6 else 6))**2<1 and y>9 and not y>21.6
        inflate(c,f,A[0:4],5,lo=-.1,hi=1.02)
        for x,y in((9,14),(9,15),(9,16),(10,17)): c.p(x,y,A[4])
        c.p(12,21,A[1]); c.outline()
        d=C(24,24)
        inflate(d,lambda x,y:((x-12)/7.4)**2+((y-9.6)/4.6)**2<1 and y<12.2,B[1:5],4.5,lo=-.1,hi=1.)
        for y in range(4,13):
            for x in range(3,21):
                if d.g(x,y)[3] and (x+y*2)%4==0: 
                    q=d.g(x,y); d.p(x,y,B[max(0,[b for b in B].index(q)-1)])
        d.outline(); c.blit(d,0,0)
        c.art(11,2,[".oo.","o43o","o32o","o21o"],{'o':O,'4':B[4],'3':B[3],'2':B[2],'1':B[1]})
    else:
        soil(c)
        b={'o':O,'4':B[4],'3':B[3],'2':B[2],'1':B[1]}
        # a young tree with strong roots
        c.art(6,11,["....o32o....","...o4321o...","...o4321o...","...o4321o...","...o4321o...","..o443221o..",".o4433221o1.".replace('1.','1o')[:12],"o443o32o221o","o33oo32oo21o",".oo..oo..oo."],b)
        L=C(24,24); A2=R('8c3c30 c05c2c e88c38 fcc454 fff0a4')
        inflate(L,lambda x,y:(x-7.3)**2+(y-8.6)**2<17 or (x-16.6)**2+(y-8.8)**2<16.5 or (x-12)**2+(y-5.8)**2<21,A2[0:4],4.2,lo=-.1,hi=1.02)
        for x,y in((9,3),(10,3),(9,4),(4,7),(5,7)): L.p(x,y,A2[4])
        for x,y in((10,8),(11,9),(12,9),(13,8),(6,10),(16,6),(17,10),(15,10)): L.p(x,y,A2[1] if x<15 else A2[0])
        L.outline(); c.blit(L,0,0)
    return c
if __name__=='__main__':
    save(sword(),'placeholder_sword.png')
    save(strip([heart(k) for k in range(10)]),'placeholder_heart/idle.png')
    save(strip([scale(k) for k in range(10)]),'placeholder_golden_scale/idle.png')
    save(strip([dragon(k) for k in range(10)]),'placeholder_dragon_heart/idle.png')
    for n,f in(('vine',vine),('bridge',acorn)):
        save(f(0),f'placeholder_{n}_seed/idle.png'); save(f(1),f'placeholder_{n}_seed/grown.png')
