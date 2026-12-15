local _, F = ...
local L=F.L or function(s) return s end
local function route(name,zone,mobs)
    return {name=name,zone=zone,mobs=mobs,note=""}
end
local function mob(name,items)
    return {name=name,items=items or {}}
end
local function ref(url,kind,p,n)
    return {url=url,kind=kind,p=p,n=n,date="2026-12-13"}
end
local ticker="https://farm-ticker.vercel.app/"
local brain="https://foreverdb.net/item/8394-basilisk-brain"
local arathi="https://foreverbase.org/ru/db/npc/2762/"
local catalog={
    [4306]="Шелковый материал",
    [2589]="Льняной материал",
    [2996]="Рулон льняной ткани",
    [13444]="Сильнейшее зелье маны",
    [12809]="Охранный камень",
    [7069]="Первородный воздух",
    [8396]="Потроха стервятника",
    [12436]="Э'ко великанов",
    [12803]="Субстанция Жизни",
    [20520]="Темная руна",
    [8394]="Мозг василиска",
    [13446]="Сильнейшее лечебное зелье",
    [12811]="Сфера Праведности",
    [7080]="Субстанция Воды",
    [2091]="Волшебная пыль",
    [12431]="Э'ко фурболгов племени Зимней Спячки",
    [20424]="Мясо песчаного червя",
    [8393]="Клешня скорпока",
    [7191]="Кабельная система с плавкими предохранителями",
    [7081]="Дыхание ветра",
    [18286]="Фрагмент сконцентрированной маны",
    [18285]="Осколок кристаллизованной маны",
    [5051]="Пещерная крыса",
    [8392]="Обожженные легкие вепря",
    [18224]="Корень корнехлеста",
    [18237]="Челюсть мастифа",
    [4481]="Оберег Гребня",
    [18222]="Колючая лоза",
    [14227]="Железношелковая паутина",
    [18236]="Погрызушка клана Гордок",
    [19933]="Светящаяся кровь скорпида",
    [18223]="Зубчатый лепесток",
    [7067]="Первородная земля",
    [4581]="Клочок мягкого меха",
    [20404]="Зашифрованный Сумеречный текст",
    [7077]="Сердце огня",
    [19934]="Большой коготь скорпида",
    [11404]="Глаз злобной летучей мыши",
    [7082]="Субстанция Воздуха",
    [14047]="Рунная ткань",
    [4556]="Фрагмент крапчатой раковины",
    [4099]="Пучок шерсти гориллы",
    [4779]="Тупой зуб кодо",
    [7068]="Первородный огонь",
    [6149]="Сильное зелье маны",
    [6889]="Небольшое яйцо",
    [4480]="Громовой оберег",
    [12432]="Э'ко щербозубов",
    [8430]="Пустая слезная железа",
    [8429]="Проколотая слезная железа",
    [12435]="Э'ко йети",
    [6317]="Сырая озерная бешенка",
    [2633]="Зелье из джунглей",
}
if F.english then
    for id in pairs(catalog) do
        local it=F.goods[id]
        catalog[id]=it and it[2]~="" and it[2] or nil
    end
end
local function legacy()
    return {
        route(L("Потроха и мозги"),L("Выжженные земли"),{
            [5982]=mob(L("Черный душегуб"),{[8396]={ref("https://foreverdb.net/item/8396-vulture-gizzard","Forever",36,241),ref(ticker,L("модель XLSX"),40)}}),
            [5990]=mob(L("Краснокаменный василиск"),{[8394]={ref(brain,"Forever",44,131),ref(brain,L("архив ТЗ"),43,107),ref("https://foreverbase.org/ru/db/npc/5990/",L("без выборки"),40),ref(ticker,L("модель XLSX"),40)}})
        }),
        route(L("Грохочущие изгнанники"),L("Нагорье Арати"),{
            [2762]=mob(L("Грохочущий изгнанник"),{[4480]={ref(arathi,L("модель, без выборки"),50)},[7069]={ref(arathi,L("модель, без выборки"),26)}})
        }),
        route(L("Тест · штормоходы"),L("Пустоши"),{
            [11577]=mob(L("Вихревой штормоход"),{[7069]={ref("https://www.classic-wow.com/database/npc/11577/whirlwind-stormwalker",L("не подтверждено"),12),ref("https://foreverdb.net/item/7069-elemental-air","Classic",84)}})
        })
    }
end
local function seeds()
    local routes=legacy()
    routes[1].note=L("46–48 · основной · свежевание отдельно")
    local a=routes[2]
    a.name=L("Стихии Арати")
    a.note=L("38–39 · запасной · оберег как бонус")
    a.mobs[2592]=mob(L("Шумный изгнанник"),{[7067]={ref("https://www.foreverwiki.net/w/Rumbling_Exile/","Classic",9.9)}})
    a.mobs[2760]=mob(L("Пылающий изгой"),{[7068]={ref("https://www.foreverwiki.net/w/Burning_Exile/","Classic",11)}})
    routes[3].note=L("Эксперимент · проверить на месте")
    routes[4]=route(L("Яйца для твинка"),L("Тельдрассил"),{
        [1996]=mob(L("Сова-крикун"),{[6889]={ref("https://www.foreverwiki.net/w/Strigid_Screecher/","Classic",59)}})
    })
    routes[4].note=L("7–8 · для твинка")
    return routes
end
local function equal(a,b)
    if type(a)~="table" or type(b)~="table" then return a==b end
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil then return false end end
    return true
end
local function upgrade(db)
    if db.presets==1 then return end
    local old,names=legacy(),{}
    for _,r in ipairs(db.routes) do names[r.name]=true end
    for i,r in ipairs(seeds()) do
        local index
        for j,x in ipairs(db.routes) do
            if equal(x,old[i]) or equal(x,r) then index=j break end
        end
        if not index or db.routes[index].name~=r.name then
            local base,n=r.name,1
            while names[r.name] do
                r.name=base..L(" · пресет ")..n
                n=n+1
            end
        end
        db.routes[index or #db.routes+1]=r
        names[r.name]=true
    end
    db.presets=1
end
function F.copy(v)
    if type(v)~="table" then return v end
    local r={}
    for k,x in pairs(v) do r[k]=F.copy(x) end
    return r
end
function F.ids(t)
    local r={}
    for k in pairs(t) do r[#r+1]=k end
    table.sort(r)
    return r
end
function F.init(market,char)
    local db,c=FarmSessionDB,FarmSessionChar
    if (db and db.version~=1) or (c and c.version~=1) then return false end
    db=db or {version=1,routes={},names={},markets={}}
    upgrade(db)
    db.snapshots=db.snapshots or {}
    for id,name in pairs(catalog) do db.names[id]=db.names[id] or name end
    c=c or {version=1,index=1,history={},marks=true}
    FarmSessionDB,FarmSessionChar=db,c
    db.markets[market]=db.markets[market] or {}
    F.db,F.c,F.market,F.char,F.prices=db,c,market,char,db.markets[market]
    if F.setupGuide then F.setupGuide() end
    if c.live then c.live.paused=true end
    return true
end
function F.route() return F.db.routes[F.c.index] end
function F.price(id,value,source,scan,qty)
    return {id=id,value=value,source=source,market=F.market,scan=scan,added=time(),available=qty}
end
local function csv(line)
    local r,i={},1
    while i<=#line+1 do
        local v=""
        if line:sub(i,i)=='"' then
            i=i+1
            while true do
                local j=line:find('"',i,true)
                assert(j,L("Не закрыты кавычки"))
                v=v..line:sub(i,j-1)
                i=j+1
                if line:sub(i,i)~='"' then break end
                v=v..'"'
                i=i+1
            end
        else
            local j=line:find(",",i,true) or #line+1
            v=line:sub(i,j-1)
            i=j
        end
        r[#r+1]=v
        assert(i>#line or line:sub(i,i)==",",L("Проверьте разделители"))
        i=i+1
    end
    return r
end
local function number(v)
    local n=tonumber(v)
    assert(n and n>0 and n%1==0 and n<1e12,L("Нужно положительное целое число"))
    return n
end
local itemIndex
local function known(name,batch)
    local found=batch and batch[name]
    if found==false then return nil,L("несколько ID") end
    if not itemIndex then
        itemIndex={}
        for id,it in pairs(F.goods or {}) do
            local key=it[1]
            if key and key~="" then
                if itemIndex[key]~=nil then
                    itemIndex[key]=false
                else
                    itemIndex[key]=id
                end
            end
        end
    end
    local match=itemIndex[name]
    if match==false or (found and match and match~=found) then
        return nil,L("несколько ID")
    end
    found=found or match
    for id,n in pairs(F.db.names) do
        if n==name then
            if found and found~=id then return nil,L("несколько ID") end
            found=id
        end
    end
    return found,L("нет ID")
end
local function listImport(text)
    local result={shopping={},names={},prices={},count=0,unresolved={}}
    for line in text:gmatch("[^\r\n]+") do
        local items=line:match("^[^^]*%^(.*)") or line
        for word in items:gmatch("[^^]+") do
            word=word:match("^[^;]*")
            local name=word:match('^%s*"(.-)"%s*$') or word:match("^%s*(.-)%s*$")
            local id,reason=known(name)
            result.count=result.count+1
            if id then result.shopping[id]=name
            else
                result.unresolved[#result.unresolved+1]={line=result.count,name=name,reason=reason,raw=name}
            end
        end
    end
    if not next(result.shopping) then return nil,L("Нет совпадений — уточните имена или добавьте PRICE с ID"),result end
    return result
end
function F.targets(r)
    local ids={}
    for _,m in pairs(r.mobs) do
        for id in pairs(m.items) do ids[id]=F.db.names[id] or tostring(id) end
    end
    return ids
end
function F.shoppingLine(r)
    local items=F.targets(r)
    local parts={L("Фарм - ")..((r.guideID or r.note=="FarmSession 0.4") and r.name or r.zone)}
    for _,id in ipairs(F.ids(items)) do parts[#parts+1]='"'..items[id]..'"' end
    return table.concat(parts,"^")
end
local function snapshot(text)
    local t={snapshots={},prices={},names={},unresolved={},count=0}
    for line in text:gmatch("[^\r\n]+") do
        local a={}
        for x in (line.."\t"):gmatch("(.-)\t") do a[#a+1]=x end
        local id,at,sales,stock=tonumber(a[2]),tonumber(a[4]),tonumber(a[6]),tonumber(a[7])
        if #a~=7 or a[1]~="MARKET" or a[3]~=F.market or not id or id<=0 or id%1~=0
            or not at or at<=0 or at%1~=0 or at>32503680000 or not a[5]:find("%S")
            or (a[6]~="-" and (not sales or sales<0 or sales>=1e12))
            or not stock or stock<0 or stock%1~=0 or t.snapshots[id] then
            return nil,L("Строка ")..(t.count+1)..L(" — проверьте MARKET, рынок ")..F.market..L(" и числа")
        end
        t.snapshots[id]={at=at,source=a[5],sales=sales,stock=stock,market=a[3]}
        t.count=t.count+1
    end
    return t
end
function F.marketText(r,data)
    local items=F.targets(r)
    local out={L("Рынок ")..F.market..L(" — продажи/сутки (оценка) — выставлено")}
    for _,id in ipairs(F.ids(items)) do
        local x=data and data[id]
        out[#out+1]=items[id].." — "..(x and x.sales or L("нет данных")).." — "..(x and x.stock or L("нет данных"))
        if x then out[#out+1]="  "..date("%d.%m.%Y %H:%M",x.at).." — "..x.source end
    end
    return table.concat(out,"\n")
end
function F.parse(text)
    text=text:gsub("^\239\187\191","")
    if text:match("^MARKET\t") then return snapshot(text) end
    if text:find("%S") and not text:find("[\t,]") then return listImport(text) end
    local append=text:match("^%s*MOB\t") or text:match("^%s*DROP\t")
    local unresolved={}
    local lineNo,r,prices,names,count=0,nil,{},{},0
    if append then r=F.copy(F.route()) end
    local ok,err=pcall(function()
        local batch={}
        for line in text:gmatch("[^\r\n]+") do
            lineNo=lineNo+1
            if not line:find("\t") and line:find(",") then
                local b=csv(line)
                if #b==6 and b[1]~="Цена" and b[1]~="Price" and b[6]~="" then
                    local id=number(b[6])
                    if batch[b[2]]==nil then batch[b[2]]=id
                    elseif batch[b[2]]~=id then batch[b[2]]=false end
                end
            end
        end
        lineNo=0
        for line in (text:gsub("^\239\187\191",""):gsub("\r","").."\n"):gmatch("(.-)\n") do
            lineNo=lineNo+1
            if line:find("%S") then
                local a={}
                for x in (line.."\t"):gmatch("(.-)\t") do a[#a+1]=x end
                local k=a[1]
                if k=="ROUTE" then
                    assert(not r and count==0 and a[2] and a[2]~="",L("Нужно название одного маршрута"))
                    r=route(a[2],a[3] or GetRealZoneText(),{})
                    r.note=a[4] or ""
                elseif k=="MOB" and r then
                    local id=number(a[2])
                    assert(a[3] and a[3]~="" and (append or not r.mobs[id]),L("Нужно имя или повтор NPC"))
                    r.mobs[id]=r.mobs[id] or mob(a[3])
                    r.mobs[id].name=a[3]
                elseif k=="DROP" and r then
                    local m=assert(r.mobs[number(a[2])],L("Сначала укажите MOB"))
                    local id=number(a[3])
                    assert(a[4] and a[4]~="",L("Нужно название"))
                    names[id]=a[4]
                    m.items[id]=m.items[id] or {}
                    if a[5] and a[5]~="" then
                        local p=tonumber((a[5]:gsub(",",".")))
                        assert(p and p>=0 and p<=100,L("Шанс от 0 до 100"))
                        local t=ref(a[6] or "-",a[7] or L("импорт"),p,tonumber(a[8]))
                        t.date=a[9] or date("%Y-%m-%d")
                        local duplicate=false
                        for _,old in ipairs(m.items[id]) do
                            if old.p==t.p and old.url==t.url and old.kind==t.kind and old.n==t.n and old.date==t.date then duplicate=true end
                        end
                        if not duplicate then table.insert(m.items[id],t) end
                    end
                else
                    assert(not r,L("Ожидается MOB или DROP"))
                    local b=csv(line)
                    local own=(b[4] or ""):match("^%s*(.-)%s*$")
                    if b[1]~="Цена" and b[1]~="Price" and (k=="PRICE" or own=="" or own=="0" or own=="Нет" or own:lower()=="false" or own:lower()=="no") then
                        local id,v,q
                        if k=="PRICE" then
                            id,v=number(a[2]),number(a[3])
                            if a[4] and a[4]~="" then names[id]=a[4] end
                        else
                            assert(#b==5 or #b==6,L("Нужны 5 полей CSV или PRICE с табуляцией"))
                            v,q=number(b[1]),tonumber(b[5])
                            assert(b[2] and b[2]~="",L("Нужно название предмета"))
                            if b[6] and b[6]~="" then
                                id=number(b[6])
                                names[id]=b[2]
                            else
                                local reason
                                id,reason=known(b[2],batch)
                                if id then names[id]=b[2] end
                                if not id then
                                    unresolved[#unresolved+1]={line=lineNo,name=b[2],reason=reason,raw=line:gsub(",$","")}
                                end
                            end
                            assert(q and q>=0,L("Проверьте количество"))
                        end
                        if id and (not prices[id] or prices[id].value>v) then prices[id]=F.price(id,v,k=="PRICE" and L("вручную") or "CSV",nil,q) end
                        count=count+1
                    end
                end
            end
        end
        assert((r and next(r.mobs)) or count>0,L("Нет данных"))
    end)
    if not ok then return nil,L("Строка ")..lineNo.." — "..tostring(err):gsub("^.-:%d+: ","") end
    local result={route=r,prices=prices,names=names,unresolved=unresolved,count=count}
    if not r and not next(prices) then return nil,L("Нет совпадений — укажите ID"),result end
    return result
end
function F.apply(t)
    if F.invalidate then F.invalidate() end
    if t.snapshots then
        local data=F.db.snapshots[F.market] or {}
        for id,x in pairs(t.snapshots) do
            if not data[id] or x.at>=data[id].at then data[id]=x end
        end
        F.db.snapshots[F.market]=data
        return
    end
    if t.shopping then F.c.shopping=F.copy(t.shopping) end
    if t.route then
        local i=#F.db.routes+1
        for j,r in ipairs(F.db.routes) do if r.name==t.route.name then i=j end end
        F.db.routes[i]=t.route
        F.c.index=i
    end
    for k,v in pairs(t.prices) do F.prices[k]=v end
    for k,v in pairs(t.names) do F.db.names[k]=v end
end
function F.export(r)
    local out={table.concat({"ROUTE",r.name,r.zone,r.note},"\t")}
    for _,id in ipairs(F.ids(r.mobs)) do
        local m=r.mobs[id]
        out[#out+1]="MOB\t"..id.."\t"..m.name
        for _,item in ipairs(F.ids(m.items)) do
            local line=table.concat({"DROP",id,item,F.db.names[item] or item},"\t")
            local refs=m.items[item]
            if #refs==0 then out[#out+1]=line end
            for _,x in ipairs(refs) do out[#out+1]=table.concat({line,x.p,x.url,x.kind,x.n or "",x.date},"\t") end
        end
    end
    return table.concat(out,"\n")
end
function F.start(free)
    if F.c.live then return end
    local zone=GetRealZoneText and GetRealZoneText() or F.route().zone
    local plan=free and route(zone,zone,{}) or F.copy(F.route())
    F.c.live={free=free,zone=zone,log={},classified=true,skins=0,route=plan,market=F.market,char=F.char,start=time(),active=0,prices=F.copy(F.prices),kills=0,group=0,dead={},seen={},items={},stats={},coins=0}
end
function F.startTest()
    if F.c.live then return end
    F.c.free=false
    F.start(false)
    local s=F.c.live
    for id,p in pairs(s.prices) do
        if p.source~="CSV" and p.source~="вручную" and p.source~="manual" then s.prices[id]=nil end
    end
    s.limit=900
    s.fresh=0
    s.targets=F.targets(s.route)
    for id in pairs(s.targets) do
        local p=F.quote(id)
        s.prices[id]=p or s.prices[id]
        if p then s.fresh=s.fresh+1 end
    end
end
function F.routeTotals(s)
    local totals={route=0,other=0,unknown=0}
    local counts={}
    for _,e in ipairs(s.log or {}) do
        local k=e.origin or "unknown"
        totals[k]=totals[k]+e.cash
        for id,q in pairs(e.qty) do
            local t=counts[id] or {route=0,other=0,unknown=0}
            t[k]=t[k]+q
            counts[id]=t
        end
    end
    for id,t in pairs(counts) do
        local route=F.value(s,id,t.route)
        local both=F.value(s,id,t.route+t.other)
        totals.route=totals.route+route
        totals.other=totals.other+both-route
    end
    return totals.route,totals.other,F.total(s)-totals.route-totals.other
end
function F.comparison()
    local rows,legacy={},0
    for _,s in ipairs(F.c.history) do
        if s.market==F.market and s.active>0 and not s.free then
            if s.classified then
                local value,other,unknown=F.routeTotals(s)
                rows[#rows+1]={s=s,h=math.floor(value*3600/s.active),other=other,unknown=unknown}
            else
                legacy=legacy+1
            end
        end
    end
    table.sort(rows,function(a,b) return a.h>b.h end)
    local out={L("Оценка з/ч — ")..F.market..L(" — по сессиям")}
    for _,row in ipairs(rows) do
        local s=row.s
        out[#out+1]=F.gold(row.h)..L(" з/ч — ")..s.route.name.." — "..F.duration(s.active)..((s.limit or s.active<=900) and L(" — маленькая выборка") or "")
        out[#out+1]=L("Вне рейтинга за сессию — стороннее ")..F.gold(row.other)..L(" з — неизвестно ")..F.gold(row.unknown)..L(" з")
        out[#out+1]=date("%d.%m %H:%M",s.start)..L(" — убито ")..s.kills..L(" — обысков ")..F.searched(s)..L(" — свежеваний ")..(s.skins or 0)
    end
    if #rows==0 then out[#out+1]=L("Нет маршрутов для сравнения") end
    if legacy>0 then out[#out+1]=L("В истории без разбивки по источникам — ")..legacy end
    return table.concat(out,"\n")
end
function F.tick(dt)
    local s=F.c.live
    if not s or s.paused then return end
    s.active=s.active+dt
    if s.limit and s.active>=s.limit then
        s.active=s.limit
        return F.stop()
    end
end
function F.stop()
    local s=F.c.live
    if s then
        if F.flush then F.flush() end
        s.finish=time()
        s.dead,s.seen=nil,nil
        table.insert(F.c.history,1,s)
        F.c.live=nil
        if F.invalidate then F.invalidate() end
    end
    return s
end
local function stat(s,id)
    s.stats[id]=s.stats[id] or {kills=0,n=0,items={}}
    return s.stats[id]
end
function F.kill(g,id,mine)
    local s=F.c.live
    if not s or s.paused or s.dead[g]~=nil then return end
    s.dead[g]=mine and id or 0
    if not mine then s.group=s.group+1 return end
    s.kills=s.kills+1
    local m=stat(s,id)
    m.kills=m.kills+1
end
function F.origin(s,id,zone)
    if zone and zone~="" and s.route.zone~="" and zone~=s.route.zone then return "other" end
    if not id or id<=0 or not zone or zone=="" then return "unknown" end
    return s.route.mobs[id] and "route" or "other"
end
function F.loot(g,rows,coins,skin,w)
    local s=w and w.session or F.c.live
    if not s or (not w and s.paused) then return end
    local id=g and (w and w.dead or s.dead)[g]
    local seen=w and w.seen or s.seen
    local zone=w and w.zone or (GetRealZoneText and GetRealZoneText() or s.zone)
    local m
    if id and id>0 and not skin then
        m=stat(s,id)
        if not seen[g] then seen[g]={} m.n=m.n+1 end
    end
    if skin and next(rows) then s.skins=(s.skins or 0)+1 end
    if s.log and (next(rows) or coins>0) then
        local event={npc=id,skinned=skin,at=s.active,cash=coins,qty={},origin=F.origin(s,id,zone)}
        for i,x in pairs(rows) do event.qty[i]=x.qty end
        s.log[#s.log+1]=event
    end
    s.coins=s.coins+coins
    for i,x in pairs(rows) do
        if F.quote and (not s.prices[i] or (s.limit and not s.items[i] and not (s.targets and s.targets[i]))) then
            local p=F.quote(i,x.link)
            if p then
                s.prices[i]=p
                if not s.limit then F.prices[i]=p end
            end
        end
        local a=s.items[i] or {qty=0,unknown=0,npc=x.npc or 0,safe=x.safe,name=x.name}
        s.items[i]=a
        a.qty=a.qty+x.qty
        if x.pending then
            a.pending=true
        else
            a.safe=x.safe
            a.npc=x.npc or 0
            a.pending=nil
        end
        s.last=x.name.." ×"..x.qty
        s.recent=s.recent or {}
        table.insert(s.recent,1,{id=i,qty=x.qty})
        s.recent[4]=nil
        if skin then
            a.skin=(a.skin or 0)+x.qty
        elseif m then
            local v=m.items[i] or {hits=0,qty=0}
            m.items[i]=v
            if not seen[g][i] then v.hits=v.hits+1 seen[g][i]=true end
            v.qty=v.qty+x.qty
        else a.unknown=a.unknown+x.qty end
    end
end
function F.value(s,i,q)
    local a,p=s.items[i],s.prices[i]
    if a and a.safe and p and (not s.log or p.value*0.95>a.npc) then return math.floor(p.value*q*95/100),L("Аукцион") end
    if a and a.npc>0 then return a.npc*q,"NPC" end
    return 0,L("Без цены")
end
function F.total(s)
    local ah,npc,missing=0,0,0
    for i,a in pairs(s.items) do
        local v,k=F.value(s,i,a.qty)
        if k==L("Аукцион") then ah=ah+v elseif k=="NPC" then npc=npc+v else missing=missing+a.qty end
    end
    local total=s.coins+ah+npc
    return total,s.active>0 and math.floor(total*3600/s.active) or nil,ah,npc,missing
end
function F.gold(v) return v and string.format("%.4f",v/10000) or "—" end
function F.duration(v) return string.format("%02d:%02d:%02d",math.floor(v/3600),math.floor(v/60)%60,math.floor(v)%60) end
function F.age(p)
    if not p then return "—" end
    if p.source=="CSV" or p.source=="вручную" or p.source=="manual" then
        return p.source.." — "..date("%d.%m.%Y %H:%M",p.added)
    end
    return (p.scan and L("скан ") or L("импорт "))..math.floor((time()-(p.scan or p.added))/60)..L(" мин")
end
function F.rate(s,minutes)
    if not s.log or s.active<=0 then return nil end
    local len=minutes*60
    local cash,items=0,{}
    for k=#s.log,1,-1 do
        local e=s.log[k]
        if e.at<s.active-len then break end
        cash=cash+e.cash
        for id,q in pairs(e.qty) do items[id]=(items[id] or 0)+q end
    end
    for id,q in pairs(items) do cash=cash+F.value(s,id,q) end
    return math.floor(cash*3600/math.min(len,s.active))
end
function F.searched(s)
    local n=0
    for _,m in pairs(s.stats) do n=n+m.n end
    return n
end
function F.trend(s)
    return L("5 / 15 / 30 мин — ")..F.gold(F.rate(s,5)).." / "..F.gold(F.rate(s,15)).." / "..F.gold(F.rate(s,30))
end
function F.details(s)
    local skins,best,top,unknown=0,0,"—",0
    local total=F.total(s)
    for i,a in pairs(s.items) do
        local value=F.value(s,i,a.qty)
        if a.skin then skins=skins+F.value(s,i,a.skin) end
        unknown=unknown+F.value(s,i,a.unknown)
        if value>best then top,best=a.name,value end
    end
    local function part(x)
        return F.gold(x)..L(" з")..(total>0 and string.format(" (%.1f%%)",100*x/total) or "")
    end
    local split=""
    if s.classified and not s.free then
        local route,other,unclear=F.routeTotals(s)
        split=L("Маршрут ")..F.gold(route)..L(" з — стороннее ")..F.gold(other)..L(" з — не определено ")..F.gold(unclear)..L(" з\n")
    end
    return split..L("Свежеваний ")..(s.skins or 0).." — "..part(skins)..L(" — с трупов ")..part(total-s.coins-skins-unknown)
        ..L("\nМонеты ")..part(s.coins)..L(" — источник неизвестен ")..part(unknown)
        ..L("\nСамый ценный лут — ")..top.." ("..F.gold(best)..L(" з)"),top,best
end
function F.saveRoute(s)
    local r=route(s.route.name.." · "..date("%d.%m %H:%M:%S",s.start),s.zone or s.route.zone,{})
    for id,m in pairs(s.stats) do
        if m.kills>0 then
            local n=s.route.mobs[id]
            local x=mob(n and n.name or "NPC "..id)
            for i in pairs(m.items) do x.items[i]={} end
            r.mobs[id]=x
        end
    end
    return r
end
function F.summary(s)
    local t,h,a,n,u=F.total(s)
    return (s.limit and L("Тест 15 минут — маленькая выборка — цен из кэша на старте ")..s.fresh.."\n" or "")..s.route.name.." — "..s.char.." — "..s.market.." — "..date("%d.%m %H:%M",s.start)..L("\nАктивно ")..F.duration(s.active)..L(" / всего ")..F.duration((s.finish or time())-s.start)..L(" — Убийств ")..s.kills..L(" — Группа/спорные ")..s.group..L("\nМонеты ")..F.gold(s.coins).." — NPC "..F.gold(n)..L(" — Аукцион −5% ")..F.gold(a)..L(" — Без цены ")..u..L(" шт.\nОценка ")..F.gold(t)..L(" з — ")..F.gold(h)..L(" з/ч")..(s.repriced and L(" — Переоценка ")..date("%d.%m %H:%M",s.repriced) or "")
end
function F.cover(m)
    if m.kills==0 then return "—" end
    return string.format("%.2f%%",100*m.n/m.kills)
end
function F.report(s)
    local out={F.summary(s),F.trend(s),F.details(s),L("Активно_с\tВсего_с\tNPC\tМоб\tУбито\tОбысков\tID\tПредмет\tШт\tС дропом\tФакт_%\tШт/100\tСправка_%\tМедь/шт_AH\tИсточник цены\tВозраст\tКанал\tОценка_медь\tВсего обысков\tВсего с дропом\tВсего шт\tОбщий_%\tВсего_шт/100\tИмпорт_Unix\tСкан_Unix\tОхват_обысков\tВыборка")}
    local function row(id,m,i,x,refs)
        local p=s.prices[i]
        local a=s.items[i]
        local npc=s.route.mobs[id]
        local v,kind=F.value(s,i,x.qty)
        local refp={}
        for _,r in ipairs(refs or {}) do refp[#refp+1]=r.p.." ("..r.kind..", n="..(r.n or "?")..")" end
        local function rate(h,n) return n>0 and string.format("%.2f",100*h/n) or "—" end
        local n,h,q=0,0,0
        local function add(y)
            local z=y.stats[id]
            if z and y.market==s.market then
                n=n+z.n
                if z.items[i] then h=h+z.items[i].hits q=q+z.items[i].qty end
            end
        end
        for _,y in ipairs(F.c.history) do add(y) end
        if F.c.live then add(F.c.live) end
        out[#out+1]=table.concat({math.floor(s.active),(s.finish or time())-s.start,id,npc and npc.name or (id==0 and L("Источник неизвестен") or id==-1 and L("Снятие шкур") or "NPC "..id),m.kills,m.n,i,a and a.name or F.db.names[i] or "—",x.qty,id==0 and "—" or x.hits,rate(x.hits,m.n),rate(x.qty,m.n),table.concat(refp," / "),p and p.value or "—",p and p.source or "—",F.age(p),kind,v,n,h,q,rate(h,n),rate(q,n),p and p.added or "-",p and p.scan or "-",F.cover(m),m.n<10 and L("мало данных") or L("наблюдения")},"\t")
    end
    local ids=F.copy(s.stats)
    if not s.free then
        for id in pairs(s.route.mobs) do ids[id]=ids[id] or {kills=0,n=0,items={}} end
    end
    for _,id in ipairs(F.ids(ids)) do
        local m=ids[id]
        local plan=s.route.mobs[id] and s.route.mobs[id].items or {}
        for i in pairs(plan) do m.items[i]=m.items[i] or {hits=0,qty=0} end
        if not next(m.items) then m.items[0]={hits=0,qty=0} end
        for _,i in ipairs(F.ids(m.items)) do row(id,m,i,m.items[i],plan[i]) end
    end
    for i,a in pairs(s.items) do if a.unknown>0 then row(0,{kills=0,n=0},i,{qty=a.unknown,hits=0}) end end
    for i,a in pairs(s.items) do if a.skin then row(-1,{kills=0,n=0},i,{qty=a.skin,hits=0}) end end
    return table.concat(out,"\n")
end
