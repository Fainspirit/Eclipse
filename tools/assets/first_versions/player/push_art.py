import sys
from PIL import Image
A='assets/art/player/'; h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,); INK=h('2a1a30'); N=(0,0,0,0)
C=dict(s=h('38a0a8'),q=h('66c8c4'),u=h('2a7c90'),w=h('f4c44c'),A=h('cc8c34'),B=h('fcd8b8'),x=h('ffe9d2'),D=h('eeb696'))
ARM=['.##..##.','#xB##BB#'][:0]+['..####..','.#xxBB#.','.#xBBD#.','.#BBDD#.','.#wwAA#.','.#qssu#.','.#qssu#.','#qsssuu#','#qsssuu#']
walk=Image.open(A+'walk.png').convert('RGBA'); out=Image.open(sys.argv[1]+'/push_v1.png').convert('RGBA'); DROP=3
for k in range(8):
    f=walk.crop((k*56,48,k*56+56,96)); bob=[1,1,0,0,1,1,0,0][k]; top=min(y for y in range(48) if f.getpixel((28,y))[3])-10; px=f.load()
    for y in range(29+top,41+top):
        for x in range(56):
            is_tail=x>=41 or (y>=38+top and x>=34) or px[x,y][:3] in(h('d84858')[:3],h('ae3050')[:3],h('ee6468')[:3],h('4c1832')[:3])
            if x<=20 or (x>=36 and not is_tail): px[x,y]=N
        for x in(21,35):
            if px[x,y][3] and not px[x+(1 if x==35 else -1),y][3]: px[x,y]=INK
    up=f.crop((0,0,56,29+top)); low=f.copy(); low.paste(N,(0,0,56,29+top))
    g=Image.new('RGBA',(56,48)); s=[0,0,1,1,0,0,1,1][k]
    for x0 in(20,28):
        for j,r in enumerate(ARM):
            for i,c in enumerate(r):
                if c!='.': g.putpixel((x0+i,6+j),INK if c=='#' else C[c])
    g.alpha_composite(low); g.alpha_composite(up,(0,DROP)); out.paste(g,(k*56,48))
out.save(A+'push.png')
b=Image.open('assets/art/placeholder_block.png').convert('RGBA'); Z=6
W=Image.new('RGBA',(56*4,48*2+10),(90,156,84,255))
for i in range(4):
    g=out.crop((i*112,48,i*112+56,96)); W.alpha_composite(b,(i*56+28-b.width//2,max(0,24-b.height+0))) if i>1 else None
    W.alpha_composite(g,(i*56,0))
hr=Image.open('assets/art/placeholder_heart/idle.png'); W.alpha_composite(hr.crop((0,0,200,20)),(0,60))
W.resize((W.width*Z,W.height*Z),0).save(sys.argv[1]+'/zoom.png'); print(b.size)
