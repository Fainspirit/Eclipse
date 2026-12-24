import sys;sys.path.insert(0,'<scratch>/art_creatures/src')
from lib import *
HI=(244,255,214);LT=(178,246,142);MD=(92,214,124);SH=(40,164,132);DP=(28,112,124);DK=(34,74,104);GLOW=(134,240,164)
G0=(255,246,196);G1=(252,208,92);G2=(222,142,56);WH=(255,255,255);PK=(250,150,140);AM=(236,150,52);MOU=(120,36,70);TON=(238,110,112)
N='../horned/'
def body(w,h,b,air=0,lean=0,skirt=0):
    """w half width, h height (fill only), b bottom fill row; returns fill set and row info"""
    rows={};c=19.5
    for i in range(h):
        y=b-i;t=(i+.5)/h
        if air: # egg/drop
            v=2*t-1; v2=(v if v>0 else v*.97); half=w*(1-abs(v2)**2.3)**.5
            half*=1-.05*v
        else:
            half=w*(1-t**2.5)**.5
            if i==0: half=w-1.0
            if i<3 and skirt: half+=skirt*(1 if i<2 else .5)-(1 if i==0 else 0)
        o=lean*t*t*1.0
        x0=round(c+o-half);x1=round(c+o+half)
        rows[y]=(x0,x1,t)
    return rows
def shade(rows,flash=0):
    l=L();ys=sorted(rows);top=ys[0];bot=ys[-1];H=bot-top+1
    W=max(b-a for a,b,_ in rows.values())/2+.5
    for y,(x0,x1,t) in rows.items():
        half=(x1-x0)/2+.5;cx=(x0+x1)/2
        for x in range(x0,x1+1):
            nx=(x-cx)/W;ny=(y-(top+bot)/2)/(H/2)
            # distance from light centre, upper left
            d=math.hypot(nx+.34,(ny+.42)*.92)
            c=LT if d<.50 else MD if d<.98 else SH if d<1.36 else DP
            ed=x1-x; 
            if flash: c={LT:HI,MD:LT,SH:MD,DP:SH}[c]
            l[(x,y)]=c
    s=set(l)
    # dark foot contact, light passing through on the far side
    for (x,y) in s:
        cx=(rows[y][0]+rows[y][1])/2
        nx=(x-cx)/W;ny=(y-(top+bot)/2)/(H/2)
        if y==bot: l[(x,y)]=DK if nx>-.3 else DP
        else:
            e=math.hypot(nx/.80,ny/.76)
            if nx>.18 and ny>-.15 and .90<e<1.07 and y<bot-1 and nx+ny*.8>.55: l[(x,y)]=GLOW if .9<e else MD
    return l
def spec(l,rows,k=1):
    """window highlight upper left"""
    ys=sorted(rows);top=ys[0];H=len(ys);W=max(b-a for a,b,_ in rows.values())
    x=round(19.5-W*.30+ (rows[top][0]+rows[top][1]-39)/2*.6);y=top+max(2,round(H*.17))
    hl=stamp([".###","####","##.."] if H>14 else ["####","##.."],x,y,{'#':HI}); 
    l.over(hl.clip(l)); l.over(L({(x-1,y+4):HI} if H>14 else {}).clip(l))
HORN={-2:["gG...","lgGg.","llmmm","llmmm"],-1:["gG...","ggG..","lgGm.","llmm.","llmmm","llmmm"],
0:["G....","gG...","gGG..","lgGm.","llmm.","lllmm","llmmm"],1:["G....","gG...","gG...","ggG..","lgGm.","llmm.","lllmm","llmmm"],2:["G....","gG...","gG...","gGG..","ggGm.","llmm.","lllm.","lllmm","llmmm"]}
def horns(rows,lift=0,view=0,spread=0):
    """little dragon horns: ivory tips on jelly stubs; lift>0 stretched up, <0 pressed down"""
    ys=sorted(rows);top=ys[0];r=L();W=max(b-a for a,b,_ in rows.values())/2
    c2=rows[top][0]+rows[top][1]
    IV={'l':LT,'m':MD,'g':(255,248,220),'G':(236,204,140)};DI={'l':MD,'m':SH,'g':(236,204,140),'G':(190,140,92)}
    st=HORN[max(-2,min(2,lift))]
    def one(x0,flip,pal):
        R=[q[::-1] for q in st] if flip else st
        if flip: pal=dict(pal);
        xc=x0+2;yy=next((y for y in ys if rows[y][0]<=xc<=rows[y][1]),top)
        return stamp(R,x0,yy-len(R)+3,pal).outline()
    d=round(W*.50)+spread
    if view<2:
        lx=math.floor(c2/2)-d-3; rx=c2-lx-4
        r.over(one(lx,0,IV)); r.over(one(rx,1,{'l':SH,'m':MD,'g':(236,204,140),'G':(255,248,220)}))
    else:
        c=c2//2
        r.over(one(c+round(W*.16),0,DI)); r.over(one(c-round(W*.40)-2,0,IV))
    return r
E_OPEN=["##.","#w#","###","#a#",".#."]
def face(kind,view,cx,y,blink=0,squash=0):
    r=L();P={'#':INK,'w':WH,'a':AM,'p':PK,'m':MOU,'t':TON,'f':WH,'d':DP}
    E={'open':[".##.","#ww#","#w##","####","#aa#",".##."],'blink':["....","....","....","#..#",".##.","...."],
       'half':["....",".##.","#ww#","####","#aa#",".##."],'flat':["....","....",".##.","#ww#","#aa#",".##."],'joy':["....","....",".##.","#..#","....","...."],
       'wide':[".##.","#ww#","#ww#","####","#aa#",".##."]}
    E3={'open':['.#.','#w#','#w#','###','#a#','.#.'],'half':['...','.#.','#w#','###','#a#','.#.'],'flat':['...','...','.#.','#w#','#a#','.#.'],'blink':['...','...','...','...','###','...']}
    sm={'open':["#...#",".###."],'fang':["#...#",".###.","..f.."],'o':[".##.","#mt#",".##."],'big':["#####","#mmm#","#ttt#",".###."]}
    if view==0: xl,xr,xm,cl,cr=cx-8,cx+5,cx-2,cx-9,cx+8
    else: xl,xr,xm,cl,cr=cx-1,cx+(6 if kind=="dead" else 7),cx+2,cx-3,None
    if kind=='hurt':
        r.over(stamp(["##..",".##.","..##",".##.","##.."],xl,y+0,P)).over(stamp(["..##",".##.","##..",".##.","..##"],xr,y+0,P)).over(stamp(["####","#tt#",".##."],xm+(1 if view==0 else 0),y+5,P))
    elif kind=='dead':
        for x in(xl,xr): r.over(stamp(["#..#",".##.",".##.","#..#"],x,y+1,P))
        r.over(stamp([".###.","#...#"],xm-(0),y+6,P))
    else:
        if kind=='blink' and view==2: E=dict(E,blink=['....','....','....','####','....','....'])
        r.over(stamp(E[kind],xl,y,P)).over(stamp(E[kind] if view==0 else [q[:3] for q in E3[kind]],xr,y,P))
        r.over(stamp(["#...#",".#f#."] ,xm,y+5,P))
    if kind!='dead': r.over(stamp(["pp"],cl,y+6,P)).over(stamp(["pp"],cr if cr else -99,y+6,P))
    return r
def core(cx,cy,big=1):
    return L()
    """the crescent every slime of this land carries: a sun half eaten"""
    R=["...11..",".12....","112....","122....","1222..2",".222223","..2233."] if big else ["..11.","12...","122..","1222.",".223."]
    return stamp(R,cx-len(R)//2,cy-len(R)//2,{'1':G0,'2':G1,'3':G2})
def make(w,h,b,view,kind='open',air=0,lean=0,skirt=0,lift=0,spread=0,fy=0,cd=0,flash=0,corepos=True):
    rows=body(w,h,b,air,lean if view==2 else 0,skirt)
    l=shade(rows,flash);spec(l,rows)
    ys=sorted(rows);H=len(ys);top=ys[0];lx=lean if view==2 else 0
    out=L()
    if view==1:
        cy=top+round(H*.52)+cd
        halo=L({k:GLOW for k in ell(20,cy,5.2,min(5.2,H*.36))}).clip(l)
        pass
    if view!=1:
        f=face(kind,view,(20 if view==0 else 20+round(lx*.45)),top+round(H*.40)+fy)
        l.over(f.clip(l))
    out.over(l); out.outline()
    hn=horns(rows,max(lift,-1) if view==2 else lift,view,spread)
    res=L();res.over(hn);res.over(out)
    # merge horn roots: let light flow across the join
    for (x,y),c in hn.items():
        if c!=INK and (x,y) in out and out[(x,y)]==INK and (x,y+1) in l and (x,y-1) in hn and hn[(x,y-1)]!=INK: res[(x,y)]=c
    return res
def drops(l,D,c=(LT,MD)):
    for x,y,s in D:
        if s==0: continue
        if s==1: q=L({(x,y):HI,(x+1,y):c[0],(x,y+1):c[0],(x+1,y+1):c[1]})
        else: q=stamp([".aa.","ahab","aabb",".bb."],x,y,{'a':c[0],'b':c[1],'h':HI})
        l.under(q.outline())
    return l
def main():
    idle=[];
    prm=[(14.5,21,0),(14.5,20,0),(14.7,20,-1),(15.4,20,-1),(15.6,19,-1),(15.4,19,-1),(14.8,20,0),(14.6,20,0),(14.5,21,0),(14.2,22,1),(14,22,1),(13.5,23,1),(13.4,23,1),(13.5,23,0),(14,22,0),(14.4,22,0)]
    for v in range(3):
        row=[]
        for i,(w,h,lf) in enumerate(prm):
            k='half' if i in(11,14) else 'blink' if i in(12,13) else 'open'
            row.append(make(w,h,36,v,k,lift=lf,cd=[0,0,0,1,1,1,1,0,0,0,-1,-1,-1,-1,0,0][i]))
        idle.append(row)
    save(idle,40,40,N+'idle.png')
    W=[dict(w=17.4,h=14,b=36,lift=-2,spread=1,kind='flat',fy=-1),dict(w=14.4,h=22,b=36,lift=-1,lean=3),dict(w=12.2,h=26,b=34,air=1,lift=-1,lean=3,kind='open'),dict(w=12.5,h=23,b=30,air=1,lift=1,lean=1),
       dict(w=13.4,h=21,b=29,air=1,lift=2,lean=-1),dict(w=13,h=23,b=32,air=1,lift=2,lean=-2),dict(w=16.6,h=16,b=36,lift=0,spread=0,kind='flat',lean=0),dict(w=15.6,h=19,b=36,lift=-1,lean=1)]
    walk=[]
    for v in range(3):
        row=[make(view=v,**a) for a in W]
        pass
        walk.append(row)
    save(walk,40,40,N+'walk.png')
    Hh=[dict(w=17.2,h=14,b=36,lift=-2,spread=1,flash=1,lean=-3,fy=-1),dict(w=12.4,h=25,b=36,lift=2,lean=-4),dict(w=16.4,h=17,b=36,lift=-1,lean=1),dict(w=14.4,h=22,b=36,lift=1)]
    hurt=[[make(view=v,kind='hurt',**a) for a in Hh] for v in range(3)]
    for r in hurt: drops(r[0],[(3,17,0),(35,16,1),(20,14,0)]);drops(r[1],[(2,20,0),(36,21,0)])
    save(hurt,40,40,N+'hurt.png')
    die=[]
    for v in range(3):
        row=[make(17,13,36,v,'hurt',lift=-2,spread=1,flash=1,fy=-1),make(11.5,27,36,v,'dead',lift=0)]
        row.append(drops(make(17,11,36,v,'dead',lift=-3,spread=2,fy=-2),[(5,17,1),(12,11,2),(23,13,1),(31,16,2),(18,20,0),(28,9,0)]))
        def puddle(parts):
            l=L()
            for px,py,rx,ry in parts:
                for (x,y) in ell(px,py,rx,ry):
                    n=((x-px)/rx+.3)*.6+(y-py)/ry
                    l[(x,y)]=LT if n<-.25 else MD if n<.45 else SH
                if rx>5:
                    for (x,y) in ell(px-rx*.4,py-ry*.45,rx*.25,.6): l[(x,y)]=HI
            return l.outline()
        row.append(drops(puddle([(19.5,32,17.6,4.2)]),[(3,22,1),(33,19,2),(8,17,1),(26,14,1),(17,22,2)]))
        row.append(drops(puddle([(19.5,33,17.4,3.3)]),[(4,28,0),(34,24,1),(12,26,1),(24,20,1)]))
        row.append(drops(puddle([(17,33.5,12.6,2.6),(33,33.5,3.4,1.6)]),[(10,24,0),(24,17,1)]))
        row.append(drops(puddle([(12,34,5.4,1.7),(24,34,3.4,1.4),(33,34.5,1.2,.6)]),[(25,14,0)]))
        row.append(drops(puddle([(12,35,2.2,.8),(24,35,1.2,.5)]),[]))
        die.append(row)
    save(die,40,40,N+'die.png')
main()
