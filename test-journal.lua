-- Deterministic simulated client for the statistics, achievement and sharing code.
local frames,buttons,strings={},{},{}
local function noop() end
local function new(kind,name,parent)
    local f={shown=true,script={},kind=kind,parent=parent}
    frames[#frames+1]=f
    if name then frames[name]=f end
    if kind=="Button" then buttons[#buttons+1]=f end
    if kind=="text" then strings[#strings+1]=f end
    function f:CreateTexture() return new("texture",nil,self) end
    function f:CreateFontString() return new("text",nil,self) end
    function f:SetAttribute(k,v)
        if not rawget(self,"attrs") then self.attrs={} end
        self.attrs[k]=v
    end
    function f:GetAttribute(k) return self.attrs[k] end
    function f:SetText(s) self.value=s end
    function f:GetText() return self.value end
    function f:GetStringWidth() return 160 end
    function f:SetPoint(...) self.anchor={...} end
    function f:SetSize(w,h) self.width=w self.height=h end
    function f:SetAlpha(a) self.alpha=a end
    function f:SetTexture(s)
        if type(s)=="string" then
            local file=assert(io.open("Buffection/Media/"..s:match("[^\\]+$"),"rb"))
            file:close()
        end
        self.file=s
    end
    function f:SetScript(k,v) self.script[k]=v end
    function f:IsVisible() return self.shown and (not rawget(self,"parent") or self.parent:IsVisible()) end
    function f:SetEnabled(v) self.enabled=v end
    function f:SetScale(v) self.scale=v end
    function f:GetScale() return self.scale or 1 end
    function f:IsShown() return self.shown end
    function f:Hide() self.shown=false if self.script.OnHide then self.script.OnHide(self) end end
    function f:Show() self.shown=true end
    function f:SetShown(x) if x then self:Show() else self:Hide() end end
    return setmetatable(f,{__index=function() return noop end})
end
CreateFrame=new
UISpecialFrames={}
local ns={}
for _,file in ipairs({"Journal","Track","Heart","Pages","Dashboard"}) do assert(loadfile("Buffection/"..file..".lua"))("Buffection",ns) end
local J=ns.journal
local cfg={preview=false,panelPercent=80}
local ts=os.time{year=2026,month=12,day=28,hour=12,min=5,sec=0}
local start=ts
local clock=500
local player="p1"
local group,guild,combat=false,false,false
local chat={}
local function safe() return not combat end
date=os.date
function GetTime() return clock end
function GetServerTime() return ts end
function issecretvalue(v) return v=="secret" end
function UnitGUID(u) if u=="player" then return player elseif u=="target" then return "friend" elseif group and u=="party1" then return "party" end end
function UnitName(u) return "Test","Friend" end
function UnitIsPlayer() return true end
function UnitExists(u) return UnitGUID(u)~=nil end
function UnitIsUnit(a,b) return a==b end
function UnitIsFriend() return true end
function IsInRaid() return false end
function IsInGroup() return group end
function IsInGuild() return guild end
function GetGuildInfo() return "Test Guild" end
C_ChatInfo={SendChatMessage=function(msg,ch) chat[#chat+1]={msg,ch,clock} end}
C_Spell={GetSpellName=function(id) return "Intellect" end}
local aura
C_UnitAuras={GetAuraDataByIndex=function(u,i) if i==1 then return aura end end}
local function setup()
    ns.heart.init(cfg,safe,noop)
    J.init(cfg,safe,noop)
    J.track(cfg,safe,error,{[1459]=true},{})
    J.ui(cfg,safe,noop)
end
setup()
local function add(kind,id,ret)
    J.record(kind,id,"Name "..id,kind=="BUILTIN" and "BOW" or "Intellect",ret)
end
local function runCast(k,ok)
    J.cast("UNIT_SPELLCAST_SENT","player","Test-Friend",k,1459)
    J.cast(ok and "UNIT_SPELLCAST_SUCCEEDED" or "UNIT_SPELLCAST_FAILED","player",k,1459)
end
assert(#J.defs==24 and not J.options.PARTY and not J.options.GUILD and not J.options.sound)
runCast("fail",false)
aura={spellId=1459,sourceUnit="player",auraInstanceID=10,expirationTime=clock+3600}
J.poll()
assert(not J.stats(false,3).given)
runCast("same",true)
J.poll()
clock=clock+2 J.poll()
assert(not J.stats(false,3).given)
J.mark("friend",1459,"target")
runCast("ok",true)
aura.expirationTime=clock+3600
J.poll() runCast("ok",true) J.poll()
assert(J.stats(false,3).given==1 and J.stats(false,3).returned==1)
aura=nil
runCast("other",true)
aura={spellId=1459,sourceUnit="party1",auraInstanceID=15}
J.poll()
clock=clock+2 J.poll()
assert(J.stats(false,3).given==1)
add("received","friend") add("BUILTIN","friend") add("WHISPER","friend")
assert(J.earned[15] and J.stats(false,3).thanks==1 and J.stats(false,3).gesture=="BOW")
player="p2"
add("given","friend")
assert(J.stats(true,3).given==1 and J.stats(false,3).given==2 and J.stats(false,3).unique==1)
ts=ts+86400
assert(not J.stats(false,1).given and J.stats(false,2).given==2)
ts=ts+7*86400
assert(not J.stats(false,2).given and J.stats(false,3).given==2)
local _,streak=J.stats(false,3)
assert(streak==0)
print("PASS: failed / duplicate casts, attribution, Buff Back, identity and calendar rollovers")
J.open(2)
local function visible(o)
    while o do if not o.shown then return false end o=rawget(o,"parent") end
    return true
end
local function press(t)
    for _,b in ipairs(buttons) do
        if rawget(b,"txt") and b.txt.value==t and visible(b) then b.script.OnClick(b) return end
    end
    error(t)
end
local function find(s)
    for _,l in ipairs(strings) do if visible(l) and l.value==s then return true end end
end
press("<")
assert(find("Secret achievement") and not find("Midnight Charity"))
J.manual(20,"GUILD") assert(#chat==0)
J.open(1) press("Character") press("Today") press("This week") press("Lifetime")
J.open(3)
assert(not find("Reset statistics") and J.stats(false,3).given==2)
print("PASS: journal UI, filters, hidden names and removal of partial data reset")
-- Begin a separate sample account, preserving the prior achievement fixture.
cfg.journal.account,cfg.journal.characters={},{}
J.clearTracking()
ts=start
group,guild=true,true
J.option("PARTY") J.option("GUILD")
add("given","1")
assert(#J.pending==0)
for i=2,25 do add("given",tostring(i)) end
assert(#J.pending==2)
J.flush() J.flush()
assert(#chat==1 and chat[1][1]=="[Buffection] Achievement earned: [Social Butterfly] — Buffed 25 unique players!")
clock=clock+4.99 J.flush() assert(#chat==1)
clock=clock+.02 J.flush() assert(#chat==2 and chat[2][2]=="PARTY")
for i=26,69 do add("given",tostring(i)) end
assert(J.earned[21] and #J.pending==0)
clock=clock+6
J.manual(21,"GUILD") assert(#chat==2)
J.option("secret") J.manual(21,"GUILD") assert(#chat==3)
J.option("secret")
for i=70,100 do add("given",tostring(i)) end
assert(#J.pending==2)
group,guild=false,false
clock=clock+6 J.flush() assert(#chat==3 and #J.pending==0)
J.manual(2,"GUILD") J.manual(2,"PARTY") assert(#chat==3)
group,guild=true,true
cfg.preview=true
for _,ch in ipairs({"GUILD","PARTY"}) do
    clock=clock+6
    J.manual(2,ch)
    assert(#chat==3 and #J.pending==0)
end
print("PASS: private preview blocks manual guild and party shares without queuing")
for i=101,500 do add("given",tostring(i)) end
assert(#J.pending==0)
cfg.preview=false
J.option("GUILD") J.option("PARTY")
print("PASS: sharing format, five-second throttle, channel checks, privacy, no retroactive posting")
ts=start-12*3600-5*60
for i=1,50 do add("given",tostring(i),true) end
for i=1,50 do add("given","1") end
for i=1,100 do add("BUILTIN",tostring(i)) end
for i=1,5000 do add("received",tostring(i)) end
for i=501,10000 do add("given",tostring(i)) end
for i=1,29 do ts=ts+86400 add("given","1") end
for id,d in ipairs(J.defs) do assert(J.earned[id],d.title) end
local promotions=0
for _,id in ipairs(J.toasts) do if id<0 then promotions=promotions+1 end end
assert(promotions==9 and #J.toasts-promotions==24)
local event=frames[1]
event.script.OnUpdate(event,.15)
assert(#J.toasts==23+promotions and find("Achievement Earned"))
local toast
for _,o in ipairs(frames) do if rawget(o,"tag") and rawget(o,"desc") then toast=o end end
for _,item in ipairs({toast.icon,toast.tag,toast.title,toast.desc}) do
    assert(item.anchor[2]+item.width/2==toast.width/2)
end
assert(toast.bg.file:match("Gold.tga$") and toast.icon.file:match("Award1.tga$"))
clock=clock+5
toast.script.OnUpdate(toast)
assert(not toast:IsShown())
J.toasts={20}
event.script.OnUpdate(event,.15)
assert(find("Secret Achievement Unlocked") and toast.bg.file:match("Silver.tga$") and toast.icon.file:match("Award20.tga$"))
J.pause("PLAYER_REGEN_DISABLED")
assert(not toast:IsShown())
setup() assert(J.earned[24] and #J.pending==0)
print("PASS: all 24 unlocks, one-time awards, regular and secret toasts, expiration, persistence")
-- An overlapping pair must not award two buffs for one observed aura.
local originalCfg=cfg
cfg={preview=false,panelPercent=80}
setup()
J.clearTracking()
aura=nil
runCast("overlap1",true)
runCast("overlap2",true)
aura={spellId=1459,sourceUnit="player",auraInstanceID=61,expirationTime=clock+3600}
J.poll()
assert(J.stats(false,3).given==1 and J.stats(false,3).unique==1)
clock=clock+1
runCast("refresh",true)
aura.expirationTime=clock+3600
J.poll()
assert(J.stats(false,3).given==2 and J.stats(false,3).unique==1)
runCast("replacement",true)
aura.auraInstanceID=62
J.poll()
assert(J.stats(false,3).given==3)
J.clearTracking()
for _,unknown in ipairs({"secret",{spellId=1459,sourceUnit="secret"},{spellId="secret",name="secret"}}) do
    aura=unknown
    runCast("unreadable",true)
    aura={spellId=1459,sourceUnit="player",auraInstanceID=62,expirationTime=clock+3600}
    J.poll()
    assert(J.stats(false,3).given==3)
    J.clearTracking()
end
local knownPlayer=player
player="secret"
local hidden,days,available=J.stats(true,3)
assert(not hidden.given and days==0 and not available and J.stats(false,3).given==3)
player=knownPlayer
assert(J.stats(true,3).given==3)
cfg=originalCfg
setup()
print("PASS: one credit per application, genuine refresh and replacement, restricted baseline and unavailable character identity")
-- Recover earned milestones without announcing them on the next event.
cfg={preview=false,panelPercent=80,journal={account={life={unique=347,given=500,received=2}},options={GUILD=true,PARTY=true}},
     notices={back={},achievement={duration=8},rank={size=30}},positions={journal={x=3}}}
J.pending={} J.toasts={}
setup()
assert(J.earned[1]==true and J.earned[3]==true and not J.earned[4] and J.unlocked[6] and J.rank()==6)
assert(cfg.notices.back.duration==10 and cfg.notices.rank.size==30 and cfg.notices.achievement.duration==8)
assert(cfg.notices.achievement.size==80 and cfg.notices.rank.opacity==100 and not cfg.positions.journal)
add("received","visitor")
assert(#J.pending==0 and #J.toasts==0)
J.open(2) assert(find("Earned"))
J.close()
for i=348,500 do add("given","legacy"..i) end
assert(#J.pending==2 and J.pending[1].id==4 and J.pending[2].id==4)
assert(type(J.earned[4])=="number" and J.unlocked[6] and not J.options.rankGUILD and not J.options.rankPARTY)
J.pause("PLAYER_LEAVING_WORLD")
cfg=originalCfg
setup()
print("PASS: missing unlock dates, no old announcements, fresh awards, independent sharing, partial preferences")
-- Load the exact manifest, then simulate spell and aura traffic through both real event handlers.
SlashCmdList={}
local first=#frames+1
local addon={}
for file in io.lines("Buffection/Buffection_Forever.toc") do
    if file:match("%.lua$") then assert(loadfile("Buffection/"..file))("Buffection",addon) end
end
local observer,core=frames[first],frames[first+1]
local function emit(frame,...) frame.script.OnEvent(frame,...) end
BuffectionDB={preview=false,WHISPER=true,BUILTIN=false,messages={WHISPER="Saved {name}."}}
SlashCmdList=SlashCmdList or {}
function InCombatLockdown() return false end
function UnitAffectingCombat() return false end
function UnitIsDeadOrGhost() return false end
function UnitInParty() return false end
function UnitInRaid() return false end
local incoming
C_UnitAuras.GetAuraDataByIndex=function(u,i) if i~=1 then return end if u=="player" then return incoming end return aura end
aura=nil
emit(core,"ADDON_LOADED","Buffection")
emit(core,"PLAYER_ENTERING_WORLD")
incoming={name="Mark",spellId=1126,sourceUnit="target",auraInstanceID=71,expirationTime=clock+3600}
emit(core,"UNIT_AURA","player")
local liveJ=addon.journal
assert(liveJ.stats(false,3).received==1 and liveJ.stats(false,3).whispers==1 and chat[#chat][1]=="Saved Test.")
emit(observer,"UNIT_SPELLCAST_SENT","player","Test Friend","cast-1",1459)
emit(observer,"UNIT_SPELLCAST_SUCCEEDED","player","cast-1",1459)
aura={spellId=1459,sourceUnit="player",auraInstanceID=99}
observer.script.OnUpdate(observer,.2)
assert(liveJ.stats(false,3).given==1 and liveJ.earned[15])
assert(not liveJ.options.GUILD and not liveJ.options.PARTY)
SlashCmdList.BUFFECTION("stats")
assert(frames.BuffectionJournal:IsShown())
print("PASS: actual manifest startup, existing whisper settings, automatic response, incoming and outgoing stats, dashboard")
-- Model a nameplate cast from another addon's keypress, without changing target.
local oldGUID=UnitGUID
function UnitGUID(u) if u=="nameplate6" then return "unit-6" end return oldGUID(u) end
function UnitName(u) if u=="nameplate6" then return "Second","Friend" end return "Test","Friend" end
aura=nil
emit(observer,"UNIT_SPELLCAST_SENT","player","Second Friend","cast-2",1459)
emit(observer,"UNIT_SPELLCAST_SUCCEEDED","player","cast-2",1459)
aura={spellId=1459,sourceUnit="player",auraInstanceID=100}
observer.script.OnUpdate(observer,.2)
assert(liveJ.stats(false,3).given==2 and liveJ.stats(false,3).unique==2)
assert(UnitGUID("target")=="friend")
print("PASS: simulated nameplate recipient with a different target selected")
SlashCmdList.BUFFECTION("ranks")
assert(find("Civilian") and find("Equipped • Pin"))
press(">") assert(find("Locked"))
press("Locked") assert(select(3,liveJ.rank())==1)
liveJ.pause("PLAYER_LEAVING_WORLD")
J.open(1)
assert(find("Maximum rank reached"))
J.open(4) assert(find("Please Touch Grass"))
press("<") press("Equip") setup()
assert(select(3,J.rank())==9 and J.rank()==10)
press("Auto-equip")
assert(select(3,J.rank())==10)
J.pause("PLAYER_LEAVING_WORLD")
cfg={preview=false,panelPercent=80,journal={account={life={unique=347}},characters={},earned={},options={notify=false}}}
setup()
assert(J.rank()==5 and J.unlocked[5]==true and not J.unlocked[6] and #J.toasts==0 and #J.pending==0)
assert(not J.options.rankGUILD and not J.options.rankPARTY)
J.open(1) assert(find("153 buffs to go"))
J.open(4) press("<") press("Equip")
assert(select(3,J.rank())==4)
J.option("rankGUILD") J.option("rankPARTY")
assert(#J.pending==0)
for i=348,500 do add("given","sameFriend") end
assert(J.stats(false,3).unique==348 and J.stats(false,3).given==500 and not J.earned[4])
print("PASS: repeated buffs count for ranks, unique-player achievements stay separate")
add("given","new500")
assert(J.rank()==6 and select(3,J.rank())==4 and #J.pending==2 and #J.toasts==1)
local count=#chat
clock=clock+10
combat=true J.flush() assert(#chat==count)
combat=false J.flush() J.flush()
assert(#chat==count+1 and chat[#chat][1]=="[Buffection] Rank unlocked: [Community Favorite] — Gave 500 buffs!")
J.option("rankPARTY") assert(#J.pending==0)
event.script.OnUpdate(event,.2)
assert(find("Rank unlocked!"))
J.pause("PLAYER_REGEN_DISABLED") assert(not find("Rank unlocked!"))
setup() assert(#J.pending==0 and #J.toasts==0 and select(3,J.rank())==4)
J.equip(nil)
group,guild=false,false
J.option("rankPARTY")
for i=501,1000 do add("given","new"..i) end
assert(#J.pending==0 and select(3,J.rank())==7)
group,guild=true,true
cfg.preview=true
for i=1001,2500 do add("given","new"..i) end
assert(#J.pending==0 and J.rank()==8)
print("PASS: ten ranks, silent migration, Showcase, saved favorites, auto-equip, maximum, independent sharing, combat, preview, channel checks and queue")
-- Optional shortcut through the actual manifest and slash handler.
J.close()
local heart=BuffectionDB.heart
assert(not heart.enabled and not heart.floating and not heart.locked and heart.tooltip)
assert(heart.size==24 and heart.opacity==100 and not frames.BuffectionHeart)
UIParent={shown=true,GetEffectiveScale=function() return .8 end,GetWidth=function() return 1000 end,GetHeight=function() return 800 end}
Minimap={GetCenter=function() return 600,450 end,GetEffectiveScale=function() return 1 end,
    GetWidth=function() return 150 end,GetHeight=function() return 150 end}
local x,y,shift=600,525,false
function GetCursorPosition() return x,y end
function IsShiftKeyDown() return shift end
function IsMouseButtonDown() return true end
GameTooltip=new("tooltip")
function GameTooltip:SetText(value,r,g,b,alpha,wrap)
    assert(alpha==nil or type(alpha)=="number","SetText argument 5 must be numeric")
    assert(wrap==nil or type(wrap)=="boolean")
    self.value=value
end
function GameTooltip:SetOwner(o) self.owner=o self.lines={} end
function GameTooltip:IsOwned(o) return self.owner==o end
function GameTooltip:AddLine(s) self.lines[s]=true end
function GameTooltip:AddDoubleLine(s,v) self.lines[s]=v end
local cmd=SlashCmdList.BUFFECTION
cmd("heart")
assert(find("Heart shortcut") and find("24 px"))
press("OFF")
local icon=frames.BuffectionHeart
assert(icon:IsShown() and icon.width==24 and icon.alpha==1 and icon.anchor[2]==Minimap)
local function mouse(key)
    icon.script.OnMouseDown(icon,key)
    if icon.script.OnUpdate then icon.script.OnUpdate(icon,.1) end
    icon.script.OnMouseUp(icon,key)
    icon.script.OnClick(icon,key)
end
icon.script.OnEnter(icon)
assert(GameTooltip.lines.Civilian and GameTooltip.lines["Buffs given"]=="2" and GameTooltip.lines["Buffs received"]=="1")
icon.script.OnLeave(icon) assert(not GameTooltip:IsShown())
shift=true mouse("LeftButton")
assert(heart.dx==0 and heart.dy==1 and icon.anchor[5]==93.75 and find("Heart shortcut"))
press("Minimap")
x,y=400,320 mouse("LeftButton")
assert(heart.x==.5 and heart.y==.5 and icon.anchor[2]==UIParent)
press("OFF") assert(heart.locked)
x,y=100,200 mouse("LeftButton")
assert(heart.x==.5 and heart.y==.5)
press("+") assert(icon.width==26)
local function lastButton(t)
    for k=#buttons,1,-1 do
        local b=buttons[k]
        if rawget(b,"txt") and b.txt.value==t and visible(b) then b.script.OnClick(b) return end
    end
    error(t)
end
lastButton("-") assert(icon.alpha==.9)
lastButton("ON") assert(not heart.tooltip)
icon.script.OnEnter(icon) assert(not GameTooltip:IsShown())
press("Floating") assert(icon.anchor[5]==93.75)
press("Minimap") assert(icon.anchor[4]==500)
shift=false mouse("LeftButton") assert(find("Account"))
mouse("RightButton") assert(find("Full reset") and frames.BuffectionJournal:IsShown())
mouse("LeftButton") assert(find("Account"))
cmd("heart")
emit(core,"PLAYER_REGEN_DISABLED") assert(not icon:IsShown())
emit(core,"PLAYER_REGEN_ENABLED") assert(icon:IsShown())
emit(core,"ADDON_LOADED","Buffection")
emit(core,"PLAYER_ENTERING_WORLD")
assert(heart.locked and heart.floating and icon.width==26 and icon.alpha==.9 and not heart.tooltip)
cmd("heart") press("Reset positions") assert(heart.x==.84 and heart.dx==-.8)
press("ON") assert(not icon:IsShown() and not heart.enabled)
for _,key in ipairs({"stats","achievements","ranks","sharing","heart"}) do
    cmd(key) assert(frames.BuffectionJournal:IsShown() and not icon:IsShown())
end
print("PASS: optional heart defaults, tooltip, scale, clicks, drag, lock, position memory, combat, reload and hidden commands")
-- 0.8 Dashboard, optional tips and notification controls in the actual manifest.
assert(not frames.BuffectionWelcome and BuffectionDB.messages.WHISPER=="Saved {name}.")
local function pickButton(title,n)
    for _,b in ipairs(buttons) do
        if rawget(b,"txt") and b.txt.value==title and visible(b) then
            n=(n or 1)-1
            if n==0 then return b end
        end
    end
    error("Missing button "..title)
end
local function clickWidget(b) b.script.OnClick(b) end
cmd("")
for _,v in ipairs({"General","Buff Back","Statistics","Ranks","Achievements"}) do
    press(v) assert(not find("v0.9.12")) press("< Home") assert(find("v0.9.12"))
end
press("Replies") assert(frames.BuffectionPanel:IsShown() and find("Emote • auto"))
do
    local function hit(text)
        for _,l in ipairs(strings) do
            if visible(l) and l.value==text and l.parent.kind=="Button" then clickWidget(l.parent) return end
        end
        error("Missing editor control "..text)
    end
    assert(not BuffectionDB.splitReplies and not find("Strangers"))
    hit("Split replies")
    assert(find("Strangers") and find("Party & raid"))
    hit("Party & raid")
    assert(find("Group included") and not find("Include group"))
    assert(find("One reply per buff") and not find("Send all"))
    hit("Whisper • auto")
    hit("Emote • auto")
    assert(BuffectionDB.groupReplies.WHISPER and not BuffectionDB.groupReplies.BUILTIN)
    hit("Strangers")
    hit("Split replies")
    assert(find("Include group"))
    assert(find("Strangers only") and not find("Party & raid"))
    print("PASS: split controls, active audience, single reply and inclusion switch in the full editor")
end
cmd("") assert(not frames.BuffectionPanel:IsShown())
local b=pickButton("General")
b.script.OnEnter(b) assert(GameTooltip:IsShown()) b.script.OnLeave(b)
press("General") press("Explanatory tooltips   ON") press("< Home")
b.script.OnEnter(b) assert(not GameTooltip:IsShown())
press("General") press("Explanatory tooltips   OFF") press("Detection, emotes & cooldowns")
assert(find("Detect buffs") and not find("Emote • auto"))
local detect
for _,l in ipairs(strings) do if visible(l) and l.value=="Detect buffs" then detect=l.parent end end
for i=1,98 do
    detect.script.OnEnter(detect)
    assert(GameTooltip:IsShown() and GameTooltip.value=="Watch for new buffs and refreshes outside combat.")
    detect.script.OnLeave(detect)
    assert(not GameTooltip:IsShown())
end
print("PASS: 98 Detect buffs hovers with strict tooltip alpha and wrap checks")
cmd("about") assert(find("THIS ONE'S FOR YOU, UNSUNG HEROES OF AZEROTH!!!"))
cmd("size 70") assert(frames.BuffectionJournal.scale==.7)
local root=frames.BuffectionJournal
function root:GetCenter() return 500,400 end
root.script.OnDragStop(root)
cmd("notifications")
assert(BuffectionDB.positions.journal.x==350)
do
    function RegisterStateDriver() end
    C_Spell.GetSpellTexture=function(id) return id end
    cmd("back")
    press("Notification settings")
    assert(find("Buff Back") and not find("Rank-ups") and not find("Achievements"))
    press("Preview & drag")
    assert(addon.back.previewing())
    cmd("notifications")
    assert(not addon.back.previewing() and find("Rank-ups") and find("Achievements"))
    press("Rank-ups") press("Preview & drag")
    assert(find("Rank unlocked!"))
    cmd("back preview")
    assert(addon.back.previewing() and not find("Rank unlocked!"))
    liveJ.toasts={1}
    observer.script.OnUpdate(observer,.2)
    assert(#liveJ.toasts==1)
    addon.back.cancelSample()
    observer.script.OnUpdate(observer,.2)
    assert(#liveJ.toasts==0 and find("Achievement Earned"))
    clock=clock+10
    for _,w in ipairs(frames) do
        if rawget(w,"tag") and w.script.OnUpdate then w.script.OnUpdate(w) end
    end
    cmd("notifications")
    print("PASS: Buff Back settings isolation, mutually exclusive samples and deferred real notification")
end
local opts=BuffectionDB.notices
local before=#chat
for i,name in ipairs({"Buff Back","Achievements","Rank-ups"}) do
    press(name)
    for j=1,12 do press("-") end
    local config=({opts.back,opts.achievement,opts.rank})[i]
    assert((i==1 and BuffectionDB.backSize or config.size)==30)
    for j=1,12 do press("+") end
    assert((i==1 and BuffectionDB.backSize or config.size)==120)
    clickWidget(pickButton("-",2))
    assert(config.opacity==90)
    clickWidget(pickButton("+",3))
    assert(config.duration==(i==1 and 15 or 8))
    if i~=1 then
        press("Preview & drag")
        local sample
        for _,w in ipairs(frames) do
            if rawget(w,"sample")==true and w:IsShown() then sample=w end
        end
        assert(sample and sample.scale==1.2 and sample.duration==8)
        clock=clock+1 sample.script.OnUpdate(sample) assert(sample.alpha==.9)
        function sample:GetCenter() return 350,250 end
        sample.script.OnDragStop(sample)
        assert(BuffectionDB.positions[i==2 and "achievement" or "rank"].x==420)
        press("Reset position")
        clock=clock+7 sample.script.OnUpdate(sample) assert(not sample:IsShown())
    end
end
press("+") clickWidget(pickButton("-",2))
assert(opts.rank.opacity==80 and opts.achievement.opacity==90 and opts.back.opacity==90)
assert(#chat==before and liveJ.rank()==1 and liveJ.stats(false,3).unique==2)
print("PASS: dashboard navigation, upgrade, About, tooltip preference, independent size, opacity, durations, silent previews and drag")
do
    function UnitIsPVP() return false end
    function UnitLevel() return 60 end
    function UnitClass(u) return "class",u=="player" and "MAGE" or "DRUID" end
    function UnitInParty(u) return u=="target" end
    C_SpellBook={IsSpellKnown=function(id) return id==1459 end}
    BuffectionDB.buffBack=true
    BuffectionDB.splitReplies=true
    BuffectionDB.group=false
    BuffectionDB.groupReplies={BUILTIN=false,WHISPER=false,SAY=false}
    BuffectionDB.preview=false
    aura=nil
    clock=clock+301
    incoming={name="Mark",spellId=1126,sourceUnit="target",auraInstanceID=177,expirationTime=clock+3600}
    emit(core,"UNIT_AURA","player")
    local popup=frames.BuffectionReturn
    assert(not popup:IsShown() and not addon.back.previewing())
    assert(#chat==before)
    addon.back.clear()
    print("PASS: live-mode party aura never opens a stranger return card")
end
do
    function UnitClass(u) return "class",u=="player" and "DRUID" or "PRIEST" end
    function UnitInParty() return false end
    C_SpellBook.IsSpellKnown=function(id) return id==9884 end
    C_Spell.GetSpellName=function(id) return id==9884 and "Mark of the Wild" or "spell"..id end
    local oldUnitGUID=UnitGUID
    UnitGUID=function(u) if u=="nameplate28" then return oldUnitGUID("target") end return oldUnitGUID(u) end
    clock=clock+301
    incoming={name="Fortitude",spellId=1243,sourceUnit="nameplate28",auraInstanceID=180,expirationTime=clock+3600}
    emit(core,"UNIT_AURA","player")
    local popup=frames.BuffectionReturn
    local icon=popup.icons[1]
    local function try(key)
        icon.script.OnMouseDown(icon,"LeftButton")
        icon.script.PreClick(icon,"LeftButton",false)
        assert(not icon.attrs.unit and icon.attrs.type1=="macro" and icon.attrs.macrotext1=="/targetexact Test Friend" and not icon.attrs.spell1)
        icon.script.PostClick(icon,"LeftButton",false)
        assert(find("Click to cast"))
        icon.script.OnMouseDown(icon,"LeftButton")
        icon.script.PreClick(icon,"LeftButton",false)
        assert(icon.attrs.unit=="target" and icon.attrs.spell1==9884 and icon.attrs.type1=="spell")
        icon.script.PostClick(icon,"LeftButton",false)
        assert(popup:IsShown())
        emit(observer,"UNIT_SPELLCAST_SENT","player","Test Friend",key,9884)
    end
    try("failed")
    emit(observer,"UNIT_SPELLCAST_FAILED","player","failed",9884)
    assert(popup:IsShown() and addon.back.status():find("failed"))
    local n=liveJ.stats(false,3).given
    try("retry")
    emit(observer,"UNIT_SPELLCAST_SUCCEEDED","player","retry",9884)
    assert(popup:IsShown() and liveJ.stats(false,3).given==n)
    aura={spellId=9884,sourceUnit="player",auraInstanceID=181,name="Mark of the Wild"}
    observer.script.OnUpdate(observer,.2)
    assert(not popup:IsShown() and liveJ.stats(false,3).given==n+1)
    assert(liveJ.stats(false,3).returned==1)
    UnitGUID=oldUnitGUID
    print("PASS: failed druid cast remains available, successful retry with verified Mark closes and counts once")
end
cmd("general") press("Full reset")
local input=frames.BuffectionResetText
local button=pickButton("Reset Buffection")
local old=BuffectionDB
local reloads=0
function ReloadUI() reloads=reloads+1 end
function UIParent:IsVisible() return true end
for _,s in ipairs({"","reset","RESET ","Reset","RESETx"," RESET"}) do
    input:SetText(s) input.script.OnTextChanged(input)
    assert(not button.enabled)
    clickWidget(button)
    assert(BuffectionDB==old and reloads==0)
end
input:SetText("RESET") input.script.OnTextChanged(input)
assert(button.enabled) press("Cancel") press("Full reset")
assert(input:GetText()=="" and not button.enabled)
input:SetText("RESET") input.script.OnTextChanged(input)
clickWidget(button)
assert(reloads==1 and BuffectionDB~=old and BuffectionDB.preview and not BuffectionDB.journal and not BuffectionDB.messages)
-- Reload a clean namespace just as the client would after confirmation.
local function boot()
    local n=#frames
    local booted={}
    for file in io.lines("Buffection/Buffection_Forever.toc") do
        if file:match("%.lua$") then assert(loadfile("Buffection/"..file))("Buffection",booted) end
    end
    local main=frames[n+2]
    emit(main,"ADDON_LOADED","Buffection")
    emit(main,"PLAYER_ENTERING_WORLD")
    return main,booted
end
local main,newAddon=boot()
assert(frames.BuffectionWelcome:IsShown() and not BuffectionDB.welcomePending and BuffectionDB.preview)
assert(newAddon.journal.rank()==1 and not next(newAddon.journal.earned) and not BuffectionDB.heart.enabled)
for _,w in ipairs(buttons) do if rawget(w,"parent")==frames.BuffectionWelcome then clickWidget(w) break end end
assert(find("v0.9.12") and not frames.BuffectionWelcome:IsShown())
emit(main,"PLAYER_ENTERING_WORLD") assert(not frames.BuffectionWelcome:IsShown())
BuffectionDB=nil
boot()
assert(frames.BuffectionWelcome:IsShown() and BuffectionDB.preview)
print("PASS: exact RESET, invalid text, cancellation, private defaults, first install, Explore and one-time welcome")
