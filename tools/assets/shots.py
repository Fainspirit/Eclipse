import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
def st(name,f,n=4,w=16):
    os.makedirs('assets/art/shots',exist_ok=True); o=Image.new('RGBA',(w*n,w))
    for i in range(n): p=Pic(w,w); f(p,i/n); o.paste(p.done(),(i*w,0))
    o.save(f'assets/art/shots/{name}.png')
def fire(p,t): p.limb(9,8,2+sin(t*tau),8+sin(t*tau),4.5,1,FIRE); p.ball(10,8,2.6,2.6,hexs('fcb840','fff0a0','ffffff','ffffff','ffffff'),edge=False)
def ice(p,t): p.poly([(15,8),(8,4.5),(2,8),(8,11.5)],ICE); p.poly([(15,8),(8,4.5),(6,8)],ICE,shade=.95 if t<.5 else .75,edge=False)
def sand(p,t): p.ball(8,8,4.6,4.6,SAND,rot=t*pi); p.px(6+3*sin(t*tau),7,SAND[0],2,2)
def star(p,t):
    q=[(8+cos(a*pi/4+t*pi/2)*(6.6 if a%2==0 else 2.8),8+sin(a*pi/4+t*pi/2)*(6.6 if a%2==0 else 2.8)) for a in range(8)]; p.poly(q,hexs('6c3ca8','9c5cd8','c890f4','ecc8ff','ffffff')); p.px(7,7,(255,255,255),2,2)
def ray(p,t): p.ball(8,8,6,3.4+sin(t*tau)*.6,GOLDR); p.ball(8,8,3.4,1.6,hexs('fff0a8','ffffff','ffffff','ffffff','ffffff'),edge=False)
def spore(p,t): p.ball(8,8,4.4+sin(t*tau)*.6,4.4-sin(t*tau)*.6,CAP); p.px(6,6,(255,236,210),2,1); p.px(9,8,(255,236,210),1,1)
def goo(p,t): p.ball(8,8+sin(t*tau),4.6,4,SLIME)
for n,f in dict(fire=fire,ice=ice,sand=sand,star=star,ray=ray,spore=spore,goo=goo).items(): st(n,f)
# chains around what a guardian keeps shut
o=Image.new('RGBA',(48*4,48))
for i in range(4):
    p=Pic(48,48)
    for j in range(14):
        u=(j+i/4)/14; 
        for s in(-1,1): p.ball(24+s*(u*2-1)*15,10+u*26,2.1,1.4,GOLDR,rot=s*.9)
    o.paste(p.done(),(i*48,0))
o.save('assets/art/shots/seal.png')
