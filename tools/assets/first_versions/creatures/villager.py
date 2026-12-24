from lib import *
PAL={'#':INK,'H':(255,206,122),'h':(240,152,76),'m':(212,108,56),'d':(164,70,52),'D':(120,46,50),
'k':(255,236,214),'s':(252,216,184),'S':(244,190,152),'q':(214,142,116),'b':(248,164,146),'f':(222,140,104),
'W':(255,255,255),'e':(34,74,72),'g':(70,146,100),'G':(138,204,122),'l':(206,92,88),'M':(120,50,52),'w':(255,248,240),
'R':(248,128,104),'r':(214,72,76),'t':(172,46,72),'T':(124,32,64),
'c':(255,246,222),'C':(232,212,184),'n':(188,158,146),
'P':(138,158,206),'b2':0,'B':(92,110,172),'V':(116,136,192),'N':(64,72,128),'Y':(250,204,96),
'u':(188,130,84),'v':(142,90,66),'x':(104,62,58),'X':(74,42,52)}
PAL.pop('b2')
HEAD="""\
.........##..###........
.......##hm##mmd#.......
.....##HHhmmhmmmd##.....
....#hHHhhmmhhmmmdd#....
...#hHHhhmmhhmmmmmdd#...
..#hhHHhhmmhmmmmmmmdd#..
..#hHHhhmmhhmmmdmmddd#..
.#hhHhhhmmhhmmddmmmddD#.
.#hhhhhmhhhmmmdmmmdmdD#.
..#hhhmdhhhmmmSmmddmdD#.
.#hhmhSdhSmSssmSsmSmdd#.
..#hmSs##ssssss##ssdd#..
..#hdS#We#ssss#We#sdD#..
.#s#sq#ee#ssss#ee#qd#s#.
.#sSqsegGessssegGesqSq#.
.#sSqbbssssssssssbbqSq#.
..##qbfbssMssMssbfbq##..
....#qsssssMMssssSq#....
.....##qSSSssSSSq##.....""".split('\n')
BODY="""\
......#RrrrrrrttT#......
....#cc#RrrrrttT#cC#....
...#cCc#cRrrrtTC#cCn#...
...#ccC#VcRrtTCB#cCn#...
...#cCC#VBcrTCBN#CCn#...
...#cCn#YVBBBBNY#Cnn#...
...#kss#VBBBBBBN#sSq#...
...#ksS#VBPPPPBN#sSq#...
...#ssS#VBVBBNBN#sSq#...
...#sSq#VBVVBBBN#SSq#...""".split('\n')
LEGS="""\
....###VBBBBBBBNN###....
......#VBBBBBBBNN#......
......#VBBBNNBBNN#......
......#VBBN##BBNN#......
......#BBBN##BBNN#......
......#PPVB##PVBN#......
......#uvvx##uvxx#......
......#uvvx##vvxx#......
......#vxxX##vxXX#......
.......####..####.......""".split('\n')
for n,R in(('H',HEAD),('B',BODY),('L',LEGS)):
    for i,r in enumerate(R): assert len(r)==24,(n,i,len(r),r)
assert len(HEAD)==19 and len(BODY)==10 and len(LEGS)==10
MID=["#cc#......","#cCc#.##..","#ccCn#ks#.","#ncCCcsSq#",".#ncCnqq#.","..#####..."]
UP=["......####.","......#ksS#","......#ssS#","......#sSq#",".....#ccn#.","#cc##cCn#..","#cCcccCn#..","#ncCCCn#...",".#nnnn#....","..####....."]
OUT=["......####..","......#ksS#.",".......#ssS#".replace('.......','......#',1)[:12],"......#sSq#.",".....#ccn#..","#cc##cCn#...","#cCcccCn#...","#ncCCCn#....",".#nnnn#.....","..####......"]
UP[:4]=[".......##.#.","......#kS#S#","......#ksSS#","......#sSq#."]
OUT[0]="........##.#.";OUT[1]=".......#kS#S#";OUT[2]=".......#ksSS#";OUT[3]="......#ssSq#."
def fr(hd,bd,eye='open',arm=None,mouth=0,tilt=0):
    l=L();ox=8
    l.over(stamp(LEGS,ox,37,PAL))
    B=list(BODY)
    if arm:
        B=[B[0]]+[r[:17]+'.......' for r in B[1:]]
    b=stamp(B,ox,27+bd,PAL)
    if arm: 
        for y in range(28+bd,37+bd+1): b.setdefault((ox+17,y),INK) if y>31 else None
        if True:
            for y in range(37,39):
                for x in(17,18,19): l.pop((ox+x,y),None) if y==37 else None
            l[(ox+17,37)]=INK
            for y in range(28,38+bd): b.pop((ox+17,y),None)
    l.over(b)
    H=list(HEAD)
    if eye=='half':
        H[11]="..#hmSsssssssssssssdd#..";H[12]="..#hdSs##ssssss##ssdD#..";H[13]=".#s#sq#ee#ssss#ee#qd#s#."
    if eye in('shut','joy'):
        H[11]="..#hmSsssssssssssssdd#.."
        if eye=='shut': H[12]="..#hdSssssssssssssSdD#..";H[13]=".#s#sq#ss#ssss#ss#qd#s#.";H[14]=".#sSqss##ssssss##ssqSq#."
        else: H[12]="..#hdSs##ssssss##sSdD#..";H[13]=".#s#sq#ss#ssss#ss#qd#s#.";H[14]=".#sSqssssssssssssssqSq#."
    if mouth: H[15]=".#sSqbbssssssssssbbqSq#.";H[16]="..##qbfbssMMMMssbfbq##..";H[17]="....#qssssMttMsssSq#...."
    for r in H: assert len(r)==24,r
    l.over(L({(x,27+hd):c for x,c in zip(range(16,24),[INK]+[PAL['q']]*6+[INK])}) if bd>hd else {})
    # neck shade under the head
    l.over(stamp(H,ox+tilt,8+hd,PAL))
    if arm:
        A={'mid':(MID,28),'up':(UP,23),'out':(OUT,23)}[arm]
        l.over(stamp(A[0],ox+16,A[1]+bd,PAL))
    return l
F=[fr(0,0),fr(0,0),fr(0,1),fr(1,1,'half'),fr(1,1,'shut'),fr(1,1),fr(1,1),fr(0,0,arm='mid'),
   fr(0,0,arm='up',mouth=1),fr(0,0,'joy',arm='out',mouth=1),fr(1,1,'joy',arm='up',mouth=1),fr(1,1,'joy',arm='out',mouth=1),fr(1,1,arm='up',mouth=1),fr(1,1,arm='mid'),fr(1,1),fr(0,0)]
save([F],40,48,'placeholder_villager/idle.png')
