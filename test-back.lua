-- Simulate WoW widgets and inspect secure attributes. This never invokes a game cast.
unpack=unpack or table.unpack
local ns,frames={},{}
local time,combat,dead,flagged,level,blocked,inGroup=0,false,false,false,60,false,false
local caster,recipient="PALADIN","DRUID"
local units={A="first",B="second",C="third"}
local auras,unknown={},{}
local function noop() end
local function new(kind,name,parent,template)
    local self={scripts={},attrs={},shown=true}
    if name then frames[name]=self end
    if template=="SecureActionButtonTemplate" then self.secure=true end
    function self:CreateTexture() return new("tex") end
    function self:CreateFontString() return new("font") end
    function self:SetAttribute(k,v) assert(not combat) self.attrs[k]=v end
    function self:SetText(t) self.text=t end
    function self:SetTextColor(r,g,b) self.color=g end
    function self:SetScale(v) self.scale=v end
    function self:SetScript(k,v) self.scripts[k]=v end
    function self:Show() assert(not combat) self.shown=true end
    function self:Hide() assert(not combat) self.shown=false end
    function self:SetShown(x) self.shown=x end
    function self:IsShown() return self.shown end
    return setmetatable(self,{__index=function() return noop end})
end
CreateFrame=new
UISpecialFrames={}
UIParent=new("parent")
function RegisterStateDriver(_,typ,s) assert(typ=="visibility" and s:find("%[combat%] hide")) end
function GetTime() return time end
function InCombatLockdown() return combat end
function UnitGUID(u) return units[u] end
function UnitExists(u) return units[u]~=nil end
function UnitIsPlayer() return true end
function UnitIsFriend() return true end
function UnitIsUnit(a,b) return a==b end
function UnitIsDeadOrGhost() return dead end
function UnitAffectingCombat() return combat end
function UnitIsPVP() return flagged end
function UnitInParty() return inGroup end
function UnitInRaid() return false end
function UnitClass(u) return "localized", u=="player" and caster or recipient end
function UnitLevel() return level end
function issecretvalue(v) return v=="secret" end
C_Spell={GetSpellName=function(id) return "spell"..id end,GetSpellTexture=function(id) return id end,
    IsSpellInRange=function() return not blocked end}
C_SpellBook={IsSpellKnown=function(id) return not unknown[id] end}
C_UnitAuras={GetAuraDataByIndex=function(u,i) return (auras[u] or {})[i] end}
assert(loadfile("Buffection/BuffBack.lua"))("Buffection",ns)
local back=ns.back
local cfg={enabled=true,debug=true,panelPercent=80}
back.init(cfg,function() return not combat end,function(msg) if msg:find("failed") then error(msg) end end)
local function receive(u,id) back.receive(u,units[u],u.." Dawn","Buff "..(id or 123),id or 123) end
receive("A")
assert(not cfg.buffBack and not frames.BuffectionReturn)
-- The real Buff Back settings page is exercised through the manifest test.
back.preview()
local f=frames.BuffectionReturn
local function tick(t) time=time+t f.scripts.OnUpdate() end
local function click(i,expect)
    local b=f.icons[i]
    assert(b.secure and not b.attrs.type)
    b.scripts.OnMouseDown(b,"LeftButton")
    b.scripts.PreClick(b,"LeftButton")
    if expect then
        assert(b.attrs.type=="spell" and b.attrs.spell==expect and b.attrs.unit=="A")
    else assert(not b.attrs.type) end
    b.scripts.PostClick(b)
    assert(not b.attrs.type)
end
assert(f.shown and f.timer.text=="10s")
local initialScale=f.scale
f.timer.SetScale=function() error("Unexpected timer resize") end
f.timer.SetAlpha=function() error("Unexpected timer fade") end
click(1)
tick(6.99)
assert(f.timer.text=="4s" and f.timer.color>.5)
tick(.51)
assert(f.timer.text=="3s" and f.timer.color<.3 and f.scale==initialScale)
tick(2)
assert(f.timer.text=="1s")
tick(.5)
assert(not f.shown)
cfg.buffBack=true
cfg.preview=true receive("A") assert(not f.shown) cfg.preview=false
receive("A")
assert(f.shown and f.icons[1].offer==25291 and f.icons[2].offer==25290 and f.icons[3].offer==20217)
tick(3)
receive("A",222) receive("B") receive("B",222) receive("C")
assert(f.timer.text=="7s" and f.wait.text=="2 waiting" and f.rows[2][2].text=="Buff 222")
tick(7)
assert(f.title.text=="B Dawn" and f.timer.text=="10s" and f.wait.text=="1 waiting")
units.C="replaced"
tick(10)
assert(not f.shown)
receive("A")
units.A="wrong" click(1)
tick(.3) assert(not f.shown)
units.A="first"
level=12 recipient="WARRIOR"
receive("A")
assert(f.icons[1].offer==19834 and not f.icons[2].shown)
click(1,19834) assert(not f.shown)
unknown[19834]=true receive("A") click(1,19740)
level=3 receive("A") assert(not f.shown)
level="secret" receive("A") assert(not f.shown)
level=60 recipient="PRIEST" receive("A") assert(f.icons[1].offer==25290)
flagged=true click(1) tick(.3) assert(not f.shown)
receive("A") assert(not f.shown)
flagged=false blocked=true receive("A") assert(not f.shown) blocked=false
inGroup=true receive("A") assert(not f.shown) inGroup=false
dead=true receive("A") assert(not f.shown) dead=false
caster="MAGE" recipient="ROGUE" receive("A") assert(not f.shown)
recipient="DRUID" receive("A") receive("B")
auras.B={{spellId=23028,name="group intellect"}}
click(1,10157) assert(not f.shown)
receive("A")
auras.A={{spellId=1459,name="intellect"}}
click(1) tick(.4) assert(not f.shown)
auras={}
caster="PRIEST" recipient="WARRIOR"
receive("A") assert(f.icons[1].offer==10938 and f.icons[2].offer==10958)
combat=true back.clear() combat=false back.clear() assert(not f.shown)
caster="DRUID" receive("A") assert(f.icons[1].offer==9885 and f.icons[2].offer==9910)
tick(10.01) assert(not f.shown)
caster="SHAMAN" receive("A") assert(not f.shown)
print("PASS: preview, steady countdown and color change, merge, FIFO, identity, click gating, classes, ranks, unknown levels, PvP, range, group, dead, existing buffs, combat")
caster="PALADIN" recipient="DRUID"
auras.A={{spellId=19740,name="spell19740",sourceUnit="player"}}
receive("A") assert(not f.shown)
auras={}
receive("A") receive("B")
local b=f.icons[1]
b.scripts.OnMouseDown(b,"LeftButton")
tick(10)
b.scripts.PreClick(b,"LeftButton")
assert(f.title.text=="B Dawn" and not b.attrs.type)
b.scripts.PostClick(b)
back.clear()
receive("A")
b.scripts.OnMouseDown(b,"LeftButton")
units.A="swapped"
b.scripts.PreClick(b,"LeftButton")
assert(not b.attrs.type)
b.scripts.PostClick(b)
back.clear()
print("PASS: existing own blessing, rollover during click, token swapped before release")
back.clear()
cfg.notices.back.duration=20
cfg.notices.back.opacity=30
cfg.backSize=30
back.preview()
assert(f.scale==.3 and f.timer.text=="20s")
tick(19) assert(f.shown and f.timer.text=="1s")
tick(1.1) assert(not f.shown)
print("PASS: smallest Buff Back preview and 20-second countdown")
