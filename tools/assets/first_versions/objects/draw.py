from lib import *
# ---- shared details
def tuft(c,x,y,rows):
    c.art(x,y,rows,{'0':MOSS[0],'1':MOSS[1],'2':MOSS[2],'3':MOSS[3]})
def body(c,ramp,t=4,f=2,ty=27):
    "a cube: lit top face, darker front, soft corners, outline"
    w,h=c.W,c.H
    c.rect(0,0,w-1,h-1,O); c.rect(1,1,w-2,ty,ramp[t]); c.rect(1,ty+1,w-2,h-2,ramp[f])
    c.cut([(0,0),(w-1,0),(0,h-1),(w-1,h-1)])
SUN=["....#....",
     ".#.....#.",
     "...###...",
     "..#...#..",
     "#.#...#.#"]
def eclipse(c,cx,cy,dark,light,r=4):
    "sun ring with rays, half covered by a moon: a carved groove, dark with a lit lower right lip"
    P=set()
    for y in range(-9,10):
        for x in range(-9,10):
            d=math.hypot(x,y)
            if abs(d-r)<.55: P.add((x,y))
            if d<r-.5 and math.hypot(x-1.8,y+1.2)>r-1.1: P.add((x,y))
    for a in range(8):
        dx,dy=[(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1),(0,-1),(1,-1)][a]
        s=(r+2,r+3) if a%2==0 else (r-1+(r>4),r+(r>4))
        for k in s: P.add((dx*k,dy*k))
    for x,y in P:
        if (x+1,y+1) not in P: c.px(cx+x+1,cy+y+1,light)
    for x,y in P: c.px(cx+x,cy+y,dark)

def block():
    c=C(28,60); S=STONE; body(c,S,3,2)
    # top: raised rim, sunken panel
    c.frame(1,1,26,27,S[5],S[3]); c.frame(2,2,25,26,S[4],S[3])
    c.frame(4,4,23,24,S[1],S[5]); c.rect(5,5,22,23,S[3]); c.h(5,22,5,S[2]); c.v(5,5,23,S[2])
    eclipse(c,14,14,S[1],S[5])
    c.pts(S[4],[(7,21),(8,21),(20,7),(21,8),(20,21),(7,8)]); c.pts(S[2],[(8,22),(21,9),(20,22),(19,20)])
    # front: cornice, panel, plinth
    c.h(1,26,28,S[5]); c.h(1,26,29,S[3]); c.h(1,26,30,S[3]); c.h(1,26,31,S[1]); c.h(1,26,32,S[1])
    c.v(1,33,58,S[3]); c.v(26,29,58,S[1]); c.v(25,33,53,S[1])
    c.h(1,26,54,S[4]); c.h(1,26,55,S[3]); c.h(1,25,56,S[2]); c.h(1,26,57,S[2]); c.h(1,26,58,S[1])
    c.frame(4,34,23,52,S[0],S[4]); c.rect(5,35,22,51,H('3e4260')); c.h(5,22,35,S[0]); c.v(5,35,51,S[0])
    # raised squared spiral
    sp=[(7,49,7,37),(7,37,20,37),(20,37,20,49),(20,49,11,49),(11,49,11,41),(11,41,16,41),(16,41,16,45)]
    for q in sp:
        c.line(q[0]+1,q[1]+1,q[2]+1,q[3]+1,S[0])
    for q in sp: c.line(*q,S[4])
    c.h(11,20,49,S[3]); c.v(20,39,49,S[3]); c.v(16,42,45,S[3]);c.px(7,37,S[5])
    # chips and cracks
    c.pts(O,[(21,27),(22,28),(22,29),(21,30)]); c.pts(S[5],[(23,29),(23,28)]); c.pts(S[2],[(20,27),(21,26),(22,27),(21,28),(21,29)])
    c.pts(O,[(2,43),(3,44),(3,45),(2,46)]); c.pts(S[5],[(2,47),(4,46)])
    c.pts(S[1],[(24,8),(25,9),(24,10),(25,11)]); c.pts(S[5],[(25,10)])
    c.pts(S[0],[(17,55),(18,56),(17,57)]); c.pts(S[4],[(18,55),(19,56)])
    c.cut([(1,0),(0,1)]); c.pts(O,[(1,1)]); c.px(26,1,O); c.cut([(27,1),(26,0)])
    # moss
    tuft(c,1,51,["2......","32.....","231....","2321...","23221..","122110.","0110100"])
    tuft(c,20,55,["....2.","..232.",".12211","011010"]); tuft(c,1,21,["2...","32..","231.","2321","1221","0110",".0.."])
    return c
def conjured():
    c=C(28,60); A=ARC; body(c,A,4,2)
    # top: cut gem facets around a table
    def tri(c,box,cols):
        x0,y0,x1,y1=box; d=5
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                e=[(y-y0,cols[0]),(x-x0,cols[1]),(x1-x,cols[2]),(y1-y,cols[3])]
                m=min(e,key=lambda q:q[0])
                c.px(x,y,m[1] if m[0]<d else cols[4])
    tri(c,(1,1,26,27),(A[5],A[4],A[3],A[3],A[4]))
    c.frame(5,5,22,23,A[3],A[5]); 
    for y in range(6,23):
        for x in range(6,22):
            k=(x+y)
            c.px(x,y,A[5] if k in(17,18,19,20,23) else A[4])
    c.line(1,1,5,5,CY[3]); c.line(26,1,22,5,CY[3]); c.line(1,27,5,23,A[5]); c.line(26,27,22,23,A[4])
    tri(c,(1,28,26,58),(A[3],A[3],A[1],A[1],A[1]))
    c.h(1,26,28,CY[3]); c.frame(6,33,21,53,A[0],A[3])
    c.line(1,29,5,33,A[5]); c.line(26,29,22,33,A[4]); c.line(1,58,5,54,A[4]); c.line(26,58,22,54,A[2])
    # glow deep inside, a four pointed star
    for y in range(34,53):
        for x in range(7,21):
            dx,dy=abs(x-13.5),abs(y-43)
            v=dx*dy*.55+dx*.62+dy*.5
            col=CY[3] if v<1.9 else CY[2] if v<3.3 else CY[1] if v<4.6 else CY[0] if v<6.0 else A[0]
            c.px(x,y,col)
    c.pts(CY[2],[(9,37),(18,49),(17,36)]); c.pts(CY[1],[(9,49),(8,37),(10,37),(9,36),(9,38)])
    c.v(2,33,50,A[4]); c.v(3,35,41,A[5]); c.pts(A[5],[(3,44),(3,45)]); c.v(25,40,55,A[2])
    c.cut([(1,0),(0,1),(26,0),(27,1)]); c.pts(O,[(1,1),(26,1)])
    return c
def facet(c,poly,planes,ramp,lo=.5):
    "one big rock: outline polygon, and faces given as slope and a point on their edge to the front"
    from PIL import ImageDraw
    im=Image.new('1',(c.W,c.H)); ImageDraw.Draw(im).polygon(poly,fill=1); q=im.load()
    ts=[tone(norm((a,b,1)),lo) for a,b,_,_ in planes]; m={}
    for y in range(c.H):
        for x in range(c.W):
            if q[x,y]: 
                z,i=min((-(a*(x-u)+b*(y-v)),i) for i,(a,b,u,v) in enumerate(planes)); m[x,y]=(0,i,ts[i])
    paint(c,m,ramp); return m
def shade(c,l,ramp,d):
    "chips: move pixels up or down the ramp"
    for x,y in l:
        k=c.p[x,y][:3]
        if k in ramp: c.px(x,y,ramp[max(0,min(5,ramp.index(k)+d))])
def crack(c,l,ramp):
    c.pts(O,l); shade(c,{(x+1,y+a) for x,y in l for a in(0,1)}-set(l),ramp,1)
def hl(x,y,n): return [(x+i,y) for i in range(n)]
def boulder():
    c=C(28,60); G=GRAY
    facet(c,[(8,9),(12,8),(18,8),(23,12),(26,19),(27,27),(27,42),(24,50),(19,56),(15,57),(8,57),(3,52),(1,46),(0,38),(0,25),(2,17),(5,12)],
      [(-.62,-.6,9,21),(.1,-.95,14,20),(.75,-.5,20,24),(-.95,.05,5,34),(.02,.12,13,34),(-.25,-.25,9,30),(.95,.15,20,36),(-.6,.75,7,46),(.12,1.05,14,46),(.7,.75,19,45)],G,1.15)
    crack(c,[(17,22),(17,23),(16,24),(17,25),(18,26),(17,27),(18,28),(18,29),(19,30),(18,31)],G)
    crack(c,[(16,25),(15,26),(14,26)],G); crack(c,[(6,39),(7,40),(7,41),(8,42),(8,43),(9,44),(8,45)],G); crack(c,[(22,44),(21,45),(22,46),(21,47)],G)
    shade(c,hl(10,31,3)+hl(11,32,1)+hl(5,28,2)+hl(12,38,2)+hl(3,41,2)+hl(17,14,2)+hl(10,51,3),G,-1)
    shade(c,hl(14,36,3)+hl(11,41,2)+hl(6,18,3)+hl(7,17,1)+hl(23,33,2)+hl(22,38,1)+hl(16,49,3)+hl(3,33,2),G,1)
    c.inline()
    tuft(c,8,9,["...222233..","..2333222..","22332.12221",".2222211121","1221.1100.1","111..0..0..","10.........","0.........."])
    tuft(c,18,37,[".22.","2321","1210",".10."]); tuft(c,3,49,["2...","321.","2221","1110"])
    return c
def planks_v(c,x0,x1,y0,y1,W,n,t):
    w=(x1-x0+1)/n
    for i in range(n):
        a=x0+round(i*w); b=x0+round((i+1)*w)-1; k=t[i%len(t)]
        c.rect(a,y0,b,y1,W[k]); c.v(a,y0,y1,W[k+1]); c.v(b,y0,y1,W[k-2])
        r=random.Random(i*7+3)
        x=a+1+r.randrange(max(1,b-a-1)); 
        y=y0+r.randrange(4); 
        while y<y1:
            l=r.randrange(3,7); c.v(x,y,min(y+l,y1),W[k-1]); y+=l+r.randrange(2,4); x=a+1+(x-a)%max(1,b-a-1)
def bracket(c,x,y,sx,sy,n=6):
    "iron corner"
    I=IRON
    for i in range(n):
        for j in range(2 if i>2 else 4-(i>1)):
            for a,b in((i,j),(j,i)): c.px(x+sx*a,y+sy*b,I[3] if (sy>0 and b==0) or (sx>0 and a==0) else I[2])
    for i in range(n):
        lim=2 if i>2 else 4-(i>1)
        for a,b in((i,lim),(lim,i)): c.px(x+sx*a,y+sy*b,WOOD[1])
    c.px(x+sx,y+sy,I[5]); c.px(x+sx+1,y+sy+1,I[0])
def crate():
    c=C(28,60); W=WOOD; body(c,W,4,2)
    # top
    planks_v(c,5,22,5,23,W,3,(3,3,3))
    c.rect(1,1,26,4,W[4]); c.h(1,26,1,W[5]); c.h(4,23,5,W[0]); c.h(5,22,4,W[3])
    c.rect(1,23,26,27,W[4]); c.h(4,23,23,W[5]); c.h(1,26,27,W[3])
    c.rect(1,5,4,23,W[4]); c.v(1,2,26,W[5]); c.v(4,5,22,W[3]); c.rect(23,5,26,23,W[4]); c.v(23,5,22,W[5]); c.v(26,2,26,W[3])
    c.v(5,5,22,W[1])
    c.pts(W[3],[(9,2),(10,2),(11,2),(12,3),(13,3),(16,2),(17,2),(8,25),(9,25),(10,25),(11,24),(12,24),(16,25),(17,25),(18,25),(2,10),(2,11),(3,12),(3,13),(24,9),(24,10),(25,11),(25,12),(25,16),(24,17),(2,17),(2,18)])
    # knot
    c.pts(W[1],[(13,12),(14,11),(14,13),(15,12)]); c.px(14,12,W[2])
    # front boards
    for i,y in enumerate(range(33,54,5)):
        c.rect(5,y,22,y+4,W[2]); c.h(5,22,y,W[3]); c.h(5,22,y+4,W[0])
        r=random.Random(i+5); x=6+r.randrange(4)
        while x<21: l=r.randrange(2,6); c.h(x,min(x+l,22),y+1+r.randrange(1,3),W[1]); x+=l+r.randrange(2,4)
    c.rect(1,28,26,32,W[3]); c.h(1,26,28,W[5]); c.h(1,26,29,W[4]); c.h(5,22,32,W[2]); c.h(5,22,33,W[0])
    c.rect(1,53,26,58,W[3]); c.h(5,22,53,W[4]); c.h(1,26,58,W[1]); c.h(1,26,57,W[2])
    c.rect(1,33,4,53,W[3]); c.v(1,29,57,W[4]); c.v(4,33,52,W[2]); c.rect(23,33,26,53,W[3]); c.v(23,33,52,W[4]); c.v(26,29,57,W[1]); c.v(25,33,53,W[2])
    # brace, wide board with its shadow
    for i in range(19):
        y=52-i; x=5+round(i*17/18)
        for k,col in((-3,W[5]),(-2,W[4]),(-1,W[3]),(0,W[3]),(1,W[2]),(2,W[1]),(3,W[0]),(4,W[0])):
            yy=y+k
            if 33<=yy<=52: c.px(x,yy,col)
    c.pts(W[2],[(9,47),(10,46),(11,46),(14,42),(15,41),(18,38),(19,37)])
    c.pts(W[2],[(8,30),(9,30),(10,30),(11,31),(15,31),(16,30),(17,30),(8,55),(9,55),(10,56),(11,56),(15,55),(16,55),(17,55),(2,40),(2,41),(3,42),(3,43),(24,39),(24,40),(24,46),(24,47)])
    for x,sx in((1,1),(26,-1)):
        for y,sy in((1,1),(27,-1),(29,1),(58,-1)): bracket(c,x,y,sx,sy)
    c.h(1,26,28,W[5]); c.h(1,6,28,IRON[4]); c.h(21,26,28,IRON[4])
    return c
def rivet(c,x,y):
    I=IRON; c.rect(x,y,x+1,y+1,I[4]); c.px(x,y,I[5]); c.px(x+1,y+1,I[2]); c.pts(I[1],[(x+2,y+1),(x+1,y+2),(x+2,y+2)])
def iron():
    c=C(28,60); I=IRON; RU=R('6c3838 9c5040 c87848'); body(c,I,3,2)
    c.frame(1,1,26,27,I[5],I[2]); c.frame(2,2,25,26,I[4],I[2]); 
    c.frame(5,5,22,22,I[1],I[5]); c.rect(6,6,21,21,I[2]); c.h(6,21,6,I[1]); c.v(6,6,21,I[1])
    # slanting glints on the plate
    for y in range(7,22):
        for x in range(7,22):
            k=x+y
            if k in(19,20,21,22,25): c.px(x,y,I[3])
            if k in (31,): c.px(x,y,I[3])
    # handle
    c.rect(9,15,19,17,I[1]); c.rect(8,12,10,16,I[3]); c.rect(17,12,19,16,I[3]); c.rect(9,11,18,13,I[4]); c.h(9,18,11,I[5]); c.h(11,16,13,I[2]); c.h(11,16,14,I[0]); c.pts(I[5],[(8,12),(17,14)]); c.pts(I[1],[(10,15),(19,15),(10,16),(19,16),(8,17),(9,17),(17,17),(18,17)])
    for x,y in((2,2),(23,2),(2,23),(23,23),(13,2),(13,23),(2,13),(23,13)): rivet(c,x,y)
    # front
    c.h(1,26,28,I[5]); c.h(1,26,29,I[3]); c.v(1,29,57,I[3]); c.v(26,29,58,I[1]); c.h(1,26,58,I[1])
    c.frame(5,33,22,53,I[0],I[4]); c.rect(6,34,21,52,I[1]); c.h(6,21,34,I[0]); c.v(6,34,52,I[0])
    for i in range(19):
        x=6+round(i*15/18); y=34+i
        for xx,k in((x,0),(27-x,1)):
            for d,col in((-2,I[4]),(-1,I[3]),(0,I[2]),(1,I[2]),(2,I[0]),(3,I[0])):
                if 34<=y+d<=52: c.px(xx,y+d,col) if not(col==I[0] and c.p[xx,y+d][:3] in(I[2],I[3],I[4])) else 0
    c.rect(11,40,16,46,I[2]); c.frame(10,39,17,47,I[5],I[0]); c.frame(11,40,16,46,I[3],I[1]); rivet(c,13,42)
    for x,y in((2,30),(23,30),(2,54),(23,54),(13,30),(13,54),(2,42),(23,42)): rivet(c,x,y)
    # rust running down from rivets
    c.pts(RU[1],[(3,45),(3,46),(3,47),(24,57),(15,56),(14,57),(4,57)]); c.pts(RU[0],[(2,46),(3,48),(3,49),(25,56),(24,33),(24,34),(24,35)]); c.pts(RU[2],[(2,45),(23,33)])
    c.pts(RU[1],[(8,51),(9,52),(8,52),(7,52),(7,51),(20,52),(21,51)]); c.px(7,50,RU[0]); c.pts(RU[2],[(8,53),(20,53)])
    return c
def cracked():
    c=C(32,64); E=R('3c2638 6a4642 946850 c0905e dcb478 f6e0a8')
    facet(c,[(7,3),(11,1),(21,1),(27,4),(30,8),(31,20),(30,34),(31,48),(30,58),(26,60),(4,60),(1,57),(0,44),(2,34),(1,22),(2,10),(5,5)],
      [(-.35,-.8,8,16),(.25,-.85,18,15),(.75,-.45,25,17),(-.85,0,5,30),(-.15,-.1,9,28),(.12,.12,16,30),(.9,.1,25,34),(-.5,.5,7,50),(.1,.75,16,52),(.7,.6,24,51)],E,1.45)
    # broken away hollows, with darkness behind
    def hole(rows,x,y):
        c.art(x,y,rows,{'#':O,'d':E[0],'l':E[5],'m':E[1]})
        shade(c,[(x+i,y+j) for j,r in enumerate(rows) for i,ch in enumerate(r) if ch=='+'],E,-1)
    main=[(14,2),(14,3),(15,4),(15,5),(14,6),(15,7),(16,8),(16,9),(15,10),(15,11),(14,12),(15,13),(16,14),(16,15),(17,16),(17,17),(16,18),(16,19),(15,20),(15,21),(16,22),(16,23)]
    crack(c,main,E); c.pts(O,[(15,6),(16,7),(15,12),(15,14),(16,16),(15,19),(16,21)])
    crack(c,[(17,29),(18,30),(18,31),(17,32),(17,33),(18,34),(19,35),(19,36),(18,37),(18,38),(17,39),(17,40),(16,41),(17,42),(17,43),(18,44),(18,45),(17,46),(17,47),(16,48),(16,49),(17,50),(17,51),(18,52),(18,53),(17,54),(17,55),(17,56),(18,57),(18,58)],E)
    c.pts(O,[(18,33),(19,34),(18,36),(17,41),(17,45),(17,49)])
    crack(c,[(13,25),(12,25),(11,24),(10,24),(9,25),(8,25),(7,24),(6,24),(5,23),(4,23),(3,24),(2,24)],E)
    crack(c,[(20,26),(21,25),(22,25),(23,24),(24,24),(25,23),(26,23),(27,24),(28,23),(29,23)],E)
    crack(c,[(16,41),(15,42),(14,42),(13,43),(12,43),(11,44),(10,44),(9,45),(8,46),(7,46),(6,47),(5,47),(4,48),(3,48)],E)
    crack(c,[(19,37),(20,38),(21,38),(22,39),(23,39),(24,40),(25,41),(26,41),(27,42),(28,42),(29,43)],E)
    crack(c,[(10,45),(10,46),(11,47),(11,48),(10,49),(10,50)],E); crack(c,[(24,41),(24,42),(23,43),(23,44),(24,45)],E)
    crack(c,[(8,26),(8,27),(9,28),(9,29),(8,30),(8,31)],E); crack(c,[(16,9),(17,10),(18,10),(19,11),(20,11),(21,10),(22,10)],E); crack(c,[(23,23),(23,22),(22,21),(22,20)],E)
    hole(["..###...",".##dd##.","##ddddd#","#ddddm#l",".#ddm#l.","..##ml..","...ll..."],13,23)
    shade(c,hl(6,14,3)+hl(7,15,1)+hl(20,16,3)+hl(10,35,3)+hl(12,36,1)+hl(5,38,2)+hl(21,31,3)+hl(12,54,2)+hl(22,52,2)+hl(24,13,2),E,-1)
    shade(c,hl(9,9,3)+hl(19,6,3)+hl(11,31,2)+hl(4,31,2)+hl(21,46,2)+hl(13,50,2)+hl(6,53,2),E,1)
    c.inline()
    c.cut([(x,y) for y in(0,63) for x in range(32)])
    # rubble at its foot
    for x,y,w in((1,58,4),(7,59,3),(23,58,4),(28,59,3)):
        c.rect(x,y,x+w,y+3,O); c.cut([(x,y+3),(x+w,y+3)]+([(31,59)] if y>58 else []))
        c.rect(x+1,y+1,x+w-1,y+2,E[2]); c.h(x+1,x+w-1,y+1,E[4]); c.px(x+1,y+1,E[5]); c.px(x+w-1,y+2,E[1])
    return c
def hidden():
    c=C(32,64); A=R('3e2e78 5a4a9c 7a68bc 9a8cd8 c4baf2 f6f2ff')
    c.rect(0,0,31,63,A[1]); c.rect(1,1,30,30,A[3]); c.rect(1,31,30,62,A[2])
    c.frame(1,1,30,30,A[5],A[4]); c.h(1,30,31,A[5])
    c.v(1,32,60,A[4])
    # moon phases on the top, inside a ring
    cx,cy=15.5,15.5
    for y in range(2,30):
        for x in range(2,30):
            d=math.hypot(x-cx,y-cy)
            if abs(d-11.5)<.5: c.px(x,y,A[5])
            elif d<11: c.px(x,y,A[2])
            if abs(d-9.3)<.4 and (int(math.degrees(math.atan2(y-cy,x-cx))+360)//15)%2: c.px(x,y,A[3])
            if d<5.6: c.px(x,y,A[5] if math.hypot(x-cx-2.6,y-cy+1.8)>4.7 else A[1])
            elif d<6.6: c.px(x,y,A[1])
    for x,y in((4,4),(27,4),(4,27),(27,27)):
        c.pts(A[4],[(x-1,y),(x+1,y),(x,y-1),(x,y+1)]); c.px(x,y,A[5])
    # eye with a slit pupil, and lashes of light
    eye=["......#######......",
         "...###ooooooo###...",
         ".##oooo@@0@@oooo##.",
         "##oooo@w@0@@@oooo##",
         "#ooooo@@@0@@@ooooo#",
         "##oooo@@@0@@@oooo##",
         ".##oooo@@0@@oooo##.",
         "...###ooooooo###...",
         "......#######......"]
    c.art(6,38,eye,{'#':A[5],'o':A[1],'@':A[4],'w':H('ffffff'),'0':A[0]})
    c.pts(A[5],[(15,34),(15,35),(9,36),(8,35),(21,36),(22,35),(15,49),(15,50),(9,48),(21,48)])
    # mist rising from below
    for x in range(1,31):
        t=55+round(2*math.sin(x*.42+.6)+.9*math.sin(x*.9))
        for y in range(t,63): c.px(x,y,A[1])
        c.px(x,t,A[3])
        t=59+round(1.4*math.sin(x*.5+2.4))
        for y in range(t,63): c.px(x,y,A[0])
    c.pts(A[4],[(4,49),(4,51),(27,47),(27,50),(24,51)]); c.pts(A[5],[(27,48),(27,49),(26,48),(28,48),(27,47)])
    for y in range(64):
        for x in range(32):
            p=c.p[x,y]; c.p[x,y]=(*p[:3],240 if p[:3] in(A[5],) else 210)
    c.cut([(0,0),(31,0),(0,63),(31,63)]); return c
def hook():
    c=C(16,48); W=WOOD;G=GOLD;I=IRON
    # ring
    for y in range(0,18):
        for x in range(16):
            d=math.hypot(x-7.5,y-9.5)
            if 3.0<=d<5.9:
                a=(-(x-7.5)-(y-9.5))/max(d,.1); inn=d<4.2
                a=-a if inn else a
                c.px(x,y,G[4] if a>.9 else G[3] if a>.1 else G[2] if a>-.8 else G[1])
    c.pts(G[5],[(4,6),(5,5),(4,7)])
    e=[(x,y) for y in range(18) for x in range(16) if not c.solid(x,y) and any(c.solid(x+a,y+b) for a,b in((1,0),(-1,0),(0,1),(0,-1)))]
    c.pts(O,e)
    # iron cap holding it
    c.rect(3,14,12,20,I[2]); c.rect(4,15,5,19,I[3]); c.v(4,15,19,I[4]); c.rect(10,15,12,20,I[1]); c.h(4,11,14,I[4]); c.h(3,12,20,I[0]); c.rect(6,13,9,15,I[3]); c.h(6,8,13,I[5]); c.pts(I[5],[(5,17)]); c.px(7,17,I[4]);c.px(8,18,I[0])
    # shaft
    for y in range(21,40):
        for x,t in zip(range(4,12),(3,4,3,3,2,2,1,1)): c.px(x,y,W[t])
    c.h(4,11,21,W[1]); c.pts(W[2],[(6,24),(6,25),(6,26),(7,27),(7,28),(6,34),(6,35),(7,36)]); c.pts(W[1],[(9,23),(9,24),(8,25),(8,33),(9,34),(9,35),(9,36)])
    # rope
    for y in range(28,33):
        for x in range(3,13):
            k=(x+y*2)%4; b=1 if x>9 else 0
            c.px(x,y,[R('e8cc98 c89c68 a47448 74483c')[min(3,(0 if k<1 else 1 if k<3 else 2)+b)]][0])
    c.h(4,11,33,W[0])
    # stone foot
    G2=GRAY
    r=Rock(8,43,8,6,6,9,sides=9,mid=5,front=(0,.1)); m=rocks(16,48,[r],G2)
    f=C(16,48); paint(f,{k:v for k,v in m.items() if 37<=k[1]<=47},G2); f.inline(); c.paste(f,0,0)
    c.rect(4,36,11,39,W[2]);c.rect(4,36,5,39,W[4]);c.rect(10,36,11,39,W[1]); c.h(4,11,39,W[0])
    o=C(16,48); keep={(x,y) for x,y in e}
    # outline sides
    for y in range(13,48):
        for x in range(16):
            if not c.solid(x,y) and any(c.solid(x+a,y+b) and c.p[x+a,y+b][:3]!=O for a,b in((1,0),(-1,0),(0,1),(0,-1))): o.px(x,y,O)
    c.paste(o,0,0); c.h(3,12,47,O) if not any(c.solid(x,47) for x in range(16)) else 0
    return c

# ---- pillar
def pillar_parts():
    E=EARTH; T=C(32,32)
    T.rect(0,0,31,31,O); T.rect(1,1,30,31,E[4]); T.frame(1,1,30,31,E[5],E[3])
    LT=H('d8b47c')
    T.pts(E[3],[(x,31) for x in range(1,31)]); T.h(2,29,30,E[5]); T.v(30,2,30,E[3]); T.v(29,3,29,LT)
    # calm: a few larger worn patches, one crack from the rim, pebbles
    for x,y,n in((6,8,6),(7,9,7),(9,10,4),(17,16,7),(16,17,9),(18,18,5),(6,23,5),(7,24,5),(21,25,5),(20,6,4)): T.h(x,x+n,y,LT)
    for x,y,n in((8,11,3),(18,19,3),(8,25,2),(21,7,2),(12,5,2),(4,17,2),(13,27,3),(25,12,1)): T.h(x,x+n,y,E[3])
    for l in([(24,30),(24,29),(23,28),(23,27),(22,26),(21,26)],[(1,13),(2,13),(3,14),(4,14),(5,13)],[(17,1),(17,2),(18,3),(18,4)]): T.pts(E[3],l); T.pts(E[2],l[:2]); T.pts(E[5],[(x+1,y+1) for x,y in l[2:] if (x+1,y+1) not in l])
    for x,y in((24,20),(12,21),(13,14)): T.px(x,y,E[5]); T.px(x+1,y,LT); T.px(x+1,y+1,E[2]); T.px(x,y+1,E[3]); T.px(x+2,y+1,E[3])
    T.cut([(0,0),(1,0),(0,1),(31,0),(30,0),(31,1)]); T.pts(O,[(1,1),(30,1)])
    F=C(32,64)
    rs=[]; r=random.Random(12)
    for a in [(7,6,11,10),(24,8,11,11),(10,22,10,10),(28,25,9,11),(19,30,8,9),(4,36,9,11),(16,45,10,10),(30,44,9,11),(5,55,10,11),(22,59,10,10)]:
        rs.append(Rock(a[0],a[1],a[2],a[3],7,r.randrange(999),sides=6,mid=5,flat=.99,front=(.05,.12)))
    F.rect(0,0,31,63,E[0]); paint(F,rocks(32,64,rs,E),E,gap=True)
    F2=C(32,64)
    for y in range(64):
        for x in range(32):
            t=E.index(F.p[x,y][:3]); 
            t=min(t,4)
            if x>25 and t>0: t-=1
            if y<2: t=min(t,1)-0
            F2.px(x,y,E[t])
    F2.v(0,0,63,O); F2.v(31,0,63,O)
    return T,F2
def vines_over():
    V=C(32,64); M=R('16303a 1c5048 2f8250 4fa64e 86cc56 c4ec7c')
    for n,(x0,ph,am) in enumerate(((6,0,2.2),(15,2,2.8),(25,4,2.2),(20,1.2,3))):
        pr=None
        for y in range(64):
            x=round(x0+am*math.sin(y*.19+ph)+.8*math.sin(y*.43+n))
            V.px(x+2,y,M[0]); V.px(x-1,y,M[0]) if y%5 else 0
            V.px(x,y,M[3]); V.px(x+1,y,M[1])
    LF=["..00..",".0340.","034520","034320",".0220.","..00.."]
    LL=[".000..","03440.","034530",".02320","..0020","....0."]
    LR=[r[::-1] for r in LL]
    r=random.Random(8)
    for y in range(-2,64,7):
        for x0,ph,am,n in((6,0,2.2,0),(15,2,2.8,1),(25,4,2.2,2)):
            yy=y+(n*2)%5; x=round(x0+am*math.sin(yy*.19+ph)+.8*math.sin(yy*.43+n))
            s=((y+2)//7+n)%2
            V.art(x-5 if s else x+1,yy,LL if s else LR,{str(i):M[i] for i in range(6)})
    return V
def pillar():
    T,F=pillar_parts(); V=vines_over(); a=[];b=[]
    for i in range(17):
        c=C(32,96); d=C(32,96)
        if i:
            top=64-4*i; 
            for q,fr in((c,None),(d,V)):
                q.paste(F.im.crop((0,0,32,4*i)),0,top+32)
                if fr:
                    q.paste(fr.im.crop((0,0,32,4*i)),0,top+32)
                q.paste(T,0,top)
                if fr: # leaves curl over the rim
                    for x,y in((5,30),(16,29),(24,30)): q.art(x-2,top+y,[".00..","0340.","03420"," 020."],{'0':H('1c5048'),'2':MOSS[1],'3':MOSS[2],'4':MOSS[3]})
                q.h(0,31,95,O); q.v(0,top+32,95,O) ; q.v(31,top+32,95,O)
        a.append(c); b.append(d)
    strip(a,'placeholder_pillar/rise'); strip(b,'placeholder_pillar/vines')

# ---- chest
RED=R('3c1430 6c2040 a03448 cc5458')
def chest_box(c,y0=25):
    "front of the box, rows y0..39"
    W=WOOD;G=GOLD
    c.rect(5,y0,34,39,O); c.rect(6,y0+1,33,38,W[2])
    for k,y in enumerate((y0+1,y0+6,y0+10)):
        e=(y0+5,y0+9,38)[k]
        c.h(6,33,y,W[3]); c.h(6,33,e,W[1]); 
    c.pts(W[1],[(14,y0+3),(15,y0+3),(16,y0+3),(24,y0+4),(25,y0+4),(13,y0+8),(14,y0+8),(23,y0+7),(24,y0+7),(25,y0+7),(15,y0+12),(16,y0+12),(17,y0+12),(24,y0+11),(25,y0+11)])
    c.h(6,33,38,W[0])
    for x in(6,29):
        for i,t in enumerate((3,4,2,2,1)): c.v(x+i,y0+1,38,G[t])
        c.h(x,x+4,38,G[0]); c.px(x+1,y0+1,G[5])
        for y in(y0+3,y0+10): c.pts(G[5],[(x+2,y)]); c.pts(G[0],[(x+3,y+1)])
        c.v(x+5 if x==6 else x-1,y0+1,38,W[0])
    c.h(5,34,y0,O); c.cut([(5,39),(34,39)])
def chest_closed():
    c=C(40,40); W=WOOD;G=GOLD
    chest_box(c)
    # domed lid rows 13..26
    top=13; rows=[4,5,5,4,3,4,4,3,2,3,2,1]
    c.rect(5,top+2,34,26,O); c.h(7,32,top,O); c.h(6,33,top+1,O)
    for i,t in enumerate(rows):
        y=top+1+i; ins=1 if i==0 else 0
        c.h(6+ins+(i==0),33-ins-(i==0),y,W[t])
    c.pts(W[1],[]); c.pts(W[3],[(14,16),(15,16),(22,15),(23,15),(24,15)]); c.pts(W[2],[(13,19),(14,19),(15,19),(24,20),(25,20),(23,19)]); c.pts(W[1],[(14,23),(15,23),(24,22),(25,22)])
    gr=[4,5,5,4,4,3,3,3,2,2,2,1]
    for x in(6,29):
        for i,t in enumerate(gr):
            y=top+1+i
            for k,d in enumerate((0,1,0,-1,-2)):
                if i==0 and (x+k in(6,33,7,32)): continue
                c.px(x+k,y,G[max(0,min(5,t+d-(0)))])
        c.v(x+5 if x==6 else x-1,top+2,top+12,W[0])
        c.pts(G[5],[(x+2,20)]); c.pts(G[0],[(x+3,21)])
    c.h(6,33,26,O); c.h(6,33,25,G[1]); c.h(6,33,24,G[3]); c.h(6,12,24,G[4])
    # lock plate
    c.art(16,21,["OOOOOOOO","O444332O","O4333321","O43OO321","O43OO21O","O33OO21O","O323321O","OO2211OO",".OOOOOO."],{'O':O,'4':G[4],'3':G[3],'2':G[2],'1':G[1]})
    c.v(23,21,27,O); c.px(17,22,G[5])
    return c
def chest_open(state=3,light=0):
    "state 1 ajar, 2 half, 3 open"
    c=C(40,40); W=WOOD;G=GOLD
    glow=[None,GOLD[3],GOLD[4],GOLD[5]][light]
    if state==1:
        l=chest_closed().im.crop((0,0,40,26)); c.paste(l,0,-4) if 0 else c.im.alpha_composite(l.crop((0,4,40,26)),(0,0)) if 0 else None
        lid=C(40,40); lid.im.paste(l,(0,0)); lid.p=lid.im.load()
        s=C(40,40); s.im.paste(lid.im.crop((0,13,40,26)),(0,8)); c.paste(s,0,0)
        c.rect(6,21,33,25,G[4]); c.h(6,33,21,G[3]); c.rect(9,23,30,24,G[5]); c.v(5,20,26,O); c.v(34,20,26,O)
        chest_box(c); return c
    # raised lid seen from inside, over the opening
    y0={2:9,3:4}[state]
    c.rect(5,y0+1,34,26,O); c.h(6,33,y0,O)
    lh=17-y0
    c.rect(6,y0+1,33,17,W[2]); c.h(7,32,y0+1,W[5]); c.h(6,33,y0+2,W[3])
    # red lining set in the lid
    c.rect(9,y0+3,30,16,RED[1]); c.h(9,30,y0+3,RED[0]); c.v(9,y0+3,16,RED[0]); 
    for x in(13,18,23,28): c.v(x-1,y0+5,15,RED[2]) if state==3 else 0; c.v(x,y0+4,16,RED[0])
    c.h(10,29,16,RED[2])
    for x in(6,31):
        c.rect(x,y0+1,x+2,17,G[2]); c.v(x,y0+1,17,G[3]); c.v(x+2,y0+1,17,G[1]); c.h(x,x+2,y0+1,G[4])
        c.px(x+1,y0+4,G[5]); c.px(x+1,14,G[5])
    c.cut([(5,y0),(34,y0),(5,y0+1),(34,y0+1)]); c.pts(O,[(6,y0+1),(33,y0+1)])
    c.h(5,34,17,O)
    # inside of the box
    c.rect(6,18,33,25,H('1c1024')); c.h(6,33,18,W[1]); c.h(6,33,19,W[0]); c.v(6,18,25,W[1]); c.v(33,18,25,W[0]); c.rect(9,20,30,21,RED[0])
    chest_box(c)
    c.h(6,33,25,G[3]); c.h(6,14,25,G[4]); c.h(5,34,24,O); c.px(5,25,O)
    # hasp hole
    c.rect(17,26,22,31,O); c.rect(18,26,21,30,G[2]); c.h(18,21,26,G[4]); c.v(18,26,30,G[3]); c.rect(19,28,20,29,O)
    if light:
        c.rect(6,18,33,23,G[4]); c.h(6,33,18,G[3]); c.rect(9,19,30,23,G[5] if light>1 else G[4])
        c.h(6,33,23,G[5]); c.h(6,33,25,G[5]); c.h(9,30,16,G[3])
        if light>1: c.h(9,30,15,RED[3]); c.h(9,30,14,RED[2])
    return c
def star(c,x,y,s,cols=None):
    G=cols or GOLD
    if s==0: c.px(x,y,G[4]); return
    for k in range(1,s+1):
        for a,b in((k,0),(-k,0),(0,k),(0,-k)): c.px(x+a,y+b,G[4] if k<s else G[3])
    c.px(x,y,G[5])
    if s>2: c.pts(G[4],[(x+1,y+1),(x-1,y-1),(x+1,y-1),(x-1,y+1)])
def ray(c,x0,y0,x1,y1,w0,w1,col):
    n=abs(y1-y0)
    for i in range(n+1):
        t=i/n; x=x0+(x1-x0)*t; w=(w0+(w1-w0)*t)/2; y=y0-i
        for xx in range(math.floor(x-w+.5),math.floor(x+w+.5)): c.px(xx,y,col)
def chest():
    f=chest_closed(); f.save('placeholder_chest/full')
    e=chest_open(3); e.save('placeholder_chest/taken')
    fs=[]; G=GOLD
    a=chest_closed()
    for x0,x1 in((6,15),(24,33)): a.h(x0,x1,26,G[5]); a.h(x0,x1,25,G[4])
    star(a,5,26,2); star(a,34,26,2); fs.append(a)
    b=chest_open(1,3); star(b,3,19,2);star(b,36,17,2); star(b,20,23,2); fs.append(b)
    def burst(c,rad,turn,low):
        "wedges of light around the opening, long and short by turns, behind a bright dome"
        for y in range(0,24):
            for x in range(40):
                dx,dy=x-19.5,23.5-y; d=math.hypot(dx*.95,dy); a=math.degrees(math.atan2(dy,dx))+turn
                k=a%24; n=int(a//24)%2; w=(5.4 if n else 3.6)
                r=rad if n else rad*.8
                off=abs(k-12)
                if 38<a-turn<142 and d<r and off<w*(1.45-1.3*d/r)+.3: c.px(x,y,G[5] if d<r*.55 and off<w*.7 else G[4] if d<r*.8 else G[3])
                q=math.hypot(dx*.62,dy)
                if q<low: c.px(x,y,G[5])
                elif q<low+1.3: c.px(x,y,G[4])
        c.h(5,34,24,O); c.h(6,33,23,G[5])
    d=chest_open(2,3); burst(d,18,0,6); star(d,3,12,1); star(d,36,9,1); fs.append(d)
    g=chest_open(3,3); burst(g,24,12,8); star(g,2,17,1); star(g,37,15,2); fs.append(g)
    h=chest_open(3,2); star(h,20,9,3); star(h,11,6,1); star(h,30,5,2); star(h,3,11,1); star(h,37,16,1); star(h,14,13,1); star(h,26,13,0); fs.append(h)
    k=chest_open(3,0); star(k,20,3,1); star(k,29,8,1); star(k,12,9,0); star(k,36,6,1); star(k,24,14,0); star(k,3,8,0); fs.append(k)
    strip(fs,'placeholder_chest/take')
# ---- pedestal
def pedestal(lit=0):
    c=C(40,64); S=GRAY
    # slab: top face 31..39, edge 40..44
    c.rect(5,31,34,45,O); c.h(7,32,30,O); c.h(6,33,30,O)
    c.rect(6,31,33,39,S[4]); c.h(7,32,31,S[5]); c.v(6,32,39,S[5]); c.h(6,33,39,S[5])
    # dish: dark wall at the back, lit lip in front
    for y in range(32,39):
        for x in range(7,33):
            d=math.hypot((x-19.5)/10.6,(y-35)/3.3); e=math.hypot((x-19.5)/9.2,(y-35.6)/2.5)
            if d<1: c.px(x,y,S[1] if y<35 else S[5])
            if e<1: c.px(x,y,(S[2] if e>.6 or y<35 else S[3]) if not lit else GOLD[1] if e>.8 else GOLD[2] if e>.5 or lit<2 and e>.35 else GOLD[3])
    if lit: c.pts(GOLD[4],[(x,38) for x in range(13,27)]); c.pts(GOLD[3],[(x,39) for x in range(15,25)])
    c.rect(6,40,33,44,S[3]); c.h(6,33,40,S[4]); c.h(6,33,43,S[2]); c.h(6,33,44,S[1]); c.v(33,40,44,S[1]); c.v(32,41,43,S[2])
    for x in range(9,31,4): c.pts(S[1],[(x,41),(x+1,42),(x+2,41)]); c.pts(S[4],[(x,42),(x+2,42)])
    # shaft
    c.rect(9,45,30,56,O)
    for x in range(10,30):
        t=4 if x<12 else 3 if x<17 else 2 if x<26 else 1
        c.v(x,46,56,S[t])
    c.h(10,29,46,S[1]); c.h(10,29,45,S[0])
    c.frame(13,47,26,56,S[1],S[4]); c.rect(14,48,25,55,S[2])
    # base steps
    c.rect(7,56,32,59,O); c.rect(8,57,31,59,S[3]); c.h(8,31,57,S[5]); c.h(27,31,57,S[4]); c.h(8,31,59,S[1]); c.v(31,58,59,S[1])
    c.h(8,31,56,O)
    c.rect(4,59,35,63,O); c.rect(5,60,34,62,S[3]); c.h(5,34,60,S[5]); c.h(28,34,60,S[4]); c.h(5,34,62,S[1]); c.v(34,61,62,S[1]); c.cut([(4,63),(35,63),(4,59),(35,59)])
    # carved eclipse on the shaft
    g=(GOLD[3],GOLD[4]) if lit else (S[0],S[4])
    gl=["....#....",".#.....#.","...###...","..##..#..","#.##..#.#","..###.#..","...###...",".#.....#."]
    for j,r in enumerate(gl):
        for i,ch in enumerate(r):
            if ch=='#' and (j+1>=len(gl) or i+1>8 or gl[j+1][i+1]!='#'): c.px(16+i,49+j if j<7 else 55,S[4] if not lit else GOLD[1])
    for j,r in enumerate(gl):
        for i,ch in enumerate(r):
            if ch=='#': c.px(15+i,48+j,g[0])
    # age: chips, cracks, moss
    c.pts(O,[(26,45),(27,44),(27,43),(26,42)]); c.pts(S[5],[(28,43),(28,42)])
    c.pts(S[1],[(28,48),(28,49),(27,50),(28,51),(28,52)]); c.pts(S[1],[(12,61),(13,62),(13,60)]); c.px(14,61,S[5])
    c.pts(O,[(33,31),(33,32),(32,31)]); c.pts(S[2],[(32,32),(31,31)]); c.cut([(34,31),(33,30),(34,30),(5,30)])
    tuft(c,4,56,["...2...","..232..",".2321..",".132211","0121100",".00.0.."]); tuft(c,28,60,["..23..",".2321.","122110"]); tuft(c,6,40,["232123","12.1.2",".1...1"])
    return c
def orb(c,cy,ph,r=6.2,halo=True,cx=19.5):
    G=GOLD; cy+=.5
    if halo:
        R0=10.5 if ph in(1,2,3) else 9.6
        for y in range(64):
            for x in range(40):
                if math.hypot(x-cx,y-cy)<R0: c.px(x,y,G[4],80) if not c.solid(x,y) else 0
    for y in range(64):
        for x in range(40):
            d=math.hypot(x-cx,y-cy)
            if d<r+.9:
                l=math.hypot(x-cx+2.1,y-cy+2.3)
                c.px(x,y,G[0] if d>=r else G[5] if l<1.7 else G[4] if l<3.6 else G[3] if l<6 else G[2] if l<7.8 else G[1])
    if r>5: # rim light from below, crescent
        for y in range(64):
            for x in range(40):
                d=math.hypot(x-cx,y-cy)
                if r-1.5<d<r-.4 and (x-cx)>1 and (y-cy)>1: c.px(x,y,G[3])
def ped():
    pedestal().save('placeholder_pedestal/taken')
    fs=[]
    for i,dy in enumerate((0,-1,-2,-3,-2,-1)):
        c=pedestal(2 if i in(0,1,5) else 1); cy=17+dy
        orb(c,cy,i)
        # sparks circling
        for k in range(3):
            a=math.radians(i*20+k*120); x=round(19.5+12.5*math.cos(a)); y=round(cy+.5+9*math.sin(a)); star(c,x,y,1 if (i+k)%3==0 else 0)
        fs.append(c)
    strip(fs,'placeholder_pedestal/full')
    fs=[]
    for i in range(6):
        c=pedestal([2,1,1,0,0,0][i]); cy=[14,11,9,9,9,9][i]
        if i<2: orb(c,cy,1,r=6.2-.6*i)
        elif i==2: star(c,19,9,8); star(c,20,9,8); orb(c,9,1,r=4,halo=False); star(c,8,4,1); star(c,31,14,1); star(c,30,3,1); star(c,9,15,1)
        else:
            rad=[0,0,0,8,12,14][i]
            for k in range(8 if i<5 else 6):
                a=math.radians(k*(45 if i<5 else 60)+i*12); star(c,round(19.5+rad*math.cos(a)),max(1,round(11+rad*.75*math.sin(a))+(i-3)*2),[2,2,1][i-3] if k%2==0 else [1,1,0][i-3])
            if i==3: star(c,19,10,3)
        fs.append(c)
    strip(fs,'placeholder_pedestal/take')
if __name__=='__main__':
    for n,f in dict(block=block,conjured_block=conjured,boulder=boulder,crate=crate,iron_crate=iron,cracked_rock=cracked,hidden_block=hidden,hook_post=hook).items(): f().save('placeholder_'+n)
    pillar(); chest(); ped()
