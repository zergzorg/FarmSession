#!/usr/bin/env python3
"""Build a versioned FarmSession data file. No executable code is downloaded."""
import argparse, csv, gzip, hashlib, io, itertools, json, math, os, re, shutil, subprocess, tempfile
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor

ROOT = Path(__file__).resolve().parents[1]
BASE = 'https://farm-ticker.vercel.app/data/'
REV = '199a4bb1c365c06c4e5d925b52ad6f3ffd4530be'
DB = 'ClassicDB_1_12_1_z2815.sql.gz'
FILES = {k+'.json': BASE+k+'.json' for k in ('mobs','items','loot','atlas')}
for part in ['Full_DB/'+DB,'locales/Russian/locales_creature.sql','locales/Russian/locales_item.sql']:
    FILES[part.split('/')[-1]]='https://raw.githubusercontent.com/cmangos/classic-db/'+REV+'/'+part

def check(ok, msg):
    if not ok:
        raise ValueError(msg)

def load(path):
    return json.loads(path.read_text(encoding='utf8'))

def sql(path):
    with gzip.open(path,'rt',encoding='utf8',errors='replace') as f:
        for line in f:
            match=re.match(r"INSERT INTO `(creature_template|item_template)` VALUES \(",line)
            if not match: continue
            for row in line[match.end():].rstrip().removesuffix(');').split('),('):
                a=next(csv.reader([row],quotechar="'",escapechar=chr(92)))
                if match[1]=='item_template':
                    yield 'item',int(a[0]),(a[3],int(a[5]),int(a[9]),int(a[105]))
                else:
                    yield 'creature',int(a[0]),(a[1],int(a[12]),int(a[33]))

def ru(path):
    names={}
    for line in path.read_text().splitlines():
        if ' VALUES (' in line:
            a=next(csv.reader([line.split(' VALUES (',1)[1]],quotechar="'",escapechar=chr(92),skipinitialspace=True))
            names[int(a[0])]=a[1]
    return names

def loop(points):
    pool=sorted(points)
    dist=lambda p,q:math.hypot(1.5*(p[0]-q[0]),p[1]-q[1])
    stops=[]
    while pool and len(stops)<7:
        center=max(pool,key=lambda p:sum(dist(p,q)<5 for q in pool))
        stops.append(center)
        pool=[q for q in pool if dist(q,center)>=6]
    if not stops: return []
    def length(rest):
        seq=[stops[0],*rest,stops[0]]
        return sum(dist(a,b) for a,b in zip(seq,seq[1:]))
    return [stops[0],*min(itertools.permutations(stops[1:]),key=length)]

def lua(x):
    if isinstance(x,str):
        check(all(ord(c)>=32 for c in x),'control character')
        return json.dumps(x,ensure_ascii=False)
    if isinstance(x,(tuple,list)):return '{'+','.join(map(lua,x))+'}'
    check(type(x) in (float,int) and math.isfinite(x),'invalid number')
    return str(x)

def sample(v,ids):
    if not v:return [0,0,0,'']
    k,l,n=(v[t] for t in 'kln')
    check(all(type(q)==int and 0<=q<10**9 for q in (k,l,n)) and k>=l>=n,'invalid sample')
    rows=[]
    for key,pair in v['items'].items():
        hits,qty=pair
        check(key.isdigit() and int(key)>0 and type(hits)==type(qty)==int and 0<hits<=n and hits<=qty<10**9,'invalid drops')
        ids.add(int(key))
        rows.append(f'{key},{hits},{qty}')
    return [k,l,n,';'.join(rows)]

def build(folder):
    mobs,items,loot,atlas=(load(folder/(k+'.json')) for k in ('mobs','items','loot','atlas'))
    check(loot['license']=='CC-BY-SA-4.0' and type(loot['built'])==int and len(mobs)>1800 and len(items)>1200 and len(loot['mobs'])>1500,'incomplete feed or license changed')
    check(len(atlas['points'])>1400 and len(atlas['areas'])>=40,'incomplete atlas')
    for imp in loot['imports']:
        check(imp['license'] in ['MIT','CC BY 4.0','CC BY-SA 4.0'] and imp['notice'],'review new license')
    data={'item':{},'creature':{}}
    for t,i,v in sql(folder/DB): data[t][i]=v
    cn=ru(folder/'locales_creature.sql')
    it=ru(folder/'locales_item.sql')
    ids=set(map(int,items))
    npc={}
    classic={}
    obs={}
    points=0
    byname={}
    for en,lo,hi,rank,zone,_,_,drops,i,_ in mobs:
        check(type(i)==int and i>0 and i not in npc and en and 0<=lo<=hi<=255 and rank in (0,1),'invalid mob')
        key=str(i)
        zone=atlas['zones'].get(key,zone)
        byname[en,zone]=i
        coords=atlas['points'].get(key,[])
        check(all(0<=x<=100 and 0<=y<=100 for x,y in coords),'bad coordinates')
        path=loop(coords)
        if i==5982:
            path=[[49.1,19.4],[62.5,26.1],[54.5,36.3],[54.7,44.3],[44.3,24.8]]
            check(all(p in coords for p in path),'Black Slayer route changed')
        points+=len(coords)
        typ=data['creature'].get(i,('',0,0))[1]
        npc[i]=[cn.get(i) or en,en,lo,hi,rank,zone,atlas['areas'].get(zone,0),typ,coords,path]
        classic[i]={(id,0):(p,q) for id,q,p in drops}
        v=loot['mobs'].get(key,{})
        obs[i]=sample(v,ids)+sample(v.get('skin'),ids)
    check(all(int(k) in npc for k in loot['mobs']),'unknown NPC')
    for id,row in items.items():
        names,quality,category,icon,sources,vendor=row
        check(names.get('en') and isinstance(vendor,(float,int)) and vendor>=0,'invalid item')
        if isinstance(sources,list):
            for src in sources:
                if src[0]!='s':continue
                i=byname.get((src[1],src[5]))
                if i:classic[i][int(id),1]=(src[6],src[7])
    links=set()
    for i,rows in classic.items():
        encoded=[]
        for (j,skin),(p,q) in sorted(rows.items()):
            check(0<=p<=100 and q>=0 and j in ids,'bad classic link')
            encoded.append(f'{j},{p},{q},{skin}')
            links.add((i,j,skin))
        npc[i].append(';'.join(encoded))
        for skin,field in enumerate([3,7]):
            for raw in obs[i][field].split(';'):
                if raw:links.add((i,int(raw.split(',')[0]),skin))
    for i,j in [(6518,12803),(6519,12803),(1821,14227),(1822,14227),(7438,12820),(7440,12820),(7441,12820),(7132,7080),(7107,14256),(11739,14227),(2761,7070),(5982,8396)]:
        check((i,j,0) in links and npc[i][8] and i in cn,'missing preset')
    catalog={}
    for j in sorted(ids):
        row=items.get(str(j))
        en,quality,sell,bind=data['item'].get(j,('',-1,0,-1))
        names=row[0] if row else {}
        if row:
            quality={'P':0,'C':1,'U':2,'R':3,'E':4}[row[1]]
            sell=row[5]
        catalog[j]=[names.get('ru') or it.get(j) or '',names.get('en') or en,quality,sell,bind,row[2] if row else '']
    check(catalog[4757][2]==0 and catalog[8396][3]==0,'item schema changed')
    notice=json.dumps({k:v for k,v in loot.items() if k!='mobs'},ensure_ascii=False,indent=2)
    check(']====]' not in notice,'unsafe notice')
    out=['--[====[','Farm Ticker https://farm-ticker.vercel.app/data/loot.json','Adaptation: FarmSession; normalized counts, separate skinning, numeric indices. CC BY-SA 4.0; see LICENSE-DATA.txt.',notice,']====]','local _,F=...',f'F.built={loot["built"]}',f'F.links={len(links)}','-- CC BY-SA 4.0']
    for name,rows in [('observed',obs),('npcs',npc),('goods',catalog)]:
        if name=='npcs':out.append('-- Classic reference data: CMaNGOS classic-db, GPL-3.0; see GPL-3.0.txt and SOURCES.md.')
        out.append('F.'+name+'={')
        out.extend(f'[{i}]={lua(row)},' for i,row in sorted(rows.items()))
        out.append('}')
    print('NPC',len(npc),'observed',len(loot['mobs']),'skins',sum(bool(v[4]) for v in obs.values()),'items',len(ids),'localized',sum(bool(v[0]) for v in catalog.values()),'links',len(links),'points',points)
    return ('\n'.join(out)+'\n').encode()

def publish(dest,body):
    previous=dest.read_bytes() if dest.exists() else None
    if previous==body:return
    if previous:
        old=int(re.search(rb'F.built=(\d+)',previous)[1])
        check(int(re.search(rb'F.built=(\d+)',body)[1])>=old,'older feed')
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        stage=Path(tmp)/'Catalog.lua'
        stage.write_bytes(body)
        subprocess.run([shutil.which('luajit') or '/opt/homebrew/bin/luajit','-bl',stage,os.devnull],check=True)
        if previous:
            copy=Path(tmp)/'previous'
            copy.write_bytes(previous)
            os.replace(copy,dest.with_suffix('.lua.bak'))
        os.replace(stage,dest)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--offline',type=Path)
    parser.add_argument('--addon',type=Path,default=ROOT/'FarmSession')
    args=parser.parse_args()
    with tempfile.TemporaryDirectory() as work:
        folder=args.offline or Path(work)
        def fetch(k):
            subprocess.run(['curl','-fsSL','--retry','2','--max-time','120',FILES[k],'-o',folder/k],check=True)
        if not args.offline:
            with ThreadPoolExecutor(5) as pool:list(pool.map(fetch,FILES))
        publish(args.addon/'Catalog.lua',build(folder))

if __name__=='__main__':main()
