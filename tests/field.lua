local F,send={},nil
local timers={}
local i,read,money,cash=8396,true,false,1000
local guid="Creature-0-1-2-3-5982-A"
function time() return 100 end
date=os.date
GetTime=time
function CreateFrame() return {SetScript=function(_,_,cb) send=function(...) cb(nil,...) end end,RegisterEvent=function() end} end
function UnitGUID(u) return u=="player" and "player" or guid end
function UnitName() return "Волк" end
function GetRealZoneText() return "Лесоречье" end
function GetNumLootItems() return 1 end
function GetLootSlotLink() if read and not money then return "item:"..i end end
function GetLootSlotInfo() return nil,"Вещь "..i,1 end
function GetLootSlotType() return money and 2 or 1 end
function GetLootSourceInfo() return guid,1 end
function GetMoney() return cash end
function IsInGroup() return false end
function GetItemInfo() return "Вещь",nil,2,nil,nil,nil,nil,nil,nil,nil,12,nil,nil,0 end
C_Timer={After=function(_,cb) timers[#timers+1]=cb end}
local function wait()
 while #timers>0 do table.remove(timers,1)() end
end
LOOT_ITEM_SELF="Ваша добыча: %s."
LOOT_ITEM_SELF_MULTIPLE="Ваша добыча: %sx%d."
for _,name in ipairs({"Model","Game"}) do assert(loadfile("FarmSession/"..name..".lua"))("",F) end
F.init("EU/Alliance","Hero")
local function take()
 send("LOOT_OPENED")
 send("LOOT_SLOT_CLEARED",1)
 send("LOOT_CLOSED")
end
F.start(true)
local s=F.c.live
send("PARTY_KILL","player",guid)
take()
guid=guid.."B"
send("PARTY_KILL","player",guid)
i,read=8394,false
send("LOOT_READY")
send("CHAT_MSG_LOOT","Ваша добыча: item:8396.")
read=true
take()
wait()
print("items",s.items[8396].qty,s.items[8394] and s.items[8394].qty)
money=true
take()
cash=1050
send("PLAYER_MONEY")
send("PLAYER_MONEY")
wait()
print("coins",s.coins)
local csv=assert(F.parse('1,"Мозг василиска",1,"Да",3\n888,"Мозг василиска",1,"",2'))
print("CSV",csv.prices[8394].value)
assert(s.items[8396].qty==1 and s.items[8394].qty==1)
assert(s.coins==50 and csv.prices[8394].value==888)
assert(s.route.name=="Лесоречье" and s.route.mobs[5982].name=="Волк")
assert(F.searched(s)==2)
money=false
i=2318
local calls=0
Auctionator={API={v1={GetAuctionPriceByItemID=function(_,id)
    calls=calls+1
    return id==2318 and 1000 or 10
end}}}
send("UNIT_SPELLCAST_SUCCEEDED","player","cast",8613)
take()
wait()
assert(s.skins==1 and s.items[2318].skin==1 and F.searched(s)==2 and not s.stats[5982].items[2318])
assert(F.value(s,2318,1)==950 and calls==1)
F.tick(301)
F.loot(nil,{[123]={name="Хлам",qty=1,safe=true,npc=25}},0)
assert(F.value(s,123,1)==25 and calls==2)
assert(F.rate(s,5)==300)
s.paused=true
F.tick(1800)
assert(F.rate(s,5)==300 and s.active==301)
s.paused=false
F.tick(600)
assert(F.rate(s,15)==100 and F.rate(s,5)==0)
assert(F.rate(s,30)==select(2,F.total(s)))
assert(F.saveRoute(F.stop()).mobs[5982].items[8394])
print("Skinning, prices, route, active windows OK")
F.prices[2318]=F.price(2318,10000,"Auctionator")
Auctionator.API.v1.GetAuctionPriceByItemID=function() return 40000 end
local stack=2
function GetLootSlotInfo() return nil,"Кожа",stack end
F.start(true)
s=F.c.live
send("PARTY_KILL","player",guid)
take()
send("UNIT_SPELLCAST_SUCCEEDED","player","late",8613)
wait()
local price=s.prices[2318].value
print("snapshot, skins",price,s.skins)
guid=guid.."Money"
money=true
take()
local function pay(n)
    cash=cash+n
    send("PLAYER_MONEY")
end
pay(40)
pay(60)
wait()
local split=s.coins
take()
F.flush()
F.stop()
F.start(true)
pay(33)
wait()
pay(1000)
print("split, after stop, new",split,s.coins,F.c.live.coins)
money=false
function IsInGroup() return true end
stack=1
take()
guid=guid.."C"
stack=2
take()
send("CHAT_MSG_LOOT","Ваша добыча: item:2318x2.")
wait()
local group=F.c.live.items[2318].qty
print("group",group)
assert(price==10000)
assert(s.skins==1 and s.items[2318].skin==2 and F.searched(s)==0)
assert(split==100 and s.coins==133 and F.c.live.coins==0)
assert(group==2)
stack=1
take()
stack=2
read=false
send("LOOT_READY")
send("CHAT_MSG_LOOT","Ваша добыча: item:2318x2.")
read=true
take()
wait()
assert(F.c.live.items[2318].qty==4)
print("Delayed group slot OK")
local function equalStacks(second)
    local before=F.c.live.items[2318].qty
    stack,i=1,2318
    take()
    send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
    guid=guid.."D"
    read=false
    send("LOOT_READY")
    send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
    i,read=second,true
    take()
    wait()
    return F.c.live.items[2318].qty-before
end
local same=equalStacks(2318)
print("Equal stacks",same)
assert(same==2)
assert(equalStacks(8394)==1)
for _,cleared in ipairs({false,true}) do
    local before=F.c.live.items[2318].qty
    i,read=2318,true
    take()
    send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
    guid=guid.."E"
    read=false
    send("LOOT_READY")
    send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
    if cleared then send("LOOT_SLOT_CLEARED",1) end
    send("LOOT_CLOSED")
    wait()
    assert(F.c.live.items[2318].qty-before==(cleared and 2 or 1))
end
print("Unread group slots OK")
local before=F.c.live.items[2318].qty
read=true
take()
send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
guid=guid.."F"
read=false
take()
send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
send("CHAT_MSG_LOOT","Ваша добыча: item:2318.")
wait()
print("After close",F.c.live.items[2318].qty-before)
assert(F.c.live.items[2318].qty==before+2 and F.c.live.items[2318].unknown==before+2)
assert(not next(F.c.live.stats))
F.stop()
local zone="Выжженные земли"
function GetRealZoneText() return zone end
Auctionator=nil
i,read,stack=8396,true,1
F.apply(assert(F.parse('1000,"Потроха стервятника",1,"",5')))
F.startTest()
local groupEnd=F.c.live
F.tick(899)
take()
F.tick(1)
send("CHAT_MSG_LOOT","Ваша добыча: item:8396.")
send("CHAT_MSG_LOOT","Ваша добыча: item:8396.")
wait()
function IsInGroup() return false end
F.startTest()
local skinEnd=F.c.live
F.tick(899)
send("PARTY_KILL","player",guid)
i=2318
take()
F.tick(1)
F.startTest()
local nextRun=F.c.live
send("UNIT_SPELLCAST_SUCCEEDED","player","late",8613)
wait()
zone="Тельдрассил"
guid="Creature-0-1-2-3-1996-Z"
i=6889
send("PARTY_KILL","player",guid)
take()
wait()
F.tick(900)
print("Final group, skins, CSV, egg",groupEnd.items[8396] and groupEnd.items[8396].qty,skinEnd.skins,groupEnd.prices[8396] and groupEnd.prices[8396].value,F.total(nextRun))
print(F.comparison():match("[^\n]+\n([^\n]+)"))
assert(groupEnd.items[8396] and groupEnd.items[8396].qty==1 and groupEnd.active==900)
assert(skinEnd.skins==1 and skinEnd.items[2318].skin==1 and F.searched(skinEnd)==0 and not nextRun.items[2318])
assert(groupEnd.prices[8396].value==1000 and F.value(groupEnd,8396,1)==950)
assert(nextRun.items[6889].qty==1 and F.total(nextRun)==12 and F.routeTotals(nextRun)==0)
local routeCash,foreign,unknown=F.routeTotals(nextRun)
assert(routeCash==0 and foreign==12 and unknown==0)
assert(select(3,F.routeTotals(groupEnd))==950)
assert(F.comparison():find("стороннее 0.0012",1,true))
zone="Выжженные земли"
guid="Creature-0-1-2-3-5982-F"
i=8396
function IsInGroup() return true end
for _,mode in ipairs({"timer","manual","pause"}) do
    F.startTest()
    local old=F.c.live
    F.tick(899)
    send("LOOT_READY")
    if mode=="timer" then F.tick(1)
    elseif mode=="manual" then F.stop()
    else F.flush() old.paused=true end
    assert(F.settling(old))
    send("LOOT_OPENED")
    send("LOOT_SLOT_CLEARED",1)
    send("LOOT_CLOSED")
    send("PARTY_KILL","player",guid)
    i=6889
    take()
    i=8396
    if mode~="pause" then F.startTest() end
    send("CHAT_MSG_LOOT","Ваша добыча: item:8396.")
    send("CHAT_MSG_LOOT","Ваша добыча: item:8396.")
    wait()
    assert(not F.settling(old) and old.items[8396].qty==1 and not old.items[6889] and old.group==0)
    if mode=="pause" then
        F.tick(10)
        assert(old.active==899)
        old.paused=false
    else assert(not next(F.c.live.items)) end
    F.stop()
end
function IsInGroup() return false end
F.startTest()
local routeRun=F.c.live
send("PARTY_KILL","player",guid)
take()
zone="Тельдрассил"
F.apply(assert(F.parse("PRICE\t8396\t5000")))
wait()
assert(F.routeTotals(routeRun)==950 and F.age(routeRun.prices[8396]):find("CSV"))
F.stop()
F.startTest()
local manual=F.c.live
assert(manual.prices[8396].value==5000 and F.age(manual.prices[8396]):find("вручную"))
Auctionator={API={v1={GetAuctionPriceByItemID=function() return 9000 end}}}
take()
wait()
assert(manual.prices[8396].value==5000)
F.stop()
F.startTest()
assert(F.c.live.prices[8396].value==9000 and F.prices[8396].value==5000)
F.stop()
print("Boundary, pause, manual stop, source and fallback OK")
