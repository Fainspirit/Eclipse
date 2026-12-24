"""Swamp and mountain: whole sheets from the field's and the cave's, and the swamp's trees"""
import sys,colorsys,random,math; from PIL import Image,ImageDraw
S=sys.argv[1]; sys.path.insert(0,S); import newtiles as N
h=N.h
def remap(src,dst,fn):
    i=Image.open(f'assets/art/{src}_tiles.png').convert('RGBA').crop((0,0,256,928)); p=i.load(); memo={}
    for y in range(i.height):
        for x in range(256):
            c=p[x,y]
            if c[3]==0: continue
            k=(c,19*32<=y<21*32)
            if k not in memo: memo[k]=tuple(max(0,min(255,round(v))) for v in fn(*c[:3],k[1]))+(c[3],)
            p[x,y]=memo[k]
    i.save(f'assets/art/{dst}_tiles.png')
def swamp(r,g,b,pit):
    H,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
    if .2<H<.48: H,s,v=.235+(H-.33)*.35,s*.82,v*.74
    elif .48<=H<.7 and s>.25: H,s,v=.40+(H-.55)*.2,s*.62,v*.66
    else: s,v=s*.8,v*.82
    return [q*255 for q in colorsys.hsv_to_rgb(H,s,v)]
def mountain(r,g,b,pit):
    H,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255); l=(r*.3+g*.59+b*.11)
    if pit and l<95: t=min(1,l/60); return (70+60*t,122+60*t,146+54*t)
    if .5<H<.68 and s>.35: return (r,g,b)
    if H>.68 or s<.17: return (l*1.32,l*1.12,l*.68) if l>62 else (l*1.5+12,l*1.05+6,l*.75+8)
    return (r*1.02,g*.9,b*.72)
remap('field','swamp',swamp); remap('cave','mountain',mountain)
N.L['swamp']=dict(path='a08c60 88744c 68583c',stone='b8c0a8 98a48c 78886c... '.replace('... ',' ')+'586850 3c4c3c 202c28',roof='8c8454 706c44 545438 3c4030 20282c',plaster='c8c0a0 a49c7c',wood='5c4c38 403428')
N.L['mountain']=dict(path='c8a868 b09054 8c6c40',stone='e4d8b8 c4b490 a0906c 7c6c50 58483c 30242c',roof='c87850 a85c44 84443c 5c3034 30202c',plaster='e8d4a8 c4a87c',wood='74503c 503430')
o=Image.new('RGBA',(512,50*32),(255,0,255,255))
for i,n in enumerate(('swamp','mountain')): o.alpha_composite(N.build(n),(i*256,0))
o.save(S+'/lands2.png')
# --- trees of the swamp: the volcano's bare ones, greener, with moss hanging from the branches
v=Image.open('assets/art/volcano_trees.png').convert('RGBA'); p=v.load(); INK=(28,20,32,255); out=v.copy(); q=out.load(); rnd=random.Random(3)
bark={(138,122,124):h('8c8468'),(102,88,94):h('686450'),(74,62,72):h('4c4c40'),(52,42,54):h('343832'),(28,20,32):h('1c2424')}
for y in range(136):
    for x in range(384):
        if p[x,y][:3] in bark and p[x,y][3]==255: q[x,y]=bark[p[x,y][:3]]
M=[h('a4b454'),h('7c9444'),h('587440'),h('3c5438')]; ink=h('1c2c28')
def clump(x0,y0,rx,lo,hi):
    moss={}
    for dx in range(-rx,rx+1):
        top=y0-round(math.sqrt(max(0,1-(dx/(rx+.5))**2))*rx*.55); n=rnd.randint(lo,hi)-abs(dx)//2
        for y in range(top,y0+max(1,n)): moss[x0+dx,y]=0 if y<=top+1 and dx<rx//2 else 1 if (y-top)<4 else 2 if (y-top)<8 else 3
    for (x,y) in moss:
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            if (x+a,y+b) not in moss and lim[0]<=x+a<lim[2] and lim[1]<=y+b<lim[3]: q[x+a,y+b]=ink
    for (x,y),k in moss.items():
        if lim[0]<x<lim[2]-1 and lim[1]<y<lim[3]-1: q[x,y]=M[min(3,k+((x+y)%5==0))]
for k in range(4):
    lim=(k*96,0,k*96+96,104); pts=[]
    for i in range(400):
        x,y=rnd.randint(k*96+8,k*96+87),rnd.randint(8,62)
        if p[x,y][3]==255 and all(abs(x-a)>9 or abs(y-b)>8 for a,b in pts): pts.append((x,y))
    for x,y in sorted(pts,key=lambda a:a[1]): clump(x,y,rnd.randint(4,7),5,13)
    lim=(k*32,104,k*32+32,136); 
    for x,y in((8,116),(22,115),(15,112),(16,121)): clump(k*32+x,y,rnd.randint(4,6),4,8)
for y in range(104,136):
    for x in range(128,160): q[x,y]=(30,44,38,255) if rnd.random()>.12 else (36,52,42,255)
out.save('assets/art/swamp_trees.png')
g=Image.new('RGBA',(384,136),(96,112,60,255)); g.alpha_composite(out)
w=Image.new('RGBA',(1300,1100),(40,40,40,255)); w.paste(o.crop((0,0,512,928)),(0,0)); w.paste(g.resize((768,272),0),(524,0))
f=Image.open('assets/art/swamp_tiles.png').convert('RGBA'); w.paste(o.crop((0,928,512,1568)).crop((0,0,512,640)),(524,290)); w.save(S+'/lands2v.png')
