local _,F=...
local L=F.L or function(s) return s end
local worldIds={[4]=1419,[45]=1417,[490]=1449,[28]=1422,[618]=1452,[361]=1448,[1377]=1451,[141]=1438,[405]=1443}
local function mapFor(id)
    local zone=F.zone(id)
    local current=C_Map.GetBestMapForUnit("player")
    if current and GetRealZoneText()==zone then return current end
    local fallback=worldIds[F.npcs[id][7]]
    if C_Map.GetMapChildrenInfo then
        for _,root in ipairs({1414,1415}) do
            for _,m in ipairs(C_Map.GetMapChildrenInfo(root,3,true) or {}) do
                if m.name==zone or m.name==F.npcs[id][6] then return m.mapID end
            end
        end
    end
    if fallback and C_Map.GetMapInfo(fallback) then return fallback end
end
function F.path(id)
    return F.c.paths[id] or F.npcs[id][10]
end
function F.advance(nav,delta)
    nav.index=(nav.index-1+delta)%#F.path(nav.id)+1
end
function F.reorder(nav)
    local p=F.copy(F.path(nav.id))
    local j=nav.index%#p+1
    p[nav.index],p[j]=p[j],p[nav.index]
    F.c.paths[nav.id]=p
end
function F.distance(map,x,y,p)
    if C_Map.GetWorldPosFromMapPos and CreateVector2D then
        local a,u=C_Map.GetWorldPosFromMapPos(map,CreateVector2D(x,y))
        local b,v=C_Map.GetWorldPosFromMapPos(map,CreateVector2D(p[1]/100,p[2]/100))
        if a and a==b and u and v then
            local x1,y1=u:GetXY()
            local x2,y2=v:GetXY()
            return math.sqrt((x1-x2)^2+(y1-y2)^2)
        end
    end
end
function F.arrive(nav,d)
    if d and d<=25 and not nav.manual and #F.path(nav.id)>1 then
        F.advance(nav,1)
        return true
    end
end
local pins,lines,labels={},{},{}
local function clear()
    for _,list in ipairs({pins,lines,labels}) do
        for _,x in ipairs(list) do x:Hide() end
    end
end
local function paint(nav)
    local map=WorldMapFrame
    local child=map.ScrollContainer and map.ScrollContainer.Child
    local shown=map:IsShown() and map:GetMapID()
    local w,h=child and child:GetWidth(),child and child:GetHeight()
    if nav.shown==shown and nav.width==w and nav.height==h and nav.drawn==nav.index then return end
    nav.shown,nav.width,nav.height,nav.drawn=shown,w,h,nav.index
    clear()
    if not child or shown~=nav.map or not w or w<=0 or h<=0 then return end
    local function pos(p) return w*p[1]/100,-h*p[2]/100 end
    for j,p in ipairs(F.npcs[nav.id][9]) do
        local dot=pins[j] or child:CreateTexture(nil,"OVERLAY")
        pins[j]=dot
        dot:SetColorTexture(1,.8,.23,.85)
        dot:SetSize(5,5)
        dot:ClearAllPoints()
        dot:SetPoint("CENTER",child,"TOPLEFT",pos(p))
        dot:Show()
    end
    local path=F.path(nav.id)
    for j,p in ipairs(path) do
        if #path>1 and child.CreateLine then
            local line=lines[j] or child:CreateLine(nil,"ARTWORK")
            lines[j]=line
            line:SetThickness(2)
            line:SetColorTexture(1,.76,.14,.95)
            line:SetStartPoint("TOPLEFT",child,pos(p))
            line:SetEndPoint("TOPLEFT",child,pos(path[j%#path+1]))
            line:Show()
        end
        local text=labels[j] or child:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        labels[j]=text
        text:ClearAllPoints()
        text:SetPoint("CENTER",child,"TOPLEFT",pos(p))
        text:SetText(j==nav.index and "|cff45ff9c["..j.."]|r" or "|cffffffff"..j.."|r")
        text:Show()
    end
end
local tracker
function F.navigate(id,panel,button,label)
    local path=F.path(id)
    if #path==0 or F.npcs[id][7]==0 then return nil,L("Нет точек открытого мира") end
    if not C_Map or not WorldMapFrame then return nil,L("Карта пока недоступна") end
    local map=mapFor(id)
    if not map then return nil,L("Откройте маршрут в его зоне") end
    local nav={id=id,map=map,index=1}
    if not tracker then
        tracker=panel("navigation",382,91,0,-184)
        tracker:SetFrameStrata("FULLSCREEN_DIALOG")
        tracker.title=label(tracker,10,9,355)
        tracker.pos=label(tracker,10,32,360)
        button(tracker,8,58,50,L("Назад"),function() F.advance(tracker.nav,-1) end)
        button(tracker,60,58,66,L("Дальше"),function() F.advance(tracker.nav,1) end)
        button(tracker,128,58,83,L("Поменять"),function()
            F.reorder(tracker.nav)
            tracker.nav.drawn=nil
        end)
        tracker.auto=button(tracker,213,58,66,L("Авто"),function(b)
            tracker.nav.manual=not tracker.nav.manual
            b:SetText(tracker.nav.manual and L("Вручную") or L("Авто"))
        end)
        button(tracker,281,58,54,L("Сброс"),function()
            F.c.paths[tracker.nav.id]=nil
            tracker.nav.index=1
            tracker.nav.drawn=nil
        end)
        button(tracker,337,58,36,"×",function() tracker:Hide() clear() end)
        local elapsed=0
        tracker:SetScript("OnUpdate",function(_,dt)
            elapsed=elapsed+dt
            if elapsed<.25 then return end
            elapsed=0
            local n=tracker.nav
            local list=F.path(n.id)
            local p=list[n.index]
            local unit=C_Map.GetPlayerMapPosition(n.map,"player")
            local d
            if unit then
                local x,y=unit:GetXY()
                if x and y then d=F.distance(n.map,x,y,p) end
            end
            if F.arrive(n,d) then p=list[n.index] d=nil end
            tracker.pos:SetText(string.format("%d/%d    %.1f, %.1f    %s",n.index,#list,p[1],p[2],d and math.floor(d+.5)..L(" ярд.") or F.zone(n.id)))
            paint(n)
        end)
    end
    tracker.nav=nav
    tracker.auto:SetText(L("Авто"))
    tracker.title:SetText(F.npcs[id][1]..L("  /  по прямой"))
    tracker:Show()
    if OpenWorldMap then OpenWorldMap(map) else WorldMapFrame:Show() end
    WorldMapFrame:SetMapID(map)
    paint(nav)
    return true
end
