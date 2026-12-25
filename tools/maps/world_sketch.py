"""Draws the plan of the bigger overworld in solid colors: lands, ways between them, dungeons and towns.
Usage: python tools/maps/world_sketch.py <picture to write>
The plan itself is in DESIGN.md ("A bigger overworld"); change both together. Also checks that in the order of the
story every land and every needed spell can be reached. Needs numpy, Pillow and the font Arial.

STATIC generation: helps to make the drawn maps. Never runs in the game
"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
if len(sys.argv) != 2: sys.exit(__doc__)
W,H,P=480,600,4 # Cells, and pixels for each
rng=np.random.default_rng(7)
# area: biome, rectangles x0 y0 x1 y1 in tiles
A={
"Northwest Woods":("forest",[(0,0,52,95),(0,95,150,238)]),
"Ashwood":("ash",[(52,0,138,95)]),
"Mountain":("mountain",[(150,122,392,238),(358,0,392,122)]),
"Volcano":("volcano",[(138,0,358,122)]),
"Frozen Lake":("winter",[(392,0,480,112)]),
"Falls":("field",[(392,112,480,238)]),
"North Road":("field",[(0,238,170,300)]),
"Sanctuary":("field",[(170,238,302,300)]),
"River":("field",[(302,238,480,300)]),
"Village":("field",[(0,300,165,416)]),
"Castle":("field",[(165,300,298,416)]),
"River Road":("field",[(298,300,366,416)]),
"Eastern Ruins":("ruins",[(366,300,480,416)]),
"Farm":("field",[(0,416,122,478)]),
"Grove":("forest",[(122,416,202,478)]),
"Home":("field",[(202,416,350,478)]),
"East Bank":("wet",[(350,416,480,474)]),
"Desert":("desert",[(0,478,128,600)]),
"Hills":("field",[(128,478,200,600)]),
"Swamp":("swamp",[(200,478,302,600)]),
"Lake":("wet",[(302,478,390,582),(350,474,390,478),(302,582,335,600)]),
"Coast":("field",[(390,474,480,600),(335,582,390,600)]),
}
C={"field":(116,176,84),"forest":(52,112,68),"mountain":(146,122,78),"volcano":(94,58,72),"desert":(226,200,136),"swamp":(98,112,62),"winter":(214,226,246),"water":(66,118,190),"lava":(214,84,40),"ash":(112,106,108),"ruins":(134,150,84),"wet":(84,146,98),"sand":(236,216,150),"ice":(150,200,236)}
def noise(cell):
    g=rng.uniform(-1,1,(H//cell+3,W//cell+3)).astype("f4")
    return np.asarray(Image.fromarray(g).resize((g.shape[1]*cell,g.shape[0]*cell),Image.BICUBIC))[cell:cell+H,cell:cell+W]
names=list(A); base=np.zeros((H,W),int)
for i,n in enumerate(names):
    for x0,y0,x1,y1 in A[n][1]: base[y0:y1,x0:x1]=i+1
assert base.min()>0
Y,X=np.mgrid[0:H,0:W]
def warp(a,b): return a*noise(38)+b*noise(13)
sx=np.clip((X+warp(15,5)).round().astype(int),0,W-1); sy=np.clip((Y+warp(15,5)).round().astype(int),0,H-1)
area=base[sy,sx]-1
rgb=np.array([C[A[n][0]] for n in names],"u1")[area]
wx,wy=X+7*noise(20)+2*noise(8),Y+7*noise(20)+2*noise(8)
def ell(cx,cy,rx,ry): return ((wx-cx)/rx)**2+((wy-cy)/ry)**2<1
def line(pts,r):
    m=np.zeros((H,W),bool)
    for (ax,ay),(bx,by) in zip(pts,pts[1:]):
        t=np.clip(((wx-ax)*(bx-ax)+(wy-ay)*(by-ay))/((bx-ax)**2+(by-ay)**2),0,1)
        m|=np.hypot(wx-ax-t*(bx-ax),wy-ay-t*(by-ay))<r
    return m
water=ell(440,146,16,18)|line([(440,150),(436,205),(442,254),(400,260),(350,254),(326,280),(320,330),(332,375),(318,420),(328,452),(358,464),(356,505)],7)
water|=ell(348,533,31,32)&~ell(357,539,10,9)
water|=ell(132,268,13,10)|ell(140,350,7,25)|ell(48,580,12,8)|ell(233,520,11,9)|ell(278,515,12,8)|ell(230,580,12,8)
SHORE=[(505,455),(482,478),(471,505),(469,535),(460,562),(438,580),(402,591),(358,599),(318,625)]
smooth=noise(24); wx0,wy0=wx,wy; wx,wy=X+5*smooth,Y+5*smooth
poly=Image.new("1",(W+80,H+80)); ImageDraw.Draw(poly).polygon([(x+20,y+20) for x,y in SHORE+[(540,640)]],fill=1)
sea=np.asarray(poly)[np.clip(wy.round().astype(int)+20,0,H+79),np.clip(wx.round().astype(int)+20,0,W+79)]
beach=np.zeros((H,W),bool)
for k,r in enumerate([4,8,13,15,15,12,8,4]): beach|=line(SHORE[k:k+2],r)
wx,wy=wx0,wy0
water|=line([(374,546),(398,554),(420,564),(444,584)],6)
rgb[beach&~sea]=C["sand"]; water|=sea
rgb[water]=C["water"]
rgb[ell(438,48,20,17)]=C["ice"]
lava=ell(195,65,25,17)|ell(325,42,15,20)|ell(262,98,40,9)
rgb[lava]=C["lava"]
img=Image.fromarray(rgb).resize((W*P,H*P),Image.NEAREST)
# area borders: thin and dark
big=np.kron(area,np.ones((P,P),int)); e=np.zeros(big.shape,bool)
e[:,1:]|=big[:,1:]!=big[:,:-1]; e[1:]|=big[1:]!=big[:-1]; e&=~np.kron(sea,np.ones((P,P),bool))
a=np.asarray(img).copy(); a[e]=(a[e]*.45).astype("u1")
OPEN=[("Northwest Woods","North Road",.3),("Northwest Woods","North Road",.75),("North Road","Village",.35),("Sanctuary","Castle",.45),("River","River Road",.8),("River","Eastern Ruins",.55),("Eastern Ruins","East Bank",.55),("Village","Castle",.65),("Village","Farm",.5),("Castle","Home",.4),("Castle","River Road",.25),("Farm","Grove",.5),("Grove","Home",.5),("Grove","Hills",.5),("Hills","Swamp",.45),("Home","Swamp",.4),("Home","Lake",.25),("Swamp","Lake",.6),("Home","East Bank",.3),("East Bank","Coast",.6),
("Mountain","Falls",.5),("Mountain","Frozen Lake",.6),("Ashwood","Volcano",.4)]
SPELL=[("Northwest Woods","Mountain",.55,"Grow"),("Sanctuary","Mountain",.5,"Blast"),("River","Mountain",.45,"Hook"),("Northwest Woods","Ashwood",.75,"Freeze"),("Mountain","Volcano",.12,"Light"),("Mountain","Volcano",.62,"Magnet"),("Falls","Frozen Lake",.75,"Flame"),("Falls","River",.25,"Freeze"),("Farm","Desert",.35,"Hook"),("Hills","Desert",.6,"Bolt"),("Village","Grove",.5,"Flame"),("Lake","Coast",0,"Sea Dragon"),("Lake","East Bank",.85,"Raise")]
# home order: spell -> area it is in, spells it needs
HOME={"Flame":("Northwest Woods",[]),"Mind Read":("Sanctuary",[]),"Blast":("Village",[]),"Bolt":("Eastern Ruins",["Flame"]),"Grow":("Hills",["Flame"]),"Hook":("Castle",["Bolt","Mind Read"]),"Erupt":("Desert",["Hook"]),"Freeze":("Swamp",["Flame","Grow"]),"Light":("Frozen Lake",["Flame","Grow","Freeze"]),"Magnet":("Mountain",["Bolt","Hook","Blast"]),"Stop":("Volcano",["Hook","Magnet","Freeze","Light"]),"Raise":("East Bank",["Bolt"]),"Sea Dragon":("Falls",["Freeze"])}
have,reach=set(),{"Home"}
while True:
    old=(len(have),len(reach))
    for _ in names: reach|={y for c in OPEN+[c for c in SPELL if c[3] in have] for x,y in((c[0],c[1]),(c[1],c[0])) if x in reach}
    new={k for k,(a,n) in HOME.items() if a in reach and set(n)<=have}-have
    have|=new
    if (len(have),len(reach))==old: break
if set(HOME)-have or set(names)-reach: print("Can't be reached:",sorted(set(HOME)-have),sorted(set(names)-reach))
def crossing(a,b,f):
    A_,B_=area==names.index(a),area==names.index(b); near=np.zeros_like(A_)
    near[:,1:]|=B_[:,:-1]; near[:,:-1]|=B_[:,1:]; near[1:]|=B_[:-1]; near[:-1]|=B_[1:]
    if f==0: i_=np.nonzero(near&A_&water&(Y>530)); return (int(np.mean(i_[1])),int(np.mean(i_[0]))),np.array([.93,.37])
    ys,xs=np.nonzero(near&A_&~water&~lava); assert len(xs)>12,(a,b,len(xs))
    o=np.argsort(xs if np.ptp(xs)>np.ptp(ys) else ys); k=o[int(f*(len(o)-1))]; x,y=xs[k],ys[k]
    m=np.hypot(X-x,Y-y)<14
    v=np.array([X[m&B_].mean()-X[m&A_].mean(),Y[m&B_].mean()-Y[m&A_].mean()]); v/=np.hypot(*v)
    return (x,y),v
SIDE=560; out=Image.new("RGB",(W*P+SIDE,H*P),(30,32,38)); out.paste(Image.fromarray(a),(0,0)); d=ImageDraw.Draw(out)
F=lambda s,b=False: ImageFont.truetype("arialbd.ttf" if b else "arial.ttf",s)
L={"Mountain":(272,182),"Northwest Woods":(75,165),"Volcano":(256,56),"Ashwood":(98,50),"Coast":(424,528),"Falls":(413,196),"Castle":(230,358),"Lake":(318,572),"River":(400,284),"Swamp":(256,550),"Frozen Lake":(438,86),"Desert":(66,545),"Hills":(168,545),"Village":(74,358),"River Road":(347,345),"Home":(268,448)}
def road(p,q,spell):
    p,q=np.array(p,float),np.array(q,float); c=(255,214,64) if spell else (255,255,255); n=np.hypot(*(q-p)); u=(q-p)/n
    d.line([tuple(p),tuple(q)],fill=(20,20,24),width=17)
    if spell:
        for t in np.arange(0,n,22): d.line([tuple(p+u*t),tuple(p+u*min(t+13,n))],fill=c,width=9)
    else: d.line([tuple(p),tuple(q)],fill=c,width=9)
    for e in (p,q): d.ellipse((e[0]-13,e[1]-13,e[0]+13,e[1]+13),fill=c,outline=(20,20,24),width=4)
TAGS=[]
for lst,spell in ((OPEN,0),(SPELL,1)):
    for a_,b_,f,*sp in lst:
        (x,y),v=crossing(a_,b_,f); road(((x-v[0]*11)*P,(y-v[1]*11)*P),((x+v[0]*11)*P,(y+v[1]*11)*P),spell)
        if sp: TAGS.append((x*P+(24 if abs(v[1])>abs(v[0]) else 0),y*P+(0 if abs(v[1])>abs(v[0]) else 38),sp[0],'lm' if abs(v[1])>abs(v[0]) else 'mm'))
for i,n in enumerate(names):
    x0,y0,x1,y1=A[n][1][-1] if n not in L else (0,0,0,0)
    x,y=L.get(n,((x0+x1)/2,(y0+y1)/2)); b=max(A[n][1],key=lambda r:(r[2]-r[0])*(r[3]-r[1]))
    d.text((x*P,y*P),n,font=F(34,True),fill="white",stroke_width=4,stroke_fill=(20,20,24),anchor="ms")
    d.text((x*P,y*P+8),"%d x %d"%(b[2]-b[0],b[3]-b[1]),font=F(24),fill="white",stroke_width=3,stroke_fill=(20,20,24),anchor="mt")
x=W*P+36; d.text((x,36),"Overworld at 3x",font=F(33,True),fill="white"); d.text((x,98),"480 x 600 tiles (now 160 x 200)\nNumbers: about how many tiles",font=F(27),fill=(200,204,212),spacing=8)
y=200
for k,t in [("field","Field"),("forest","Forest (field with dense trees)"),("mountain","Mountain"),("volcano","Volcano"),("desert","Desert"),("swamp","Swamp"),("winter","Winter"),("ice","Ice"),("ash","Ashwood (burnt forest, new)"),("ruins","Overgrown ruins"),("wet","Wetland (humid, overgrown)"),("sand","Beach"),("water","Water"),("lava","Lava")]:
    d.rectangle((x,y,x+50,y+38),fill=C[k],outline="white"); d.text((x+68,y+19),t,font=F(26),fill="white",anchor="lm"); y+=42
y+=30; d.text((x,y),"What the view shows (15 x 11):",font=F(28),fill="white"); d.rectangle((x,y+46,x+60,y+91),outline="white",width=3)
y+=112; d.text((x,y),"Thin lines: borders of areas",font=F(28),fill="white")
y+=52; road((x+13,y+16),(x+110,y+16),0); d.text((x+140,y+16),"Open way",font=F(28),fill="white",anchor="lm")
y+=60; road((x+13,y+16),(x+110,y+16),1); d.text((x+140,y+16),"Way that needs the spell",font=F(28),fill="white",anchor="lm")
MAIN={1:("Woods Hollow",58,120),2:("Eastern Palace",440,338),3:("Castle Keep",212,338),4:("Desert Temple",58,506),5:("Mountain Tower",345,150),6:("Swamp Ruins",258,578),7:("Ice Cavern",463,28),8:("Ember Forge",300,72)}
SMALL={9:("Hill Cave",150,502),10:("Smithy Cellar",84,430),13:("Guard Yard (not built)",196,384),14:("Cliff Cave",160,572),18:("Lumber Loft",122,132),19:("Pillar Garden",462,440),20:("Mirror Court",452,384),21:("Mole Run",20,440),22:("Dry Well",78,574),24:("Ram Arena (not built)",300,208),26:("Drowned Shrine",418,128),27:("Castle Cells",268,384),30:("Eclipse Stair",215,18)}
def mark(x,y,n,big):
    r=19 if big==2 else 27 if big else 21; k=(20,20,24)
    if big: d.polygon([(x,y-r*1.35),(x+r*1.35,y),(x,y+r*1.35),(x-r*1.35,y)],fill=(196,48,56),outline="white",width=4)
    else: d.ellipse((x-r,y-r,x+r,y+r),fill=(92,60,150),outline="white",width=4)
    d.text((x,y),str(n),font=F(22 if big==2 else 28 if big else 23,True),fill="white",anchor="mm")
def town(x,y):
    d.polygon([(x-30,y+24),(x-30,y-4),(x,y-32),(x+30,y-4),(x+30,y+24)],fill=(186,70,50),outline=(20,20,24),width=5)
    d.rectangle((x-8,y+4,x+8,y+22),fill=(20,20,24))
for D,big in((MAIN,1),(SMALL,0)):
    for n,(t,px,py) in D.items():
        assert not water[py,px] and not lava[py,px],t
        mark(px*P,py*P,n,big)
town(74*P,340*P); town(452*P,506*P)
for tx,ty,t,an in TAGS: d.text((tx,ty),t,font=F(25,True),fill=(255,226,110),stroke_width=4,stroke_fill=(20,20,24),anchor=an)
y+=70; town(x+34,y+20); d.text((x+84,y+20),"Town",font=F(26),fill="white",anchor="lm")
y+=68; d.text((x,y),"Main dungeons",font=F(30,True),fill="white"); y+=62
for n,(t,_,_) in MAIN.items(): mark(x+34,y,n,2); d.text((x+84,y),t,font=F(26),fill="white",anchor="lm"); y+=56
y-=8; d.text((x,y),"Small dungeons and trials",font=F(30,True),fill="white"); y+=60
for n,(t,_,_) in SMALL.items(): mark(x+34,y,n,0); d.text((x+84,y),t,font=F(26),fill="white",anchor="lm"); y+=43
out.save(sys.argv[1])
