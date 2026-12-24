import math
exec(''.join(open('sea_art.py').readlines()[:56]).replace("A='assets/art/player/'","A='player32/'"))
import walk2
R='<project>/assets/art/'
BOB=[2,1,0,1,2,1,0,1]
for n in('walk','carry_walk'):
    new=frames(n,fluke=False); im=Image.new('RGBA',(W*8,H*3))
    old=Image.open(R+'player_sea/'+n+'.png').convert('RGBA')
    for k in range(8):
        for j,d in enumerate(('down','up')):
            f=new[k][j]; x,y=walk2.tail_path(d,k)[-1]; x=round(x)+4; y=round(y)+(BOB[k] if n=='walk' else 0)
            hangs=abs(walk2.sway(d,k)[1])<.3
            put(f,FLUKE[::-1] if hangs else FLUKE,x-4,min(y-3,41) if hangs else y-6,under=d=='down')
            im.paste(f,(k*W,j*H))
        side=fins(recolor(Image.open('player32/'+n+'.png').convert('RGBA').crop((k*W,2*H,k*W+W,3*H))),2)
        im.paste(side,(k*W,2*H))
    if n=='carry_walk': print('side row as before',im.crop((0,96,448,144)).tobytes()==old.crop((0,96,448,144)).tobytes())
    im.save(R+'player_sea/'+n+'.png')
    Image.open('player32/'+n+'.png').save(R+'player/'+n+'.png')
