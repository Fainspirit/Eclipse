"""The Ember Forge: hammers, pans, weights, ingots, bellows, its relief, falling embers and the Ember Lord without his fire.
Also the dust that hangs over the chasm before its land. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from paint import *
from PIL import ImageDraw
ART='assets/art/'
IRON=hexs('2a2e4a','464e70','6c7898','9caabe','dce6ee'); SOOT=hexs('1c1a2c','302c40','484458','686478','8c8898')
GOLD=hexs('7c4028','b06c30','dc9c3c','f4c85c','fff0a8'); HOT=hexs('8c1c20','cc3c1c','f07820','fcbc3c','fff4b0')
ROCK=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc'); LEATHER=hexs('3c2030','643040','8c4c48','b47454','d8a470'); WOOD=hexs('45263a','6a3838','8c5038','b07444','d09c5c')
def save(n,im):
    f=ART+n+'.png'; os.makedirs(os.path.dirname(f),exist_ok=True); im.save(f)
def canvas(w,h):
    im=Image.new('RGBA',(w,h)); return im,ImageDraw.Draw(im)
def row(frames):
    w,h=frames[0].size; o=Image.new('RGBA',(w*len(frames),h))
    for i,f in enumerate(frames): o.paste(f,(i*w,0))
    return o
def R(d,x0,y0,x1,y1,c): d.rectangle([x0,y0,x1,y1],fill=(*c,255)) # both ends included
def P(d,pts,c,line=None): d.polygon(pts,fill=(*c,255),outline=(*(line or c),255))
def rivet(d,x,y): R(d,x,y,x+3,y+3,LINE); R(d,x+1,y+1,x+2,y+2,IRON[3]); d.point((x+1,y+1),(*IRON[4],255))

ROD=110 # Pixels of its rod above the head, fading into the dark
def hammer(name,w,deep,front=36):
    im,d=canvas(w,ROD+deep+front); m=w//2; t=ROD; b=ROD+deep
    # rod, into the socket in the middle of the head
    r=10 if w<120 else 16; foot=t+deep//2
    R(d,m-r,0,m+r-1,foot,LINE); R(d,m-r+2,0,m+r-3,foot,IRON[1]); R(d,m-r+3,0,m-r+5,foot,IRON[3]); R(d,m+r-6,0,m+r-3,foot,IRON[0])
    for y in range(8,foot-12,22): R(d,m-r,y,m+r-1,y+5,LINE); R(d,m-r+1,y+1,m+r-2,y+4,GOLD[1]); R(d,m-r+1,y+1,m+r-2,y+1,GOLD[3])
    head,h=canvas(w,ROD+deep+front)
    # the top of the head, cut at its corners
    P(h,[(6,t),(w-7,t),(w-1,t+6),(w-1,b),(0,b),(0,t+6)],IRON[2],LINE)
    h.line([(7,t+2),(w-8,t+2)],fill=(*IRON[4],255)); h.line([(2,t+7),(2,b-2)],fill=(*IRON[3],255),width=2); R(h,w-5,t+7,w-3,b-2,IRON[1])
    R(h,10,t+9,w-11,b-8,LINE); R(h,11,t+10,w-12,b-9,IRON[1]); R(h,11,b-10,w-12,b-9,IRON[3]); R(h,11,t+10,w-12,t+11,IRON[0])
    for x in(4,w-9):
        for y in(t+8,b-10): rivet(h,x,y)
    # the front, worn bright at the edge that strikes, with a glow left in its seams
    f=b+front-1
    R(h,0,b,w-1,f,LINE); R(h,1,b+1,w-2,f-1,IRON[1]); R(h,1,b+1,w-2,b+2,IRON[4]); R(h,1,b+3,w-2,b+5,IRON[2])
    R(h,1,f-8,w-2,f-1,IRON[2]); R(h,1,f-3,w-2,f-1,IRON[3]); R(h,1,f-9,w-2,f-9,IRON[0])
    for x in range(16,w-8,16): R(h,x,b+7,x,f-10,IRON[0]); R(h,x+1,b+7,x+1,f-10,IRON[2])
    k=8 if w<120 else 11; cy=(b+7+f-9)//2 # a flame for a crest
    P(h,[(m,cy-k),(m+k-2,cy+2),(m+k//2,cy+k-1),(m-k//2,cy+k-1),(m-k+2,cy+2)],GOLD[2],LINE); P(h,[(m,cy-k//2+1),(m+k//2-1,cy+3),(m,cy+k-3),(m-k//2+1,cy+3)],HOT[1])
    for x in range(9,w-8,(w-18)//4): 
        if abs(x-m)>14: h.point((x,b+12),(*HOT[2],255)); h.point((x+1,b+13),(*HOT[1],255)); h.point((x,b+14),(*HOT[1],255))
    # the rod stands in front of the hole it goes into
    im.alpha_composite(head); d=ImageDraw.Draw(im)
    R(d,m-r,t,m+r-1,foot,LINE); R(d,m-r+2,t,m+r-3,foot,IRON[1]); R(d,m-r+3,t,m-r+5,foot,IRON[3]); R(d,m+r-6,t,m+r-3,foot,IRON[0])
    d.ellipse([m-r-5,foot-5,m+r+4,foot+8],fill=(*GOLD[1],255),outline=(*LINE,255)); d.arc([m-r-4,foot-4,m+r+3,foot+7],180,360,fill=(*GOLD[3],255)); R(d,m-r+2,foot-6,m+r-3,foot+1,IRON[1]); R(d,m-r+3,foot-6,m-r+5,foot+1,IRON[3])
    px=im.load()
    for y in range(ROD-14):
        for x in range(w):
            c=px[x,y]
            if c[3]: px[x,y]=(*c[:3],int(255*min(1,y/(ROD-30))))
    save(name,im)

def pan():
    # a riveted pan on four chains, warm from what it usually carries
    im,d=canvas(96,104)
    P(d,[(8,2),(87,2),(95,10),(95,87),(87,95),(8,95),(0,87),(0,10)],SOOT[2],LINE)
    P(d,[(1,88),(8,95),(87,95),(94,88),(94,94),(86,102),(9,102),(1,94)],SOOT[1],LINE) # its side, below
    d.line([(9,3),(86,3)],fill=(*SOOT[4],255)); d.line([(1,11),(1,86)],fill=(*SOOT[4],255))
    P(d,[(13,10),(82,10),(87,15),(87,82),(82,87),(13,87),(8,82),(8,15)],SOOT[1],LINE); P(d,[(15,14),(81,14),(84,17),(84,81),(80,84),(15,84),(11,80),(11,18)],IRON[1])
    d.line([(15,14),(81,14)],fill=(*SOOT[0],255),width=2)
    for y in range(22,82,12): 
        R(d,14,y,81,y,IRON[0]); R(d,14,y+1,81,y+1,IRON[2])
    for x,y in((20,30),(62,24),(44,54),(70,66),(26,70),(52,76),(34,40)): R(d,x,y,x+5,y+1,HOT[1]); R(d,x+1,y,x+3,y,HOT[2])
    for x,y in((5,5),(82,5),(5,80),(82,80)):
        d.ellipse([x-2,y-2,x+11,y+11],fill=(*GOLD[1],255),outline=(*LINE,255)); d.ellipse([x+1,y+1,x+8,y+8],fill=(*LINE,255)); d.arc([x-1,y-1,x+10,y+10],180,300,fill=(*GOLD[3],255))
        for i in range(3): # the start of its chain, going up out of sight
            z=y+2-i*6; d.ellipse([x+2,z-3,x+7,z+3],outline=(*(IRON[3] if i%2==0 else IRON[2]),255),width=2)
    save('ferry_pan',im)

def weight():
    frames=[]
    for i in range(8):
        im,d=canvas(32,72); y=int(6+i/7*28) # top of the weight
        for x in(1,27): R(d,x,4,x+3,68,LINE); R(d,x+1,5,x+2,67,WOOD[3]); R(d,x+2,5,x+2,67,WOOD[1])
        R(d,0,2,31,8,LINE); R(d,1,3,30,7,WOOD[2]); R(d,1,3,30,3,WOOD[4])
        d.ellipse([12,0,19,8],fill=(*GOLD[2],255),outline=(*LINE,255))
        for z in range(8,y+4,5): d.ellipse([14,z-2,17,z+3],outline=(*IRON[3],255))
        P(d,[(10,y+2),(21,y+2),(26,y+10),(26,y+32),(5,y+32),(5,y+10)],IRON[2],LINE); R(d,7,y+11,9,y+30,IRON[3]); R(d,22,y+11,24,y+30,IRON[1]); R(d,6,y+28,25,y+31,IRON[0])
        P(d,[(15,y+13),(20,y+19),(15,y+25),(10,y+19)],GOLD[2],LINE)
        R(d,0,66,31,71,LINE); R(d,1,67,30,70,ROCK[2]); R(d,1,67,30,67,ROCK[4])
        frames.append(im)
    save('counterweight/sink',row(frames))

def ingot(ramp,glow=0.0):
    im,d=canvas(32,48)
    P(d,[(4,12),(27,12),(30,33),(1,33)],ramp[3],LINE); P(d,[(6,14),(25,14),(27,30),(4,30)],ramp[2]); d.line([(5,13),(26,13)],fill=(*ramp[4],255)); d.line([(4,14),(2,31)],fill=(*ramp[4],255))
    P(d,[(1,33),(30,33),(30,46),(1,46)],ramp[1],LINE); R(d,2,34,29,35,ramp[3]); R(d,2,43,29,45,ramp[0])
    P(d,[(16,17),(20,22),(16,27),(12,22)],ramp[1]); d.line([(16,17),(12,22)],fill=(*ramp[0],255)) # the forge's stamp
    if glow:
        for x,y in((7,18),(22,26),(9,38),(20,40),(25,37)): 
            if (x+y+int(glow*7))%3: R(d,x,y,x+2,y+1,ramp[4])
    return im
def ingots():
    frames=[]
    for i in range(4):
        k=(0,1,2,1)[i]; ramp=[tuple(min(255,c+k*9) for c in col) for col in HOT]; frames.append(ingot(ramp,i+1))
    save('ingot/hot',row(frames)); save('ingot/cold',ingot(IRON))

def bellows():
    def one(open_,fire):
        im,d=canvas(48,48); top=12 if open_ else 22
        R(d,3,40,38,46,LINE); R(d,4,41,37,45,WOOD[1]); R(d,4,41,37,41,WOOD[3]) # its board
        n=4; h=(40-top)/n
        for i in range(n): # folds
            y=top+i*h; R(d,6,int(y),33,int(y+h),LINE); R(d,7,int(y)+1,32,int(y+h)-1,LEATHER[3 if i%2==0 else 2]); R(d,7,int(y)+1,32,int(y)+1,LEATHER[4]); R(d,28,int(y)+1,32,int(y+h)-1,LEATHER[1])
        R(d,3,top-5,38,top,LINE); R(d,4,top-4,37,top-1,WOOD[2]); R(d,4,top-4,37,top-4,WOOD[4])
        R(d,17,top-11,23,top-4,LINE); R(d,18,top-10,22,top-5,GOLD[2]); R(d,18,top-10,19,top-6,GOLD[4])
        P(d,[(38,34),(46,37),(46,42),(38,45)],IRON[2],LINE); d.line([(39,36),(45,38)],fill=(*IRON[4],255))
        if fire: P(d,[(43,28),(47,34),(44,38),(41,34)],HOT[2+fire%2]); d.point((44,34),(*HOT[4],255))
        return im
    save('bellows/off',one(False,0)); save('bellows/on',row([one(True,1),one(True,2),one(False,1),one(True,2)]))

def smith_relief():
    # cut into the wall: a smith at his anvil, whose hammer hangs in the air and never comes down
    im,d=canvas(96,64); S,H,D=ROCK[2],ROCK[3],ROCK[1]
    R(d,0,0,95,63,LINE); R(d,1,1,94,62,ROCK[1]); R(d,1,1,94,2,ROCK[3]); R(d,4,5,91,59,LINE); R(d,5,6,90,58,ROCK[0])
    def part(pts,c=S): P(d,pts,c,LINE)
    part([(52,46),(80,46),(76,50),(72,51),(72,55),(78,58),(54,58),(60,55),(60,51),(56,50)]); d.line([(53,47),(79,47)],fill=(*ROCK[4],255)) # anvil
    part([(18,30),(34,28),(40,36),(38,58),(14,58),(15,38)]); part([(22,40),(36,39),(37,58),(20,58)],D) # body and apron
    d.ellipse([20,13,36,29],fill=(*S,255),outline=(*LINE,255)); d.line([(23,15),(30,14)],fill=(*ROCK[4],255)); part([(24,24),(37,24),(34,34),(27,34)],H) # head and beard
    part([(34,29),(50,18),(53,22),(39,37)],H); part([(36,38),(54,43),(53,47),(35,45)],H) # his arms: one up, one at the anvil
    part([(49,21),(63,12),(65,15),(51,24)],D) # the handle
    part([(58,7),(68,6),(72,17),(62,20)],ROCK[4]); part([(56,43),(68,43),(68,46),(56,46)],HOT[2]) # its head, and the iron that still waits
    for a,b in(((62,24),(60,30)),((67,23),(67,30)),((72,21),(75,27))): d.line([a,b],fill=(*GOLD[3],255)) # where it would go
    save('smith_relief',im)

def dust():
    frames=[]; rng=np.random.RandomState(5); motes=[(rng.randint(3,29),rng.randint(4,28),rng.rand()*6.28) for _ in range(11)]
    for i in range(8):
        im,d=canvas(32,32)
        for x,y,a in motes:
            t=i/8*math.tau+a; k=(math.sin(t)+1)/2; c=(255,240,200,int(110+145*k)); X=int(x+2*math.cos(t)); Y=int(y+1.6*math.sin(t*1)); d.point((X,Y),c)
            if k>.4: d.rectangle([X,Y,X+1,Y+1],fill=(255,240,200,int(200*k)))
        frames.append(im)
    save('dust_motes/idle',row(frames))

def falling_ember():
    frames=[]
    for i in range(4):
        p=Pic(32,56); s=(0,2,1,-1)[i]
        p.limb(16,38,16+s,14,8,2,HOT[1:],glow=True); p.limb(12,38,10-s,22,4,1,HOT[2:],glow=True,edge=False); p.limb(20,38,22-s,25,4,1,HOT[2:],glow=True,edge=False)
        p.ball(16,42,10,9,SOOT); p.ball(14,39,4,3,HOT[1:],edge=False); p.px(19,44,HOT[2],3,1); p.px(12,46,HOT[2],2,1)
        frames.append(p.done())
    save('falling_ember/idle',row(frames))

def spent():
    # his flames have gone out: what was fire is grey smoke with a last red in it
    for name in('idle','hurt','cast'):
        im=Image.open(ART+'ember_lord/%s.png'%name).convert('RGBA'); a=np.array(im).astype(int); r,g,b=a[...,0],a[...,1],a[...,2]
        fire=(a[...,3]>0)&(r>150)&(r-b>70); light=(r+g+b)/(3*255.0); col=np.array(SOOT+[(176,172,190)]); q=np.clip((light*7).astype(int)-1,0,5)
        a[...,:3][fire]=col[q][fire]
        eyes=(np.array(im)[...,0]>240)&(np.array(im)[...,1]>225); ys=np.arange(a.shape[0])%96; eyes&=((ys>50)&(ys<72))[:,None]; a[...,:3][eyes]=(236,120,70)
        save('ember_lord/%s_spent'%name,Image.fromarray(a.astype(np.uint8)))

def front():
    # a chimney for the outside, with the glow of the fires below it
    im,d=canvas(64,128)
    P(d,[(12,20),(51,20),(60,127),(3,127)],SOOT[2],LINE); P(d,[(13,21),(24,21),(18,126),(4,126)],SOOT[3]); P(d,[(44,21),(50,21),(59,126),(48,126)],SOOT[1])
    for j,y in enumerate(range(30,126,12)):
        k=(y-20)/107; x0,x1=int(12-9*k),int(51+9*k); d.line([(x0,y),(x1,y)],fill=(*LINE,255))
        for x in range(x0+(6 if j%2 else 14),x1-2,16): d.line([(x,y),(x,y+11)],fill=(*LINE,255))
    R(d,7,12,56,22,LINE); R(d,8,13,55,21,SOOT[3]); R(d,8,13,55,14,SOOT[4]); R(d,14,8,49,14,LINE); R(d,16,10,47,13,HOT[1]); R(d,20,10,43,12,HOT[3])
    P(d,[(24,126),(24,108),(32,100),(40,108),(40,126)],HOT[1],LINE); P(d,[(28,126),(28,112),(32,107),(36,112),(36,126)],HOT[3])
    save('forge_chimney',im)

hammer('forge_hammer',96,64); hammer('great_hammer',160,96,48); pan(); weight(); ingots(); bellows(); smith_relief(); dust(); falling_ember(); spent(); front()
