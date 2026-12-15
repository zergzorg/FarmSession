local F={}
time=os.time
date=os.date
GetRealZoneText=function() return "Выжженные земли" end
SlashCmdList={}
local frames={}
local proto={}
local function noop() end
local mt={__index=function(_,k) return proto[k] or (k:match("^[A-Z]") and noop) end}
function CreateFrame(kind,id,parent)
    local f=setmetatable({kind=kind,id=id,parent=parent,scripts={},visible=true},mt)
    frames[#frames+1]=f
    return f
end
function proto:SetScript(e,fn) self.scripts[e]=fn end
function proto:SetText(t) self.text=t end
function proto:SetPoint(...) self.point={...} end
function proto:SetSize(w,h) self.w=w self.h=h end
function proto:SetHeight(h) self.h=h end
function proto:CreateTexture() return CreateFrame("Texture",nil,self) end
function proto:CreateFontString() return CreateFrame("Label",nil,self) end
function proto:IsShown() return self.visible end
function proto:Show() self.visible=true end
function proto:Hide() self.visible=false end
function proto:SetShown(x) self.visible=x end
function proto:GetFrameLevel() return 1 end
function proto:GetWidth() return self.w end
function proto:GetHeight() return self.h end
function proto:GetCenter() return 100,100 end
function proto:GetEffectiveScale() return 2 end
GetCursorPosition=function() return 200,400 end
Minimap=CreateFrame("Frame")
Minimap:SetSize(150,150)
GameTooltip=CreateFrame("Tooltip")
for _,name in ipairs({"Model","Game","UI"}) do assert(loadfile("FarmSession/"..name..".lua"))("",F) end
local function login()
    frames={}
    assert(F.init("EU/Alliance","Tester"))
    F.ui()
    local hud,win=frames[1],frames[2]
    local fold,close,map,timer
    for _,f in ipairs(frames) do
        if f.parent==hud and f.kind=="Button" then
            if f.text=="×" then close=f else fold=f end
        end
        if f.id=="FarmSessionMinimapButton" then map=f end
        if f.scripts.OnUpdate then timer=f end
    end
    return hud,win,fold,close,map,timer
end
local hud,win,fold,close,map,timer=login()
assert(hud.visible and not win.visible)
fold.scripts.OnClick()
assert(hud.h==34 and fold.text=="+")
close.scripts.OnClick()
assert(not hud.visible and F.c.hudHidden)
map.scripts.OnDragStart()
map.scripts.OnUpdate()
map.scripts.OnDragStop()
assert(not map.scripts.OnUpdate and map.point[5]==80)
hud,win,fold,close,map,timer=login()
assert(not hud.visible and hud.h==34 and map.point[5]==80)
map.scripts.OnClick(map,"LeftButton")
assert(hud.visible and not win.visible)
fold.scripts.OnClick()
assert(hud.h==304 and fold.text=="-")
map.scripts.OnClick(map,"RightButton")
assert(win.visible)
map.scripts.OnClick(map,"RightButton")
F.startTest()
close.scripts.OnClick()
timer.scripts.OnUpdate(timer,40)
assert(F.c.live.active==40 and not hud.visible)
timer.scripts.OnUpdate(timer,860)
assert(not win.visible and not hud.visible and F.c.history[1].active==900)
SlashCmdList.FARMSESSION("hud")
assert(hud.visible)
print("HUD, minimap, dragging, login and hidden timer OK")
local function opacity(parent)
    for _,b in ipairs(frames) do
        if b.parent==parent and b.text=="%" then b.scripts.OnClick(b) return end
    end
    error("No opacity control")
end
opacity(hud)
assert(F.c.opacity==2)
opacity(win)
opacity(hud)
opacity(hud)
assert(F.c.opacity==5)
hud,win,fold,close,map,timer=login()
assert(F.c.opacity==5)
opacity(hud)
assert(F.c.opacity==1)
timer.scripts.OnUpdate(timer,1)
assert(hud.h==130)
F.start(false)
F.kill("a",5982,true)
F.kill("b",5982,true)
F.loot("a",{[42]={qty=1,name="Тяжелый кремниевый топор",npc=8336,safe=false}},265)
F.loot(nil,{[43]={qty=1,name="Остатки миниатюризации",npc=0,safe=false}},0)
timer.scripts.OnUpdate(timer,155)
assert(hud.h==304)
local values={}
local out=arg[1] and assert(io.open(arg[1],"w"))
for _,f in ipairs(frames) do
    if f.text and f.point and (f.parent==hud or f.parent.parent==hud or f.parent.parent and f.parent.parent.parent==hud) then
        local y=-f.point[3]
        if f.kind=="Button" and f.parent~=hud then y=y+238 end
        values[f.text]=true
        if out then out:write(f.kind,"\t",f.point[2],"\t",y,"\t",f.w or 0,"\t",f.text,"\n") end
    end
end
if out then out:close() end
assert(values["86с 01м"] and values["Без цены"] and values["5 мин   -"])
print("Opacity, idle and live HUD OK")
local function control(name)
    for _,b in ipairs(frames) do
        if b.parent==hud and b.text==name then return b end
    end
    error(name)
end
local hover=true
function proto:IsMouseOver() return hover end
local function click(name)
    local b=control(name)
    assert(b.visible)
    b.scripts.OnClick(b)
    timer.scripts.OnUpdate(timer,0.01)
end
click("Мини")
assert(hud.h==166 and control("Все").visible)
click("Текст")
assert(control("Фон").visible)
hover=false
timer.scripts.OnUpdate(timer,0.01)
assert(hud.h==100 and not close.visible and not fold.visible)
hover=true
timer.scripts.OnUpdate(timer,0.01)
click("Все")
hover=false
timer.scripts.OnUpdate(timer,0.01)
assert(hud.h==238 and not close.visible)
hud,win,fold,close,map,timer=login()
timer.scripts.OnUpdate(timer,1)
assert(F.c.textOnly and not close.visible)
hover=true
timer.scripts.OnUpdate(timer,0.01)
click("Фон")
assert(hud.h==304 and not F.c.textOnly)
SlashCmdList.FARMSESSION("mini")
SlashCmdList.FARMSESSION("text")
hover=false
timer.scripts.OnUpdate(timer,0.01)
assert(hud.h==100 and not close.visible)
print("Mini, text only, hover, login and commands OK")

UIParent=CreateFrame("Frame")
UIParent:SetSize(1280,800)
function proto:GetLeft() return self.left end
function proto:GetTop() return self.top end
local function drag(frame,x,y)
    frame.left,frame.top=x,y
    frame.scripts.OnDragStart(frame)
    frame.scripts.OnDragStop(frame)
end
drag(hud,700,110)
drag(win,240,740)
hud,win,fold,close,map,timer=login()
timer.scripts.OnUpdate(timer,0.01)
local function at(f,x,y)
    local p=f.point
    assert(p[1]=="TOPLEFT" and p[2]==UIParent and p[3]=="TOPLEFT")
    assert(math.abs(p[4]-x)<0.001 and math.abs(p[5]-y)<0.001)
end
at(hud,700,-690)
at(win,240,-60)
UIParent:SetSize(1920,1200)
hud,win,fold,close,map,timer=login()
timer.scripts.OnUpdate(timer,0.01)
at(hud,1050,-1035)
at(win,360,-90)
print("Independent positions, compact HUD and resolution change OK")
