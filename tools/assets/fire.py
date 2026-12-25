"""A fire on the floor, with the flames of the hearth over burning logs. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from paint import *
from PIL import Image
WOOD=hexs('2c2430','4a2836','71403c','9a5f45')
FLAMES=27 # Rows of the hearth's picture above its bowl

hearth=Image.open('assets/art/hearth/on.png').convert('RGBA')
frames=hearth.width//32
sheet=Image.new('RGBA',(32*frames,48))
for i in range(frames):
    p=Pic(32,48)
    p.limb(5,42,26,37,2.6,2.6,WOOD); p.limb(6,37,27,42,2.6,2.6,WOOD); p.ball(7,43,2.4,1.8,WOOD); p.ball(25,44,2,1.6,WOOD)
    sheet.paste(p.done(),(32*i,0))
    flame=hearth.crop((32*i,0,32*i+32,FLAMES))
    sheet.paste(flame,(32*i,12),flame)
os.makedirs('assets/art/fire',exist_ok=True); sheet.save('assets/art/fire/idle.png')
