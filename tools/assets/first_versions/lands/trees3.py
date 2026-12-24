import sys,math,random; from PIL import Image,ImageDraw
S=sys.argv[1]; A='assets/art/'
FW,FH=96,104
def blank(): return Image.new('RGBA',(384,FH+32))
def shadow(im,cx,cy,w,h,c=(20,40,50,90)):
    l=Image.new('RGBA',im.size); ImageDraw.Draw(l).ellipse((cx-w//2,cy-h//2,cx+w//2,cy+h//2),fill=c); im.alpha_composite(l)
old=Image.open(S+'/old_trees.png').convert('RGBA')
def h(s): return tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,)
# --- field: the approved mockup, with a trunk drawn at the size it is seen
bark=[c for _,c in sorted(old.crop((16,52,48,62)).getcolors(),reverse=True) if c[3]==255]; bark=sorted(set(bark),key=lambda c:-sum(c[:3])); print(bark)
def trunk(im,k):
    rnd=random.Random(k*7+1); ink=bark[-1]; top,bot=74,100
    cols={x:rnd.choice((0,0,1)) for x in range(-24,25)}
    inside={}
    for y in range(top,bot):
        t=(y-top)/(bot-1-top); hw=13+5.5*t**2.2
        for x in range(-24,25):
            if abs(x+.5)<=hw and not (y==bot-1 and abs(x+.5)>hw-3): inside[x,y]=(x+.5)/hw
    for (x,y),u in inside.items():
        if any((x+a,y+b) not in inside for a,b in((1,0),(-1,0),(0,1))): c=ink
        else:
            v=(u+1)/2*4.4+(.5 if (x*5+(y//5)*3+k)%7==0 else 0)+(.35 if (y+cols[x]*3)%9==0 else 0)
            c=bark[min(len(bark)-2,int(v))]
        im.putpixel((48+x,y),c)
f=blank()
for k in range(4):
    im=Image.new('RGBA',(FW,FH)); shadow(im,48,95,80,16); trunk(im,k)
    for i,(x,y) in enumerate([(16,0),(0,14),(32,14),(16,30)]):
        j=(i+k)%4; im.alpha_composite(old.crop((j*64,0,j*64+64,50)),(x,y))
    f.paste(im,(k*FW,0)); f.paste(old.crop((k*32,64,k*32+32,96)),(k*32,FH))
f.paste((18,52,56,255),(128,FH,160,FH+32)); f.save(A+'field_trees.png')
# --- the others only get the new height
for n in('winter','desert'):
    i=Image.open(f'{S}/art_lands/{n}_trees.png').convert('RGBA'); o=blank(); o.paste(i.crop((0,0,384,96)),(0,8)); o.paste(i.crop((0,96,384,128)),(0,FH)); o.save(A+n+'_trees.png')
# --- volcano: dead, bare and full of branches
INK=h('1c1420'); C=[h('8a7a7c'),h('66585e'),h('4a3e48'),h('342a36')]
def dead(w,hh,seed,foot,trunk_w,length,levels,spread):
    rnd=random.Random(seed); px={}
    def limb(x,y,a,l,r,lv):
        n=max(3,int(l)); bend=rnd.uniform(-.35,.35); pts=[]
        for i in range(n+1):
            t=i/n; ang=a+bend*t; pts.append((x,y,r*(1-.38*t))); x+=math.sin(ang)*l/n; y-=math.cos(ang)*l/n
        for q,(cx,cy,rr) in enumerate(pts):
            for yy in range(int(cy-rr)-1,int(cy+rr)+2):
                for xx in range(int(cx-rr)-1,int(cx+rr)+2):
                    d=math.hypot(xx+.5-cx,yy+.5-cy)
                    if d<=max(rr,.72):
                        s=((xx+.5-cx)+(yy+.5-cy)*.5)/max(rr,1)
                        k=0 if s<-.45 else 1 if s<.15 else 2 if s<.7 else 3
                        if rr>4 and (xx*3+(yy//4)*5+seed)%9==0: k=min(3,k+1)
                        px[xx,yy]=C[k]
        if lv==0: return
        a+=bend; end=pts[-1]
        kids=[-1,1] if lv<levels else [-1.15,-.25,.7,1.2]
        for s in kids: limb(end[0],end[1],a*.75+s*spread*rnd.uniform(.75,1.2),l*rnd.uniform(.66,.84),end[2]*.74,lv-1)
        for s in ((-1,1) if lv>1 else (rnd.choice((-1,1)),)): # side twigs
            p=pts[int(n*rnd.uniform(.45,.75))]
            if lv<levels: limb(p[0],p[1],a+s*rnd.uniform(.7,1.15),l*rnd.uniform(.4,.6),max(.7,p[2]*.45),max(0,lv-2))
    limb(w/2,foot,rnd.uniform(-.06,.06),length,trunk_w,levels)
    for s in((-1,1) if w>32 else ()): # roots
        for i in range(9):
            for j in range(max(1,5-i//2)): px[int(w/2+s*(trunk_w*.7+i)-(s<0)),foot-j]=C[1 if s<0 else 3]
    im=Image.new('RGBA',(w,hh)); return im,px
def finish(im,px):
    w,hh=im.size
    px={p:c for p,c in px.items() if 1<=p[0]<w-1 and 1<=p[1]<hh-1}
    for x,y in px:
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            if (x+a,y+b) not in px: im.putpixel((x+a,y+b),INK)
    for p,c in px.items(): im.putpixel(p,c)
    return im
v=blank(); lands=Image.open(S+'/art_lands/volcano_trees.png').convert('RGBA')
for k in range(4):
    im,px=dead(FW,FH,[11,23,37,52][k],98,7.5,30,4,.62); shadow(im,48,96,64,13,(20,12,20,90)); v.paste(finish(im,px),(k*FW,0))
    im,px=dead(32,32,[3,8,15,27][k],28,2.0,8,2,.8); shadow(im,16,28,24,6,(20,12,20,90)); v.paste(finish(im,px),(k*32,FH))
v.paste(lands.crop((128,96,160,128)),(128,FH)); v.save(A+'volcano_trees.png')
o=Image.new('RGBA',(384,272),(94,150,84,255)); o.alpha_composite(f); b=Image.new('RGBA',(384,136),(120,104,104,255)); b.alpha_composite(v); o.paste(b,(0,136)); o.resize((1536,1088),0).save(S+'/t3.png')
