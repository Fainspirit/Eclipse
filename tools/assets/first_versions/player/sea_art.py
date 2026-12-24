import sys,math
from PIL import Image
A='assets/art/player/'; O='assets/art/player_sea/'; W,H=56,48
h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4)); INK=h('2a1a30')
M='''ffffff e6fbff f1edff c4f0f8 d6ceee 94d8ec b2a7d8 5cb0d8 8a7db6 3c84b8 5c4f86 2c5a90 fff8f4 f0fcff
ff9c90 a6f0ff ee6468 54b8f0 d84858 3088dc ae3050 2060b4 7c2042 183c80 4c1832 102858
fbc094 c8f4e8 f4a070 80e0d8 de7c5c 48b4c0 b4544e 2c84a0
66c8c4 9c94f4 38a0a8 6c60d4 2a7c90 5048ac 1c566e 3c3488 17384c 28245c a6eee0 c8c4ff
ffe9d2 e8f6fc fcd8b8 cce6f4 eeb696 9cc4e0 f8a49c f0a8d0 c4705f 8c78b0 7c4448 4c4878
fff6d4 ffe4dc fce8b0 ffbcb0 e0bc78 f08c90 b48448 b85c78
8c5840 3c5c90 6a4038 2c4470 b67c50 5880b4 4a2a34 1c2c50'''.split()
MAP={h(M[i]):h(M[i+1]) for i in range(0,len(M),2)}
HORN={h(v) for v in('ffe4dc','ffbcb0','f08c90','b85c78')}; TAIL={h(v) for v in('a6f0ff','54b8f0','3088dc','2060b4','183c80')}
FIN=dict(a=h('c8f4e8'),b=h('80e0d8'),c=h('48b4c0'),d=h('2c84a0'),k=INK)
EAR=['kk.......','kakk.....','.kbakkk..','.kbdbaakk','..kbdbbak','kkkcbddbk','kbbddcbbk','.kkcbbbck','...kkccck','.....kkk.']
FLUKE=['.kk....kk.','kabk..kbak','kabbkkbbck','.kbdbbdck.','.kcbddbck.','..kcddck..','...kccck..']
def put(im,rows,x,y,flip=False,under=False):
    for j,r in enumerate(rows):
        if flip: r=r[::-1]
        for i,c in enumerate(r):
            if c!='.' and 0<=x+i<W and 0<=y+j<H and (not under or not im.getpixel((x+i,y+j))[3]): im.putpixel((x+i,y+j),FIN[c]+(255,))
def comps(im,colors,ok=lambda x,y:True):
    left={(x,y) for y in range(H) for x in range(W) if im.getpixel((x,y))[3] and im.getpixel((x,y))[:3] in colors and ok(x,y)}; out=[]
    while left:
        q=[left.pop()]; c=set(q)
        while q:
            x,y=q.pop()
            for a in(-1,0,1):
                for b in(-1,0,1):
                    n=(x+a,y+b)
                    if n in left: left.remove(n); c.add(n); q.append(n)
        out.append(c)
    return sorted(out,key=len,reverse=True)
def recolor(im):
    im=im.copy(); p=im.load()
    for y in range(im.height):
        for x in range(im.width):
            c=p[x,y]
            if c[3]: p[x,y]=MAP.get(c[:3],c[:3])+(c[3],)
    return im
def fins(f,row,ears=True,fluke=True):
    horns=[c for c in comps(f,HORN,lambda x,y:y<20) if len(c)>12]
    if fluke:
        t=comps(f,TAIL,lambda x,y:y>24 and (x<17 if row==2 else x>38))
        if t:
            x,y=min(t[0],key=lambda q:(q[1],q[0])); put(f,FLUKE,x-4,y-5)
    if ears and horns:
        b=max(y for c in horns[:2] for _,y in c)
        if row<2 and len(horns)>1:
            l=min(horns[:2],key=lambda c:min(c)); r=max(horns[:2],key=lambda c:max(c))
            put(f,EAR,min(x for x,_ in l)-5,b+2,under=True); put(f,EAR,max(x for x,_ in r)-3,b+2,True,True)
        elif row==2: put(f,EAR,min(x for x,_ in horns[0])+4,b+5)
    return f
def frames(n,ears=True,fluke=True):
    im=recolor(Image.open(A+n+'.png').convert('RGBA')); rows=im.height//H
    return [[fins(im.crop((k*W,j*H,k*W+W,j*H+H)),j,ears,fluke) for j in range(rows)] for k in range(im.width//W)]
def save(n,fs):
    o=Image.new('RGBA',(W*len(fs),H*len(fs[0])))
    for i,c in enumerate(fs):
        for j,f in enumerate(c): o.paste(f,(i*W,j*H))
    o.save(O+n+'.png'); return o
done={}
for n in('blink','carry_idle','carry_walk','cast','fall','hurt','idle','push','swing','walk'): done[n]=save(n,frames(n))
done['roll']=save('roll',frames('roll',False,False))
L1,L2=h('a8dcf4')+(255,),h('4c90cc')+(255,)
sw=[]; walk=frames('walk',fluke=False); WL=34
for k in range(8):
    col=[]; w=k/8*2*math.pi
    for j in range(3):
        f=Image.new('RGBA',(W,H)); tx=[41,41,3][j]; put(f,FLUKE,tx,WL-6+round(1.4*math.sin(w+2)))
        f.alpha_composite(walk[k][j],(0,3+round(math.sin(w)*1.4)) )
        for y in range(WL,H):
            for x in range(W): f.putpixel((x,y),(0,0,0,0))
        for a,b in((17,38),(tx+1,tx+8)):
            g=(k//2+(a>30))%2
            for x in range(max(0,a-2-g),min(W,b+3+g)): f.putpixel((x,WL),L1 if (x+k)%7 else L2)
            for x in range(a-g,b+1+g):
                if (x+k)%5<3: f.putpixel((x,WL+1),L2)
        col.append(f)
    sw.append(col)
done['swim']=save('swim',sw)
Z=4; R=Image.new('RGBA',(6*W*Z,5*H*Z),(90,156,84,255)); R.paste((47,111,176,255),(0,3*H*Z,3*W*Z,4*H*Z))
def show(n,k,j,x,y): R.alpha_composite(done[n].crop((k*W,j*H,k*W+W,j*H+H)).resize((W*Z,H*Z),0),(x*W*Z,y*H*Z))
for j in range(3):
    show('idle',0,j,j,0); show('walk',2,j,3+j,0); show('swing',2,j,j,1); show('cast',2,j,3+j,1); show('push',2,j,j,2); show('carry_idle',0,j,3+j,2); show('swim',2,j,j,3); show('hurt',1,min(j,2),3+j,3); show('fall',1,j,j,4); show('roll',2+j,j,3+j,4)
R.save(sys.argv[1]+'/zoom.png')
