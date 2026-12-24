"""Small painter for creatures: shaded solids at pixel size, lit from the upper left, with outlines"""
import numpy as np, math
from PIL import Image
LINE=(27,22,46)
def hexs(*s): return [tuple(int(c[i:i+2],16) for i in (0,2,4)) for c in s]
class Pic:
    def __init__(s,w,h):
        s.w,s.h=w,h; s.rgb=np.zeros((h,w,3),np.uint8); s.on=np.zeros((h,w),bool); s.glow=np.zeros((h,w),bool)
        s.Y,s.X=np.mgrid[0:h,0:w]+0.5
    def put(s,mask,shade,ramp,edge=True,glow=False):
        n=len(ramp); q=np.clip((shade*n).astype(int),0,n-1); col=np.array(ramp,np.uint8)[q]
        if edge: # a dark rim where it covers other parts
            m=np.pad(mask,1); inner=m[1:-1,1:-1]&m[:-2,1:-1]&m[2:,1:-1]&m[1:-1,:-2]&m[1:-1,2:]
            rim=mask&~inner; o=np.pad(s.on&~mask,1); near=o[:-2,1:-1]|o[2:,1:-1]|o[1:-1,:-2]|o[1:-1,2:]
            col[rim&near]=tuple(int(c*.55) for c in ramp[0])
        s.rgb[mask]=col[mask]; s.on|=mask; s.glow[mask]=glow
    def ball(s,x,y,rx,ry,ramp,rot=0,lift=0.0,**k):
        c,d=math.cos(rot),math.sin(rot); dx,dy=s.X-x,s.Y-y
        u=(dx*c+dy*d)/rx; v=(-dx*d+dy*c)/ry; r=u*u+v*v; m=r<=1
        z=np.sqrt(np.clip(1-r,0,1)); nx=u*c-v*d; ny=u*d+v*c
        s.put(m,np.clip(0.36-0.42*nx-0.5*ny+0.28*z+lift,0,.999),ramp,**k)
    def limb(s,x0,y0,x1,y1,r0,r1,ramp,lift=0.0,**k):
        dx,dy=x1-x0,y1-y0; L=dx*dx+dy*dy or 1e-6
        t=np.clip(((s.X-x0)*dx+(s.Y-y0)*dy)/L,0,1); px,py=x0+t*dx,y0+t*dy; r=r0+(r1-r0)*t
        ux,uy=(s.X-px)/np.maximum(r,.01),(s.Y-py)/np.maximum(r,.01); d=ux*ux+uy*uy
        s.put(d<=1,np.clip(0.45-0.42*ux-0.45*uy+lift,0,.999),ramp,**k)
    def curve(s,pts,r0,r1,ramp,**k):
        n=len(pts)-1; e=k.pop('edge',True)
        for i in range(n): s.limb(*pts[i],*pts[i+1],r0+(r1-r0)*i/n,r0+(r1-r0)*(i+1)/n,ramp,edge=e and i==0,**k)
    def poly(s,pts,ramp,shade=None,**k):
        m=np.zeros((s.h,s.w),bool); j=len(pts)-1
        for i in range(len(pts)):
            (xi,yi),(xj,yj)=pts[i],pts[j]
            if yi!=yj: m^=((yi>s.Y)!=(yj>s.Y))&(s.X<(xj-xi)*(s.Y-yi)/(yj-yi)+xi)
            j=i
        xs,ys=[p[0] for p in pts],[p[1] for p in pts]
        sh=np.full((s.h,s.w),shade) if shade is not None else np.clip(1-((s.X-min(xs))/(max(xs)-min(xs)+.1)*.45+(s.Y-min(ys))/(max(ys)-min(ys)+.1)*.55),0,.999)
        s.put(m,sh,ramp,**k)
    def px(s,x,y,c,w=1,h=1,glow=False):
        x,y=int(math.floor(x)),int(math.floor(y)); a=slice(max(y,0),max(y+h,0)); b=slice(max(x,0),max(x+w,0)); s.rgb[a,b]=c; s.on[a,b]=True; s.glow[a,b]=glow
    def done(s,line=LINE,flash=0.0,alpha=1.0):
        o=np.pad(s.on,1); near=(o[:-2,1:-1]|o[2:,1:-1]|o[1:-1,:-2]|o[1:-1,2:])&~s.on
        out=np.zeros((s.h,s.w,4),np.uint8); rgb=s.rgb.astype(float)*(1-flash)+255*flash
        out[...,:3]=rgb.astype(np.uint8); out[s.on,3]=int(255*alpha); out[near]=(*line,int(255*alpha))
        return Image.fromarray(out)
def eye(p,x,y,k=1,iris=(236,176,60),shut=False,angry=True,flip=1):
    w=max(2,round(3*k)); h=max(3,round(4*k))
    if shut: p.px(x-w/2,y+h/4,LINE,w,max(1,round(k))); return
    p.px(x-w/2,y-h/2,(250,246,236),w,h); p.px(x-w/2+(w-max(1,w-1))/2*(1+flip*.99),y-h/2+h//4,iris,max(1,w-1),h-h//4)
    p.px(x-w/2+(w-1)/2*(1+flip*.99),y-h/2+h/2,LINE,max(1,round(k)),max(1,h//2))
    if angry: p.px(x-w/2-(flip<0),y-h/2-round(k),LINE,w+1,max(1,round(k)))
SMOKE=hexs('8a86ac','a8a6c8','c8c8e0','e8e8f4','ffffff')
def puff(w,h,cx,cy,t,k=1):
    p=Pic(w,h); n=6
    if t<.35:
        for i in range(n):
            a=i*math.tau/n; p.ball(cx+math.cos(a)*5*k*(1+t),cy+math.sin(a)*4*k*(1+t),5.5*k,5*k,SMOKE,edge=False)
        p.ball(cx,cy,6*k,5.5*k,SMOKE,edge=False)
    else:
        for i in range(n+1):
            a=i*math.tau/(n+1)+.4; d=(8+13*t)*k; r=max(.8,(1.05-t)*4.6*k); p.ball(cx+math.cos(a)*d,cy+math.sin(a)*d*.8-t*4*k,r,r,SMOKE)
        if t<.8:
            for a in(.2,2.3,4.4): p.px(cx+math.cos(a)*6*k,cy+math.sin(a)*6*k,(255,224,130),2,2)
    return p.done()
def strip(rows): # rows of frames to one sheet
    w,h=rows[0][0].size; o=Image.new('RGBA',(w*len(rows[0]),h*len(rows)))
    for y,r in enumerate(rows):
        for x,f in enumerate(r): o.paste(f,(x*w,y*h))
    return o
