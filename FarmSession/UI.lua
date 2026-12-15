local _,F=...
local L=F.L or function(s) return s end
local function panel(key,w,h,x,y)
    local c=F.c
    c.positions=c.positions or {}
    local p=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    p:SetSize(w,h)
    p:SetPoint("CENTER",x,y)
    p:SetFrameStrata("DIALOG")
    p:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    p:SetBackdropColor(.035,.058,.075,.96)
    p:SetBackdropBorderColor(.49,.39,.2)
    p:SetMovable(true)
    p:SetClampedToScreen(true)
    p:EnableMouse(true)
    p:RegisterForDrag("LeftButton")
    p:SetScript("OnDragStart",p.StartMoving)
    local function bounds()
        local scale=UIParent:GetEffectiveScale()/p:GetEffectiveScale()
        return UIParent:GetWidth()*scale,UIParent:GetHeight()*scale
    end
    function p:RestorePosition()
        local pos=c.positions[key]
        if not pos then
            return
        end
        local width,height=bounds()
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT",UIParent,"TOPLEFT",pos.x*width,pos.y*height)
    end
    p:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        local left,top=self:GetLeft(),self:GetTop()
        if left and top then
            local width,height=bounds()
            c.positions[key]={x=left/width,y=top/height-1}
            self:RestorePosition()
        end
    end)
    p:RestorePosition()
    return p
end
local function button(p,x,y,w,label,fn)
    local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
    b:SetSize(w,24)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetText(label)
    b:SetScript("OnClick",fn)
    return b
end
local function label(p,x,y,w)
    local l=p:CreateFontString(nil,"OVERLAY","GameFontNormal")
    l:SetPoint("TOPLEFT",x,-y)
    l:SetWidth(w)
    if l.SetWordWrap then l:SetWordWrap(false) end
    l:SetJustifyH("LEFT")
    return l
end
local function minimapButton(c,toggle,menu)
    if not Minimap then return end
    local b=CreateFrame("Button","FarmSessionMinimapButton",Minimap)
    b:SetSize(31,31)
    b:SetFrameLevel(Minimap:GetFrameLevel()+8)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local border=b:CreateTexture(nil,"OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(50,50)
    border:SetPoint("TOPLEFT")
    local bg=b:CreateTexture(nil,"BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(24,24)
    bg:SetPoint("CENTER",0,1)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    icon:SetSize(18,18)
    icon:SetPoint("CENTER",0,1)
    local function place()
        local a=c.mapAngle or math.rad(215)
        local x,y=math.cos(a),math.sin(a)
        if GetMinimapShape and GetMinimapShape()=="SQUARE" then
            local d=math.max(math.abs(x),math.abs(y))
            x,y=x/d,y/d
        end
        b:ClearAllPoints()
        b:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+5),y*(Minimap:GetHeight()/2+5))
    end
    b:SetScript("OnDragStart",function()
        GameTooltip:Hide()
        b:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local mx,my=Minimap:GetCenter()
            local scale=Minimap:GetEffectiveScale()
            if mx and my then
                c.mapAngle=math.atan2(y/scale-my,x/scale-mx)
                place()
            end
        end)
    end)
    b:SetScript("OnDragStop",function() b:SetScript("OnUpdate",nil) end)
    b:SetScript("OnClick",function(_,key)
        if key=="RightButton" then menu() else toggle() end
    end)
    b:SetScript("OnEnter",function()
        GameTooltip:SetOwner(b,"ANCHOR_LEFT")
        GameTooltip:AddLine("FarmSession")
        if c.live then
            GameTooltip:AddLine((c.live.paused and L("Пауза ") or L("Фарм "))..F.duration(c.live.active))
        end
        GameTooltip:AddLine(L("ЛКМ — показать или скрыть счётчик"),1,1,1)
        GameTooltip:AddLine(L("ПКМ — меню"),1,1,1)
        GameTooltip:AddLine(L("Перетащите значок вдоль края карты"),1,1,1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    Minimap:HookScript("OnSizeChanged",place)
    place()
end
local function money(v)
    local g,s,m=math.floor(v/10000),math.floor(v/100)%100,v%100
    if g>0 then return string.format(L("%dз %02dс %02dм"),g,s,m) end
    if s>0 then return string.format(L("%dс %02dм"),s,m) end
    return m..L("м")
end
local function rate(v)
    if not v then return "-" end
    return (string.format("%.2f",v/10000):gsub("%.",","))
end
local function clockText(v)
    local text=F.duration(v)
    if v<3600 then return text:sub(4) end
    return text
end
local function caption(parent,x,y,w,align)
    local l=label(parent,x,y,w)
    l:SetJustifyH(align or "LEFT")
    l:SetTextColor(.76,.81,.86)
    return l
end
local function fit(l,text,font)
    l:SetFontObject(font or GameFontNormal)
    l:SetText(text)
    if l:IsTruncated() then l:SetFontObject(GameFontNormalSmall) end
end
local function separator(parent,y)
    local line=parent:CreateTexture(nil,"BACKGROUND")
    if line then
        line:SetColorTexture(.73,.58,.29,.45)
        line:SetSize(350,1)
        line:SetPoint("TOPLEFT",12,-y)
        return line
    end
end
function F.ui()
    local c=F.c
    if c.free==nil then c.free=not c.live or c.live.free==true end
    local hud=panel("hud",374,304,340,150)
    local win=panel("menu",720,486,0,0)
    win:Hide()
    local title=label(hud,12,10,144)
    local bare=false
    local levels={100,75,50,25,0}
    local function opacity()
        local alpha=levels[c.opacity or 1]/100
        hud:SetBackdropColor(.035,.058,.075,bare and 0 or alpha)
        hud:SetBackdropBorderColor(.49,.39,.2,bare and 0 or 1)
        win:SetBackdropColor(.035,.058,.075,alpha)
    end
    local function opacityButton(parent,x,y)
        local function tip(b)
            GameTooltip:SetOwner(b,"ANCHOR_TOP")
            GameTooltip:AddLine(L("Прозрачность фона: ")..(100-levels[c.opacity or 1]).."%")
            GameTooltip:AddLine(L("Нажмите для смены уровня"),1,1,1)
            GameTooltip:Show()
        end
        local b=button(parent,x,y,32,"%",function(self)
            if parent==hud then c.textOnly=false end
            c.opacity=(c.opacity or 1)%#levels+1
            opacity()
            tip(self)
        end)
        b:SetScript("OnEnter",tip)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        return b
    end
    local percent=opacityButton(hud,265,5)
    opacityButton(win,630,6)
    opacity()
    local body=CreateFrame("Frame",nil,hud)
    body:SetSize(374,304)
    body:SetPoint("TOPLEFT",0,0)
    local function visible(show)
        c.hudHidden=not show
        hud:SetShown(show)
    end
    local function toggle()
        visible(c.hudHidden)
    end
    local footer=CreateFrame("Frame",nil,body)
    footer:SetSize(374,66)
    footer:SetPoint("TOPLEFT",0,-238)
    local fold
    local height=304
    local function resize(h)
        if height==h then return end
        local x,y=hud:GetLeft(),hud:GetTop()
        if x and y then
            hud:ClearAllPoints()
            hud:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x,y)
        end
        height=h
        hud:SetHeight(h)
        hud:RestorePosition()
        body:SetHeight(h)
        footer:ClearAllPoints()
        footer:SetPoint("TOPLEFT",0,66-h)
    end
    local function layout()
        body:SetShown(not c.compact)
        resize(c.compact and 34 or 304)
        fold:SetText(c.compact and "+" or "-")
    end
    local mini=button(hud,161,5,50,L("Мини"),function()
        c.mini=not c.mini
        c.compact=false
        layout()
    end)
    local text=button(hud,213,5,50,L("Текст"),function()
        c.textOnly=not c.textOnly
    end)
    local function hint(b,msg)
        b:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_TOP")
            GameTooltip:AddLine(msg,1,1,1)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    end
    hint(mini,L("Сократить сводку или вернуть все показатели"))
    hint(text,L("Только текст. Наведите мышь, чтобы вернуть кнопки."))
    fold=button(hud,299,5,32,"-",function()
        c.compact=not c.compact
        layout()
    end)
    local close=button(hud,333,5,32,"×",function() visible(false) end)
    layout()
    visible(not c.hudHidden)
    local idle=caption(body,12,39,350)
    local stats=CreateFrame("Frame",nil,body)
    stats:SetSize(374,236)
    stats:SetPoint("TOPLEFT",0,0)
    local lines={separator(stats,33),separator(stats,96),separator(stats,145)}
    local columns={}
    for i,align in ipairs({"LEFT","CENTER","RIGHT"}) do
        local x=12+(i-1)*118
        local name=caption(stats,x,41,114,align)
        local value=caption(stats,x,57,114,align)
        local count=caption(stats,x,79,114,align)
        local source=caption(stats,x,103,114,align)
        local trend=caption(stats,x,124,114,align)
        columns[i]={name=name,value=value,count=count,source=source,trend=trend}
    end
    local recent=caption(stats,12,153,190)
    local missing=caption(stats,205,153,157,"RIGHT")
    missing:SetTextColor(1,.72,.36)
    local drops={}
    for i=1,3 do
        local y=153+i*20
        drops[i]={name=caption(stats,12,y,236),amount=caption(stats,252,y,110,"RIGHT")}
    end
    local head=label(win,14,12,461)
    local status=label(win,14,458,692)
    local scroll=CreateFrame("ScrollFrame",nil,win,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",16,-160)
    scroll:SetSize(656,282)
    local box=CreateFrame("EditBox",nil,scroll)
    box:SetWidth(652)
    box:SetHeight(282)
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetFontObject(ChatFontNormal)
    box:SetScript("OnEscapePressed",function() box:ClearFocus() end)
    box:SetScript("OnCursorChanged",function(_,_,y,_,h)
        local pos=scroll:GetVerticalScroll()
        if -y<pos then scroll:SetVerticalScroll(-y)
        elseif -y+h>pos+282 then scroll:SetVerticalScroll(-y+h-282) end
    end)
    scroll:SetScrollChild(box)
    local selected,idx,preview,raw,shown
    local reportText,copying
    local function show(text,msg,copy)
        shown=nil
        win:Show()
        head:SetText("FarmSession   /   "..(c.free and L("Свободный фарм") or F.route().name))
        box:SetText(text or "")
        box:SetCursorPosition(0)
        scroll:SetVerticalScroll(0)
        status:SetText(msg or "")
        if copy then box:SetFocus() box:HighlightText() else box:ClearFocus() end
    end
    local function route()
        show(F.export(F.route()),L("Для правки нажмите «Проверить» и «Применить»."),true)
        head:SetText(F.route().zone.." — "..F.route().name)
    end
    local function report(s,copy)
        selected=s
        if s then
            reportText=F.report(s)
            local view={F.summary(s),F.trend(s),F.details(s),""}
            for _,id in ipairs(F.ids(s.stats)) do
                local m=s.stats[id]
                local name=s.route.mobs[id] and s.route.mobs[id].name or "NPC "..id
                view[#view+1]=name..L(" — убито ")..m.kills..L(" — обысков ")..m.n.."/"..m.kills.." ("..F.cover(m)..")"..(m.n<10 and L(" — мало данных") or "")
                local keys={}
                for item in pairs(s.route.mobs[id] and s.route.mobs[id].items or {}) do keys[item]=true end
                for item in pairs(m.items) do keys[item]=true end
                for _,item in ipairs(F.ids(keys)) do
                    local x=m.items[item] or {qty=0,hits=0}
                    local rate=m.n>0 and string.format(L("%.1f%% (%d/%d) — %.1f шт./100"),100*x.hits/m.n,x.hits,m.n,100*x.qty/m.n) or L("нет обысков")
                    view[#view+1]="  "..(F.db.names[item] or item).." ×"..x.qty.." — "..rate
                end
            end
            view[#view+1]=""
            for _,id in ipairs(F.ids(s.items)) do
                local a=s.items[id]
                local v,k=F.value(s,id,a.qty)
                view[#view+1]=a.name.." ×"..a.qty.." — "..k.." "..F.gold(v).." — "..F.age(s.prices[id])..(a.unknown>0 and L(" — источник неизвестен ×")..a.unknown or "")
            end
            if s.market==F.market and not s.free then
                view[#view+1]=F.marketText(s.route,F.db.snapshots[F.market])
            end
            if s.repriced then view[#view+1]=L("Цены обновлены вручную") end
            show(copy and reportText or table.concat(view,"\n"),copy and L("Сводка и TSV выделены. Скопируйте текст.") or L("Подробная статистика и справочные шансы доступны в копии отчёта."),copy)
            if F.settling(s) then status:SetText(L("Ждём последние события добычи. Отчёт обновится автоматически.")) end
            shown,copying=s,copy
        else show(L("Нет сессий")) end
    end
    function F.refreshReport(s)
        if shown==s and win:IsShown() then report(s,copying) end
    end
    local function prices(t,names,filter)
        local out={L("ID\tПредмет\tМедь\tИсточник\tВозраст\tДоступно\tРынок")}
        for _,i in ipairs(F.ids(filter or t)) do
            local p=t[i]
            if p then
                out[#out+1]=table.concat({i,(names and names[i]) or F.db.names[i] or i,p.value,p.source,F.age(p),p.available or "—",p.market},"\t")
            else
                out[#out+1]=i.."\t"..filter[i].."\t—"
            end
        end
        return table.concat(out,"\n")
    end
    local function pending(rows)
        local out={}
        for _,entry in ipairs(rows) do out[#out+1]=entry.raw.."," end
        return table.concat(out,"\n")
    end
    local function cycle()
        if c.live then return status:SetText(L("Сначала завершите сессию.")) end
        c.free=false
        c.index=c.index%#F.db.routes+1
        F.refresh()
        route()
    end
    local function target()
        local mobs=c.live and c.live.free and c.live.route.mobs or F.route().mobs
        local ids=F.ids(mobs)
        if #ids==0 then return show(L("Сначала выберите цель в мире.")) end
        idx=(idx or 0)%#ids+1
        local id=ids[idx]
        local name=mobs[id].name:gsub("[/\r\n;]","")
        show("/targetexact "..name,"NPC "..id..L(" — скопируйте в макрос. Повторный клик — следующий моб. Метка вручную /tm 8"),true)
    end
    button(win,666,6,40,"×",function() win:Hide() end)
    local function row(y,buttons)
        local w=math.floor(694/#buttons)
        for i,b in ipairs(buttons) do button(win,13+(i-1)*w,y,w-3,b[1],b[2]) end
    end
    row(39,{
        {L("Маршрут"),function()
            if not c.live then c.free=false F.refresh() end
            route()
        end},{L("Следующий"),cycle},{L("Цель"),target},
        {L("Подсветка"),function() c.marks=not c.marks F.refresh() status:SetText(c.marks and L("Подсветка включена") or L("Подсветка выключена")) end},
        {L("Цены"),function() show(prices(F.prices,nil,c.shopping),c.shopping and L("Фильтр активен — нажмите «Все цены» для сброса.") or L("Возраст импорта не равен возрасту скана.")) end},
        {L("История"),function()
            if #c.history==0 then return show(L("Нет завершённых сессий")) end
            local j=1
            for k,v in ipairs(c.history) do if v==selected then j=k%#c.history+1 end end
            report(c.history[j])
            status:SetText(j.." / "..#c.history..L(" — нажмите «История» для следующей записи"))
        end}
    })
    row(68,{
        {L("Все цены"),function() c.shopping=nil show(prices(F.prices),L("Фильтр снят")) end},
        {L("Вставить"),function() show("",L("Вставьте TSV маршрута, PRICE или CSV Auctionator.")) box:SetFocus() end},
        {L("Проверить"),function()
            raw=box:GetText()
            local err,missing
            preview,err,missing=F.parse(raw)
            if missing then
                if missing.shopping then return show(pending(missing.unresolved),err) end
                show(pending(missing.unresolved),L("Неясные названия. Допишите ID после последней запятой и проверьте снова."))
                return
            end
            if not preview then return status:SetText(err) end
            local view=preview.route and raw or prices(preview.prices,preview.names)
            local issues=preview.unresolved
            if preview.snapshots then view=L("Снимок рынка — без изменения цен\n")..raw end
            if preview.shopping then view=L("Фильтр цен — без изменения маршрута\n")..prices(F.prices,nil,preview.shopping) end
            if #issues>0 then
                local lines={L("Уточните ID")}
                for _,x in ipairs(issues) do
                    lines[#lines+1]=x.line.." — "..x.name.." — "..x.reason
                end
                view=table.concat(lines,"\n").."\n\n"..view
            end
            local summary=preview.route and L("Проверьте маршрут.") or (L("Распознано ")..(preview.count-#issues)..L(" из ")..preview.count..L(" — уточнить ")..#issues)
            show(view,summary..L(" Нажмите «Применить»."))
            preview.text=box:GetText()
        end},
        {L("Применить"),function()
            if not preview or preview.text~=box:GetText() then return status:SetText(L("Сначала проверьте текст.")) end
            if preview.route and c.live then return status:SetText(L("Сначала завершите сессию.")) end
            local issues=preview.unresolved
            local shopping=preview.shopping
            if preview.route then c.free=false end
            F.apply(preview)
            preview=nil
            F.refresh()
            if shopping then
                show(prices(F.prices,nil,shopping).."\n"..pending(issues),L("Фильтр цен сохранён. Не распознано — ")..#issues)
            elseif #issues>0 then
                show(pending(issues),L("Сохранены известные цены. Допишите ID после последней запятой и нажмите «Проверить»."))
            else
                show(L("Данные сохранены."))
            end
        end},
        {L("+ Моб"),function()
            local id,name=F.target()
            if not id or c.live then return status:SetText(L("Выберите NPC вне сессии.")) end
            c.free=false
            local r=F.route()
            r.mobs[id]=r.mobs[id] or {items={}}
            r.mobs[id].name=name
            route()
        end},
        {L("+ Предмет"),function()
            local m=F.target()
            local link=box:GetText()
            local i=tonumber(link:match("item:(%d+)"))
            if not i or not F.route().mobs[m] or c.live then return status:SetText(L("Выберите моба маршрута, нажмите «Вставить» и Shift-клик по предмету.")) end
            F.db.names[i]=link:match("%[(.-)%]") or tostring(i)
            local items=F.route().mobs[m].items
            items[i]=items[i] or {}
            route()
        end}
    })
    row(97,{
        {L("В маршрут"),function()
            if c.live then return status:SetText(L("Завершите текущую сессию.")) end
            local s=shown or c.history[1]
            if not s or s.kills==0 then return status:SetText(L("Откройте отчёт с убийствами.")) end
            local r=F.saveRoute(s)
            show(F.export(r),L("Проверьте название и мобов, затем нажмите «Проверить» и «Применить»."),true)
        end},
        {L("Из Auctionator"),function() local msg=F.auction() show(prices(F.prices),msg) end},
        {L("Отчёт"),function() report(c.live or c.history[1]) end},
        {L("Переоценить"),function()
            if not selected or selected.market~=F.market or shown~=selected or (selected==c.live and not selected.paused) then
                return status:SetText(L("Сначала откройте отчёт этого рынка и остановите таймер."))
            end
            selected.prices=F.copy(F.prices)
            selected.repriced=time()
            report(selected)
        end},
        {L("Копировать отчёт"),function() report(selected or c.live or c.history[1],true) end}
    })
    if hooksecurefunc and ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink",function(link)
            if win:IsShown() and box:HasFocus() and link:find("item:") then box:Insert(link) end
        end)
    end
    local mode
    mode=button(footer,9,0,157,L("Свободный фарм"),function()
        if c.live then return end
        c.free=not c.free
        F.refresh()
    end)
    button(footer,169,0,96,L("Отчёт"),function() report(c.live or c.history[1]) end)
    button(footer,268,0,96,L("Цены"),function() show(prices(F.prices,nil,c.shopping)) end)
    local start
    start=button(footer,9,31,110,L("Старт"),function()
        if c.live then
            if not c.live.paused then F.flush() end
            c.live.paused=not c.live.paused
        else
            F.start(c.free)
            F.observe()
            F.refresh()
        end
        selected=c.live
        start:SetText(c.live.paused and L("Продолжить") or L("Пауза"))
        shown=nil
    end)
    local stop=button(footer,121,31,74,L("Стоп"),function() if c.live then report(F.stop()) start:SetText(L("Старт")) end end)
    button(footer,197,31,80,L("Цель"),target)
    local function menu()
        if win:IsShown() then win:Hide() else route() end
    end
    button(footer,279,31,85,L("Меню"),menu)
    minimapButton(c,toggle,menu)
    local function startTest()
        if c.live then return status:SetText(L("Сначала завершите сессию.")) end
        F.startTest()
        F.refresh()
        selected,shown=c.live,nil
        start:SetText(L("Пауза"))
        visible(true)
        win:Hide()
    end
    local board
    local function guide()
        if not F.makeBoard then return end
        if not board then
            board=F.makeBoard(panel,button,label,win,function(action,r)
                if action==3 then startTest()
                elseif action==4 then
                    local names={}
                    for _,x in ipairs(r.items) do
                        if x.price.ah or x==r.main then names[x.item]=F.itemName(x.item) end
                    end
                    local parts={L("Фарм - ")..r.name}
                    for _,i in ipairs(F.ids(names)) do parts[#parts+1]='"'..names[i]..'"' end
                    show(table.concat(parts,"^"),L("Скопируйте строку в Auctionator."),true)
                else route() end
            end)
        end
        board()
    end
    if F.makeBoard then button(win,480,6,146,L("Что фармить"),guide) end
    row(126,{
        {L("Тест 15 минут"),startTest},
        {L("Сравнить"),function() show(F.comparison(),L("Текущий персонаж и рынок. Короткие замеры отмечены.")) end},
        {L("Список Auctionator"),function()
            show(F.shoppingLine(F.route()),L("Скопируйте строку в импорт списков Auctionator."),true)
        end},
        {L("Рынок"),function()
            show(F.marketText(F.route(),F.db.snapshots[F.market]),"MARKET — ID — "..F.market..L(" — Unix — источник — продажи/сутки — выставлено"))
        end},
        {L("Снимок рынка"),function()
            show("MARKET\tID\t"..F.market..L("\tUnix\tИсточник\t-\tШтук"),L("Замените поля, разделитель — табуляция. Без оборота оставьте прочерк."),true)
        end}
    })
    local lastView,lastMini,lastText
    local function updateView()
        local plain=c.textOnly and not hud:IsMouseOver() or false
        local h=c.compact and 34 or ((c.live and (c.mini and 100 or 238) or 64)+(plain and 0 or 66))
        if lastView==h and height==h and bare==plain and lastMini==c.mini and lastText==c.textOnly then return false end
        lastMini,lastText=c.mini,c.textOnly
        lastView,bare=h,plain
        opacity()
        resize(h)
        title:SetWidth(bare and 350 or 144)
        for _,b in ipairs({mini,text,percent,fold,close,footer}) do b:SetShown(not bare) end
        mini:SetText(c.mini and L("Все") or L("Мини"))
        text:SetText(c.textOnly and L("Фон") or L("Текст"))
        for i,line in ipairs(lines) do line:SetShown(not bare and (i==1 or not c.mini)) end
        for _,col in ipairs(columns) do
            col.source:SetShown(not c.mini)
            col.trend:SetShown(not c.mini)
        end
        recent:SetShown(not c.mini)
        missing:SetShown(not c.mini)
        for _,row in ipairs(drops) do
            row.name:SetShown(not c.mini)
            row.amount:SetShown(not c.mini)
        end
        return true
    end
    local acc=1
    local timer=CreateFrame("Frame")
    timer:SetScript("OnUpdate",function(_,dt)
        local finished=F.tick(dt)
        if finished then
            if not c.hudHidden then report(finished) end
            acc=1
        end
        if not c.hudHidden and updateView() then acc=1 end
        acc=acc+dt
        if acc<0.5 then return end
        acc=0
        local s=c.live
        if c.hudHidden then return end
        local name=s and s.route.name or (c.free and GetRealZoneText() or F.route().name)
        fit(title,(name:gsub(" · "," - ")))
        local elapsed=s and clockText(s.limit and math.ceil(s.limit-s.active) or s.active)
        local state=s and (s.paused and L("Пауза") or s.limit and L("Осталось") or L("Фарм"))
        if c.compact then
            if s then
                local _,h=F.total(s)
                fit(title,state.." "..elapsed.."   "..rate(h)..L(" з/ч"))
            end
            return
        end
        stats:SetShown(s~=nil)
        idle:SetShown(not s)
        mode:SetText(c.free and L("Свободный фарм") or L("По маршруту"))
        mode:SetEnabled(not s)
        stop:SetEnabled(s~=nil)
        start:SetText(not s and L("Старт") or s.paused and L("Продолжить") or L("Пауза"))
        if not s then
            idle:SetText(c.free and L("Нажмите «Старт» в любой зоне.") or L("Маршрут выбран. Нажмите «Старт»."))
            return
        end
        local total,h,ah,npc,u=F.total(s)
        local headings={state,L("Всего"),L("За час")}
        local values={elapsed,money(total),rate(h)..L(" з/ч")}
        local counts={L("Убито ")..s.kills,L("Обыскано ")..F.searched(s),L("Шкуры ")..(s.skins or 0)}
        local sources={L("Монеты ")..money(s.coins),"NPC "..money(npc),L("Аукцион ")..money(ah)}
        for i,minutes in ipairs({5,15,30}) do
            local col=columns[i]
            col.name:SetText(headings[i])
            fit(col.value,values[i],GameFontNormalLarge)
            if i==1 then col.value:SetTextColor(1,1,1)
            elseif i==2 then col.value:SetTextColor(1,.84,.42)
            else col.value:SetTextColor(.52,.94,.71) end
            col.count:SetText(counts[i])
            fit(col.source,sources[i])
            col.source:SetTextColor(.82,.86,.91)
            local v=s.active>=minutes*60 and F.rate(s,minutes)
            fit(col.trend,minutes..L(" мин   ")..(v and rate(v)..L(" з/ч") or "-"))
            col.trend:SetTextColor(.76,.81,.86)
        end
        recent:SetText(L("Последняя добыча"))
        missing:SetText(u>0 and (L("Без цены: ")..u..L(" шт.")) or "")
        for i,row in ipairs(drops) do
            local x=s.recent and s.recent[i]
            if x then
                local a=s.items[x.id]
                local v,kind=F.value(s,x.id,x.qty)
                fit(row.name,x.qty.." × "..a.name)
                row.name:SetTextColor(.93,.95,.98)
                row.amount:SetText(kind==L("Без цены") and L("Без цены") or money(v))
                if kind==L("Без цены") then row.amount:SetTextColor(1,.72,.36)
                else row.amount:SetTextColor(1,.85,.48) end
            else
                row.name:SetText(i==1 and L("Пока нет добычи") or "")
                row.amount:SetText("")
            end
        end
    end)
    SLASH_FARMSESSION1="/fsfarm"
    SlashCmdList.FARMSESSION=function(msg)
        local mapID=tonumber(msg:match("^map%s+(%d+)$"))
        if mapID and F.npcs and F.npcs[mapID] then
            local ok,err=F.navigate(mapID,panel,button,label)
            if ok then win:Hide() else show(err) end
        elseif msg=="guide" then guide()
        elseif msg=="hud" then toggle()
        elseif msg=="text" then c.textOnly=not c.textOnly visible(true)
        elseif msg=="mini" then c.mini=not c.mini c.compact=false layout() visible(true)
        else visible(true) route() end
    end
end
