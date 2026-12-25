import numpy as np, sys, wave
SR=32000; rng=np.random.default_rng(7); out=sys.argv[1] if len(sys.argv)>1 else 'assets/sound'
def T(d): return np.arange(int(d*SR))/SR
def sweep(f0,f1,d,p=1.): t=T(d); f=f0*(f1/f0)**((t/d)**p); return 2*np.pi*np.cumsum(f)/SR
def noise(d): return rng.standard_normal(int(d*SR))
def lp(x,f):  # one pole, twice; f may change
    f=np.broadcast_to(f,x.shape); a=1-np.exp(-2*np.pi*f/SR); y=np.empty_like(x); s=u=0.
    for i in range(len(x)): s+=a[i]*(x[i]-s); u+=a[i]*(s-u); y[i]=u
    return y
def hp(x,f): return x-lp(x,f)
def bp(x,lo,hi): return hp(lp(x,hi),lo)
def E(d,a=.004,k=6.): t=T(d); return np.minimum(1,t/a)*np.exp(-t/d*k)*np.minimum(1,(d-t)/.01)
def tone(f,d,k=5,h=(1,.3,.1),a=.004): t=T(d); return sum(g*np.sin(2*np.pi*f*(i+1)*t) for i,g in enumerate(h))*E(d,a,k)
def mix(*p):
    n=max(int(o*SR)+len(x) for o,x in p); y=np.zeros(n)
    for o,x in p: i=int(o*SR); y[i:i+len(x)]+=x
    return y
def echo(x,d=.09,g=.35,n=3): return mix(*[(i*d,x*g**i) for i in range(n+1)])
def lin(a,b,d): return np.linspace(a,b,int(d*SR))
n=lambda m:440*2**((m-69)/12)
def arp(ms,step,d,**k): return mix(*[(i*step,tone(n(m),d,**k)) for i,m in enumerate(ms)])
bell=(1,.5,.25,.1)
S=dict(
 sword=bp(noise(.17),500,lin(6000,1500,.17))*np.sin(np.pi*np.linspace(0,1,int(.17*SR)))**1.4*1.6,
 roll=bp(noise(.26),150,lin(500,1400,.26))*np.sin(np.pi*np.linspace(0,1,int(.26*SR)))**1.2*1.5,
 hit=mix((0,np.sin(sweep(260,70,.16))*E(.16,.002)),(0,lp(noise(.08),3000)*E(.08,.001)*1.2)),
 hurt=mix((0,sum(np.sin(sweep(520,190,.26)*k)/k for k in(1,2,3))*E(.26,.003,4)*.6),(0,lp(noise(.1),2500)*E(.1,.001))),
 clang=mix((0,sum(np.sin(2*np.pi*f*T(.4))*g for f,g in((1130,1),(1790,.7),(2710,.5),(3960,.3)))*E(.4,.001,8)*.5),(0,noise(.03)*E(.03,.001)*.5)),
 defeat=mix((0,np.sin(sweep(420,60,.34))*E(.34,.003,4)),(.02,bp(noise(.34),200,lin(3500,500,.34))*E(.34,.01,5)*1.3)),
 boss_defeat=mix(*[(i*.16,np.sin(sweep(300-i*25,45,.5))*E(.5,.003,4)+lp(noise(.5),lin(2500,300,.5))*E(.5,.002,4)*1.4) for i in range(7)],(1.15,lp(noise(1.6),lin(1800,120,1.6))*E(1.6,.01,4)*2.2)),
 roar=lp((sum(np.sin(sweep(95,62,1.0)*k+2*np.sin(2*np.pi*31*T(1.0)))/k for k in range(1,9))+noise(1.0)*.7),lin(1700,500,1.0))*np.sin(np.pi*np.linspace(0,1,SR)**.5)*1.3,
 shot=mix((0,np.sin(sweep(900,320,.2))*E(.2,.003,4)*.7),(0,bp(noise(.16),700,4000)*E(.16,.004)*.7)),
 jump=np.sin(sweep(170,430,.18))*E(.18,.006,3),
 scale=arp((88,93),.06,.3,h=bell,k=6)*.7, heart=arp((72,76,79),.055,.22,h=(1,.2))*.8, mana=echo(np.sin(sweep(500,1500,.22))*E(.22,.01,3)*.6+tone(n(91),.22,h=bell)*.3),
 reward=mix((0,arp((67,71,74,79),.1,.3,k=4,h=(1,.5,.35,.2))),(.42,sum(tone(n(m),.9,k=3.2,h=(1,.5,.3,.15)) for m in(71,74,79,83))*.45)),
 open=mix((0,bp(noise(.12),200,1300)*E(.12,.004)*1.4),(.08,np.sin(sweep(130,210,.2)+1.5*np.sin(2*np.pi*42*T(.2)))*E(.2,.02,3)*.7)),
 buy=mix((0,tone(n(84),.12,h=bell)),(.07,tone(n(91),.4,h=bell,k=6))),
 quest=mix((0,arp((74,78,81),.11,.35,h=(1,.4,.2),k=4)),(.34,tone(n(86),.8,h=bell,k=4))),
 switch=mix((0,noise(.02)*E(.02,.001)*.8),(0,tone(520,.07)),(.06,tone(780,.12))),
 gate=mix((0,lp(noise(.7),lin(500,240,.7))*(1+.8*np.sign(np.sin(2*np.pi*17*T(.7))))*E(.7,.04,2)*2.4),(.62,np.sin(sweep(110,45,.3))*E(.3,.002)*1.2)),
 **{'break':mix((0,lp(noise(.3),lin(5000,700,.3))*E(.3,.001,6)*1.5),*[(o,tone(f,.08,h=(1,.6))*.5) for o,f in((.03,330),(.08,270),(.12,410))])},
 splash=mix((0,bp(noise(.4),300,lin(4500,900,.4))*E(.4,.012,5)*1.5),*[(.12+i*.05,np.sin(sweep(f,f*2,.05))*E(.05,.004,3)*.4) for i,f in enumerate((420,560,480,700))]),
 fall=np.sin(sweep(850,130,.55))*E(.55,.01,2.2)*.8,
 push=lp(noise(.3),500)*(1+.6*np.sin(2*np.pi*26*T(.3)))*np.sin(np.pi*np.linspace(0,1,int(.3*SR)))*2.6,
 pick_up=np.sin(sweep(260,520,.1))*E(.1,.004,3), throw=mix((0,np.sin(sweep(520,230,.18))*E(.18,.005,3)*.5),(0,bp(noise(.16),400,2600)*E(.16,.02,4))),
 door=mix((0,lp(noise(.12),900)*E(.12,.003)*2),*[(.1+i*.11,lp(noise(.07),1200)*E(.07,.002)*(1.3-i*.35)) for i in range(3)]),
 death=mix(*[(i*.24,tone(n(m),.7,k=3,h=(1,.4,.25))) for i,m in enumerate((74,70,67,61,57))]),
 cursor=tone(n(81),.05,h=(1,.3),k=4)*.6, choose=mix((0,tone(n(79),.07)),(.05,tone(n(86),.14)))*.8, back=mix((0,tone(n(76),.07)),(.05,tone(n(69),.12)))*.8,
 talk=tone(n(74),.035,h=(1,.4,.3),k=3)*.5, refuse=mix((0,tone(155,.1,h=(1,.7,.5,.3),k=2)),(.12,tone(130,.16,h=(1,.7,.5,.3),k=3)))*.8,
 fire=mix((0,bp(noise(.5),150,lin(900,2600,.5))*E(.5,.05,4)*2),(0,np.sin(sweep(140,70,.4))*E(.4,.02,4)*.6)),
 ice=mix(*[(i*.035,tone(f,.32,h=(1,0,.35,.2),k=7)*.5) for i,f in enumerate((2093,2637,3136,2489,3520))],(0,hp(noise(.2),3000)*E(.2,.002,6)*.4)),
 water=mix(*[(i*.045,np.sin(sweep(f,f*1.9,.09))*E(.09,.008,3)*.7) for i,f in enumerate((300,410,340,520,450,620))],(0,bp(noise(.36),500,2600)*E(.36,.04,4)*.7)),
 spark=sum(np.sign(np.sin(sweep(f,f*.6,.3)))*.25 for f in(230,347))*E(.3,.002,4)*(rng.random(int(.3*SR)//160+1).repeat(160)[:int(.3*SR)]>.35)+hp(noise(.3),2500)*E(.3,.001,5)*.7,
 wind=bp(noise(.6),250,lin(500,2300,.6))*np.sin(np.pi*np.linspace(0,1,int(.6*SR))**.7)**1.3*2.2,
 quake=mix((0,lp(noise(.9),lin(260,90,.9))*(1+.7*np.sin(2*np.pi*13*T(.9)))*E(.9,.02,3)*6),(0,np.sin(sweep(75,36,.7))*E(.7,.004,3))),
 blast=mix((0,lp(noise(.8),lin(4500,180,.8))*E(.8,.001,4.5)*2.2),(0,np.sin(sweep(150,34,.6))*E(.6,.001,3.5)*1.4)),
 magic=echo(mix(*[(i*.04,tone(n(m),.22,h=(1,.3,.15),k=5)*.6) for i,m in enumerate((74,79,83,86))])),
 grow=mix(*[(i*.06,np.sin(sweep(n(m),n(m+3),.12))*E(.12,.01,3)*.7) for i,m in enumerate((55,59,62,67,71,74))]),
 warp=echo((np.sin(sweep(300,1400,.3)+3*np.sin(sweep(9,40,.3)))*np.sin(np.pi*np.linspace(0,1,int(.3*SR))))*.7,.07,.4),
 dark=echo((np.sin(sweep(240,95,.5)+2*np.sin(2*np.pi*7*T(.5)))+.5*np.sin(sweep(254,99,.5)))*E(.5,.05,3)*.7,.12),
 fanfare=mix(*[(o,tone(n(m),d,k=2.6,h=(1,.6,.4,.25,.12))*.6) for o,m,d in((0,67,.16),(.13,67,.12),(.24,67,.12),(.35,72,.5),(.62,71,.2),(.78,74,.22),(.95,79,1.1),(.95,76,1.1),(.95,72,1.1),(.95,60,1.1))],(1.0,arp((84,88,91,96),.07,.5,h=bell,k=5)*.35)),
 stone=mix((0,lp(noise(.45),lin(700,250,.45))*E(.45,.03,3)*3),(.3,np.sin(sweep(120,60,.16))*E(.16,.002)*1.2)),
 cut=mix((0,hp(noise(.07),2500)*E(.07,.002,5)),(.05,bp(noise(.22),1200,5000)*E(.22,.02,5)*.9)), # Last, so the noise of the others stays the same
)
loud=dict(cursor=.10,talk=.07,choose=.15,back=.14,sword=.15,roll=.12,push=.13,switch=.16)
for k,y in S.items():
    y=y-y.mean(); w=max(1,int(.05*SR)); r=np.sqrt(np.convolve(y**2,np.ones(w)/w,'same').max()); y=y/r*loud.get(k,.2); y=np.tanh(y)
    f=int(.004*SR); y[-f:]*=np.linspace(1,0,f)
    with wave.open(f'{out}/{k}.wav','wb') as h: h.setnchannels(1); h.setsampwidth(2); h.setframerate(SR); h.writeframes((y*32767).astype('<i2').tobytes())
print(len(S),'sounds')
