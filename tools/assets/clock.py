"""The clock tower: its big clock, still and running, and one of its iron gears. Run from the repository root"""
import sys,os,math; sys.path.insert(0,os.path.dirname(__file__)); from paint import *
WOOD=hexs('4a2836','71403c','9a5f45','c08555','e0b478'); BRASS=hexs('7c4028','b06c30','dc9c3c','f4c85c','fff0a8')
PAPER=hexs('8a6a60','b89a80','dcc8a4','f2e6c8','fffaea'); IRON=hexs('2e3048','4c5270','6c7694','929cb4','c4ccd8')

# A tall case, with a face and a pendulum behind glass. `swing` moves the pendulum, `minute` the long hand
def clock(swing,minute):
    p=Pic(40,64)
    p.poly([(6,12),(34,12),(34,62),(6,62)],WOOD); p.poly([(4,12),(20,2),(36,12)],WOOD); p.poly([(3,58),(37,58),(37,63),(3,63)],WOOD)
    p.poly([(12,34),(28,34),(28,56),(12,56)],IRON[:2],shade=.2)
    p.limb(20,34,20+swing,49,.7,.7,BRASS,edge=False); p.ball(20+swing,50,3,3,BRASS)
    p.ball(20,21,11,11,BRASS); p.ball(20,21,8.5,8.5,PAPER)
    for i in range(12): p.px(round(20+7*math.sin(i*math.tau/12)),round(21-7*math.cos(i*math.tau/12)),LINE)
    for length,turn in ((4,4.17/12),(6,minute/60)): p.limb(20,21,20+length*math.sin(turn*math.tau),21-length*math.cos(turn*math.tau),.6,.6,[LINE,LINE],edge=False)
    return p.done()

def save(name,frames):
    sheet=Image.new('RGBA',(frames[0].width*len(frames),frames[0].height))
    for i,frame in enumerate(frames): sheet.paste(frame,(frames[0].width*i,0))
    os.makedirs('assets/art/'+name,exist_ok=True); sheet.save(f'assets/art/{name}/idle.png')

save('clock_still',[clock(0,10)])
save('clock_running',[clock(s,m) for s,m in ((-4,10),(-2,10),(2,11),(4,11),(2,11),(-2,10))])

# Stands on its rim, thick enough to be pushed
p=Pic(32,48)
for i in range(10):
    a=i*math.tau/10; p.limb(16+10*math.cos(a),31+10*math.sin(a),16+14*math.cos(a),31+14*math.sin(a),2.4,2.2,IRON)
p.ball(16,31,12,12,IRON); p.ball(16,31,8,8,IRON[1:]); p.ball(16,31,3,3,BRASS)
for i in range(5): p.ball(16+5.6*math.cos(i*math.tau/5-.3),31+5.6*math.sin(i*math.tau/5-.3),1.4,1.4,[LINE,LINE],edge=False)
os.makedirs('assets/art/clock_gear',exist_ok=True); p.done().save('assets/art/clock_gear/idle.png')
