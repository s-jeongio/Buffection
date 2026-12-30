-- Passive correlation. No keybind, target changes, spell hooks or combat log.
local _,ns=...
local J=ns.journal
local casts,used,mark,credited={},{},nil,{}
local cfg,safe,log,spells,names
local function read(v)
    if not issecretvalue or not issecretvalue(v) then return v end
end
local function valid(unit)
    if not read(UnitExists(unit)) or not read(UnitIsPlayer(unit)) or UnitIsUnit(unit,"player")
        or not read(UnitIsFriend("player",unit)) then return end
    local guid=read(UnitGUID(unit))
    local first,last=UnitName(unit)
    if not guid or not read(first) or (issecretvalue and issecretvalue(last)) then return end
    return guid,first..(last and last~="" and " "..last or "")
end
local function clean(s) return (s:gsub("%-"," "):lower()) end
local function locate(target,priority)
    local found
    local function try(u)
        local id,name=valid(u)
        if id and clean(name)==target then found={unit=u,id=id,name=name} return true end
    end
    if priority and try(priority) then return found end
    for _,u in ipairs({"target","mouseover","focus"}) do if try(u) then return found end end
    for i=1,4 do if try("party"..i) then return found end end
    if IsInRaid() then
        for i=1,40 do if try("raid"..i) then return found end end
    end
    if C_NamePlate and C_NamePlate.GetNamePlates then
        for _,plate in ipairs(C_NamePlate.GetNamePlates()) do
            local u=not (plate.IsForbidden and plate:IsForbidden()) and read(plate.namePlateUnitToken)
            if u and try(u) then return found end
        end
    end
    for i=1,40 do if try("nameplate"..i) then return found end end
end
-- Distinguish an empty slot from data we cannot inspect. A missing baseline
-- must never turn an old aura into a new one.
local function snapshot(unit,id,title)
    for i=1,255 do
        local aura=C_UnitAuras.GetAuraDataByIndex(unit,i,"HELPFUL")
        if issecretvalue and issecretvalue(aura) then return nil,false end
        if not aura then return nil,true end
        local spell,name=read(aura.spellId),read(aura.name)
        if not spell and not name then return nil,false end
        if spell==id or name==title then
            local u=read(aura.sourceUnit)
            if not u then return nil,false end
            if u=="player" or read(UnitIsUnit(u,"player")) then
                return {key=read(aura.auraInstanceID),expires=read(aura.expirationTime),duration=read(aura.duration)},true
            end
        end
    end
    return nil,false
end
local function attribution(c,p)
    local a=snapshot(p.unit,c.id,c.title)
    if not a then return end
    if c.before then
        if (a.key and c.before.key and a.key~=c.before.key)
            or (a.expires and c.before.expires and a.expires>c.before.expires+0.25) then return a end
    elseif c.baseline or (a.duration and a.duration>0 and a.expires and a.expires-a.duration>=c.at-0.3) then
        return a
    end
end
-- Overlapping SENT/SUCCEEDED pairs can point to the same application.
-- Remember each recipient and spell for just longer than the cast timeout.
local function claim(p,c,a,t)
    local key=p.id.."|"..c.title
    local prev=credited[key]
    if prev and not ((a.key and prev.key and a.key~=prev.key)
        or (a.expires and prev.expires and a.expires>prev.expires+.25)) then return false end
    a.untilTime=t+12
    credited[key]=a
    return true
end
function J.mark(guid,id,unit,feedback)
    mark={guid=guid,id=id,unit=unit,at=GetTime(),feedback=feedback}
end
function J.clearTracking() casts,used,mark,credited={},{},nil,{} end
function J.cast(event,unit,a,b,d)
    if not safe() or unit~="player" then return end
    local now=GetTime()
    local sent=event=="UNIT_SPELLCAST_SENT"
    local key
    if sent then key=read(b) else key=read(a) end
    if not key or key=="" or used[key] then return end
    if sent then
        local id,target=read(d),read(a)
        if not id or not target or target=="" then return end
        local title=read(C_Spell.GetSpellName(id))
        if not title or not (spells[id] or names[title]) then return end
        local via=mark and mark.id==id and now-mark.at<1 and mark or nil
        local who=locate(clean(target),via and via.unit)
        local c={at=now,id=id,target=clean(target),title=title,who=who,via=via}
        if via then
            mark=nil
            if via.feedback then via.feedback("Cast sent, waiting for confirmation") end
        end
        if who then
            c.before,c.baseline=snapshot(who.unit,id,title)
            if not c.baseline then return end
        end
        casts[key]=c
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
        local c=casts[key]
        if c and read(b)==c.id then
            c.success=now
            if c.via and c.via.feedback then c.via.feedback("Cast succeeded, checking recipient") end
        end
    else
        local c=casts[key]
        if c and c.via and c.via.feedback then c.via.feedback("Cast failed or interrupted") end
        casts[key]=nil
    end
end
function J.poll()
    if not safe() then return end
    local t=GetTime()
    for k,expiry in pairs(used) do if t>=expiry then used[k]=nil end end
    for k,a in pairs(credited) do if t>=a.untilTime then credited[k]=nil end end
    for k,c in pairs(casts) do
        if t-c.at>10 or (c.success and t-c.success>1.5) then
            casts[k]=nil
            if cfg.debug and c.success then log("Stats skipped "..c.title.." • recipient or aura unconfirmed.") end
        elseif c.success then
            local p=c.who
            if not p or read(UnitGUID(p.unit))~=p.id then
                p=locate(c.target)
                if c.who and p and p.id~=c.who.id then p=nil end
            end
            local observed=p and attribution(c,p)
            if observed then
                casts[k]=nil
                used[k]=t+12
                if claim(p,c,observed,t) then
                    local returned=c.via and c.via.guid==p.id
                    J.record("given",p.id,p.name,c.title,returned)
                    if returned and c.via.feedback then c.via.feedback("Return buff confirmed",true) end
                end
            end
        end
    end
end
function J.track(settings,guard,logger,ids,titles)
    cfg,safe,log,spells,names=settings,guard,logger,ids,titles
end
