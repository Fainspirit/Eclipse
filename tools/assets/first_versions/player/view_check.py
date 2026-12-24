def check(n,i,S):
    T=i.height; out=[]; box=[]
    for k in range(i.width//S):
        c=i.crop((k*S,0,k*S+S,T)); px=c.load(); al=lambda x,y:0<=x<S and 0<=y<T and px[x,y][3]
        P=[(x,y) for y in range(T) for x in range(S) if al(x,y)]; seen=set(); comps=0
        for p in P:
            if p in seen: continue
            comps+=1; st=[p]; seen.add(p)
            while st:
                a,b=st.pop()
                for q in((a+1,b),(a-1,b),(a,b+1),(a,b-1)):
                    if al(*q) and q not in seen: seen.add(q); st.append(q)
        bare=[p for p in P if px[p][:3]!=(42,26,48) and any(not al(p[0]+a,p[1]+b) for a,b in((1,0),(-1,0),(0,1),(0,-1)))]
        bb=c.getbbox(); box.append((bb[2]-bb[0],bb[3]-bb[1]))
        if comps>1 or bare: out.append((k,comps,bare))
    print(n,out or 'clean','w x h',box)
