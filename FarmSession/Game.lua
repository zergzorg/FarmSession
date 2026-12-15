local _,F=...
local L=F.L or function(s) return s end
local frame=CreateFrame("Frame")
local window
local pending={}
local function secret(v) return issecretvalue and issecretvalue(v) end
function F.npc(g)
    if secret(g) or type(g)~="string" then return end
    return tonumber(g:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
end
function F.target()
    local g=UnitGUID("target")
    local name=UnitName("target")
    if F.npc(g) and not secret(name) then return F.npc(g),name end
end
local skin,observed,payout
local skinIDs={[8613]=true,[8617]=true,[8618]=true,[10768]=true}
local function remember(u)
    local s=F.c.live
    if not s or s.paused or not s.free then return end
    local guid=UnitGUID(u)
    local id=F.npc(guid)
    if not id then return end
    local name=UnitName(u)
    if name and not secret(name) then
        local m=s.route.mobs[id] or {items={}}
        m.name=name
        s.route.mobs[id]=m
    end
end
function F.observe()
    if not UnitGUID or not UnitName then return end
    remember("target")
    remember("mouseover")
end
local pins={}
local visible={}
local function hide(u)
    if pins[u] then pins[u]:Hide() pins[u]=nil end
end
local function mark(u)
    visible[u]=true
    remember(u)
    hide(u)
    if F.c.free or not F.c.marks or not C_NamePlate then return end
    local id=F.npc(UnitGUID(u))
    local m=id and F.route().mobs[id]
    if not m then return end
    local name=UnitName(u)
    if not secret(name) and name then m.name=name end
    local p=C_NamePlate.GetNamePlateForUnit(u,issecure and issecure())
    if not p or (p.IsForbidden and p:IsForbidden()) then return end
    local icon=p.FarmSessionIcon
    if not icon then
        icon=p:CreateTexture(nil,"OVERLAY")
        icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
        icon:SetSize(15,15)
        icon:SetPoint("RIGHT",p,"LEFT",0,0)
        p.FarmSessionIcon=icon
    end
    icon:Show()
    pins[u]=icon
end
function F.refresh()
    for u in pairs(pins) do hide(u) end
    if not F.c.marks and not F.c.free then return end
    for u in pairs(visible) do pcall(mark,u) end
    if C_NamePlate and C_NamePlate.GetNamePlates then
        for _,p in ipairs(C_NamePlate.GetNamePlates()) do
            if (not p.IsForbidden or not p:IsForbidden()) and p.namePlateUnitToken then pcall(mark,p.namePlateUnitToken) end
        end
    end
end
function F.auction()
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    if not api or not api.GetAuctionPriceByItemID then return L("Нет API Auctionator. Вставьте CSV.") end
    local n=0
    for id in pairs(F.c.shopping or F.db.names) do
        local ok,v=pcall(api.GetAuctionPriceByItemID,"FarmSession",id)
        if ok and type(v)=="number" and v>0 then
            F.prices[id]=F.price(id,v,"Auctionator")
            n=n+1
        end
    end
    if F.invalidate then F.invalidate() end
    return L("Цен обновлено — ")..n
end
function F.quote(id,link)
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    if not api or not api.GetAuctionPriceByItemID then return end
    if link and api.GetAuctionPriceByItemLink then
        local ok,v=pcall(api.GetAuctionPriceByItemLink,"FarmSession",link)
        if ok and type(v)=="number" and v>0 then return F.price(id,v,"Auctionator") end
    end
    local ok,v=pcall(api.GetAuctionPriceByItemID,"FarmSession",id)
    if ok and type(v)=="number" and v>0 then
        return F.price(id,v,"Auctionator")
    end
end
local waiting={}
local function resolve(x,id)
    local info=C_Item and C_Item.GetItemInfo or GetItemInfo
    local data={info(x.link or id)}
    if data[14]==nil or data[11]==nil then
        x.pending=true
        waiting[id]=true
        return false
    end
    x.grey=data[3]==0
    x.safe=not x.grey and (data[14]==0 or data[14]==2 or data[14]==3)
    x.npc=data[11]
    x.pending=nil
    return true
end
local function retry(id)
    if not waiting[id] then return end
    local function fill(s)
        local x=s and s.items[id]
        if x and x.pending and not resolve(x,id) then return false end
        return true
    end
    if not fill(F.c.live) then return end
    for _,s in ipairs(F.c.history) do
        if not fill(s) then return end
    end
    waiting[id]=nil
end
local function request(id)
    if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    C_Timer.After(1,function() retry(id) end)
end
local function restore(s)
    if not s then return end
    for id,x in pairs(s.items) do
        if x.pending and not resolve(x,id) then request(id) end
    end
end
local function readSlot(w,i)
    local src={}
    if GetLootSourceInfo then
        local results={pcall(GetLootSourceInfo,i)}
        if results[1] then
            table.remove(results,1)
            src=results
        end
    end
    if not secret(src[1]) and type(src[1])=="string" and src[1]:match("^GameObject%-") then w.object=true end
    if #src~=2 or not F.npc(src[1]) or (w.g and w.g~=src[1]) then w.mixed=true
    else w.g=src[1] end
    local link=GetLootSlotLink(i)
    local _,name,q=GetLootSlotInfo(i)
    if not secret(link) and link and not secret(q) and not secret(name) then
        local id=tonumber(link:match("item:(%d+)"))
        if id then
            w.slots[i]={id=id,name=name or tostring(id),qty=math.max(q or 1,1),link=link}
            return
        end
    elseif GetLootSlotType and GetLootSlotType(i)==(Enum and Enum.LootSlotType and Enum.LootSlotType.Money or LOOT_SLOT_MONEY or 2) then
        w.slots[i]={money=true}
        w.hasMoney=true
        return
    end
    w.slots[i]={unread=true}
end
local function balance()
    local current=GetMoney()
    local gain=current-(observed or current)
    observed=current
    if gain<=0 then return end
    if window and window.hasMoney then
        window.coins=window.coins+gain
    elseif payout and (GetTime or time)()-payout.closed<1 then
        local s=payout.session
        s.coins=s.coins+gain
        if s.log then s.log[#s.log+1]={at=s.active,npc=payout.g and payout.dead[payout.g],cash=gain,qty={},origin=F.origin(s,payout.g and payout.dead[payout.g],payout.zone)} end
        if F.refreshReport then F.refreshReport(s) end
    end
end
local function open(eventName)
    local n=GetNumLootItems()
    if n==0 then return end
    if not window then
        if not payout then observed=GetMoney() else balance() end
        local s=F.c.live
        window={session=s,dead=s.dead,seen=s.seen,zone=GetRealZoneText and GetRealZoneText() or s.zone,slots={},rows={},cleared={},coins=0,group=IsInGroup(),opened=GetTime and GetTime() or time()}
        if skin and skin.session==F.c.live and window.opened-skin.at<1.5 then window.skin=skin end
        skin=nil
    end
    if eventName=="LOOT_OPENED" then window.openedEvent=true end
    for i=1,n do
        local old=window.slots[i]
        if not window.cleared[i] and (not old or old.unread) then readSlot(window,i) end
    end
end
local function collect(w,x)
    local a=w.rows[x.id]
    if a then a.qty=a.qty+x.qty return end
    resolve(x,x.id)
    w.rows[x.id]=x
    F.db.names[x.id]=F.db.names[x.id] or x.name
end
local function clear(i)
    local x=window and window.slots[i]
    if not x or window.cleared[i] then return end
    window.cleared[i]=true
    if x.unread then
        window.mixed=true
        return
    end
    window.slots[i]=nil
    if x.money then window.money=true return end
    collect(window,x)
end
local function pattern(fmt)
    if not fmt then return "^$" end
    local v=fmt:gsub("%%%d%$","%%"):gsub("([%^%$%(%)%.%[%]%*%+%-%?])","%%%1")
    return "^"..v:gsub("%%s","(.+)"):gsub("%%d","(%%d+)").."$"
end
local one,many=pattern(LOOT_ITEM_SELF),pattern(LOOT_ITEM_SELF_MULTIPLE)
local function receipt(msg)
    if secret(msg) or type(msg)~="string" then return end
    local link,n=msg:match(many)
    link=link or msg:match(one)
    local id=link and tonumber(link:match("item:(%d+)"))
    if not id then return end
    local qty=tonumber(n) or 1
    local function match(w,allowUnread,clearedOnly)
        if not w then return end
        local x
        if not clearedOnly then x=w.rows[id] end
        if not x and not clearedOnly then
            for _,slot in pairs(w.slots) do if slot.id==id then x=slot break end end
        end
        if not x and allowUnread then
            for index,slot in pairs(w.slots) do
                if slot.unread and (not clearedOnly or w.cleared[index]) then
                    w.slots[index]=nil
                    w.cleared[index]=true
                    w.mixed=true
                    w.g=nil
                    x={id=id,qty=qty,link=link,name=link:match("%[(.-)%]") or F.db.names[id] or tostring(id)}
                    collect(w,x)
                    break
                end
            end
        end
        if not x then return end
        w.receipts=w.receipts or {}
        w.receipts[id]=(w.receipts[id] or 0)+qty
        return true
    end
    local function available(w)
        if not w then return 0 end
        local total=w.rows[id] and w.rows[id].qty or 0
        for _,slot in pairs(w.slots) do
            if slot.id==id then total=total+slot.qty end
        end
        return total-(w.receipts and w.receipts[id] or 0)
    end
    local candidate
    for _,w in ipairs(pending) do
        local left=available(w)
        if left==qty then match(w,false) return end
        if left>qty and not candidate then candidate=w end
    end
    local left=available(window)
    if left==qty then match(window,false) return end
    if candidate then match(candidate,false) return end
    if left>qty then match(window,false) return end
    local repeated=false
    for _,w in ipairs(pending) do
        if w.receipts and w.receipts[id] then repeated=true break end
    end
    if repeated and not (window and window.group) then
        for _,w in ipairs(pending) do
            if w.group and match(w,true,true) then return end
        end
        return
    end
    if window then
        window.unmatched=window.unmatched or {}
        window.unmatched[#window.unmatched+1]={id=id,qty=qty,link=link,repeated=repeated}
    else
        for _,w in ipairs(pending) do if not w.rows[id] and available(w)==0 and match(w,true) then return end end
    end
end
function F.settling(s)
    if window and window.session==s then return true end
    for _,w in ipairs(pending) do if w.session==s then return true end end
    return false
end
local function finish(w)
    for i,v in ipairs(pending) do
        if v==w then
            table.remove(pending,i)
            for _,x in pairs(w.slots) do
                if x.id and w.receipts and w.receipts[x.id] then collect(w,x) end
            end
            for id,x in pairs(w.rows) do
                local q=w.receipts and w.receipts[id] or 0
                if q==0 and w.group then w.rows[id]=nil
                elseif q>0 then x.qty=math.min(q,x.qty) end
            end
            F.loot(w.g,w.rows,w.money and w.coins or 0,w.skin~=nil,w)
            for id,x in pairs(w.rows) do
                if x.pending then
                    waiting[id]=true
                    retry(id)
                    if waiting[id] then request(id) end
                end
            end
            if F.refreshReport then F.refreshReport(w.session) end
            break
        end
    end
end
local function close()
    if not window then return end
    local w=window
    balance()
    window=nil
    if w.object and not w.skin then
        if F.refreshReport then F.refreshReport(w.session) end
        return
    end
    for _,x in ipairs(w.unmatched or {}) do
        if w.rows[x.id] then
            w.receipts=w.receipts or {}
            w.receipts[x.id]=(w.receipts[x.id] or 0)+x.qty
        else
            for index,slot in pairs(w.slots) do
                if slot.id==x.id or (slot.unread and (not x.repeated or w.cleared[index])) then
                    w.mixed=true
                    w.slots[index]=nil
                    x.name=x.link:match("%[(.-)%]") or F.db.names[x.id] or tostring(x.id)
                    collect(w,x)
                    w.receipts=w.receipts or {}
                    w.receipts[x.id]=x.qty
                    break
                end
            end
        end
    end
    if w.skin and w.g and w.skin.guid and w.g~=w.skin.guid then w.skin=nil end
    w.source=w.g
    w.closed=(GetTime or time)()
    if w.money then
        payout=w
    end
    if w.mixed or w.group or next(w.slots) then w.g=nil end
    pending[#pending+1]=w
    if not w.boundary then
        C_Timer.After(w.money and 1 or 0.65,function()
            if payout==w then payout=nil end
            finish(w)
        end)
    end
end
function F.flush(force)
    skin=nil
    if force then
        close()
        while pending[1] do finish(pending[1]) end
    elseif window and not window.boundary then
        local w=window
        w.boundary=true
        C_Timer.After(w.hasMoney and 1 or 0.65,function()
            if window==w then close() end
            if payout==w then payout=nil end
            finish(w)
        end)
    end
end
local function event(_,e,a,b,spell)
    if e=="PLAYER_LOGIN" then
        if not F.init(GetRealmName().."/"..UnitFactionGroup("player"),UnitName("player")) then print("FarmSession: unsupported schema") return end
        restore(F.c.live)
        for _,s in ipairs(F.c.history) do restore(s) end
        local api=Auctionator and Auctionator.API and Auctionator.API.v1
        if F.invalidate and api and api.RegisterForDBUpdate then
            pcall(api.RegisterForDBUpdate,"FarmSession",F.invalidate)
        end
        F.ui()
        F.refresh()
        return
    end
    if not F.c then return end
    if e=="GET_ITEM_INFO_RECEIVED" or e=="ITEM_DATA_LOAD_RESULT" then
        if not secret(a) then retry(a) end
    elseif e=="NAME_PLATE_UNIT_REMOVED" then visible[a]=nil hide(a)
    elseif e=="NAME_PLATE_UNIT_ADDED" then pcall(mark,a)
    elseif e=="PLAYER_ENTERING_WORLD" or e=="ZONE_CHANGED_NEW_AREA" then F.refresh()
    elseif e=="PLAYER_MONEY" then
        if window or payout then balance() end
    elseif e=="PLAYER_LOGOUT" then F.flush(true)
    elseif e=="CHAT_MSG_LOOT" then receipt(a)
    elseif e=="LOOT_SLOT_CLEARED" then clear(a)
    elseif e=="LOOT_CLOSED" then close()
    elseif e=="LOOT_READY" or e=="LOOT_OPENED" then
        if window and window.boundary and (e=="LOOT_READY" or window.openedEvent) then close() end
        if window or (F.c.live and not F.c.live.paused) then open(e) end
    elseif e=="UNIT_SPELLCAST_SUCCEEDED" and not secret(a) and a=="player" and not secret(spell) and skinIDs[spell] then
        local guid=UnitGUID("mouseover")
        skin={at=GetTime(),session=F.c.live,guid=F.npc(guid) and guid or nil}
        if window and (window.boundary or skin.at-window.opened<1) and (not skin.guid or skin.guid==window.g) then
            window.skin=skin
            skin=nil
        else
            for j=#pending,1,-1 do
                local w=pending[j]
                if skin.at-w.closed>=0.65 then break end
                if not w.skin and not w.hasMoney and (not skin.guid or skin.guid==w.source) then
                    w.skin=skin
                    skin=nil
                    break
                end
            end
        end
        if not F.c.live or F.c.live.paused then skin=nil end
    elseif F.c.live and not F.c.live.paused then
        if e=="PLAYER_TARGET_CHANGED" then
            remember("target")
        elseif e=="UPDATE_MOUSEOVER_UNIT" then
            remember("mouseover")
        elseif e=="PARTY_KILL" then
            remember("target")
            local id=F.npc(b)
            if id then F.kill(b,id,not secret(a) and a~=nil and not IsInGroup() and (a==UnitGUID("player") or a==UnitGUID("pet"))) end
        end
    end
end
for e in ("PLAYER_LOGIN GET_ITEM_INFO_RECEIVED ITEM_DATA_LOAD_RESULT PLAYER_LOGOUT PLAYER_ENTERING_WORLD ZONE_CHANGED_NEW_AREA PARTY_KILL UNIT_SPELLCAST_SUCCEEDED PLAYER_TARGET_CHANGED UPDATE_MOUSEOVER_UNIT PLAYER_MONEY CHAT_MSG_LOOT LOOT_READY LOOT_OPENED LOOT_SLOT_CLEARED LOOT_CLOSED NAME_PLATE_UNIT_ADDED NAME_PLATE_UNIT_REMOVED"):gmatch("%S+") do
    if not pcall(frame.RegisterEvent,frame,e) then print("FarmSession: event unavailable",e) end
end
frame:SetScript("OnEvent",event)
