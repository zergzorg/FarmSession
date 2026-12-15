local _,F=...
local L=F.L or function(s) return s end
local zones={
    [36]="Альтеракские горы",[45]=L("Нагорье Арати"),[331]="Ясеневый лес",[16]="Азшара",
    [3]="Бесплодные земли",[4]=L("Выжженные земли"),[46]="Пылающие степи",[148]="Темные берега",
    [41]="Перевал Мертвого Ветра",[405]=L("Пустоши"),[1]="Дун Морог",[14]="Дуротар",[10]="Сумеречный лес",
    [15]="Пылевые топи",[139]="Восточные Чумные земли",[12]="Элвиннский лес",[361]="Оскверненный лес",
    [357]="Фералас",[267]="Предгорья Хилсбрада",[38]="Лок Модан",[493]="Лунная поляна",[215]="Мулгор",
    [44]="Красногорье",[51]="Тлеющее ущелье",[1377]="Силитус",[130]="Серебряный бор",
    [406]="Когтистые горы",[33]="Тернистая долина",[8]="Болото Печали",[440]="Танарис",[141]=L("Тельдрассил"),
    [17]="Степи",[47]="Внутренние земли",[400]="Тысяча Игл",[85]="Тирисфальские леса",
    [490]="Кратер Ун'Горо",[28]="Западные Чумные земли",[40]="Западный Край",[11]="Болотина",[618]="Зимние Ключи",
    ["Blackfathom Deeps"]="Непроглядная Пучина",["Blackrock Depths"]="Глубины Черной горы",
    ["Blackrock Spire"]="Пик Черной горы",["Dire Maul"]="Забытый Город",Gnomeregan="Гномреган",
    Maraudon="Мародон",["Ragefire Chasm"]="Огненная Пропасть",["Razorfen Downs"]="Курганы Иглошкурых",
    ["Razorfen Kraul"]="Лабиринты Иглошкурых",["Scarlet Monastery"]="Монастырь Алого ордена",
    Scholomance="Некроситет",["Shadowfang Keep"]="Крепость Темного Клыка",Stratholme="Стратхольм",
    ["Sunken Temple"]="Затонувший храм",["The Deadmines"]="Мертвые копи",["The Stockade"]="Тюрьма",
    Uldaman="Ульдаман",["Wailing Caverns"]="Пещеры Стенаний",["Zul'Farrak"]="Зул'Фаррак"
}
function F.zone(id)
    local n=F.npcs[id]
    if F.english then return n[6] end
    return zones[n[7]] or zones[n[6]] or n[6]
end
function F.itemName(id)
    local it=F.goods[id]
    return F.db.names[id] or (it and it[1]~="" and it[1]) or (it and it[2]~="" and it[2]) or ("ID "..id)
end
local presets={
    {L("Смоляные элементали"),6519,12803,6518,12803},
    {L("Паутина Чумных земель"),1821,14227,1822,14227},
    {L("Огненная вода Зимней Спячки"),7441,12820,7438,12820,7440,12820},
    {L("Ядовитый ужас"),7132,7080},{L("Нефритовое Пламя"),7107,14256},{L("Паутина Силитуса"),11739,14227},
    {L("Четыре стихии Арати"),2762,7069,2762,4480,2592,7067,2760,7068,2761,7070,2761,4481}
}
local function addRoute(r)
    local names={}
    for _,x in ipairs(F.db.routes) do names[x.name]=true end
    local name,i=r.name,1
    while names[r.name] do
        i=i+1
        r.name=name.." ("..i..")"
    end
    table.insert(F.db.routes,r)
    return #F.db.routes
end
function F.setupGuide()
    local c=F.c
    c.favorites=c.favorites or {}
    c.paths=c.paths or {}
    c.guide=c.guide or {level=true,outdoor=true,normal=true,sort="gold"}
    if F.db.guideVersion then return end
    for _,v in ipairs(presets) do
        local r={name=v[1],zone=F.zone(v[2]),note="FarmSession 0.4",mobs={}}
        for j=2,#v,2 do
            local id,it=v[j],v[j+1]
            local m=r.mobs[id] or {name=F.npcs[id][1],items={}}
            m.items[it]={}
            r.mobs[id]=m
            F.db.names[it]=F.itemName(it)
        end
        addRoute(r)
    end
    F.db.guideVersion=1
end
local function observed(id,skin,rows)
    local t=F.observed[id]
    local o=skin and 4 or 0
    local k,l,n=t[o+1],t[o+2],t[o+3]
    for key,hits,qty in t[o+4]:gmatch("(%d+),(%d+),(%d+)") do
        local i,h,q=tonumber(key),tonumber(hits),tonumber(qty)
        rows[i]={item=i,k=k,l=l,n=n,hits=h,qty=q,skin=skin,kind="Forever",
            chance=h/n*l/k,count=q/n*l/k,confidence=n>=50 and h>=5 and 3 or n>=20 and h>=3 and 2 or 0}
    end
end
function F.evidence(id,classic)
    local normal,skins={},{}
    observed(id,false,normal)
    observed(id,true,skins)
    if id==5982 and not normal[8396] then
        normal[8396]={item=8396,n=116,hits=43,qty=43,chance=43/116,count=43/116,confidence=1,kind=L("Один отчёт"),source="https://guide.wow4ever.se/en/items/8396"}
    end
    if classic then
        for key,p,q,sk in F.npcs[id][11]:gmatch("(%d+),([^,]+),([^,]+),(%d)") do
            local i,prob=tonumber(key),tonumber(p)/100
            local rows=sk=="1" and skins or normal
            local old=rows[i]
            local n=F.observed[id][sk=="1" and 7 or 3]
            local held=i==7069 or (F.goods[i][6]~="quest" and n>=15 and n*prob>=math.max(5,4*(old and old.hits or 0)))
            if not held and (not old or old.confidence==0) then
                rows[i]={item=i,chance=prob,count=tonumber(q),confidence=1,kind="Classic",skin=sk=="1",sample=old}
            end
        end
    end
    return normal,skins
end
local prices={}
function F.invalidate()
    prices={}
    F.generation=(F.generation or 0)+1
end
local function history(i)
    local db=Auctionator and Auctionator.Database
    if not db or not db.GetPriceHistory then return end
    local ok,days=pcall(db.GetPriceHistory,db,tostring(i))
    if not ok or type(days)~="table" then return end
    local vals={}
    for j=1,math.min(14,#days) do
        local v=days[j].minSeen
        if type(v)=="number" and v>0 then vals[#vals+1]=v end
    end
    local n=#vals
    local mid=math.floor((n+1)/2)
    table.sort(vals)
    return n>=5 and (vals[mid]+vals[n-mid+1])/2 or nil,days[1] and days[1].available
end
function F.marketPrice(id)
    if prices[id] then return prices[id] end
    local it=F.goods[id]
    local sell=it[4]
    local result={unit=sell,source=L("Торговец"),vendor=sell}
    prices[id]=result
    if it[3]<=0 or (it[5]~=0 and it[5]~=2 and it[5]~=3) then return result end
    local p=F.quote and F.quote(id)
    local median,listed
    if p then
        local api=Auctionator and Auctionator.API and Auctionator.API.v1
        if api and api.GetAuctionAgeByItemID then
            local ok,d=pcall(api.GetAuctionAgeByItemID,"FarmSession",id)
            if ok and type(d)=="number" then result.age=d end
        end
        median,listed=history(id)
    else
        local saved=F.prices[id]
        if saved and (saved.source=="CSV" or saved.source=="вручную" or saved.source=="manual") then
            p=saved
            result.age=math.max(0,math.floor((time()-p.added)/86400))
            listed=p.available
        end
    end
    local snap=(F.db.snapshots[F.market] or {})[id]
    result.sales=snap and snap.sales
    result.stock=snap and snap.stock or listed
    if result.sales and result.sales>0 then result.hours=24*result.stock/result.sales end
    if not p then return result end
    result.raw,result.source,result.median=p.value,p.source,median
    local value=p.value
    if median and value>3*median then
        value=median
        result.warning=L("выше медианы")
    elseif not median and ((result.stock and result.stock<=1 and value>math.max(10000,sell*20)) or value>math.max(100000,sell*100)) then
        result.warning=L("цена без подтверждения")
        return result
    end
    if math.floor(value*.95)>sell then
        result.ah=true
        result.unit=math.floor(value*.95)
    end
    return result
end
function F.personal()
    local all={}
    for _,s in ipairs(F.c.history) do
        if s.market==F.market and s.active>0 then
            local per={}
            for id,m in pairs(s.stats) do
                if m.kills>0 then
                    local a=all[id] or {kills=0,n=0,seconds=0,items={},money=0,skin=0,trend={}}
                    all[id]=a
                    a.kills=a.kills+m.kills
                    a.seconds=a.seconds+s.active
                    a.n=a.n+m.n
                    local row={kills=m.kills,seconds=s.active,value=0,skin=0}
                    per[id]=row
                    if #a.trend<3 then table.insert(a.trend,row) end
                    for i,x in pairs(m.items) do
                        local v=a.items[i] or {hits=0,qty=0}
                        v.hits=v.hits+x.hits
                        v.qty=v.qty+x.qty
                        a.items[i]=v
                        row.value=row.value+F.value(s,i,x.qty)
                    end
                end
            end
            for _,e in ipairs(s.log or {}) do
                local row=per[e.npc]
                if row then
                    row.value=row.value+e.cash
                    if e.skinned then
                        for i,q in pairs(e.qty) do row.skin=row.skin+F.value(s,i,q) end
                    end
                end
            end
            for id,row in pairs(per) do
                local a=all[id]
                a.skin=a.skin+row.skin
                a.money=a.money+row.value+row.skin
                a.speed=a.kills*3600/a.seconds
            end
        end
    end
    return all
end
function F.eligible(id,opt,level,zone)
    local m=F.npcs[id]
    return (not opt.level or m[3]<=level) and (not opt.localOnly or F.zone(id)==zone)
        and (not opt.outdoor or m[7]>0) and (not opt.normal or m[5]==0)
        and (not opt.fav or F.c.favorites[id]) and (not opt.skin or F.observed[id][7]>0 or opt.classic and m[11]:match(",1$") or opt.classic and m[11]:find(",1;"))
end
function F.evaluate(id,opt,personal)
    local normal,skins=F.evidence(id,opt.classic)
    local m=F.npcs[id]
    local a=personal[id]
    local row={id=id,name=m[1],zone=F.zone(id),level=m[3],points=#m[9],gold=0,skin=0,ah=0,npc=0,items={},personal=a}
    local best=-1
    for _,items in ipairs({normal,skins}) do
        for i,x in pairs(items) do
            if x.confidence>0 and (not opt.strong or x.confidence==3) and (not opt.forever or x.kind=="Forever") then
                local p=F.marketPrice(i)
                local value=x.count*p.unit
                x.price=p
                x.value=value
                row.items[#row.items+1]=x
                if p.warning then row.warning=true end
                if x.skin then row.skin=row.skin+value
                else
                    row.gold=row.gold+value*100
                    if p.ah then row.ah=row.ah+value else row.npc=row.npc+value end
                    if value>best or (value==best and i<row.main.item) then row.main=x best=value end
                end
            end
        end
    end
    local x=row.main
    if not x or (opt.skin and not next(skins) and F.observed[id][7]==0) then return end
    row.price=x.price.raw
    row.sales=x.price.sales
    row.hours=x.price.hours
    row.confidence=x.confidence
    row.chance=x.chance
    row.item=F.itemName(x.item)
    if a then row.hour=row.gold*a.speed/100 end
    if opt.min and row.gold<opt.min*10000 then return end
    if opt.sales and (not row.sales or row.sales<opt.sales) then return end
    if opt.hours and (not row.hours or row.hours>opt.hours) then return end
    return row
end
function F.sortRows(rows,key,asc)
    table.sort(rows,function(a,b)
        local x,y=a[key],b[key]
        if x==y then return a.id<b.id end
        if x==nil then return false end
        if y==nil then return true end
        if asc then return x<y end
        return x>y
    end)
end
function F.pick(row)
    if F.c.live then return false end
    local id=row.id
    local m=F.npcs[id]
    local items={}
    for _,x in ipairs(row.items) do
        if x.price.ah or x==row.main then
            items[x.item]={}
            F.db.names[x.item]=F.itemName(x.item)
        end
    end
    local r={name=m[1],zone=F.zone(id),mobs={[id]={name=m[1],items=items}},note=L("Каталог #")..id,guideID=id}
    for j,old in ipairs(F.db.routes) do
        if old.guideID==id then F.c.index=j F.c.free=false return true end
    end
    F.c.index=addRoute(r)
    F.c.free=false
    return true
end
