local _,F=...
local L=F.L or function(s) return s end
local fields={
    {"name",L("Моб"),165},{"level",L("Ур."),54},{"zone",L("Зона"),121},{"item",L("Предмет"),162},
    {"chance",L("Шанс"),61},{"price",L("Цена, з"),74},{"gold",L("з/100"),73},{"hour",L("з/ч"),68},
    {"sales",L("Шт./сут"),75},{"confidence",L("Данные"),93},{"points",L("Точки"),62}
}
local filters={
    {"level",L("Мой уровень")},{"localOnly",L("Моя зона")},{"outdoor",L("Открытый мир")},{"normal",L("Без элиты")},
    {"forever",L("Только Forever")},{"classic","Classic"},{"strong",L("Надёжные")},{"skin",L("Шкуры")},{"fav",L("Избранное")}
}
local function gold(c)
    if not c then return "—" end
    return string.format(c>0 and c<100 and "%.4f" or "%.2f",c/10000)
end
local function pct(p) return p and string.format("%.1f%%",p*100) or "—" end
local function grade(x)
    if x.kind~="Forever" then return x.kind=="Classic" and "Classic" or L("1 отчёт") end
    return x.confidence==3 and L("Надёжно") or L("Базовая")
end
local function title(row)
    local n=F.npcs[row.id]
    return row.name.."  /  "..row.zone.."  /  "..n[3].."-"..n[4]..(n[5]>0 and L(" элита") or "").."  /  ID "..row.id
end
function F.card(row)
    local x,a=row.main,row.personal
    local p=x.price
    local lines={title(row)}
    local sample=x.hits and (" ("..x.hits.."/"..x.n..")") or ""
    local single=x.kind==L("Один отчёт") and L(" от 15.12.2026") or ""
    if x.kind=="Forever" then sample=sample..L("  /  доступно ")..x.l..L(" из ")..x.k end
    lines[2]=row.item.."  /  "..x.kind..single..sample.."  /  "..pct(x.chance)..string.format(L("  /  %.2f шт. при выпадении  /  в среднем 1 раз за %.1f убийств"),x.count/x.chance,1/x.chance)
    local age=p.age and (p.age..L(" дн.")) or L("возраст неизвестен")
    local trade=p.raw and (p.source.." "..gold(p.raw)..L(" з, ")..age) or L("Нет цены аукциона")
    lines[3]=trade.."  /  NPC "..gold(p.vendor)..L(" з  /  ")..(p.warning or (p.median and (L("медиана ")..gold(p.median)..L(" з")) or L("нет медианы")))..L("  /  лотов ")..(p.stock or "—")..L("  /  запас ")..(p.hours and string.format(L("%.1f ч"),p.hours) or L("нет данных"))
    lines[4]=L("За 100 убийств: аукцион −5% ")..gold(row.ah*100)..L(" з, торговец ")..gold(row.npc*100)..L(" з. Отдельно за 100 свежеваний: ")..gold(row.skin*100)..L(" з.")
    if a then
        local v=a.items[x.item] or {hits=0,qty=0}
        lines[5]=string.format(L("Лично: %d убийств, %d обысков (%s), %d находок, %d шт.  /  шанс при обыске %s  /  %.1f убийств/ч"),a.kills,a.n,pct(a.n/a.kills),v.hits,v.qty,pct(a.n>0 and v.hits/a.n),a.speed)
        local trend={}
        for _,r in ipairs(a.trend) do trend[#trend+1]=gold((r.value+r.skin)*3600/r.seconds) end
        lines[6]=L("Факт: ")..gold(a.money*100/a.kills)..L(" з/100, ")..gold(a.money*3600/a.seconds)..L(" з/ч, в т.ч. шкуры ")..gold(a.skin*3600/a.seconds)..L(" з/ч. Последние з/ч: ")..table.concat(trend," / ")
        lines[7]=string.format(L("Прогноз: %.1f шт./ч, %s з/ч без шкур. Оценка по вашей скорости, продажи не гарантированы."),x.count*a.speed,gold(row.hour))
    else
        lines[5]=L("Личных замеров нет. Запустите тест на 15 минут для прогноза в золоте за час.")
    end
    if row.warning then lines[8]=L("! Подозрительные цены ограничены медианой или ценой торговца.") end
    return lines
end
function F.makeBoard(panel,button,label,menu,apply)
    local b=panel("guide",1040,616,0,0)
    b:Hide()
    local opt=F.c.guide
    local header=label(b,16,12,960)
    local status=label(b,16,555,1000)
    local pageLabel=label(b,384,361,320)
    pageLabel:SetJustifyH("CENTER")
    local rows,controls,boxes,headers,details={},{},{},{},{}
    local list,selected,page={},nil,1
    local token=0
    local pageSize=8
    local function back() b:Hide() menu:Show() end
    button(b,991,6,36,"×",back)
    local function render()
        local pages=math.max(1,math.ceil(#list/pageSize))
        page=math.max(1,math.min(page,pages))
        pageLabel:SetText(page.." / "..pages..L("     Найдено: ")..#list)
        for j,h in ipairs(headers) do
            local field=fields[j]
            h:SetText(field[2]..(field[1]==opt.sort and (opt.asc and " +" or " -") or ""))
        end
        for j,bar in ipairs(rows) do
            local r=list[(page-1)*pageSize+j]
            bar.data=r
            bar:SetShown(r~=nil)
            if r then
                local n=F.npcs[r.id]
                local values={r.name,n[3].."-"..n[4],r.zone,r.item,pct(r.chance),gold(r.price)..(r.warning and "!" or ""),gold(r.gold),gold(r.hour),r.sales or "—",grade(r.main),r.points}
                bar.bg:SetColorTexture(.21,.41,.38,r==selected and .82 or j%2==0 and .21 or .07)
                for k,v in ipairs(values) do bar.cells[k]:SetText(tostring(v)) end
            end
        end
        local lines=selected and F.card(selected) or {L("Нет совпадений. Измените фильтры или обновите цены.")}
        for j,l in ipairs(details) do l:SetText(lines[j] or "") end
    end
    local function sort()
        F.sortRows(list,opt.sort,opt.asc)
        page=1
        selected=list[1]
        render()
    end
    local generation
    local function scan()
        token=token+1
        local ticket=token
        generation=F.generation
        local level=UnitLevel("player")
        local zone=GetRealZoneText()
        header:SetText(L("Что фармить    /    ")..UnitClass("player").." "..level.."    /    "..zone..L("    /    база ")..date("%d.%m.%Y",F.built))
        for j,v in ipairs(filters) do controls[j]:SetText((opt[v[1]] and "+ " or "")..v[2]) end
        local ids=F.ids(F.npcs)
        local personal=F.personal()
        list={}
        selected=nil
        render()
        local index,found=1,{}
        local function batch()
            if token~=ticket or not b:IsShown() then return end
            local start=debugprofilestop and debugprofilestop()
            for step=1,80 do
                local id=ids[index]
                if not id then break end
                index=index+1
                if F.eligible(id,opt,level,zone) then
                    local r=F.evaluate(id,opt,personal)
                    if r then found[#found+1]=r end
                end
                if start and debugprofilestop()-start>2 then break end
            end
            if index<=#ids then
                status:SetText(L("Расчёт ")..(index-1).." / "..#ids)
                C_Timer.After(.01,batch)
            else
                list=found
                sort()
                status:SetText(L("Цены за штуку. Оборот и запас для основного предмета. Нажмите заголовок для сортировки."))
            end
        end
        batch()
    end
    for j,f in ipairs(filters) do
        local key=f[1]
        controls[j]=button(b,14+(j-1)*113,38,110,f[2],function()
            opt[key]=not opt[key]
            if key=="forever" then opt.classic=false elseif key=="classic" then opt.forever=false end
            scan()
        end)
    end
    for j,f in ipairs({{"min",L("Мин. з/100")},{"sales",L("Мин. шт./сутки")},{"hours",L("Макс. запас, ч")}}) do
        local x=18+(j-1)*220
        label(b,x,76,125):SetText(f[2])
        local field=CreateFrame("EditBox",nil,b,"InputBoxTemplate")
        field:SetSize(72,23)
        field:SetPoint("TOPLEFT",x+125,-69)
        field:SetAutoFocus(false)
        field:SetMaxLetters(9)
        field:SetText(opt[f[1]] and tostring(opt[f[1]]) or "")
        field:SetScript("OnEscapePressed",function() field:ClearFocus() end)
        boxes[f[1]]=field
    end
    local function limits()
        local values={}
        for key,box in pairs(boxes) do
            local text=box:GetText()
            local n=tonumber((text:gsub(",",".")))
            if text~="" and (not n or n<0 or n>=1e9) then return status:SetText(L("Нужны неотрицательные числа или пустые поля.")) end
            values[key]=n
            box:ClearFocus()
        end
        for key in pairs(boxes) do opt[key]=values[key] end
        scan()
    end
    for _,box in pairs(boxes) do box:SetScript("OnEnterPressed",limits) end
    button(b,685,69,106,L("Применить"),limits)
    button(b,795,69,114,L("Сбросить"),function()
        for key in pairs(opt) do opt[key]=nil end
        opt.level,opt.normal,opt.outdoor,opt.sort=true,true,true,"gold"
        for _,box in pairs(boxes) do box:SetText("") end
        scan()
    end)
    button(b,913,69,112,L("Обновить"),function() F.invalidate() scan() end)
    local left=14
    for j,f in ipairs(fields) do
        local key=f[1]
        headers[j]=button(b,left,100,f[3]-1,f[2],function()
            if opt.sort==key then opt.asc=not opt.asc else opt.asc=key=="name" or key=="zone" or key=="item" or key=="level" end
            opt.sort=key
            sort()
        end)
        left=left+f[3]
    end
    for j=1,pageSize do
        local bar=CreateFrame("Button",nil,b)
        bar:SetSize(1008,27)
        bar:SetPoint("TOPLEFT",14,-126-(j-1)*28)
        bar.bg=bar:CreateTexture(nil,"BACKGROUND")
        bar.bg:SetAllPoints()
        bar.cells={}
        local x=4
        for k,f in ipairs(fields) do
            local cell=label(bar,x,7,f[3]-7)
            cell:SetFontObject(GameFontHighlightSmall)
            if k==7 then cell:SetTextColor(1,.83,.4) end
            bar.cells[k]=cell
            x=x+f[3]
        end
        bar:SetScript("OnClick",function() selected=bar.data render() end)
        bar:SetScript("OnEnter",function()
            local r=bar.data
            if not r then return end
            GameTooltip:SetOwner(bar,"ANCHOR_CURSOR")
            GameTooltip:AddLine(title(r))
            GameTooltip:AddLine(F.npcs[r.id][2],1,1,1)
            GameTooltip:AddLine(r.item.."  /  "..r.main.kind,1,.84,.42)
            for k,v in ipairs(r.items) do
                if k>16 then break end
                GameTooltip:AddLine((v.skin and L("Шкура: ") or "")..F.itemName(v.item).."  "..pct(v.chance).."  "..v.kind..(v.price.warning and " !" or ""),1,1,1)
            end
            GameTooltip:Show()
        end)
        bar:SetScript("OnLeave",function() GameTooltip:Hide() end)
        rows[j]=bar
    end
    button(b,14,355,96,L("Назад"),function() if page>1 then page=page-1 selected=list[(page-1)*pageSize+1] render() end end)
    button(b,928,355,96,L("Дальше"),function() if page*pageSize<#list then page=page+1 selected=list[(page-1)*pageSize+1] render() end end)
    for i=1,8 do
        details[i]=label(b,18,368+20*i,1005)
        if i>1 and i<8 then details[i]:SetTextColor(.88,.9,.93) end
    end
    for j,name in ipairs({L("Выбрать маршрут"),L("Показать на карте"),L("Тест 15 минут"),L("Список Auctionator"),L("В избранное")}) do
        local action=j
        button(b,14+203*(j-1),581,198,name,function()
            local r=selected
            if not r then return end
            if action==2 then
                local ok,msg=F.navigate(r.id,panel,button,label)
                if ok then b:Hide() else status:SetText(msg) end
            elseif action==5 then
                local fav=F.c.favorites
                fav[r.id]=not fav[r.id] or nil
                if opt.fav then scan() else status:SetText(fav[r.id] and L("Добавлено в избранное") or L("Удалено из избранного")) end
            elseif action==4 then
                b:Hide()
                apply(action,r)
            elseif F.pick(r) then
                b:Hide()
                F.refresh()
                apply(action,r)
            else status:SetText(L("Сначала завершите текущую сессию.")) end
        end)
    end
    local lastLevel,lastZone,elapsed=nil,nil,0
    b:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+(dt or 0)
        if elapsed>=1 then
            elapsed=0
            local level,zone=UnitLevel("player"),GetRealZoneText()
            if lastLevel and (level~=lastLevel or zone~=lastZone) then generation=-1 end
            lastLevel,lastZone=level,zone
        end
        if generation~=F.generation then scan() end
    end)
    return function()
        menu:Hide()
        b:SetScale(math.min(1,(UIParent:GetWidth()-20)/1040,(UIParent:GetHeight()-20)/616))
        b:RestorePosition()
        b:Show()
        scan()
    end
end
