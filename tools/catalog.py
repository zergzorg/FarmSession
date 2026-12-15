#!/usr/bin/env python3
"""Build a versioned FarmSession data file. No executable code is downloaded."""
import argparse, csv, gzip, hashlib, io, itertools, json, math, os, re, shutil, subprocess, tempfile
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor

ROOT = Path(__file__).resolve().parents[1]
BASE = 'https://farm-ticker.vercel.app/data/'
REV = '199a4bb1c365c06c4e5d925b52ad6f3ffd4530be'
DB = 'ClassicDB_1_12_1_z2815.sql.gz'
FILES = {k+'.json': BASE+k+'.json' for k in ('loot',)}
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
                    yield 'creature',int(a[0]),(a[1],int(a[12]),int(a[33]),int(a[3]),int(a[4]))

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
    loot=load(folder/'loot.json')
    check(loot['license']=='CC-BY-SA-4.0' and type(loot['built'])==int and len(loot['mobs'])>1500,'invalid snapshot')
    for imp in loot['imports']:
        check(imp['license'] in ['MIT','CC BY 4.0','CC BY-SA 4.0'] and imp['notice'],'review new license')
    data={'item':{},'creature':{}}
    for t,i,v in sql(folder/DB): data[t][i]=v
    cn=ru(folder/'locales_creature.sql')
    it=ru(folder/'locales_item.sql')
    ids={8396,8394,7067,7068,7069,7070,4480,4481,6889,12803,14227,12820,7080,14256,4757}
    npc,obs,links={},{},set()
    zones={}
    for area,name,members in [
        (4,'Blasted Lands',[5982,5990]),(45,'Arathi Highlands',[2762,2592,2760,2761]),
        (405,'Desolace',[11577]),(141,'Teldrassil',[1996]),(490,"Un'Goro Crater",[6518,6519]),
        (28,'Western Plaguelands',[1821,1822]),(618,'Winterspring',[7441,7438,7440]),
        (361,'Felwood',[7132,7107]),(1377,'Silithus',[11739])]:
        for i in members:
            zones[i]=(area,name)
    points=5
    for i in sorted(set(map(int,loot['mobs']))|zones.keys()):
        check(i>0,'invalid id')
        v=loot['mobs'].get(str(i),{})
        obs[i]=sample(v,ids)+sample(v.get('skin'),ids)
        en,typ,rank,lo,hi=data['creature'].get(i,('NPC '+str(i),0,1,0,0))
        area,name=zones.get(i,(0,'-'))
        path=[[49.1,19.4],[62.5,26.1],[54.5,36.3],[54.7,44.3],[44.3,24.8]] if i==5982 else []
        npc[i]=[cn.get(i) or en,en,lo,hi,rank,name,area,typ,path,path,'']
        for skin,field in enumerate([3,7]):
            for raw in obs[i][field].split(';'):
                if raw:
                    links.add((i,int(raw.split(',')[0]),skin))
    catalog={}
    for j in sorted(ids):
        en,quality,sell,bind=data['item'].get(j,('',-1,0,-1))
        catalog[j]=[it.get(j) or '',en,quality,sell,bind,'']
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
