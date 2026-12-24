"""Shaded ground with fallen leaves, in the free tiles behind the forest floor of the field's trees: full, across, upright, outer, inner, and two more full ones"""
import random,math; from PIL import Image
im=Image.open('assets/art/field_trees.png').convert('RGBA'); im.paste((0,0,0,0),(160,104,384,136)); h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,)
A,B,C=h('3f7848'),h('386c46'),h('2f5c42'); LEAF=[(h('6c9c48'),h('4c8044')),(h('8cac50'),h('5c8444')),(h('a89850'),h('74743c')),(h('b07c48'),h('745038'))]
def depth(k,x,y): # pixels away from the trees
    dx,dy=min(x,31-x),min(y,31-y)
    if k in(0,5,6): return -9
    if k==1: return dy
    if k==2: return dx
    if k==3: return min(dx,dy) if min(dx,dy)>5 or max(dx,dy)>9 else min(dx,dy)-2
    return math.hypot(dx,dy)
for i in range(7):
    rnd=random.Random(20+i); ox=160+i*32
    spots=[(rnd.random()*32,rnd.random()*32,rnd.uniform(3,6)) for _ in range(5)]
    for y in range(32):
        for x in range(32):
            d=depth(i,x,y); wob=9+2.4*math.sin((x+y)*math.tau/16)+1.6*math.sin((x*2-y)*math.tau/32)
            if d>=wob+2 or (d>=wob and (x+y)%2): continue
            q=C if any(math.hypot((x-a+16)%32-16,((y-b+16)%32-16)*1.6)<r for a,b,r in spots) and d<wob-4 else B if d<wob-3 and (x//2*3+y//2*5)%7<3 else A
            im.putpixel((ox+x,104+y),q)
    n=0
    while n<(13 if i in(0,5,6) else 10 if i<4 else 2):
        x,y=rnd.randint(2,28),rnd.randint(2,28)
        if depth(i,x,y)>14: continue
        n+=1; a,b=rnd.choices(LEAF,(5,3,2,1))[0]; f=rnd.choice(((((0,0),a),((1,0),a),((1,1),b),((2,1),b)),(((1,0),a),((0,1),a),((1,1),b)),(((0,1),a),((1,0),a),((2,0),a),((1,1),b))))
        for (u,v),c in f: im.putpixel((ox+x+u,104+y+v),c)
im.save('assets/art/field_trees.png')
