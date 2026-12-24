"""Things of the side quests: what hangs and lies around in their stories, a turnip and dead roots. Run from the repository root"""
import sys,os,math; sys.path.insert(0,os.path.dirname(__file__)); from paint import *
WOOD=hexs('4a2836','71403c','9a5f45','c08555','e0b478'); STONE=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc')
BRASS=hexs('7c4028','b06c30','dc9c3c','f4c85c','fff0a8'); LEAF=hexs('1e3a3c','2e5a44','48804a','74a650','acca68')
CLOTH=hexs('4a1838','742444','a83450','d05058','f07c70'); PAPER=hexs('8a6a60','b89a80','dcc8a4','f2e6c8','fffaea')
ROOT=hexs('2c2430','463a44','625460','857480','a89aa0'); SOOT=hexs('6d6f92','7e809c','8e90a8'); PURPLE=hexs('5c2448','8c3458','bc4c60','e07468','f8a884')

def save(name,p,w=40,h=48):
    os.makedirs('assets/art/'+name,exist_ok=True); p.done().save(f'assets/art/{name}/idle.png')

# A rack of pegs: a broom, an apron, and one peg with nothing but a pale stripe below it
p=Pic(40,48)
for x in (5,35): p.limb(x,12,x,45,2,2,WOOD)
p.poly([(5,12),(35,12),(35,40),(5,40)],SOOT,shade=.4)
p.limb(4,13,36,13,2.2,2.2,WOOD)
p.limb(10,15,10,30,1.1,1.1,WOOD); p.poly([(10,28),(14,39),(6,39)],BRASS) # broom
p.poly([(27,16),(33,16),(35,34),(25,34)],CLOTH); p.px(29,14,LINE,2,3) # apron
p.px(19,14,LINE,3,3); p.limb(20,19,20,34,1.4,1.4,hexs('c8c8e0','e8e8f4','ffffff'),edge=False) # the empty peg
save('keeper_rack',p)

# A bench, worn pale at one end
p=Pic(40,48)
for x in (6,33): p.limb(x,36,x,45,2,2,WOOD)
for x in (7,33): p.limb(x,25,x,35,1.4,1.4,WOOD)
p.poly([(3,24),(37,24),(37,28),(3,28)],WOOD)
p.poly([(2,33),(38,33),(38,39),(2,39)],WOOD)
p.poly([(27,33),(37,33),(37,37),(27,37)],PAPER)
for x,y in ((30,42),(33,44),(36,41),(28,45)): p.px(x,y,BRASS[2],2,1) # husks
save('keeper_bench',p)

def stone_top(p,x,y,w,h,ramp=STONE):
    p.ball(x,y,w,h*.55,ramp); p.poly([(x-w,y),(x+w,y),(x+w,y+h),(x-w,y+h)],ramp)

# A small stone with a wooden flute on it
p=Pic(40,48); stone_top(p,20,30,9,13)
p.limb(9,39,31,33,2.2,2.2,WOOD,lift=.1)
for i in range(4): p.px(15+i*4,37-i,LINE,1,2)
p.ball(8,45,2,2,PURPLE); p.ball(13,46,1.6,1.6,BRASS)
save('flute_stone',p)
p=Pic(40,48); stone_top(p,20,30,9,13); p.ball(8,45,2,2,PURPLE); p.ball(13,46,1.6,1.6,BRASS)
save('bare_stone',p)

# A brass handbell on a post
p=Pic(40,48)
p.limb(12,12,12,45,2.2,2.2,WOOD); p.limb(11,13,28,13,1.8,1.8,WOOD)
p.limb(24,14,24,19,.8,.8,ROOT); p.ball(24,23,5,5,BRASS); p.poly([(19,23),(29,23),(31,30),(17,30)],BRASS); p.ball(24,31,2,2,BRASS)
save('keeper_bell',p)

# A headstone that nobody wrote on
p=Pic(40,48)
p.ball(20,45,13,3,LEAF)
stone_top(p,20,20,11,24)
p.limb(25,16,22,24,.6,.6,STONE[:2],edge=False); p.limb(22,24,25,29,.6,.6,STONE[:2],edge=False)
for x,y in ((9,43),(12,45),(29,44),(32,42)): p.limb(x,y,x+1,y-5,1,.5,LEAF)
save('nameless_stone',p)

# Half a letter, held down by a pebble
p=Pic(40,48)
p.poly([(9,33),(29,30),(31,35),(27,37),(30,40),(24,41),(25,44),(11,45)],PAPER)
for y in (35,38,41): p.limb(12,y,23,y-1,.5,.5,ROOT[:2],edge=False)
p.poly([(27,31),(29,30),(31,35),(27,37),(30,40),(24,41),(25,44),(22,44),(22,39),(26,38),(24,35)],ROOT[:3])
p.ball(14,32,3,2.5,STONE)
save('burnt_letter',p)

# A turnip with its leaves
p=Pic(32,32)
for dx,dy in ((-7,-9),(0,-12),(7,-8)): p.limb(16,15,16+dx,15+dy,1,2.6,LEAF)
p.ball(16,20,8,7,PAPER); p.ball(16,17,6.5,3.6,PURPLE); p.limb(16,26,19,30,1.4,.5,PAPER)
save('turnip',p)

# Roots that have grown across a way, black with old water
p=Pic(32,48)
for a,b,c,d,r in ((2,16,30,44,3.2),(30,14,3,45,3.0),(8,12,14,46,2.6),(26,18,20,46,2.6),(1,30,31,27,2.4),(2,40,30,37,2.2)):
    p.limb(a,b,c,d,r,r*.7,ROOT)
for x,y in ((10,22),(22,33),(15,40),(27,24),(5,35)): p.px(x,y,ROOT[4],2,1)
p.done().save('assets/art/dead_roots.png')
