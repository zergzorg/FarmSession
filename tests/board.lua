local lang=arg[2] or "ruRU"
function GetLocale() return lang end
local F,frames,timers={},{},{}
time=os.time
date=os.date
SlashCmdList={}
GameFontHighlightSmall="small"
local function noop() end
local proto={}
local mt={__index=function(_,k) return proto[k] or (k:match("^[A-Z]") and noop or nil) end}
function CreateFrame(kind,id,parent)
    local f=setmetatable({kind=kind,id=id,parent=parent,scripts={},visible=true},mt)
    frames[#frames+1]=f
    return f
end
function proto:SetScript(e,fn) self.scripts[e]=fn end
function proto:SetText(s) self.text=s end
function proto:GetText() return self.text end
function proto:SetSize(w,h) self.w=w self.h=h end
function proto:SetWidth(w) self.w=w end
function proto:SetHeight(h) self.h=h end
function proto:GetWidth() return self.w end
function proto:GetHeight() return self.h end
function proto:SetPoint(k,x,y) self.x=x self.y=y end
function proto:CreateFontString() return CreateFrame("Text",nil,self) end
function proto:CreateTexture() return CreateFrame("Texture",nil,self) end
function proto:CreateLine() return CreateFrame("Line",nil,self) end
function proto:Show() self.visible=true end
function proto:Hide() self.visible=false end
function proto:SetShown(b) self.visible=b end
function proto:IsShown() return self.visible end
function proto:SetMapID(i) self.map=i end
function proto:GetMapID() return self.map end
UIParent=CreateFrame("Frame")
UIParent:SetSize(1280,800)
C_Timer={After=function(_,f) timers[#timers+1]=f end}
function GetRealZoneText() return lang=="ruRU" and "Выжженные земли" or "Blasted Lands" end
function UnitLevel() return 48 end
function UnitClass() return lang=="ruRU" and "Паладин" or "Paladin","PALADIN" end
function GetMoney() return 123 end
function GetRealmName() return "EU" end
function UnitFactionGroup() return "Alliance" end
function UnitName() return "Tester" end
function UnitGUID() return nil end
local event,dbupdate
local function run()
    local max,count=0,0
    while #timers>0 do
        local t=os.clock()
        table.remove(timers,1)()
        max=math.max(max,os.clock()-t)
        count=count+1
        assert(count<3000)
    end
    return max*1000,count
end
local v=18000
Auctionator={API={v1={GetAuctionPriceByItemID=function(_,i)
 if i==8396 then return v end
 if i==4757 then return 73870000 end
 return 100
end,RegisterForDBUpdate=function(_,cb) dbupdate=cb end}}}
for line in io.lines("FarmSession/FarmSession.toc") do
    local f=line:match("^(%w+%.lua)")
    if f then assert(loadfile("FarmSession/"..f))("",F) end
end
for _,f in ipairs(frames) do if f.scripts.OnEvent then event=f.scripts.OnEvent end end
event(nil,"PLAYER_LOGIN")
local board
local function press(name)
    name=F.L(name)
    for _,f in ipairs(frames) do
        if f.kind=="Button" and f.text==name and (not board or f.parent==board) then
            f.scripts.OnClick(f)
            return
        end
    end
    error(name)
end
press("Что фармить")
for _,f in ipairs(frames) do if f.w==1040 then board=f end end
assert(board.visible)
assert(F.zone(5982)==GetRealZoneText())
if lang~="ruRU" then
    assert(F.npcs[5982][1]=="Black Slayer")
    assert(F.itemName(8396)=="Vulture Gizzard")
    assert(F.db.routes[1].name=="Gizzards and brains")
end
assert(F.L("Что фармить")== (lang=="ruRU" and "Что фармить" or "What to farm"))
print("Mock batch peak ms / batches",run())
press("Моя зона")
run()
local function first()
    for _,bar in ipairs(frames) do
        if bar.parent==board and bar.visible and bar.data and bar.data.id==5982 then return bar end
    end
end
assert(first() and first().data.price==18000)
v=15000
dbupdate()
board.scripts.OnUpdate()
run()
assert(first().data.price==15000)
first().scripts.OnClick()
press("В избранное")
assert(F.c.favorites[5982])
if arg[1] then
    local out=assert(io.open(arg[1],"w"))
    for _,f in ipairs(frames) do
        if f.text and f.visible and (f.parent==board or (f.parent and f.parent.parent==board and f.parent.visible)) then
            local x,y=f.x,f.y
            if f.parent~=board then x=x+f.parent.x y=y+f.parent.y end
            out:write(f.kind,"\t",x,"\t",-y,"\t",f.w or 0,"\t",f.text,"\n")
        end
    end
    out:close()
end
WorldMapFrame=CreateFrame("Frame")
local canvas=CreateFrame("Frame")
canvas:SetSize(900,600)
WorldMapFrame.ScrollContainer={Child=canvas}
local function vector(x,y) return {GetXY=function() return x,y end} end
CreateVector2D=vector
C_Map={GetBestMapForUnit=function() return 1419 end,GetPlayerMapPosition=function() return vector(.491,.194) end,
 GetWorldPosFromMapPos=function(_,p) local x,y=p:GetXY() return 1,vector(x*3000,y*2000) end}
press("Показать на карте")
assert(WorldMapFrame.map==1419)
local tracker
for _,f in ipairs(frames) do if f.nav then tracker=f end end
tracker.scripts.OnUpdate(tracker,.4)
assert(tracker.nav.index==2)
SlashCmdList.FARMSESSION("guide")
run()
first().scripts.OnClick()
press("Тест 15 минут")
assert(F.c.live.limit==900 and F.c.live.route.mobs[5982])
print("TOC, DB event, favorites, map and test OK")
if lang~="ruRU" then
    local batch=F.parse("Price,Name,Level,Owned,Available\n12000,Vulture Gizzard,1,,5\n5,Vulture Gizzard,1,Yes,4")
    assert(batch.prices[8396].value==12000)
end
