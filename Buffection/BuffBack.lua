-- Optional return buffs. Spell actions belong exclusively to secure click buttons.
local _,ns=...
local unpack=unpack or table.unpack
local back={}
ns.back=back
local cfg,safe,log
local queue={}
local frame,gate,draw,advance
local media="Interface\\AddOns\\Buffection\\Media\\"
local function visible(v) return not issecretvalue or not issecretvalue(v) end
local function read(v) if visible(v) then return v end end
local mana={PALADIN=true,SHAMAN=true,HUNTER=true,DRUID=true,MAGE=true,PRIEST=true,WARLOCK=true}
local physical={PALADIN=true,SHAMAN=true,HUNTER=true,DRUID=true,ROGUE=true,WARRIOR=true}
-- Deliberately use trainer level as a conservative floor. No speculative higher ranks.
local catalog={
    MAGE={{"Intellect",mana,{1459,1460,1461,10156,10157},{1,14,28,42,56},{23028}}},
    DRUID={{"Mark",nil,{1126,5232,6756,5234,8907,9884,9885},{1,10,20,30,40,50,60},{21849,21850}},
           {"Thorns",physical,{467,782,1075,8914,9756,9910},{6,14,24,34,44,54}}},
    PRIEST={{"Fortitude",nil,{1243,1244,1245,2791,10937,10938},{1,12,24,36,48,60},{21562,21564}},
            {"Spirit",mana,{14752,14818,14819,27841},{30,40,50,60},{27681}},
            {"Shadow",nil,{976,10957,10958},{30,42,56},{27683}}},
    PALADIN={{"Might",physical,{19740,19834,19835,19836,19837,19838,25291},{4,12,22,32,42,52,60},{25782,25916}},
             {"Wisdom",mana,{19742,19850,19852,19853,19854,25290},{14,24,34,44,54,60},{25894,25918}},
             {"Kings",nil,{20217},{20},{25898}}}
}
local lastCheck
local function stranger(u)
    local party,raid=UnitInParty(u),UnitInRaid(u)
    return visible(party) and visible(raid) and not party and not raid
end
function back.status()
    if not cfg.buffBack then return "Off" end
    if not cfg.enabled then return "Detection is off" end
    if cfg.preview then return "Private preview pauses live offers" end
    local p=queue[1]
    if p and p.lost then return "Caster no longer in view" end
    if p and p.selected then
        if read(UnitGUID("target"))==p.guid then return "Giver selected • click to cast" end
        return "Exact target not selected • select the giver manually"
    end
    if p and p.clicked and p.feedback then
        if p.feedback=="Click received" and GetTime()-p.clickTime>1 then
            return "No spellcast detected for spell "..p.clicked.." on "..p.clickUnit
        end
        return p.feedback.." • spell "..p.clicked.." • "..p.clickUnit
    end
    return lastCheck or "Waiting for a new buff"
end
local function knows(fn,id)
    if type(fn)~="function" then return false end
    local ok,value=pcall(fn,id)
    return ok and read(value)==true
end
local function learned(id)
    local book=C_SpellBook or {}
    return (knows(book.IsSpellKnown,id) or knows(book.IsSpellKnownOrInSpellBook,id)
        or knows(IsPlayerSpell,id) or knows(IsSpellKnown,id)) and read(C_Spell.GetSpellName(id))
end
-- A transient target or mouseover can disappear while a stable token still exists.
local function resolve(p)
    local function matches(u)
        return read(UnitExists(u)) and read(UnitGUID(u))==p.guid
    end
    -- Prefer a manually selected giver even when the original nameplate still exists.
    if matches("target") then return "target" end
    if p.unit~="mouseover" and matches(p.unit) then return p.unit end
    if matches("focus") then return "focus" end
    for i=1,4 do if matches("party"..i) then return "party"..i end end
    if IsInRaid and IsInRaid() then
        for i=1,40 do if matches("raid"..i) then return "raid"..i end end
    end
    for i=1,40 do if matches("nameplate"..i) then return "nameplate"..i end end
    if matches("mouseover") then return "mouseover" end
end
local function eligible(p)
    if not safe() or not cfg.enabled or not cfg.buffBack or cfg.preview then return end
    local u=resolve(p)
    p.lost=not u
    if not u then return nil,"Caster no longer in view" end
    p.unit=u
    if not read(UnitExists(u)) or read(UnitGUID(u))~=p.guid or not read(UnitIsPlayer(u))
        or not read(UnitIsFriend("player",u)) or UnitIsUnit(u,"player") then return nil,"Invalid recipient" end
    if UnitIsPVPFreeForAll then
        local ffa=UnitIsPVPFreeForAll(u)
        if not visible(ffa) or ffa then return nil,"Free-for-all PvP or unavailable flag" end
    end
    local dead,pvp,combat=UnitIsDeadOrGhost(u),UnitIsPVP(u),UnitAffectingCombat(u)
    if not visible(dead) or not visible(pvp) or not visible(combat) or dead or pvp or combat then return nil,"Recipient dead, in combat, PvP flagged or unavailable" end
    if not stranger(u) then return nil,"Strangers only" end
    local _,caster=UnitClass("player")
    if not visible(caster) or not catalog[caster] then return nil,"No supported return spells for your class" end
    local _,class=UnitClass(u)
    local level=read(UnitLevel(u))
    if not level or level<1 or not visible(class) or not (mana[class] or physical[class]) then return nil,"Recipient class or level unavailable" end
    local have={}
    for i=1,255 do
        local aura=C_UnitAuras.GetAuraDataByIndex(u,i,"HELPFUL")
        if not visible(aura) then return nil,"Recipient buffs unavailable" end
        if not aura then break end
        local id,title=read(aura.spellId),read(aura.name)
        if not id and not title then return nil,"Recipient buff unavailable" end
        if p.clicked and (id==p.clicked or (title and title==C_Spell.GetSpellName(p.clicked)))
            and read(aura.sourceUnit)=="player" then
            return nil,"Return buff confirmed"
        end
        if id then have[id]=true end
        if title then have[title]=true end
        if caster=="PALADIN" then
            if not visible(aura.sourceUnit) then return nil,"Blessing source unavailable" end
            if aura.sourceUnit=="player" then
                -- A second blessing from us would replace our earlier blessing.
                for _,known in ipairs({19740,19742,20217,1038,20911,19977,25782,25894,25898,25895,25899,25890}) do
                    if id==known or (title and title==C_Spell.GetSpellName(known)) then return nil,"Your blessing is already active" end
                end
            end
        end
    end
    local options={}
    local reason="No missing buff for this class"
    for _,family in ipairs(catalog[caster]) do
        local title,classes,ids,levels,groups=unpack(family)
        local missing=not classes or classes[class]
        for _,id in ipairs(ids) do
            if have[id] or have[C_Spell.GetSpellName(id)] then missing=false end
        end
        for _,id in ipairs(groups or {}) do
            if have[id] or have[C_Spell.GetSpellName(id)] then missing=false end
        end
        if missing then
            if #options==0 then reason="No learned rank for this level" end
            for rank=#ids,1,-1 do
                local id=ids[rank]
                if levels[rank]<=level and learned(id) then
                    reason="Out of range or range unavailable"
                    local range=C_Spell.IsSpellInRange and C_Spell.IsSpellInRange(id,u)
                    if visible(range) and range~=false and range~=0 then
                        options[#options+1]={id=id,title=title,rank=rank}
                    end
                    break
                end
            end
        end
    end
    if #options>0 then return options end
    return nil,reason
end
local function choices(p)
    if p.demo then return p.demo end
    local ok,res,reason=pcall(eligible,p)
    if ok then
        if not res and reason then lastCheck=reason end
        return res
    end
    lastCheck="Eligibility check failed • "..tostring(res)
    if cfg.debug then log("Buff Back check failed: "..tostring(res)) end
end
local function pic(parent,id,x,y,w,h,layer)
    local t=parent:CreateTexture(nil,layer or "ARTWORK")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    if id then t:SetTexture(media..id..".tga") end
    return t
end
local function text(parent,x,y,w,h,size,align,serif)
    local l=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    l:SetFont(media..(serif and "CormorantGaramond_400Regular.ttf" or "DMSans_400Regular.ttf"),size,"")
    l:SetShadowOffset(0,0)
    l:SetWordWrap(false)
    l:SetPoint("TOPLEFT",x,-y)
    l:SetSize(w,h)
    l:SetJustifyH(align or "LEFT")
    return l
end
local function button(parent,x,y,w,h,title,click)
    local b=CreateFrame("Button",nil,parent)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetSize(w,h)
    b:SetScript("OnClick",click)
    if title then
        local line=b:CreateTexture(nil,"BACKGROUND")
        line:SetPoint("BOTTOM",0,0)
        line:SetSize(w,1)
        line:SetColorTexture(.5,.41,.54,.56)
        local hover=b:CreateTexture(nil,"HIGHLIGHT")
        hover:SetAllPoints(b)
        hover:SetColorTexture(1,.59,.47,.09)
        b.label=text(b,0,0,w,h,14,"CENTER")
        b.label:SetText(title)
    end
    return b
end
local function place()
    frame:SetScale(cfg.backSize/100)
    frame:SetAlpha(cfg.notices.back.opacity/100)
    frame:SetFrameStrata(queue[1] and queue[1].demo and "FULLSCREEN_DIALOG" or "HIGH")
    frame:ClearAllPoints()
    if cfg.backX and cfg.backY then
        frame:SetPoint("CENTER",UIParent,"BOTTOMLEFT",cfg.backX/cfg.backSize*100,cfg.backY/cfg.backSize*100)
    else frame:SetPoint("BOTTOM",UIParent,"BOTTOM",0,180) end
end
-- Both halves of one mouse click must use the same action. Only a
-- completed first click can authorize the second click on that exact icon.
-- Only a single literal name is accepted. Never shorten a surname or
-- insert conditions, control characters, or other commands into macro text.
local function exactName(name)
    if type(name)~="string" or #name>200 or not name:find("%S") then return end
    if name:find("[^%a '\128-\255%-]") then return end
    return "/targetexact "..name
end
local function bind(b,p,id,cast)
    b:SetAttribute("type1",nil)
    b:SetAttribute("unit",nil)
    b:SetAttribute("spell1",nil)
    b:SetAttribute("macrotext1",nil)
    if not p or not id or p.demo or p.lost then return end
    if cast then
        b:SetAttribute("unit","target")
        b:SetAttribute("spell1",id)
        b:SetAttribute("type1","spell")
    elseif p.command then
        b:SetAttribute("macrotext1",p.command)
        b:SetAttribute("type1","macro")
    end
end
local function notice(p)
    if not frame or queue[1]~=p then return end
    local ready=p.selected and not p.demo and read(UnitGUID("target"))==p.guid and stranger("target")
    frame.heading:SetText(ready and "Click to cast" or "Click to select target")
end
local function attachCast(b)
    b:RegisterForClicks("LeftButtonDown","LeftButtonUp")
    b:SetAttribute("checkselfcast",false)
    b:SetAttribute("checkfocuscast",false)
    b:SetScript("OnMouseDown",function(self,key)
        if key~="LeftButton" or InCombatLockdown() then return end
        self.pressed,self.downOwner=self.offer,self.owner
        self.phase,self.marked=false,false
    end)
    b:SetScript("PreClick",function(self,key,down)
        if InCombatLockdown() then return end
        local p=queue[1]
        self.valid=false
        if down then
            self.pressed,self.downOwner=self.offer,self.owner
            self.phase,self.marked=false,false
        end
        if not p or p.demo or key~="LeftButton" or not safe() or self.owner~=p or self.downOwner~=p
            or not self.offer or self.offer~=self.pressed or GetTime()>=p.untilTime then bind(self) return end
        if (SpellIsTargeting and SpellIsTargeting()) or (CursorHasItem and CursorHasItem()) then
            bind(self)
            p.selected=nil
            notice(p)
            return
        end
        local eligibleNow=false
        for _,opt in ipairs(choices(p) or {}) do
            if opt.id==self.offer then eligibleNow=true break end
        end
        if not eligibleNow then bind(self) p.selected=nil notice(p) return end
        if not self.phase then
            self.phase=(p.selected==self.offer and p.unit=="target") and "spell" or "target"
        end
        if self.phase=="target" then
            if not p.command then
                bind(self)
                lastCheck="No safe target name"
                return
            end
            if self:GetAttribute("type1")~="macro" or self:GetAttribute("macrotext1")~=p.command then
                bind(self,p,self.offer,false)
            end
            self.valid=true
            return
        end
        if p.unit~="target" or read(UnitGUID("target"))~=p.guid or not stranger("target") then
            bind(self)
            p.selected=nil
            notice(p)
            return
        end
        bind(self,p,self.offer,true)
        self.valid=true
        if self.marked then return end
        self.marked=true
        p.clicked,p.clickTime,p.feedback=self.offer,GetTime(),"Click received"
        p.clickUnit="target"
        p.clickSerial=(p.clickSerial or 0)+1
        local serial=p.clickSerial
        lastCheck=p.feedback
        if ns.journal then
            ns.journal.mark(p.guid,self.offer,"target",function(message,confirmed)
                if queue[1]~=p or serial~=p.clickSerial then return end
                p.feedback,lastCheck=message,message
                if confirmed and safe() then advance() end
            end)
        end
    end)
    b:SetScript("PostClick",function(self,key,down)
        if InCombatLockdown() or down then return end
        local p=queue[1]
        bind(self)
        if p and not p.demo and self.downOwner==p and self.owner==p then
            if self.valid and self.phase=="target" and self.offer==self.pressed then
                p.selected=self.offer
                lastCheck="First click • waiting for second click"
            else
                p.selected=nil
            end
            notice(p)
        end
        self.pressed,self.downOwner,self.marked,self.phase,self.valid=nil,nil,nil,nil,nil
    end)
    b:SetScript("OnEnter",function(self)
        if self.offer and cfg.tips~=false then
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetSpellByID(self.offer)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
local function tick()
    local p=queue[1]
    if not p or InCombatLockdown() then return end
    if not safe() then back.clear() return end
    local now=GetTime()
    local left=p.untilTime-now
    if left<=0 then
        if p.feedback then lastCheck=back.status() end
        advance()
        return
    end
    local timer=frame.timer
    local seconds=math.ceil(left)
    if p.seconds~=seconds then
        timer:SetText(seconds.."s")
        if seconds<=3 then timer:SetTextColor(0.965,0.275,0.408)
        else timer:SetTextColor(1,0.59,0.47) end
        p.seconds=seconds
    end
    if not p.check or now>=p.check then
        p.check=now+0.25
        local opts=choices(p)
        if not opts and p.lost then
            -- A mouseover token may disappear when the pointer enters the card.
            -- Leave the offer unarmed until the same GUID is visible again.
            for _,button in ipairs(frame.icons) do bind(button) end
            p.bound=nil
            p.selected=nil
            notice(p)
            p.feedback=nil
            return
        end
        if not opts then advance() return end
        if p.selected then
            local stillOffered=false
            for _,opt in ipairs(opts) do if opt.id==p.selected then stillOffered=true end end
            if not stillOffered then p.selected=nil end
            notice(p)
        end
        local changed=p.bound~=p.unit or #opts~=#p.options
        for i,v in ipairs(opts) do
            if not p.options[i] or p.options[i].id~=v.id then changed=true end
        end
        if changed then p.options=opts draw() end
    end

end
local function build()
    if frame then return end
    gate=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
    gate:SetAllPoints(UIParent)
    RegisterStateDriver(gate,"visibility","[combat] hide; show")
    frame=CreateFrame("Frame","BuffectionReturn",gate)
    frame:Hide()
    frame:SetSize(284,346)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",function(self) if safe() then self:StartMoving() end end)
    frame:SetScript("OnDragStop",function(self)
        if InCombatLockdown() then return end
        self:StopMovingOrSizing()
        self:SetUserPlaced(false)
        local x,y=self:GetCenter()
        if x and y then cfg.backX=x*cfg.backSize/100 cfg.backY=y*cfg.backSize/100 end
    end)
    pic(frame,"Return",0,0,284,346,"BACKGROUND")
    pic(frame,"Heart",16,18,21,19)
    frame.title=text(frame,46,7,192,39,23,nil,true)
    local close=button(frame,242,9,32,32,nil,function() advance() end)
    pic(close,"Close",9,9,14,14)
    frame.rows={}
    for i=1,2 do
        local y=58+(i-1)*38
        frame.rows[i]={pic(frame,nil,18,y,31,31),text(frame,59,y,210,31,15)}
    end
    pic(frame,nil,16,139,252,1):SetColorTexture(.38,.25,.33,1)
    local heading=text(frame,17,144,250,27,17)
    heading:SetTextColor(1,.59,.47)
    frame.heading=heading
    frame.icons={}
    for i=1,3 do
        local b=CreateFrame("Button",nil,frame,"SecureActionButtonTemplate")
        b:SetSize(84,91)
        pic(b,"SpellFrame",12,0,60,60)
        b.icon=pic(b,nil,15,3,54,54,"BORDER")
        b.icon:SetDrawLayer("OVERLAY")
        b.icon:SetTexCoord(.07,.93,.07,.93)
        b.caption=text(b,0,62,84,24,14,"CENTER")
        attachCast(b)
        frame.icons[i]=b
    end
    frame.badge=pic(frame,"Badge",17,291,108,32)
    frame.wait=text(frame,17,291,108,32,14,"CENTER")
    frame.timer=text(frame,195,286,72,40,28,"CENTER")
    frame:SetScript("OnUpdate",tick)
end
local function texture(id)
    return C_Spell.GetSpellTexture(id) or 134400
end
draw=function()
    if InCombatLockdown() then return end
    local p=queue[1]
    p.bound=p.unit
    frame.title:SetText(p.name)
    notice(p)
    for i,row in ipairs(frame.rows) do
        local entry=p.buffs[i]
        row[1]:SetShown(entry~=nil)
        row[2]:SetShown(entry~=nil)
        if entry then
            row[1]:SetTexture(texture(entry.id))
            row[2]:SetText(entry.title..(i==2 and #p.buffs>2 and "  +"..(#p.buffs-2) or ""))
        end
    end
    for i,b in ipairs(frame.icons) do
        local opt=p.options[i]
        bind(b,p,opt and opt.id,false)
        if b.owner~=p or b.offer~=(opt and opt.id) then
            b.pressed,b.downOwner,b.marked=nil,nil,nil
        end
        b.owner=p
        b.offer=opt and opt.id
        if opt then
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT",142-42*#p.options+84*(i-1),-182)
            b.icon:SetTexture(texture(opt.id))
            b.caption:SetText(opt.title)
        end
        b:SetShown(opt~=nil)
    end
    frame.badge:SetShown(p.demo~=nil or #queue>1)
    frame.wait:SetText(p.demo and "No casting" or (#queue>1 and (#queue-1).." waiting" or ""))
end
local function start()
    while queue[1] do
        local p=queue[1]
        local opts=choices(p)
        if opts then
            build()
            p.options=opts
            p.untilTime=GetTime()+cfg.notices.back.duration
            p.check=GetTime()+.25
            draw()
            place()
            frame:Show()
            if not p.demo then lastCheck="Return offer shown" end
            tick()
            return
        end
        table.remove(queue,1)
    end
    back.clear()
end
advance=function()
    if InCombatLockdown() then return end
    if queue[1] then table.remove(queue,1) end
    start()
end
function back.clear()
    queue={}
    if InCombatLockdown() then return end
    if frame then
        if frame:IsShown() then frame:StopMovingOrSizing() end
        frame:Hide()
        for _,b in ipairs(frame.icons) do
            bind(b)
            b.owner,b.offer,b.pressed,b.marked,b.downOwner=nil,nil,nil,nil,nil
        end
    end
end
function back.receive(unit,guid,name,title,id)
    if not cfg.buffBack or cfg.preview or not safe() or not stranger(unit) then return end
    if queue[1] and queue[1].demo then back.clear() end
    for _,p in ipairs(queue) do
        if p.guid==guid then
            p.unit=unit
            for _,entry in ipairs(p.buffs) do if entry.title==title then return end end
            p.buffs[#p.buffs+1]={id=id,title=title}
            if p==queue[1] then draw() end
            return
        end
    end
    local p={unit=unit,guid=guid,name=name,command=exactName(name),buffs={{title=title,id=id}}}
    if not choices(p) then return end
    lastCheck="Eligible offer queued"
    queue[#queue+1]=p
    if #queue==1 then start() else draw() end
end
function back.previewing() return queue[1] and queue[1].demo~=nil end
function back.cancelSample()
    if back.previewing() then back.clear() end
end
local function demo()
    if not safe() or (queue[1] and not queue[1].demo) then log("Finish the current offer first.") return end
    if ns.journal and ns.journal.prepareSample and not ns.journal.prepareSample() then return end
    queue={{name="Preview",buffs={{id=1126,title="Mark of the Wild"},{id=467,title="Thorns"}},
        demo={{id=19740,title="Might"},{id=19742,title="Wisdom"}}}}
    start()
end
function back.restyle()
    if frame and frame:IsShown() and safe() then place() end
end
function back.open()
    if safe() then ns.journal.open(11) end
end
function back.event(event)
    back.clear()
end
function back.init(db,guard,logger)
    cfg,safe,log=db,guard,logger
    cfg.backGroup=nil
    if type(cfg.backSize)~="number" then cfg.backSize=90 end
    cfg.backSize=math.max(30,math.min(120,cfg.backSize))
    if type(cfg.notices)~="table" then cfg.notices={} end
    cfg.notices.back=cfg.notices.back or {opacity=100,duration=10}
    if cfg.buffBack==nil then cfg.buffBack=false end
end
function back.preview() demo() end
