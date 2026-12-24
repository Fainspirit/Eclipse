import numpy as np, sys, re, subprocess, os
from concurrent.futures import ProcessPoolExecutor
SR=32000; rng=np.random.default_rng(1)
N={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def midi(s):
    m=re.match(r'([A-G])([#b]?)(-?\d)',s); return 12*(int(m[3])+1)+N[m[1]]+{'#':1,'b':-1,'':0}[m[2]]
def hz(m): return 440*2**((m-69)/12)
def env(n,a,d,s,r,hold):
    t=np.arange(n)/SR; e=np.minimum(1,t/max(a,1e-4)); e*=np.where(t<a,1,s+(1-s)*np.exp(-(t-a)/d)); return e*np.where(t<hold,1,np.exp(-(t-hold)/r))
def voice(kind,m,dur):
    f=hz(m); tail={'pluck':1.2,'bell':2.0,'pad':.9,'flute':.25,'reed':.2,'bass':.25,'brass':.3,'lead':.15,'choir':.9}[kind]; n=int((dur+tail)*SR); t=np.arange(n)/SR; w=2*np.pi*f*t
    if kind=='pluck': y=sum(np.sin(w*k)*k**-1.25*np.exp(-t*(2.2+k*1.1)) for k in range(1,9)); return y*env(n,.003,1,1,.25,dur+.5)*.55
    if kind=='bell': y=sum(a*np.sin(w*k)*np.exp(-t*d) for k,a,d in((1,1,1.8),(2.0,.45,2.6),(3.01,.25,4),(5.4,.12,7))); return y*env(n,.002,1,1,.5,dur+1)*.5
    if kind in('pad','choir'):
        y=0
        for d in(-.006,0,.0055):
            for k in range(1,9): y=y+np.sin(w*k*(1+d)+k*d*900)*k**(-1.7 if kind=='pad' else -2.1)*(1 if kind=='pad' or k not in(3,) else 1.9)
        return y*env(n,.28,1,1,.35,dur)*.2
    if kind=='flute':
        v=1+.0045*np.sin(2*np.pi*5.2*t)*np.clip((t-.18)*4,0,1); ph=2*np.pi*f*np.cumsum(v)/SR; nz=np.convolve(rng.standard_normal(n),np.ones(6)/6,'same')
        return (np.sin(ph)+.32*np.sin(2*ph)+.1*np.sin(3*ph)+.035*nz)*env(n,.045,.5,.85,.07,dur*.94)*.5
    if kind=='reed':
        ph=2*np.pi*f*np.cumsum(1+.003*np.sin(2*np.pi*4.6*t)*np.clip((t-.2)*3,0,1))/SR
        return sum(np.sin(ph*k)/k**1.35 for k in(1,3,5,7))*env(n,.05,.6,.85,.06,dur*.95)*.45
    if kind=='brass':
        ph=2*np.pi*f*np.cumsum(1+.003*np.sin(2*np.pi*5*t)*np.clip((t-.25)*3,0,1))/SR; b=np.clip(t/.09,0,1)*np.exp(-np.maximum(0,t-.09)*.9)*.55+.4
        return sum(np.sin(ph*k)*b**(k*.55)/k**.95 for k in range(1,9))*env(n,.03,.6,.8,.08,dur*.92)*.32
    if kind=='lead': return sum(np.sin(w*k)/k**1.15 for k in range(1,10,2))*env(n,.008,.35,.7,.05,dur*.9)*.4
    if kind=='bass': return sum(np.sin(w*k)*a for k,a in((1,1),(2,.4),(3,.18),(4,.07)))*env(n,.012,.5,.6,.08,dur*.9)*.6
def drum(k):
    n=int(.4*SR); t=np.arange(n)/SR; z=rng.standard_normal(n)
    if k=='k': return np.sin(2*np.pi*(48*t+9*(1-np.exp(-t*28))))*np.exp(-t*11)*1.0
    if k=='s': hp=z-np.convolve(z,np.ones(5)/5,'same'); return (hp*.5*np.exp(-t*22)+np.sin(2*np.pi*185*t)*np.exp(-t*26)*.5)*.7
    if k=='h': return np.diff(z,prepend=0)*np.exp(-t*60)*.16
    if k=='t': return np.sin(2*np.pi*(95*t+6*(1-np.exp(-t*20))))*np.exp(-t*8)*.8
    if k=='c': return np.diff(z,prepend=0)*np.exp(-t*12)*.2
Q={'':(0,4,7),'m':(0,3,7),'7':(0,4,10),'sus':(0,5,7),'5':(0,7,12)}
def chord(c):
    m=re.match(r'([A-G][#b]?)(.*)',c); return midi(m[1]+'3'),Q[m[2]]
def render(name,T):
    e=30/T['bpm']; bar=T['bar']; ch=T['ch'].split(); L=int(len(ch)*bar*e*2*SR); buf=np.zeros((L,2)); wet=np.zeros(L)
    def put(y,at,g,pan=0.,rev=.3):
        i=int(at*SR); idx=(np.arange(len(y))+i)%L
        np.add.at(buf,(idx,0),y*g*np.sqrt((1-pan)/2)*1.2); np.add.at(buf,(idx,1),y*g*np.sqrt((1+pan)/2)*1.2); np.add.at(wet,idx,y*g*rev)
    D={k:drum(k) for k in 'kshtc'}
    for rnd in(0,1):
        off=rnd*len(ch)*bar*e
        for b,c in enumerate(ch):
            root,q=chord(c); at=off+b*bar*e
            for i in q: put(voice(T.get('pad','pad'),root+i+(12 if root+i<50 else 0),bar*e),at,T.get('gpad',.4),(-.4,.4,0)[q.index(i)],.5)
            for j,s in enumerate(T.get('bass','0').split(',')):
                if s=='-' : continue
                k=len(T['bass'].split(',')); u=bar/k; r=root-12 if root-12>=33 else root
                if r>47: r-=12
                put(voice('bass',r+q[int(s)%3]+12*(int(s)//3),u*e),at+j*u*e,T.get('gb',.5),0,.08)
            if 'arp' in T and (rnd or not T.get('late')):
                p=T['arp'].split(','); u=bar/len(p)
                for j,s in enumerate(p):
                    if s!='-': put(voice(T.get('ai','pluck'),root+12+q[int(s)%3]+12*(int(s)//3),u*e),at+j*u*e,T.get('ga',.3)*(1.12 if j==0 else 1),.45 if j%2 else -.45,.4)
            for k,pat in T.get('dr',{}).items():
                p=pat[(b%(len(pat)//int(T['dstep'])))*int(T['dstep']):][:int(T['dstep'])]; u=bar/len(p)
                for j,s in enumerate(p):
                    if s!='.': put(D[k],at+j*u*e,T.get('gd',.5)*(1 if s=='X' else .55),.2 if k=='h' else 0,.12)
        at=off; tot=0
        for tok in T['mel'].split():
            if tok=='|': continue
            nt,d=tok.split('.') ; d=float(d.replace('h','.5')); tot+=d
            if nt!='-':
                inst=T['mi'][rnd%len(T['mi'])]; m=midi(nt)+T.get('oct',(0,0))[rnd]*12
                put(voice(inst,m,d*e),at,T.get('gm',.6),-.08,.35)
                if rnd and T.get('h'):  # an octave or a chord tone below
                    root,q=chord(ch[int((at-off)/e/bar+1e-6)%len(ch)]); low=[x for x in range(m-10,m-2) if (x-root)%12 in q]
                    if low: put(voice(T['h'],low[-1],d*e),at,T.get('gm',.6)*.5,.3,.35)
            at+=d*e
        assert abs(tot-len(ch)*bar)<1e-6,(name,tot,len(ch)*bar)
    n=int(T.get('room',1.6)*SR); t=np.arange(n)/SR
    for c in(0,1):
        ir=rng.standard_normal(n)*np.exp(-t*(6.9/T.get('room',1.6))); ir=np.convolve(ir,np.ones(4)/4,'same'); ir/=np.sqrt((ir**2).sum())
        m=np.zeros(L); 
        F=np.fft.rfft(wet,L)*np.fft.rfft(ir if n<=L else ir[:L],L); buf[:,c]+=np.fft.irfft(F,L)*.55
    buf-=buf.mean(0); buf=buf/np.sqrt((buf**2).mean())*.11; buf=np.tanh(buf*1.1)/1.1; return buf
TR=dict(
title=dict(bpm=76,bar=8,ch='Em C G D Em C Am B Em G C D C D Em Em',mel='- .4 B4.2 E5.2 | G5.5 F#5.1 E5.2 | D5.6 B4.2 | A4.4 D5.2 F#5.2 | G5.5 A5.1 B5.2 | C6.4 B5.2 G5.2 | A5.4 E5.4 | F#5.6 D#5.2 | E5.4 B5.4 | D6.4 B5.4 | C6.3 B5.1 G5.2 E5.2 | F#5.6 G5.1 A5.1 | G5.4 E5.4 | A5.4 F#5.4 | E5.8 | -.8'.replace('- .4','-.4'),mi=['flute','choir'],arp='0,1,2,3,2,1,2,1',ai='pluck',bass='0,-,2,-',gm=.7,h='flute',room=2.6),
field=dict(bpm=122,bar=8,ch='G D Em C G D C D Em Bm C G Am C D D',mel='D5.2 G5.3 A5.1 B5.2 | A5.3 G5.1 F#5.2 D5.2 | E5.2 G5.2 B5.3 A5.1 | G5.6 E5.1 F#5.1 | G5.2 D6.3 C6.1 B5.2 | A5.3 B5.1 A5.2 F#5.2 | E5.2 G5.2 C6.2 B5.2 | A5.8 | B5.3 A5.1 G5.2 E5.2 | F#5.3 G5.1 F#5.2 D5.2 | E5.2 G5.2 C6.3 B5.1 | B5.4 D6.2 B5.2 | C6.3 B5.1 A5.2 E5.2 | G5.3 A5.1 G5.2 E5.2 | F#5.2 A5.2 D6.3 C6.1 | A5.4 F#5.2 D5.2',mi=['flute','brass'],oct=(0,-1),h='flute',arp='0,2,3,2,1,2,3,2',bass='0,-,2,0,-,0,2,-',dr={'k':'X..x..x.','s':'....X...','h':'x.x.x.xx'},dstep=8,gd=.32,gm=.65),
home=dict(bpm=100,bar=6,ch='C Am F G C Em F G Am Em F C Dm G C C',mel='E5.3 D5.1 C5.2 | A4.2 C5.2 E5.2 | A5.4 G5.2 | D5.6 | E5.2 G5.2 C6.2 | B5.4 G5.2 | A5.2 G5.1 F5.1 C5.2 | G5.6 | C6.3 B5.1 A5.2 | G5.4 E5.2 | F5.2 A5.2 G5.2 | E5.6 | F5.3 E5.1 D5.2 | B4.2 D5.2 G5.2 | C5.6 | -.6',mi=['flute','pluck'],arp='0,2,3,2,1,2',bass='0,-,-',h='reed',gm=.6,gpad=.28),
cave=dict(bpm=72,bar=8,ch='Am Am F F Dm Dm E E Am C F Dm Bm E Am Am',mel='A4.3 E5.5 | -.4 C5.2 B4.2 | A4.6 -.2 | F5.4 E5.4 | D5.3 A4.5 | -.4 F5.2 D5.2 | E5.8 | G#4.4 B4.4 | C5.3 E5.5 | G5.4 E5.4 | F5.3 C5.5 | -.2 D5.2 F5.2 A5.2 | F#5.4 D5.4 | E5.4 G#4.4 | A4.8 | -.8',mi=['bell','reed'],arp='0,-,-,2,-,-,3,-',ai='pluck',ga=.2,bass='0,-',gpad=.35,room=3.6,gm=.5),
harsh=dict(bpm=108,bar=8,ch='E F E Dm E F G E Am G F E Dm F E E',mel='E5.3 F5.1 E5.2 B4.2 | C5.3 A4.1 F4.4 | G#4.2 B4.2 E5.3 D5.1 | D5.4 A4.4 | E5.2 F5.1 G#5.1 F5.2 E5.2 | C5.4 F5.4 | G5.3 F5.1 D5.2 B4.2 | E5.8 | A5.3 G5.1 E5.2 C5.2 | B4.2 D5.2 G5.4 | F5.3 E5.1 C5.2 A4.2 | G#4.8 | D5.3 E5.1 F5.2 A5.2 | C6.3 A5.1 F5.4 | E5.2 F5.1 E5.1 D5.2 G#4.2 | E5.8',mi=['reed','lead'],oct=(0,-1),h='reed',arp='0,-,2,0,-,2,3,2',bass='0,-,0,2,-,0,0,-',dr={'t':'X..x..X.X..x.xX.','h':'..x...x...x...x.','c':'........x.......'},dstep=8,gd=.42,gm=.5),
cold=dict(bpm=88,bar=8,ch='Bm G D A Bm G Em F# G A D Bm Em G A Bm',mel='F#5.4 B5.4 | A5.2 G5.2 D5.4 | F#5.3 E5.1 D5.4 | C#5.4 E5.4 | D5.2 F#5.2 B5.4 | D6.3 C#6.1 B5.4 | G5.4 E5.4 | F#5.8 | B5.3 A5.1 G5.4 | A5.3 G5.1 E5.4 | F#5.4 A5.4 | B5.6 F#5.2 | G5.3 F#5.1 E5.4 | D5.4 G5.4 | E5.4 C#5.4 | B4.8',mi=['bell','flute'],arp='3,2,1,2,3,2,1,2',ai='bell',ga=.14,bass='0,-',h='bell',pad='choir',gpad=.5,room=3.2,gm=.5),
eerie=dict(bpm=80,bar=8,ch='Cm Ab Fm G Cm Ab Db G Fm Cm Ab Eb Fm Db G Cm',mel='G4.3 C5.1 D5.2 Eb5.2 | D5.3 C5.1 Ab4.4 | C5.4 F5.2 Eb5.2 | D5.6 B4.2 | C5.2 Eb5.2 G5.4 | Ab5.3 G5.1 Eb5.4 | F5.4 Db5.4 | D5.4 G4.4 | Ab5.3 G5.1 F5.4 | Eb5.3 D5.1 C5.4 | C5.2 Eb5.2 Ab5.4 | G5.6 Eb5.2 | F5.3 Eb5.1 C5.4 | Db5.4 F5.4 | D5.2 F5.2 B4.4 | C5.8',mi=['reed','choir'],arp='0,-,2,-,1,-,2,-',ga=.2,bass='0,-,-,2',dr={'t':'x.....x.'},dstep=8,gd=.3,room=2.8,gm=.5),
castle=dict(bpm=96,bar=8,ch='Dm Bb C Dm Gm Dm Bb A F C Gm Dm Bb Gm A Dm',mel='D5.2 A5.3 G5.1 F5.2 | D5.3 F5.1 Bb5.4 | G5.2 E5.2 C5.2 E5.2 | F5.2 E5.2 D5.4 | Bb5.3 A5.1 G5.2 Bb5.2 | A5.4 F5.2 D5.2 | F5.3 G5.1 F5.2 D5.2 | E5.8 | A5.3 G5.1 F5.2 C5.2 | E5.2 G5.2 C6.4 | Bb5.2 A5.1 G5.1 D5.4 | F5.2 A5.2 D6.4 | D6.3 C6.1 Bb5.2 F5.2 | G5.2 Bb5.2 D6.2 Bb5.2 | A5.3 G5.1 E5.2 C#5.2 | D5.8',mi=['brass','reed'],oct=(-1,0),h='flute',arp='0,2,1,2,0,2,1,2',bass='0,-,2,-,0,-,2,-',dr={'k':'X...x...','s':'..x...xx'},dstep=8,gd=.25,room=2.4,gm=.55),
mountain=dict(bpm=116,bar=6,ch='Em D C D Em G Am B C D G Em Am C B Em',mel='E5.2 B5.3 A5.1 | F#5.4 A5.2 | G5.2 E5.2 C5.2 | D5.4 F#5.2 | G5.3 A5.1 B5.2 | D6.4 B5.2 | C6.2 A5.2 E5.2 | F#5.6 | E5.2 G5.2 C6.2 | D6.3 C6.1 A5.2 | B5.4 G5.2 | E5.6 | A5.3 B5.1 C6.2 | B5.2 G5.2 E5.2 | F#5.3 D#5.1 B4.2 | E5.6',mi=['flute','brass'],oct=(0,-1),h='flute',arp='0,2,3,1,2,3',bass='0,-,2',dr={'t':'X..x..','h':'..x.xx'},dstep=6,gd=.4,gm=.6),
boss=dict(bpm=164,bar=8,ch='Cm Cm Ab Bb Cm Cm Db G Fm Ab Cm Bb Ab Db G G',mel='C5.3 D5.1 Eb5.2 G5.2 | F#5.3 G5.1 Eb5.2 C5.2 | Ab5.3 G5.1 Eb5.2 C5.2 | D5.2 F5.2 Bb5.4 | C6.3 Bb5.1 G5.2 Eb5.2 | F#5.2 G5.2 C6.4 | Db6.3 C6.1 Ab5.2 F5.2 | G5.4 B5.4 | C6.2 Ab5.2 F5.2 Ab5.2 | C6.3 Eb6.1 C6.2 Ab5.2 | G5.2 Eb5.2 C5.2 G5.2 | F5.2 D5.2 Bb4.4 | C5.2 Eb5.2 Ab5.2 C6.2 | Db6.4 Ab5.2 F5.2 | G5.2 Ab5.1 G5.1 F5.2 D5.2 | B4.4 D5.2 G5.2',mi=['brass','lead'],oct=(-1,0),h='brass',arp='0,2,3,2,0,2,3,2',ga=.25,bass='0,0,3,0,0,3,0,2',gb=.6,dr={'k':'X..X..X.','s':'..X...X.','h':'xxxxxxxx'},dstep=8,gd=.4,room=1.2,gm=.6))
def one(a):
    name,out,tmp=a; b=render(name,TR[name]); raw=(np.clip(b,-1,1)*32767).astype('<i2').tobytes()
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','3',f'{out}/{name}.ogg'],input=raw,check=True)
    return f'{name}: {len(b)/SR:.0f}s peak {abs(b).max():.2f} rms {np.sqrt((b**2).mean()):.3f} ends {abs(b[0]-b[-1]).max():.3f}'
if __name__=='__main__':
    names=sys.argv[1:] or list(TR)
    with ProcessPoolExecutor(5) as p:
        for r in p.map(one,[(n,'assets/music',None) for n in names]): print(r)
