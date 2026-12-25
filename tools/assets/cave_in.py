"""A collapsed passage: piled boulders, and the same once more of it came down. Run from the repository root"""
import sys,os,math,random; sys.path.insert(0,os.path.dirname(__file__)); from paint import *
STONE=hexs('2c2430','4a3c50','6e5a68','94808a','baa8a8'); WOOD=hexs('4a2836','71403c','9a5f45','c08555')

def pile(balls,props):
    p=Pic(40,64)
    for x0,y0,x1,y1 in props: p.limb(x0,y0,x1,y1,2.2,2.2,WOOD)
    chance=random.Random(4)
    for x,y,rx,ry in balls: # Broken stones, no two alike
        turn=chance.random()
        p.poly([(x+rx*chance.uniform(.85,1.2)*math.cos((i+turn)*math.tau/7),y+ry*chance.uniform(.85,1.2)*math.sin((i+turn)*math.tau/7)) for i in range(7)],STONE)
    p.limb(14,44,18,50,.6,.6,STONE[:2],edge=False); p.limb(26,38,23,43,.6,.6,STONE[:2],edge=False)
    return p.done()

os.makedirs('assets/art/cave_in',exist_ok=True)
low=[(20,33,8,7),(11,42,8,7),(29,42,8,7),(10,54,8,7),(30,54,8,7),(20,50,9,8)]
pile(low,[(6,58,30,26)]).save('assets/art/cave_in/idle.png')
pile([(20,14,8,7),(11,22,8,7),(29,23,9,8)]+low+[(5,58,4,4),(35,59,4,3)],[(4,40,34,10)]).save('assets/art/cave_in/packed.png')
