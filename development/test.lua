local event, combat, group, dead, now, auras, calls, lines = nil,false,false,false,0,{},0,0
local labels={}
local buttons,editors={},{} 
local scale
SlashCmdList={}
UISpecialFrames={}
local function noop() end
local function widget(kind)
    local w={SetScale=function(_,v) scale=v end,GetStringWidth=function() return 160 end,SetScript=function(self,k,v) self[k]=v if k=="OnEvent" then event=v end end,
        CreateTexture=function() return widget() end, CreateFontString=function() return widget("label") end}
    if kind=="label" then labels[#labels+1]=w; w.SetText=function(self,text) self.value=text end end
    if kind=="Frame" then w.CloseButton=widget("close") end
    if kind=="EditBox" then editors[#editors+1]=w; w.SetText=function(self,text) self.value=text end; w.GetText=function(self) return self.value end end
    if kind=="Button" then buttons[#buttons+1]=w end
    return setmetatable(w,{__index=function() return noop end})
end
CreateFrame=widget
function InCombatLockdown() return combat end
UnitAffectingCombat=InCombatLockdown
function UnitIsDeadOrGhost() return dead end
function UnitIsPlayer(u) return u~="npc" end
function UnitIsUnit(a,b) return a==b end
function UnitExists(u) return u~="gone" end
function UnitIsFriend() return true end
function UnitInParty() return group end
UnitInRaid=noop
function UnitGUID(u) return "g"..u end
function UnitName(u) return "Mage"..u end
function GetTime() return now end
function issecretvalue(x) return x=="secret" end
C_UnitAuras={GetAuraDataByIndex=function(u,i) assert(not combat) return auras[i] end}
C_ChatInfo={PerformEmote=function(e,n) assert(not combat and not dead and e=="THANK" and n=="MageA") calls=calls+1 end}
local output=print
print=function() lines=lines+1 end
unpack=unpack or table.unpack
local ns={}
assert(loadfile("Buffection/BuffBack.lua"))("Buffection",ns)
assert(loadfile("Buffection/Buffection.lua"))("Buffection",ns)
local function fire(e,u) event(nil,e,u) end
local function buff(u,spell)
    now=now+6
    auras[1]={auraInstanceID=now,spellId=spell or 1459,name="Intellect",sourceUnit=u,expirationTime=now+100}
    fire("UNIT_AURA","player")
end
fire("ADDON_LOADED","Buffection")
buff("A")
fire("PLAYER_ENTERING_WORLD")
fire("UNIT_AURA","player")
assert(lines==0 and calls==0)
buff("A")
assert(lines==1 and calls==0)
SlashCmdList.BUFFECTION("")
assert(scale==0.8)
buttons[2].OnClick()
assert(BuffectionDB.preview==false)
now=now-5
buff("A") -- live one second after preview
assert(calls==1)
buttons[2].OnClick()
buttons[2].OnClick()
buff("A")
assert(calls==1) -- mode changes do not bypass live cooldown
calls=0
now=100
buff("player") buff("npc") buff(nil) buff("secret") buff("gone") buff("A",999999)
group=true buff("A") group=false
assert(calls==0)
buff("A") assert(calls==1)
now=now+61
combat=true
buff("A") fire("PLAYER_REGEN_DISABLED") buff("A")
combat=false fire("PLAYER_REGEN_ENABLED") fire("UNIT_AURA","player")
assert(calls==1)
auras[1].expirationTime=now+300
fire("UNIT_AURA","player")
assert(calls==2)
now=now+61
fire("PLAYER_LEAVING_WORLD") buff("A") fire("PLAYER_ENTERING_WORLD")
dead=true fire("PLAYER_DEAD") buff("A") dead=false fire("PLAYER_ALIVE")
fire("UNIT_AURA","player") assert(calls==2)
buttons[1].OnClick() buff("A") buttons[1].OnClick()
fire("UNIT_AURA","player") assert(calls==2)
buff("A") assert(calls==3)
now=now-5 buff("B") assert(calls==3)
now=now+100
BuffectionDB.debug=true
local attempts=0
C_ChatInfo.PerformEmote=function() attempts=attempts+1 return false end
local before=lines
buff("A")
assert(lines==before and attempts==1 and BuffectionDB.lastLiveEmote=="THANK")
now=now+100
C_ChatInfo.PerformEmote=function() error("simulated failure") end
buff("A")
assert(lines==before+1)
fire("ADDON_ACTION_BLOCKED","Buffection")
assert(lines==before+2)
output("PASS: unconfirmed emote stays quiet without retry, exceptions and blocked actions still reported")
buttons[6].OnClick()
assert(BuffectionDB.pool.THANK and BuffectionDB.pool.BOW and BuffectionDB.emote=="RANDOM")
buttons[5].OnClick()
buttons[6].OnClick()
assert(BuffectionDB.pool.BOW and BuffectionDB.emote=="BOW")
buttons[11].OnClick()
assert(BuffectionDB.cooldown==120)
fire("ADDON_LOADED","Buffection")
assert(BuffectionDB.pool.BOW and not BuffectionDB.pool.THANK)
BuffectionDB={preview=false,group=true,debug=true,emote="RANDOM",cooldown=30,attempts=17}
fire("ADDON_LOADED","Buffection")
assert(not BuffectionDB.pool.SALUTE)
assert(BuffectionDB.pool.BOW and BuffectionDB.pool.THANK and not BuffectionDB.pool.WAVE and not BuffectionDB.pool.CHEER)
assert(not BuffectionDB.preview and BuffectionDB.group and BuffectionDB.cooldown==30 and BuffectionDB.attempts==17)
BuffectionDB={emote="WAVE"}
fire("ADDON_LOADED","Buffection")
assert(not BuffectionDB.pool.WAVE and BuffectionDB.pool.THANK and BuffectionDB.emote=="THANK")
output("PASS: emote selection, one minimum, cooldown controls, saved settings migration, live after preview, blocked and failed emotes, baseline, preview, options, cooldowns, source filters, group, combat, refresh, loading, death, toggle")

local cmd=SlashCmdList.BUFFECTION
cmd("size 70")
assert(scale==0.7 and BuffectionDB.panelPercent==70)
fire("ADDON_LOADED","Buffection")
assert(BuffectionDB.panelPercent==70)
for _,arg in ipairs({"size 59","size 101","size","size x"}) do
    cmd(arg)
    assert(scale==0.7 and BuffectionDB.panelPercent==70)
end
combat=true
cmd("size 80")
assert(scale==0.7)
combat=false
cmd("size 60%")
assert(scale==0.6)
cmd("size 100")
assert(scale==1)
output("PASS: default size, saved scale, bounds, invalid input and combat guard")
local db=BuffectionDB
local sent={}
C_ChatInfo.SendChatMessage=function(text,channel,lang,name)
    table.insert(sent,{channel,text,name})
end
C_ChatInfo.PerformEmote=function(action,name)
    table.insert(sent,{"BUILTIN",action,name})
end
assert(db.BUILTIN and not db.WHISPER and not db.SAY and not db.EMOTE and not db.sendAll)
buttons[15].OnClick()
buttons[16].OnClick()
assert(db.BUILTIN)
buttons[17].OnClick()
buttons[18].OnClick()
assert(db.WHISPER and not db.EMOTE and db.SAY and not db.sendAll)
db.messages.WHISPER="{player} thanks {name} for {buff}"
now=now+400
cmd("test")
buff("A")
assert(#sent==0)
db.preview=false
db.debug=true
local savedRandom=math.random
local pick=1
math.random=function(n) assert(n==3) return pick end
local base=lines
buff("A")
assert(#sent==1 and sent[1][1]=="BUILTIN")
pick=2
now=now+90 buff("A")
assert(#sent==2 and sent[2][1]=="WHISPER")
assert(sent[2][2]=="Mageplayer thanks MageA for Intellect" and sent[2][3]=="MageA")
pick=3
now=now+90 buff("A")
assert(#sent==2)
local click=buttons[#buttons-1].OnClick
click()
assert(#sent==3 and sent[3][1]=="SAY" and lines==base)
click()
buff("A")
assert(#sent==3)
now=now+90 buff("A")
combat=true fire("PLAYER_REGEN_DISABLED") combat=false fire("PLAYER_REGEN_ENABLED")
click()
assert(#sent==3)
now=now+90 buff("A")
now=now+26 click()
assert(#sent==3)
now=now+90 buff("A")
local original=UnitGUID
UnitGUID=function() return "changed" end
click()
UnitGUID=original
assert(#sent==3)
math.random=savedRandom
db.debug=false
for i=1,40 do
    local n=#sent
    now=now+90 buff("A")
    click() click()
    assert(#sent==n+1)
end
output("PASS: defaults, tabs, quiet success, random, tokens, private previews, per-click dispatch, cooldown, expiry, changed caster and combat cancellation")
db.BUILTIN,db.WHISPER,db.EMOTE,db.SAY=false,true,false,false
db.messages.WHISPER="{name} / {fullname} / {buff}"
local function checkName(last,display,target)
    function UnitName(u)
        if u=="player" then return "River","Dawn" end
        return "Ash",last
    end
    local count=#sent
    now=now+100
    buff("A")
    if target then
        assert(#sent==count+1)
        assert(sent[#sent][2]=="Ash / "..display.." / Intellect")
        assert(sent[#sent][3]==target)
    else assert(#sent==count) end
end
checkName("Vale","Ash Vale","Ash-Vale")
checkName("North","Ash North","Ash-North")
checkName("","Ash","Ash")
checkName(nil,"Ash","Ash")
checkName("secret")
output("PASS: short and full names, same first name, whisper address, missing and restricted surnames")
db.BUILTIN,db.WHISPER=true,false
for _,pair in ipairs({{"Vale","Ash-Vale"},{"North","Ash-North"},{"","Ash"},{"secret"}}) do
    function UnitName(u) if u=="player" then return "River","Dawn" end return "Ash",pair[1] end
    local n=#sent
    now=now+100 buff("A")
    if pair[2] then
        assert(#sent==n+1 and sent[#sent][1]=="BUILTIN" and sent[#sent][3]==pair[2])
    else assert(#sent==n) end
end
db.BUILTIN,db.WHISPER=false,true
output("PASS: distinct emote addresses for matching first names, no surname and restricted surname")
local old=db.messages.WHISPER
local count=#sent
assert(db.whisperStyle=="Custom")
local edit=editors[2]
edit:SetText(old)
buttons[20].OnClick()
buttons[24].OnClick()
assert(db.whisperStyle=="Custom" and #sent==count)
buttons[30].OnClick()
assert(db.whisperStyle=="Chaotic" and db.messages.WHISPER==old and #sent==count)
function UnitName(u) if u=="player" then return "River","Dawn" end return "Ash","Vale" end
local function live()
    local n=#sent
    now=now+90 buff("A")
    assert(#sent==n+1)
    return sent[#sent][2]
end
local expected={
"Finally, someone recognizes my importance!",
"Buffing me already? At least buy me dinner first.",
"It's the little things that make Azeroth feel like home. Thank you!",
"Survival odds upgraded from questionable to slightly less questionable. Thanks, Ash!",
"Thanks for Intellect, Ash! Safe travels!",
"Your kindness will be remembered, Ash Vale.",
"i love me a free buff in this economy, thanks!"
}
assert(live()==expected[4])
local known={}
for i=21,27 do
    buttons[i].OnClick() buttons[30].OnClick()
    local response=live()
    assert(response==expected[i-20])
    assert(not known[response] and not response:find("{"))
    known[response]=true
end
buttons[28].OnClick() buttons[30].OnClick()
local rng=math.random
math.random=function(max) assert(max==7) return max end
assert(live()==expected[7])
math.random=rng
for j=1,25 do assert(known[live()]) end
buttons[29].OnClick() buttons[30].OnClick()
assert(live()=="Ash / Ash Vale / Intellect")
edit:SetText("Thanks {fullname}! From {player}.")
edit:OnTextChanged(true)
edit:OnEnterPressed()
assert(live()=="Thanks Ash Vale! From River.")
edit:SetText("|invalid")
buttons[30].OnClick()
assert(live()=="Thanks Ash Vale! From River.")
fire("ADDON_LOADED","Buffection")
assert(db.whisperStyle=="Custom" and db.messages.WHISPER=="Thanks {fullname}! From {player}.")
output("PASS: whisper migration, preview isolation, seven presets, shuffle, custom editor, validation, saved text")
db.whisperStyle="Economy"
fire("ADDON_LOADED","Buffection")
assert(db.whisperStyle=="Rough Times" and live()==expected[7])
output("PASS: Rough Times migration and unchanged whisper")

local function hasLabel(text)
    for _,v in ipairs(labels) do if v.value==text then return true end end
end
local beforePreview=#sent
buttons[20].OnClick()
assert(hasLabel("Names and buffs are filled in automatically."))
buttons[24].OnClick()
assert(hasLabel("Survival odds upgraded from questionable to slightly less questionable. Thanks, {name}!"))
buttons[25].OnClick()
assert(hasLabel("Thanks for {buff}, {name}! Safe travels!"))
buttons[26].OnClick()
assert(hasLabel("Your kindness will be remembered, {fullname}."))
edit:SetText("{player} thanks {fullname} for {buff}!")
edit:OnTextChanged(true)
assert(hasLabel("{player} thanks {fullname} for {buff}!"))
buttons[29].OnClick()
buttons[30].OnClick()
local lastLine
print=function(s) lastLine=s end
cmd("test")
assert(lastLine:find("{player} thanks {fullname} for {buff}!",1,true))
assert(#sent==beforePreview)
assert(live()=="River thanks Ash Vale for Intellect!")
output("PASS: literal placeholders, template-only test, automatic live substitution")
local function savedCount()
    local n=0
    for _,l in ipairs(labels) do if l.value=="Saved" then n=n+1 end end
    return n
end
buttons[30]:OnHide() -- clear the preceding test’s active confirmation
for i,index in ipairs({19,30}) do
    local b=buttons[index]
    local field=editors[i]
    field:SetText("Thanks!")
    b:OnMouseDown("LeftButton")
    b:OnMouseUp("LeftButton")
    b:OnClick()
    assert(savedCount()==1)
    b:OnUpdate(0.35)
    field:OnEnterPressed()
    b:OnUpdate(0.8)
    assert(savedCount()==1)
    b:OnUpdate(0.7)
    assert(savedCount()==0 and rawget(b,"OnUpdate")==nil)
    b:OnClick()
    field:OnTextChanged(true)
    assert(savedCount()==0)
    field:SetText("   ")
    b:OnClick()
    assert(savedCount()==0)
    field:SetText("Thanks!")
    b:OnClick()
    b:OnHide()
    assert(savedCount()==0)
end
output("PASS: save feedback for both panels, Enter, repeat, timeout, editing, validation and hide")

assert(hasLabel("Salute"))
db.preview=false
db.BUILTIN,db.WHISPER,db.EMOTE,db.SAY=true,false,false,false
db.pool={THANK=true}
buttons[7].OnClick()
buttons[5].OnClick()
assert(db.emote=="SALUTE")
fire("ADDON_LOADED","Buffection")
assert(live()=="SALUTE")
buttons[5].OnClick()
local originalRandom=math.random
for i,key in ipairs({"THANK","SALUTE"}) do
    math.random=function(n) assert(n==2) return i end
    assert(live()==key)
end
math.random=originalRandom
buttons[7].OnClick()
assert(live()=="THANK")
output("PASS: Salute selection, reload, rotation and deselection")
do
    assert(not db.shuffleEmotes and hasLabel("Shuffle"))
    local shuffle=buttons[8]
    shuffle.OnClick()
    assert(db.shuffleEmotes and db.pool.THANK)
    local prior="THANK"
    local seen={}
    local rng=math.random
    for i=1,120 do
        if i==40 then fire("ADDON_LOADED","Buffection") assert(db.shuffleEmotes) end
        cmd("test")
        assert(db.lastLiveEmote==prior)
        math.random=function(n) assert(n==2) return math.floor(i/2)%2+1 end
        local gesture=live()
        math.random=rng
        assert(gesture~=prior and gesture==db.lastLiveEmote)
        prior=gesture
        seen[gesture]=true
    end
    assert(seen.THANK and seen.BOW and seen.SALUTE)
    shuffle.OnClick()
    assert(not db.shuffleEmotes and live()=="THANK")
    shuffle.OnClick()
    buttons[6].OnClick()
    assert(not db.shuffleEmotes and live()=="BOW")
    buttons[5].OnClick()
    buttons[6].OnClick()
    output("PASS: Shuffle avoids consecutive repeats across 120 live simulations, preview isolation, reload, restore and manual selection")
end
local arrivals={}
ns.back.receive=function(unit,guid,name,title,id)
    arrivals[#arrivals+1]={unit,guid,name,title,id}
end
db.buffBack=true
now=now+120
local previousCount=#sent
buff("A",1126)
buff("A",467)
buff("B",1243)
assert(#arrivals==3 and arrivals[1][5]==1126 and arrivals[2][5]==467 and arrivals[3][1]=="B")
assert(#sent==previousCount+2)
fire("PLAYER_REGEN_DISABLED")
buff("A",1243)
fire("PLAYER_REGEN_ENABLED")
assert(#arrivals==3)
output("PASS: live buff detection feeds offers independently of thanks cooldowns, no combat backlog")

-- Standalone editor buttons after the two save controls and Buff Back.
fire("PLAYER_ENTERING_WORLD")
local split,include,outside,inside=buttons[32],buttons[33],buttons[34],buttons[35]
buttons[15].OnClick()
assert(not db.splitReplies and db.groupReplies.BUILTIN and not db.groupReplies.WHISPER)
db.buffBack=false
db.group=false
db.preview=false
db.sendAll=false
local raid=false
function UnitInRaid() if raid then return 7 end end
local function receiveFrom(where,expected)
    group,raid=where=="party",where=="raid"
    local n=#sent
    now=now+400
    buff("A")
    assert(#sent==n+(expected and 1 or 0),where.." unexpected count")
    if expected then assert(sent[#sent][1]==expected,where.." wrong reply") end
end
split.OnClick()
assert(db.splitReplies and not db.group)
inside.OnClick()
buttons[16].OnClick()
assert(not db.groupReplies.BUILTIN and hasLabel("Group replies off"))
fire("ADDON_LOADED","Buffection")
assert(not db.groupReplies.BUILTIN and not db.groupReplies.WHISPER and not db.groupReplies.SAY)
receiveFrom("party")
receiveFrom("raid")
local prior=#sent
click()
assert(#sent==prior)
raid=false
now=now-5
buff("A")
assert(#sent==prior+1 and sent[#sent][1]=="BUILTIN")
outside.OnClick()
buttons[16].OnClick()
assert(db.BUILTIN)
inside.OnClick()
buttons[16].OnClick()
assert(db.groupReplies.BUILTIN)
output("PASS: group silence persists, no prompt or cooldown, strangers remain enabled and group replies resume")
receiveFrom("party","BUILTIN")
receiveFrom("raid","BUILTIN")
buttons[17].OnClick()
buttons[16].OnClick()
assert(db.groupReplies.WHISPER and not db.groupReplies.BUILTIN)
db.debug=true
local logs={}
print=function(line) logs[#logs+1]=line end
receiveFrom("party","WHISPER")
receiveFrom("raid","WHISPER")
assert(#logs==0)
receiveFrom("outside","BUILTIN")
assert(#logs==0)
db.groupReplies.sendAll=true
db.sendAll=true
db.pool.CHEER=true
db.pool.WAVE=true
fire("ADDON_LOADED","Buffection")
assert(not db.groupReplies.sendAll and not db.sendAll and not db.pool.CHEER and not db.pool.WAVE and db.pool.THANK)
buttons[18].OnClick()
outside.OnClick()
buttons[17].OnClick()
buttons[16].OnClick()
buttons[18].OnClick()
assert(not db.BUILTIN and db.WHISPER and db.SAY)
assert(db.groupReplies.SAY and db.groupReplies.WHISPER)
local choice=1
math.random=function(max) assert(max==2) return choice end
for _,where in ipairs({"party","raid","outside"}) do
    choice=1
    receiveFrom(where,"WHISPER")
    local count=#sent
    click()
    assert(#sent==count)
    choice=2
    receiveFrom(where)
    click() click()
    assert(#sent==count+1 and sent[#sent][1]=="SAY")
end
assert(#logs==0)
output("PASS: Whisper or Say exclusively for each audience, no success chatter, split overrides shared filter, legacy migration")
receiveFrom("outside")
group=true
local n=#sent
click()
assert(#sent==n)
receiveFrom("party")
split.OnClick()
click()
assert(#sent==n)
receiveFrom("raid")
include.OnClick()
assert(db.group)
choice=1
receiveFrom("raid","WHISPER")
include.OnClick()
assert(not db.group)
split.OnClick()
assert(db.splitReplies and not db.group)
db.preview=true
n=#sent
receiveFrom("party")
receiveFrom("outside")
cmd("test")
click()
assert(#sent==n)
db.preview=false
fire("ADDON_LOADED","Buffection")
assert(db.splitReplies and not db.group and db.groupReplies.WHISPER)
receiveFrom("party","WHISPER")
math.random=savedRandom
output("PASS: membership change and pending prompt cancellation, shared filter restored, private previews and reload")
local savedRaid=UnitInRaid
function UnitInRaid() return "secret" end
receiveFrom("outside")
UnitInRaid=savedRaid
db.groupReplies={}
fire("ADDON_LOADED","Buffection")
assert(db.groupReplies.BUILTIN and not db.groupReplies.WHISPER)
receiveFrom("party","BUILTIN")
output("PASS: group Say prompt, unreadable membership and empty profile recovery")
for _,side in ipairs({"base","group","mixed"}) do
    BuffectionDB={preview=false,BUILTIN=false,WHISPER=side~="base",EMOTE=true,
        messages={EMOTE="old text",SAY="Keep me"},splitReplies=true,group=true,
        groupReplies={BUILTIN=false,EMOTE=true,SAY=side~="group"}}
    fire("ADDON_LOADED","Buffection")
    local cfg=BuffectionDB
    assert(cfg.EMOTE==nil and cfg.groupReplies.EMOTE==nil and cfg.messages.EMOTE==nil)
    assert(cfg.messages.SAY=="Keep me" and cfg.preview==(side~="mixed"))
    assert(cfg.BUILTIN==(side=="base") and cfg.groupReplies.BUILTIN==(side=="group"))
    assert(cfg.WHISPER==(side~="base") and cfg.groupReplies.SAY==(side~="group"))
end
assert(hasLabel("Emote • auto") and hasLabel("Say message") and not hasLabel("Custom emote • click"))
output("PASS: retired channel removed from UI, both saved profiles and messages, safe single-channel fallback")
