"""Dungeon objects: locked doors, keys, switches, carvings, brambles and hearths. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import ImageDraw
ART='assets/art/'
WOOD=hexs('45263a','6a3838','8c5038','b07444','d09c5c'); IRON=hexs('2a2e4a','464e70','6c7898','9caabe','dce6ee')
RED=hexs('3c1030','6c1c38','a02c40','cc4448','ec7460'); ROCK=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc')
def save(n,im):
    f=ART+n+'.png'; os.makedirs(os.path.dirname(f),exist_ok=True); im.save(f)
def row(frames):
    w,h=frames[0].size; o=Image.new('RGBA',(w*len(frames),h))
    for i,f in enumerate(frames): o.paste(f,(i*w,0))
    return o
def canvas(w,h):
    im=Image.new('RGBA',(w,h)); return im,ImageDraw.Draw(im)
def R(d,x0,y0,x1,y1,c): d.rectangle([x0,y0,x1,y1],fill=(*c,255)) # both ends included
def P(d,pts,c,line=None): d.polygon(pts,fill=(*c,255),outline=(*(line or c),255))

# ---- Doors: the gate's block, so it sinks into the floor the same way
def door_top(d,S,T):
    # seen from above: a framed slab, rows 0 to 31
    R(d,0,0,31,31,LINE); R(d,1,1,30,30,S[3]); R(d,1,1,30,1,S[4]); R(d,1,1,1,30,S[4]); R(d,30,2,30,30,S[2])
    R(d,4,4,27,27,S[1]); R(d,5,5,27,27,S[2]); R(d,5,27,27,27,S[3]); R(d,27,5,27,27,S[3])
    R(d,1,29,30,30,S[4]); R(d,1,31,30,31,S[1])
    for x,y in((2,2),(28,2),(2,26),(28,26)): R(d,x,y,x+1,y+1,T[1]); d.point((x,y),(*T[2],255))
def diamond(d,cx,cy,r,c): P(d,[(cx,cy-r),(cx+r,cy),(cx,cy+r),(cx-r,cy)],c)
def key_closed():
    im,d=canvas(32,80); door_top(d,ROCK,GOLDR[1:])
    # crest on top: a small iron keyhole plate
    diamond(d,15.5,15,8,LINE); diamond(d,15.5,15,7,IRON[3]); diamond(d,15.5,15,5,IRON[1]); R(d,14,12,17,15,LINE); R(d,15,15,16,19,LINE)
    R(d,0,32,31,79,LINE)
    for x0 in(1,26): # stone jambs
        R(d,x0,33,x0+4,78,ROCK[2]); R(d,x0,33,x0,78,ROCK[3]); R(d,x0+4,33,x0+4,78,ROCK[1])
        for y in(43,55,67): R(d,x0,y,x0+4,y,LINE); R(d,x0,y+1,x0+4,y+1,ROCK[4])
    R(d,7,34,24,78,WOOD[2])
    for i,x in enumerate((7,11,16,20)): # planks
        R(d,x,34,x,78,WOOD[4] if i%2==0 else WOOD[3]); R(d,x+3,34,min(x+3,24),78,WOOD[1])
        if x>7: R(d,x-1,34,x-1,78,WOOD[0])
    for x,y in((9,40),(9,41),(9,42),(13,69),(13,70),(18,38),(18,39),(22,66),(22,67),(22,68)): d.point((x,y),(*WOOD[1],255))
    for y in(36,73): # hinge straps
        R(d,6,y-1,25,y+3,LINE); R(d,7,y,24,y+2,IRON[2]); R(d,7,y,24,y,IRON[3])
        for x in(8,14,18,23): d.point((x,y+1),(*IRON[4],255))
    R(d,6,48,25,63,LINE); R(d,7,49,24,62,IRON[2]); R(d,7,49,24,50,IRON[3]); R(d,7,61,24,62,IRON[1]) # the band
    for x in(8,22): 
        for y in(52,58): R(d,x,y,x+1,y+1,IRON[4]); d.point((x+1,y+1),(*IRON[0],255))
    P(d,[(13,50),(18,50),(20,52),(20,61),(18,63),(13,63),(11,61),(11,52)],GOLDR[2],LINE); R(d,13,51,18,51,GOLDR[4]); R(d,12,53,12,60,GOLDR[3]); R(d,19,53,19,60,GOLDR[1])
    d.ellipse([14,53,17,56],fill=(*LINE,255)); P(d,[(15,56),(16,56),(17,60),(14,60)],LINE)
    return im
def big_closed():
    im,d=canvas(32,80); door_top(d,[RED[0],RED[1],RED[2],GOLDR[2],GOLDR[4]],GOLDR[2:])
    diamond(d,15.5,15.5,10,LINE); diamond(d,15.5,15.5,9,GOLDR[3]); diamond(d,15.5,15.5,7,GOLDR[1]); diamond(d,15.5,15.5,6,RED[2])
    d.ellipse([12,12,19,19],fill=(*GOLDR[2],255),outline=(*LINE,255)); R(d,14,13,15,14,GOLDR[4])
    R(d,0,32,31,79,LINE)
    for x0 in(1,26): # gold pillars
        R(d,x0,33,x0+4,78,GOLDR[2]); R(d,x0+1,33,x0+1,78,GOLDR[4]); R(d,x0+3,33,x0+4,78,GOLDR[1])
        for y in(36,49,62,74): R(d,x0,y,x0+4,y,LINE); R(d,x0,y+1,x0+4,y+2,RED[3]); R(d,x0,y+3,x0+4,y+3,LINE)
    R(d,7,34,24,78,RED[2]); R(d,7,34,24,35,RED[1]); R(d,7,34,7,78,RED[3]); R(d,24,34,24,78,RED[1]); R(d,15,34,16,78,LINE); R(d,17,34,17,78,RED[3])
    for y in(36,74):
        for x in(9,12,19,22): R(d,x,y,x+1,y+1,GOLDR[3]); d.point((x,y),(*GOLDR[4],255))
    # dragon head lock: horns, brow, eyes, snout holding the keyhole
    for s in(-1,1):
        X=lambda v:15.5+s*v
        P(d,[(X(3.5),47),(X(8.5),39),(X(8.5),45),(X(6.5),51)],BONE[3],LINE)
        P(d,[(X(6.5),52),(X(10.5),53),(X(7.5),57)],GOLDR[1],LINE)
    P(d,[(11,45),(20,45),(24,50),(23,57),(20,60),(20,67),(18,70),(13,70),(11,67),(11,60),(8,57),(7,50)],GOLDR[2],LINE)
    P(d,[(12,46),(19,46),(21,49),(10,49)],GOLDR[3]); R(d,15,46,16,58,GOLDR[4]); R(d,19,58,19,67,GOLDR[1]); R(d,12,58,12,66,GOLDR[3])
    for x in(9,18): R(d,x,51,x+4,54,LINE); R(d,x+1,52,x+3,53,(120,240,200)); d.point((x+2,52),(255,255,255,255))
    R(d,9,50,13,50,GOLDR[0]); R(d,18,50,22,50,GOLDR[0])
    d.ellipse([13,58,18,63],fill=(*LINE,255)); P(d,[(14,62),(17,62),(18,67),(13,67)],LINE)
    for s_,x0 in((-1,11),(1,20)): d.line([(x0,60),(x0+s_*3,62),(x0+s_*3,68),(x0+s_*2,70)],fill=(*GOLDR[3],255))
    for x in(12,19): R(d,x,68,x,71,BONE[4]); d.point((x,72),(*LINE,255))
    return im
def doors(name,closed):
    save(name+'/closed',closed)
    socket=Image.open(ART+'gate/open.png').convert('RGBA').crop((224,0,256,80)); frames=[]
    for i,o in enumerate((4,11,18,26,34,41,47)):
        f=Image.new('RGBA',(32,80)); f.alpha_composite(closed.crop((0,0,32,80-o)),(0,o)); d=ImageDraw.Draw(f)
        R(d,0,79,31,79,LINE)
        for j,x in enumerate((1,7,23,29,13,18)): # dust where it goes in
            if j<4 or i%2:
                x+=(i*3+j)%3-1; y=77-(i+j)%3; R(d,x-1,y,x+2,y+1,(156,148,166)); R(d,x,y-1,x+1,y-1,(196,190,200))
        frames.append(f)
    save(name+'/open',row(frames+[socket]))
doors('key_door',key_closed()); doors('big_door',big_closed())

# ---- Keys
def key(big,t):
    p=Pic(20,20); G=GOLDR
    if big:
        p.ball(6.5,7,5.2,5.2,G); p.limb(9,9.5,16,16,1.7,1.7,G); p.limb(13,13.5,10.8,16.2,1.2,1.2,G); p.limb(15.5,16,13.5,18,1.2,1.2,G)
        for x,y in((2.5,2.5),(10.5,3),(3,11.5)): p.ball(x,y,1.3,1.3,G)
        p.ball(6.5,7,2.6,2.6,RED[1:],edge=False); p.px(5,5,(255,220,210))
    else:
        p.ball(7,7,4.2,4.2,G); p.limb(9,9,15,15,1.2,1.2,G); p.limb(13,13,11,15,.9,.9,G); p.limb(15,15,13,17,.9,.9,G)
        p.px(6,6,LINE,2,2)
    im=p.done(); d=ImageDraw.Draw(im)
    spots=[(5,3),(10,10),(15,15)]
    if t:
        x,y=spots[t-1]; W=(255,255,255,255)
        d.point((x,y),W)
        if t==2: d.line([x-2,y,x+2,y],fill=W); d.line([x,y-2,x,y+2],fill=W)
        else: d.line([x-1,y,x+1,y],fill=W); d.line([x,y-1,x,y+1],fill=W)
    return im
for n,big in(('small_key',False),('big_key',True)): save(n+'/idle',row([key(big,t) for t in range(4)]))
def icon(rows,pal):
    im=Image.new('RGBA',(12,12)); 
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c!='.': im.putpixel((x,y),(*pal[c],255))
    return im
K={'#':LINE,'h':GOLDR[4],'g':GOLDR[3],'d':GOLDR[1],'r':RED[3],'w':(255,220,210)}
save('ui/small_key',icon(['.####.......','#hhgg#......','#h##d#......','#g##d#......','#ggdd#......','.####g#.....','.....#gg#...','......#gg##.','.......#ggd#','......#g#gd#','......##.##.','............'],K))
save('ui/big_key',icon(['..####......','.#hhgg#.....','#hgrrdg#....','#hrwrrd#....','#grrrrd#....','#ggrrdd#....','.#gdddhg#...','..####hgg#..','......#hgg#.','.....#gg#gd#','.....#d##gd#','......#..##.'],K))

# ---- Switch: an orb on a short post
def switch(on):
    p=Pic(32,48)
    p.ball(16,44,8.5,3,ROCK); p.limb(16,35,16,43,4,4.6,ROCK); p.ball(16,34,7,2.8,ROCK); p.limb(12.5,39,19.5,39,.8,.8,GOLDR,edge=False)
    orb=hexs('a82838','dc4a30','f48030','fcb840','fff0a0') if on else hexs('1c2468','2c48a8','3c70d8','6cb0f0','d0f4ff')
    p.ball(16,26,7.2,7.2,orb,glow=True)
    for s in(-1,1): p.curve([(16+s*5,34),(16+s*8.5,30),(16+s*7.5,25)],1.3,.7,GOLDR)
    p.px(12,22,(255,255,255),2,3); p.px(14,22,(255,255,255))
    im=p.done()
    if on:
        d=ImageDraw.Draw(im)
        for x,y in((16,15),(5,21),(27,21)): d.line([x-1,y,x+1,y],fill=(255,240,160,255)); d.line([x,y-1,x,y+1],fill=(255,240,160,255))
    return im
save('switch/off',switch(False)); save('switch/on',switch(True))

# ---- Plaque: a standing tablet on a base
def plaque():
    im,d=canvas(32,48)
    P(d,[(5,40),(5,21),(8,16),(12,14),(19,14),(23,16),(26,21),(26,40)],ROCK[3],LINE)
    d.line([(6,39),(6,21),(9,17),(12,15),(18,15)],fill=(*ROCK[4],255)); P(d,[(23,18),(25,22),(25,39),(23,39)],ROCK[2])
    diamond(d,15.5,19,3,ROCK[1]); d.point((15,19),(*GOLDR[3],255)); d.point((16,19),(*GOLDR[2],255))
    for y,segs in((24,[(9,13),(15,21)]),(28,[(9,17),(19,22)]),(32,[(9,11),(13,18),(20,22)]),(36,[(11,20)])):
        for a,b in segs: R(d,a,y,b,y,ROCK[0]); R(d,a,y+1,b,y+1,ROCK[4])
    R(d,3,40,28,46,LINE); R(d,4,41,27,42,ROCK[4]); R(d,4,43,27,45,ROCK[2]); R(d,22,43,27,45,ROCK[1])
    for x,y in((7,38),(8,39),(7,39),(9,39),(24,44),(25,44),(5,44)): d.point((x,y),(*BOG[3],255))
    return im
save('plaque',plaque())

# ---- A carved dragon face, two tiles tall
def face(on):
    p=Pic(32,64); S=ROCK
    p.poly([(2,63),(2,16),(7,10),(25,10),(30,16),(30,63)],S,shade=.55) # slab
    p.px(3,16,S[4],1,45); p.px(7,11,S[4],18,1); p.px(28,18,S[1],2,43)
    for s in(-1,1):
        X=lambda v:16+s*v
        p.curve([(X(6),24),(X(11),17),(X(12),10),(X(10),3)],2.8,.8,BONE if False else S,lift=.12) # horns
        p.poly([(X(9),29),(X(15),25),(X(12),34),(X(15),38),(X(9),40)],S) # frill
    p.ball(16,31,10.5,10,S,lift=.08)
    p.poly([(9,37),(23,37),(22,50),(19,53),(13,53),(10,50)],S,shade=.62) # snout
    p.limb(16,26,16,39,1.6,2.4,S,lift=.15,edge=False); p.ball(16,42,5,3.4,S,lift=.2)
    for s in(-1,1):
        X=lambda v:16+s*v
        p.limb(X(1.5),29,X(10),24.5,2.4,1.8,S,lift=.2) # brows
        p.ball(X(5.5),32,3.4,2.6,[LINE,LINE],edge=False)
        if on: p.ball(X(5.5),32,2.6,1.8,hexs('dc4a30','f48030','fcb840','fff0a0'),edge=False,glow=True)
        else: p.px(X(5.5)-1,32,S[0],2,1)
        p.ball(X(3.5),45,2.6,2.2,S,lift=.15); p.px(X(3.5)-1,45,LINE,2,2) # nostrils
        p.curve([(X(8),48),(X(12),52),(X(10),58),(X(13),60)],1.2,.6,S,lift=.2) # whiskers
    p.poly([(9,54),(23,54),(21,58),(11,58)],[LINE,LINE],edge=False)
    for x in(10,13,18,21): p.poly([(x-.5,53.5),(x+1.8,53.5),(x+.6,57)],BONE[2:],edge=False)
    p.poly([(11,58),(21,58),(19,62),(13,62)],S,shade=.45)
    p.ball(16,16,2.4,3,hexs('a82838','dc4a30','fcb840') if on else S[1:4])
    for x,y in((5,57),(6,58),(6,59),(26,13),(25,14),(26,15)): p.px(x,y,S[0])
    im=p.done(); d=ImageDraw.Draw(im)
    if on:
        for x in(10.5,21.5):
            for dx in(-4,4): d.point((int(x+dx),31),(252,184,64,255))
            d.point((int(x),28),(255,240,160,255))
    return im
save('stone_face/off',face(False)); save('stone_face/on',face(True))

# ---- A small guardian: a sitting dragon pup on a plinth
def statue():
    p=Pic(32,64); S=ROCK
    p.poly([(4,50),(28,50),(28,63),(4,63)],S,shade=.45); p.poly([(3,47),(29,47),(29,52),(3,52)],S,shade=.78)
    p.px(8,55,S[0],16,6); p.px(9,56,S[2],14,4); p.px(15,56,GOLDR[2],2,4); p.px(13,57,GOLDR[2],6,2)
    p.curve([(22,43),(28,42),(28,34),(24,32)],2.6,.8,S) # tail
    for s in(-1,1): p.poly([(16+s*5,31),(16+s*13,23),(16+s*12,34),(16+s*7,37)],S) # wings
    p.ball(16,39,8,8.5,S); p.ball(16,41,4,6,S,lift=.2,edge=False)
    for y in(38,41,44): p.px(14,y,S[2],4,1)
    for s in(-1,1): p.ball(16+s*7,43,3.8,4,S); p.limb(16+s*3,39,16+s*3.5,46,2,2.4,S); p.px(16+s*3.5-1,46,S[0],1,1)
    for s in(-1,1): p.curve([(16+s*4,21),(16+s*8,16),(16+s*8,11)],2,.7,BONE[:4])
    p.ball(16,25,8,7.5,S,lift=.08); p.ball(16,30,5,3.8,S,lift=.18)
    for s in(-1,1):
        p.px(16+s*3.5-1.5,23,LINE,3,3); p.px(16+s*3.5-(0 if s<0 else 1),23,S[4]); p.limb(16+s*1.5,21.5,16+s*6,20,1,1,S,edge=False)
        p.px(16+s*2-.5,29,LINE)
    p.px(12,32,LINE,8,1); p.px(13,33,BONE[3]); p.px(18,33,BONE[3])
    return p.done()
save('statue',statue())

# ---- Dry thorns, filling the tile
def bramble():
    import random; r=random.Random(11)
    DRY=hexs('5c342c','7c4830','a4642c','cc9244','ecc474'); DARK=hexs('2c1a28','3c2430','4c2c30','5c342c'); rim=(52,28,36)
    p=Pic(32,48); p.ball(16,34,13,11.5,DARK,edge=False); out=p.done()
    def layer(pts,rad,ramp):
        q=Pic(32,48); q.curve(pts,rad,.5,ramp,edge=False)
        for i,(x,y) in enumerate(pts[1:-1]): # thorns
            s=1 if i%2 else -1; q.px(x+s*2,y-1,ramp[-1]); q.px(x+s*3,y-2,ramp[-1])
        out.alpha_composite(q.done(rim))
    # looping canes, back to front
    for i in range(13):
        a=i*2.4; d=r.uniform(2,7); cx,cy=16+cos(a)*d,33+sin(a)*d*.8; R_=r.uniform(5,9); h=r.uniform(0,tau); turn=r.choice((-1,1))
        pts=[(min(max(cx+cos(h+turn*j*.65)*R_,3),28),min(max(cy+sin(h+turn*j*.65)*R_*.9,20),45)) for j in range(6)]
        layer(pts,1.5,DRY[:3] if i<5 else DRY[1:4] if i<9 else DRY[2:])
    for pts in([(8,30),(5,25),(3,19)],[(22,29),(25,24),(29,19)],[(17,28),(18,21),(16,16)],[(11,42),(6,42),(2,45)],[(22,42),(26,41),(30,44)]):
        layer(pts,1.4,DRY[2:])
    return out
save('bramble',bramble())

# ---- Hearth: a stone bowl on a foot
def hearth(t=None):
    p=Pic(32,48); S=ROCK
    p.ball(16,44,9,3,S); p.limb(16,37,16,43,4.5,6,S)
    p.poly([(3,31),(29,31),(25,39),(20,42),(12,42),(7,39)],S)
    p.ball(16,31,13.5,5,S,lift=.3); p.ball(16,31,11,3.4,[LINE,(45,30,48)],edge=False)
    p.limb(5,36,27,36,.8,.8,GOLDR,edge=False)
    if t is None:
        p.limb(9,32,22,29.5,1.5,1.5,COAL[1:4]); p.limb(11,29.5,23,32,1.5,1.5,COAL[1:4])
        for x,y in((12,31),(17,32),(20,30),(14,29)): p.px(x,y,S[2],2,1)
    else:
        a=t*tau/4
        def tongue(x,h,w,ramp,ph):
            s=sin(a+ph); p.curve([(x,30),(x+s*1.2,30-h*.45),(x-s*1.8,30-h-sin(a*2+ph)*2)],w,.5,ramp,glow=True)
        for x,h,w,ph in((9,9,3.2,0),(23,10,3.2,2),(13,17,4,4),(19,14,3.8,1),(16,19,4.4,3)): tongue(x,h,w,FIRE[:3],ph)
        for x,h,w,ph in((12,8,2.6,1),(20,9,2.6,3),(16,13,3.4,5)): tongue(x,h,w,FIRE[2:],ph)
        p.ball(16,30.5,7,2.6,FIRE[3:],edge=False,glow=True)
        p.ball(16,32.5,11,1.6,FIRE[1:4],edge=False,glow=True)
        x,y=[(8,14),(24,10),(21,6),(10,8)][t]; p.px(x,y,FIRE[3],1,2); p.px(32-x,y+6,FIRE[2],1,1)
        # front lip over the fire
        for i in range(21): 
            x=6+i; y=34.6-((x-16)/11)**2*2.6; p.px(x,y,S[4]); p.px(x,y+1,S[2])
    return p.done()
save('hearth/off',hearth()); save('hearth/on',row([hearth(t) for t in range(4)]))
