local _,ns=...
local back=ns.back
local J=ns.journal
-- Buffection | WoW Forever
local f = CreateFrame("Frame")
local db, ready, previous, refresh
local timers = {preview={}, live={}}
local result = "No live attempt this session"
local choices = {"THANK", "BOW", "CHEER", "WAVE", "SALUTE"}
local function selectedEmotes()
    local list={}
    for _,token in ipairs(choices) do
        if db.pool[token] then list[#list+1]=token end
    end
    return list
end
local function chooseEmote()
    local list=selectedEmotes()
    if #list==1 then return list[1] end
    return list[math.random(#list)]
end
local spells = {}
-- Rank IDs and group variants. Resolve localized names for additional ranks.
for _, id in ipairs({
    1243,1244,1245,2791,10937,10938,21562,21564, -- Fortitude
    1459,1460,1461,10156,10157,23028, -- Intellect
    1126,5232,6756,5234,8907,9884,9885,21849,21850, -- Wild
    14752,14818,14819,27841,27681,976,10957,10958,27683, -- Spirit, shadow protection
    467,782,1075,8914,9756,9910, -- Thorns
    19740,19834,19835,19836,19837,19838,25291,25782,25916,
    19742,19850,19852,19853,19854,25290,25894,25918,
    20217,25898,1038,25895,20911,20912,20913,20914,25899,6940,20729,
    546,131,5697,130,604
}) do spells[id] = true end
local names = {}
local function log(s) print("|cffff99beBuffection|r  "..s) end
local function readable(x) return not issecretvalue or not issecretvalue(x) end
local function safe()
    if not ready or InCombatLockdown() then return false end
    local fighting = UnitAffectingCombat("player")
    return readable(fighting) and not fighting and not UnitIsDeadOrGhost("player")
end

local channels={"BUILTIN","WHISPER","EMOTE","SAY"}
local defaults={WHISPER="Thanks for {buff}, {name}!",EMOTE="thanks {name} for {buff}.",SAY="Thanks for the buff, {name}!"}
local styles={"Sassy","Flirty","Wholesome","Chaotic","Friendly","Roleplay","Rough Times","Shuffle","Custom"}
local presets={
    ["Rough Times"]="i love me a free buff in this economy, thanks!",
    Sassy="Finally, someone recognizes my importance!",
    Flirty="Buffing me already? At least buy me dinner first.",
    Wholesome="It's the little things that make Azeroth feel like home. Thank you!",
    Chaotic="Survival odds upgraded from questionable to slightly less questionable. Thanks, {name}!",
    Friendly="Thanks for {buff}, {name}! Safe travels!",
    Roleplay="Your kindness will be remembered, {fullname}."
}
local function whisperTemplate()
    local key=db.whisperStyle
    if key=="Shuffle" then key=styles[math.random(#styles-2)] end
    return presets[key] or db.messages.WHISPER
end
local function plan(name,spell,fullName,templateOnly)
    local list={}
    for _,k in ipairs(channels) do
        if db[k] then list[#list+1]=k end
    end
    if not db.sendAll and #list>1 then list={list[math.random(#list)]} end
    local vars={name=name,fullname=fullName or name,buff=spell,player=UnitName("player") or ""}
    local replies={}
    for _,k in ipairs(list) do
        local template=k=="WHISPER" and whisperTemplate() or db.messages[k]
        local text=k=="BUILTIN" and chooseEmote() or (templateOnly and template or template:gsub("{(%a+)}",vars))
        if #text<=255 and not text:find("[%c|]") and text:find("%S") then
            replies[#replies+1]={kind=k,text=text}
        else log("Skipped "..k.." • use plain text up to 255 bytes after substitutions.") end
    end
    return replies
end
local function preview(list,name)
    for _,r in ipairs(list) do log("Preview only • "..name.." • "..r.kind.." • "..r.text) end
end
local function attempt(r,name,target,guid)
    if not safe() or db.preview or not db.enabled or not db[r.kind] then return end
    local builtin=r.kind=="BUILTIN"
    local send
    if builtin then send=C_ChatInfo and C_ChatInfo.PerformEmote or DoEmote
    else send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage end
    if not send then result=r.kind.." unavailable" log(result) return end
    db.attempts=db.attempts+1
    result="Attempted "..r.kind.." for "..name.." • delivery unconfirmed"
    local ok,response
    if builtin then ok,response=pcall(send,r.text,name)
    else ok,response=pcall(send,r.text,r.kind,nil,r.kind=="WHISPER" and target or nil) end
    if not ok or (readable(response) and response==false) then
        result=r.kind.." failed. No retry."
        log(result)
    else
        if db.debug then log(result) end
        if J and guid and not result:find("blocked") then J.record(r.kind,guid,name,r.text) end
    end
    if refresh then refresh() end
end

-- Public text is only dispatched from the button's OnClick handler.
local prompt, pending
local function discard()
    pending=nil
    if prompt then prompt:Hide() end
end
local function showNext()
    if not pending or not pending.items[1] then discard() return end
    if not prompt then
        prompt=CreateFrame("Frame",nil,UIParent,"BasicFrameTemplateWithInset")
        prompt:SetSize(376,156)
        prompt:SetPoint("TOP",UIParent,"TOP",0,-60)
        prompt:SetFrameStrata("FULLSCREEN_DIALOG")
        prompt:EnableMouse(true)
        prompt.CloseButton:SetScript("OnClick",discard)
        local title=prompt:CreateFontString(nil,"OVERLAY","GameFontNormal")
        title:SetPoint("TOPLEFT",12,-5)
        title:SetText("Buffection • Public reply")
        local body=prompt:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        body:SetPoint("TOP",0,-30)
        body:SetSize(344,78)
        body:SetWordWrap(true)
        prompt.body=body
        local function control(x)
            local b=CreateFrame("Button",nil,prompt,"UIPanelButtonTemplate")
            b:SetPoint("BOTTOM",x,11)
            b:SetSize(158,28)
            return b
        end
        local send=control(-83)
        prompt.send=send
        local skip=control(83)
        skip:SetText("Skip")
        skip:SetScript("OnClick",function()
            if pending then table.remove(pending.items,1) showNext() end
        end)
        send:SetScript("OnClick",function()
            local p=pending
            if not p or not safe() or GetTime()>=p.expires or db.preview or not db.enabled then discard() return end
            local guid=UnitGUID(p.unit)
            if not readable(guid) or guid~=p.guid or not UnitIsFriend("player",p.unit)
                or (not db.group and (UnitInParty(p.unit) or UnitInRaid(p.unit))) then
                discard() log("Caster changed or unavailable. Reply cancelled.") return
            end
            local r=table.remove(p.items,1)
            if r then attempt(r,p.name,nil,p.guid) end
            showNext()
        end)
        prompt:SetScript("OnUpdate",function()
            if not pending or not safe() or GetTime()>=pending.expires then discard() end
        end)
    end
    local r=pending.items[1]
    prompt.body:SetText(pending.name.."  •  "..r.kind.."\n"..r.text)
    prompt.send:SetText(r.kind=="EMOTE" and "Send /emote" or "Send /say")
    prompt:Show()
end

local function respond(unit, spell, spellID)
    if not safe() or not db.enabled or not unit or not UnitExists(unit) then return end
    if not UnitIsPlayer(unit) or UnitIsUnit(unit,"player") or not UnitIsFriend("player",unit) then return end
    if not db.group and (UnitInParty(unit) or UnitInRaid(unit)) then
        if db.debug then log("Skipped "..spell.." • party or raid filter") end
        return
    end
    local guid = UnitGUID(unit)
    -- Forever returns first name and surname separately.
    local name,surname = UnitName(unit)
    if not readable(guid) or not readable(name) or not guid or not name then return end
    if not readable(surname) then return end
    local hasSurname=surname and surname~=""
    local display=hasSurname and name.." "..surname or name
    local whisperTarget=hasSurname and name.."-"..surname or name
    local now = GetTime()
    if J then J.record("received",guid,display,spell) end
    if db.buffBack and not db.preview then
        local ok,err=pcall(back.receive,unit,guid,display,spell,spellID)
        if not ok and db.debug then log("Buff Back: "..tostring(err)) end
    end
    local timer = db.preview and timers.preview or timers.live
    local last = timer.byPlayer or {}
    timer.byPlayer = last
    local wait = math.max(timer.any and timer.any+5-now or 0,
        last[guid] and last[guid]+db.cooldown-now or 0)
    if wait > 0 then
        if db.debug then log("Skipped "..name.." • cooldown "..math.ceil(wait).."s") end
        return
    end
    for key,t in pairs(last) do if now-t >= 300 then last[key] = nil end end
    last[guid], timer.any = now, now
    local list=plan(name,spell,display)
    if db.preview then preview(list,display) return end
    local manual={}
    for _,r in ipairs(list) do
        if not safe() then return end
        local current=UnitGUID(unit)
        if not readable(current) or current~=guid then return end
        if r.kind=="EMOTE" or r.kind=="SAY" then manual[#manual+1]=r
        elseif r.kind=="WHISPER" then
            attempt(r,display,whisperTarget,guid)
        else attempt(r,name,nil,guid) end
    end
    if #manual>0 then
        if pending then log("Skipped public prompt • finish the previous reply first.") return end
        pending={unit=unit,guid=guid,name=display,items=manual,expires=now+25}
        showNext()
    end
end

-- Snapshot before replying. A missing or unreadable snapshot resets detection.
local function scan()
    if not safe() or not db.enabled then previous = nil return end
    local current, candidates = {}, {}
    for i=1,255 do
        local a = C_UnitAuras.GetAuraDataByIndex("player",i,"HELPFUL")
        if not readable(a) then previous = nil return end
        if not a then break end
        local id, key, title = a.spellId, a.auraInstanceID, a.name
        if not readable(id) or not readable(key) or not readable(title) then previous = nil return end
        if key and (spells[id] or names[title]) then
            local expiry = a.expirationTime
            if not readable(expiry) then expiry = nil end
            current[key] = expiry or false
            local old = previous and previous[key]
            if previous and (old == nil or (old and expiry and expiry > old+0.5)) then
                if readable(a.sourceUnit) and a.sourceUnit then
                    candidates[#candidates+1] = {a.sourceUnit,title or tostring(id),id}
                elseif db.debug then log("No readable caster for "..tostring(title)) end
            end
        end
    end
    previous = current
    for _,c in ipairs(candidates) do respond(c[1],c[2],c[3]) end
end

local panel,choosePage
local function settings(start)
    if panel then
        if J then J.place(panel,"editor") end
        panel:Show()
        choosePage(start)
        refresh()
        return
    end
    panel = CreateFrame("Frame","BuffectionPanel",UIParent)
    panel:SetSize(420,552)
    panel:SetScale(db.panelPercent/100)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:SetMovable(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart",panel.StartMoving)
    panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
    if J then J.drag(panel,"editor") J.place(panel,"editor") end
    table.insert(UISpecialFrames,"BuffectionPanel")

    local media="Interface\\AddOns\\Buffection\\Media\\"
    local white, dark = {0.98,0.97,0.99},{0.07,0.045,0.07}
    local function skin(t,id) t:SetTexture(media..id..".tga") end
    local function art(parent,x,y,w,h,id)
        local t=parent:CreateTexture(nil,"BACKGROUND")
        t:SetPoint("TOPLEFT",x,-y)
        t:SetSize(w,h)
        skin(t,id)
        return t
    end
    local function ink(t,c) t:SetTextColor(c[1],c[2],c[3]) end
    local function label(parent,x,y,w,h,text,size,align,serif)
        local l=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        local file=serif and "CormorantGaramond_400Regular.ttf" or "DMSans_400Regular.ttf"
        if not l:SetFont(media..file,size,"") and STANDARD_TEXT_FONT then
            l:SetFont(STANDARD_TEXT_FONT,size,"")
        end
        l:SetShadowOffset(0,0)
        l:SetPoint("TOPLEFT",x,-y)
        l:SetSize(w,h)
        l:SetWordWrap(false)
        l:SetJustifyH(align or "LEFT")
        l:SetText(text)
        ink(l,white)
        return l
    end
    local general=CreateFrame("Frame",nil,panel)
    local responses=CreateFrame("Frame",nil,panel)
    local whispers=CreateFrame("Frame",nil,panel)
    whispers:SetAllPoints(panel)
    general:SetAllPoints(panel)
    responses:SetAllPoints(panel)
    local parent=general
    local function button(x,y,w,h,click,tip)
        local b=CreateFrame("Button",nil,parent)
        b:SetPoint("TOPLEFT",x,-y)
        b:SetSize(w,h)
        b:SetScript("OnEnter",function()
            b:SetAlpha(.84)
            if tip and db.tips~=false then
                GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
                GameTooltip:SetText(tip,1,1,1,true)
                GameTooltip:Show()
            end
        end)
        local function clear()
            b:SetAlpha(1)
            if GameTooltip and GameTooltip:IsOwned(b) then GameTooltip:Hide() end
        end
        b:SetScript("OnLeave",clear)
        b:SetScript("OnHide",clear)
        b:SetScript("OnClick",function() click() refresh() end)
        return b
    end
    art(panel,0,0,420,552,"Panel")
    local title=label(panel,25,11,245,48,"Buffection",37,"LEFT",true)
    local heart=art(panel,0,27,24,22,"Heart")
    heart:ClearAllPoints()
    heart:SetPoint("LEFT",title,"LEFT",math.min(title:GetStringWidth()+9,224),0)
    heart:SetDrawLayer("ARTWORK")
    art(panel,282,25,76,26,"Badge"):SetDrawLayer("ARTWORK")
    local badge=label(panel,282,25,76,26,"",14,"CENTER")
    local updates={}
    local function toggle(key,text,y,tip)
        local b=button(26,y,368,41,function()
            discard()
            if defaults[key] or key=="BUILTIN" then
                local count=0
                for _,k in ipairs(channels) do if db[k] then count=count+1 end end
                if count==1 and db[key] then log("Keep at least one response enabled.") return end
            end
            db[key]=not db[key]
            if key=="enabled" or key=="preview" or key=="group" then back.clear() end
            if key=="enabled" then previous=nil scan() end
            if key=="preview" then
                if J and db.preview then J.cancel() end
                log(db.preview and "Private preview ON • sends nothing" or "Live mode ON • waiting for a new buff or refresh")
            end
        end,tip)
        label(b,10,0,280,41,text,19)
        local track=art(b,294,8,64,26,"Off")
        updates[#updates+1]=function() skin(track,db[key] and "On" or "Off") end
    end
    toggle("enabled","Detect buffs",100,"Watch for new buffs and refreshes outside combat.")
    toggle("preview","Private preview",141,"When enabled, only you see the reply. Turn off to send live emotes.")
    toggle("group","Party & raid",182,"Include buffs from members of your party or raid.")
    toggle("debug","Diagnostics",223,"Show cooldowns, unknown casters and emote attempts in chat.")
    local function option(i,y,text,selected,click,tip,glyph)
        local h=glyph and 62 or 39
        local width=glyph and 66 or 84
        local step=glyph and 75 or 94
        local b=button(27+(i-1)*step,y,width,h,click,tip)
        local bg=art(b,0,0,width,h,"Idle")
        local icon=glyph and art(b,(width-26)/2,6,26,26,glyph)
        if icon then icon:SetDrawLayer("ARTWORK") end
        local caption=label(b,0,glyph and 32 or 0,width,glyph and 25 or 39,text,glyph and 15 or 17,"CENTER")
        updates[#updates+1]=function()
            local active=selected()
            skin(bg,active and "Active" or "Idle")
            local color=active and dark or white
            ink(caption,color)
            if icon then icon:SetVertexColor(color[1],color[2],color[3]) end
        end
    end
    label(general,32,286,350,26,"Reply emotes",18)
    for i,token in ipairs(choices) do
        option(i,314,token:sub(1,1)..token:sub(2):lower(),function() return db.pool[token] end,function()
            if db.pool[token] and #selectedEmotes()==1 then return end
            db.pool[token]=not db.pool[token]
            local list=selectedEmotes()
            db.emote=#list==1 and list[1] or "RANDOM"
        end,"Keep at least one emote selected. Multiple selections play at random.",token)
    end
    label(general,32,404,350,28,"Cooldown per player",20)
    for i,seconds in ipairs({30,60,120,300}) do
        option(i,442,seconds.."s",function() return db.cooldown==seconds end,function() db.cooldown=seconds end,
            "Wait this long before thanking the same player again. All replies are at least 5 seconds apart.")
    end
    parent=panel
    local close=button(368,19,36,36,function() panel:Hide() end)
    art(close,10,10,16,16,"Close")
    local onResponses=false
    local function tab(x,text,active,click,w,y)
        local width=w or 118
        local b=button(x,y or 57,width,28,click)
        local bg=art(b,0,0,width,28,"Idle")
        local l=label(b,0,0,width,28,text,14,"CENTER")
        updates[#updates+1]=function()
            local selected=active()
            skin(bg,selected and "Active" or "Idle")
            ink(l,selected and dark or white)
        end
    end
    -- Animate the artwork only. The clickable area stays still.
    local function saveControl(x,y,width,commit,field)
        local b=button(x,y,width,28,function() end)
        local bg=art(b,0,0,width,28,"Active")
        local caption=label(b,0,0,width,28,"Save",14,"CENTER")
        ink(caption,dark)
        local check=art(b,(width-57)/2,7,14,14,"Check")
        check:SetDrawLayer("ARTWORK")
        local pop=art(b,0,0,14,13,"Heart")
        pop:SetDrawLayer("OVERLAY")
        local function reset()
            b:SetScript("OnUpdate",nil)
            bg:SetSize(width,28)
            bg:ClearAllPoints()
            bg:SetPoint("CENTER",b,"CENTER",0,0)
            bg:SetVertexColor(1,1,1)
            caption:ClearAllPoints()
            caption:SetPoint("CENTER",b,"CENTER",0,0)
            caption:SetText("Save")
            check:Hide()
            pop:Hide()
        end
        local function submit()
            reset()
            if not commit() then return end
            refresh()
            caption:SetText("Saved")
            caption:ClearAllPoints()
            caption:SetPoint("CENTER",b,"CENTER",9,0)
            check:Show()
            pop:Show()
            local elapsed=0
            local function animate(_,dt)
                elapsed=elapsed+dt
                if elapsed>=1.45 then reset() return end
                local t=math.min(1,elapsed/0.24)
                local scale=1-0.09*math.cos(2*math.pi*t)*(1-t)
                bg:SetSize(width*scale,28*scale)
                local glow=1-math.min(1,elapsed/0.65)
                bg:SetVertexColor(1,1-0.22*glow,1-0.08*glow)
                local f=math.min(1,elapsed/0.58)
                if f<1 then
                    pop:ClearAllPoints()
                    pop:SetPoint("BOTTOM",b,"TOP",width*0.28+4*f,1+18*f)
                    pop:SetAlpha(1-f*f)
                else pop:Hide() end
            end
            animate(nil,0)
            b:SetScript("OnUpdate",animate)
        end
        b:SetScript("OnMouseDown",function(_,key)
            if key=="LeftButton" then reset() bg:SetSize(width*0.94,26) end
        end)
        b:SetScript("OnMouseUp",function(_,key)
            if key=="LeftButton" then bg:SetSize(width,28) end
        end)
        b:SetScript("OnHide",reset)
        b:SetScript("OnClick",submit)
        field:SetScript("OnEnterPressed",submit)
        reset()
        return reset
    end
    local function page(v)
        onResponses=v
        general:SetShown(not v)
        responses:SetShown(v==true)
        whispers:SetShown(v=="whispers")
    end
    tab(24,"< Home",function() return false end,function() panel:Hide() if J then J.open(6) end end)
    tab(148,"Responses",function() return onResponses==true end,function() page(true) end)

    parent=responses
    toggle("BUILTIN","Built-in emote • auto",100,"Pick emotes on General. One is chosen per reply.")
    toggle("WHISPER","Whisper • auto",141,"Opt in to automatic private messages to identified buff givers. Verify delivery with a friend.")
    toggle("EMOTE","Custom emote • click",182,"Public /emote text. Click Send to post it.")
    toggle("SAY","Say • click",223,"Public /say text. Click Send to post it.")
    label(responses,32,289,350,28,"Response mode",18)
    tab(28,"Random one",function() return not db.sendAll end,function() discard() db.sendAll=false end,176,321)
    tab(214,"Send all",function() return db.sendAll end,function() discard() db.sendAll=true end,176,321)
    local hint=label(responses,30,351,365,25,"",13)
    updates[#updates+1]=function()
        hint:SetText(db.sendAll and "All enabled types. Public replies still require clicks." or "One enabled response type per eligible buff.")
    end
    local editing=3
    local editor=CreateFrame("EditBox",nil,responses,"InputBoxTemplate")
    editor:SetSize(338,28)
    editor:SetPoint("TOPLEFT",42,-438)
    editor:SetAutoFocus(false)
    editor:SetMaxBytes(180)
    local function loadText()
        editor:ClearFocus()
        editor:SetText(db.messages[channels[editing]])
        editor:SetCursorPosition(0)
    end
    local function save()
        local value=editor:GetText():match("^%s*(.-)%s*$")
        if value=="" or value:find("[%c|]") then log("Enter a plain text message.") return end
        discard()
        db.messages[channels[editing]]=value
        editor:ClearFocus()
        return true
    end
    local clearResponse
    editor:SetScript("OnEscapePressed",loadText)
    editor:SetScript("OnHide",loadText)
    for i,name in ipairs({"Whisper","Emote","Say"}) do
        local idx=i+1
        tab(28+(i-1)*94,name,function() return editing==idx end,function() clearResponse() if idx==2 then page("whispers") else editing=idx loadText() end end,87,404)
    end
    clearResponse=saveControl(310,404,79,save,editor)
    editor:SetScript("OnTextChanged",function(_,typed) if typed then clearResponse() end end)
    label(responses,30,468,360,22,"{name}   {fullname}   {buff}   {player}",13)
    loadText()
    parent=panel
    tab(272,"Whispers",function() return onResponses=="whispers" end,function() page("whispers") end)
    parent=whispers
    local draft=db.whisperStyle
    local custom=CreateFrame("EditBox",nil,whispers,"InputBoxTemplate")
    custom:SetSize(338,28)
    custom:SetPoint("TOPLEFT",42,-437)
    custom:SetAutoFocus(false)
    custom:SetMaxBytes(180)
    local mode=label(whispers,30,288,350,24,"",14)
    local sample=label(whispers,30,310,356,49,"",14)
    sample:SetWordWrap(true)
    local explanation=label(whispers,30,360,356,19,"Names and buffs are filled in automatically.",13)
    explanation:SetTextColor(0.82,0.77,0.83)
    label(whispers,30,402,245,30,"Your custom whisper",17)
    label(whispers,30,466,360,24,"{name}    {fullname}    {buff}    {player}",13)
    local function resetDraft()
        draft=db.whisperStyle
        custom:ClearFocus()
        custom:SetText(db.messages.WHISPER)
        custom:SetCursorPosition(0)
    end
    local function applyDraft()
        local value=custom:GetText():match("^%s*(.-)%s*$")
        if value=="" or value:find("[%c|]") then log("Use plain text in the custom field.") return end
        db.messages.WHISPER=value
        db.whisperStyle=draft
        resetDraft()
        return true
    end
    local function renderDraft()
        local line=presets[draft] or custom:GetText()
        local value=draft=="Shuffle" and "Picks one of all seven presets, including Flirty. Custom is excluded." or
            line:gsub("|","")
        mode:SetText("Preview • "..draft.."    /    Saved • "..db.whisperStyle)
        sample:SetText(value)
    end
    resetDraft()
    local clearWhisper
    for i,style in ipairs(styles) do
        local x=i<=6 and 28+((i-1)%2)*186 or 28+(i-7)*124
        tab(x,style,function() return draft==style end,
            function() clearWhisper() draft=style custom:ClearFocus() end,i<=6 and 178 or 116,107+math.min(3,math.floor((i-1)/2))*41)
    end
    clearWhisper=saveControl(300,403,90,applyDraft,custom)
    custom:SetScript("OnTextChanged",function(_,typed)
        if typed then clearWhisper() draft="Custom" refresh() end
    end)
    custom:SetScript("OnEscapePressed",function() resetDraft() refresh() end)
    whispers:SetScript("OnHide",resetDraft)
    updates[#updates+1]=renderDraft
    choosePage=page
    page(start)
    parent=panel
    local backButton=button(208,509,109,29,function() panel:Hide() back.open() end,"Configure the optional return-buff notification.")
    art(backButton,0,0,109,29,"Idle")
    label(backButton,0,0,109,29,"Buff Back",14,"CENTER")
    local footer=label(panel,20,505,184,36,"",13)
    if J then
        local stats=button(323,509,79,29,function() panel:Hide() J.open(7) end,"Detection, emotes, notifications and more.")
        art(stats,0,0,79,29,"Idle")
        label(stats,0,0,79,29,"General",14,"CENTER")
    end
    refresh=function()
        for _,update in ipairs(updates) do update() end
        badge:SetText(not db.enabled and "OFF" or db.preview and "PREVIEW" or "LIVE")
        footer:SetText(onResponses=="whispers" and (db.WHISPER and "Whisper enabled" or "Whisper off") or not db.enabled and "Detection is off" or db.preview and "Only you see previews" or
            db.attempts..(db.attempts==1 and " attempt" or " attempts"))
    end
    refresh()
end
function ns.hideEditor() if panel then panel:Hide() end end
function ns.editor(start)
    if not safe() then return end
    J.close()
    settings(start)
end
function ns.erase()
    if not safe() then return end
    local reload=ReloadUI or (C_UI and C_UI.Reload)
    if not reload then log("UI reload unavailable. Nothing was reset.") return end
    discard()
    back.clear()
    J.pause("PLAYER_LEAVING_WORLD")
    ns.hideEditor()
    local original=BuffectionDB
    BuffectionDB={preview=true,welcomePending=true}
    ready=false
    local ok,res=pcall(reload)
    if not ok or res==false then
        BuffectionDB=original
        ready=true
        log("Reload failed. Nothing was reset.")
    end
end
SLASH_BUFFECTION1 = "/buffection"
SLASH_BUFFECTION2 = "/bfn"
local routes={stats=1,achievements=2,sharing=3,ranks=4,heart=5,general=7,notifications=8,about=9}
SlashCmdList.BUFFECTION = function(msg)
    if not db then return end
    msg=(msg or ""):lower():match("^%s*(.-)%s*$")
    if msg=="size" or msg:match("^size%s") then
        local percent=tonumber(msg:match("^size%s+(%d+)%%?$") or "")
        if not percent or percent<60 or percent>100 then
            log("Panel size "..db.panelPercent.."% • /bfn size 60–100")
            return
        end
        if not safe() then log("Resize while alive and out of combat.") return end
        db.panelPercent=percent
        if panel then panel:SetScale(percent/100) end
        if J then J.rescale() end
        log("Panel size "..percent.."%")
    elseif msg=="back" or msg=="back preview" then
        if not safe() then log("Use Buff Back outside combat.") return end
        if panel then panel:Hide() end
        if msg=="back" then back.open() else back.preview() end
    elseif J and routes[msg] then
        if not safe() then log("Open the journal outside combat.") return end
        J.open(routes[msg])
    elseif msg=="status" then
        local ver,build,_,toc = GetBuildInfo()
        log("0.9.0 • "..ver.." ("..build..") TOC "..toc.." • "..(not db.enabled and "off" or db.preview and "preview" or "live").." • "..(previous and "watching" or "paused").." • attempts "..db.attempts)
        log(result)
    elseif msg=="test" then
        preview(plan(nil,nil,nil,true),"Template")
    elseif safe() then if J then J.open(6) else settings(false) end
    else log("Open settings while alive and out of combat.") end
end
local function baseline()
    previous = nil
    scan()
end
f:SetScript("OnEvent",function(_,event,unit)
    if event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
        if unit=="Buffection" and safe() then
            result = "WoW blocked a Buffection action. No retry."
            log(result)
        end
    elseif event=="ADDON_LOADED" then
        if unit~="Buffection" then return end
        if not BuffectionDB or not next(BuffectionDB) then BuffectionDB={welcomePending=true} end
        db = BuffectionDB
        if type(db.panelPercent)~="number" or db.panelPercent<60 or db.panelPercent>100 then
            db.panelPercent=80
        end
        back.init(db,safe,log)
        if J then
            J.init(db,safe,log)
            J.track(db,safe,log,spells,names)
            J.ui(db,safe,log)
            if ns.heart then
                ns.heart.init(db,safe,function(action)
                    if action=="settings" then
                        J.open(7)
                    else
                        if panel then panel:Hide() end
                        J.open(1)
                    end
                end)
            end
        end
        for k,v in pairs({enabled=true,preview=true,group=false,debug=false,emote="THANK",cooldown=60,attempts=0}) do
            if db[k]==nil then db[k]=v end
        end
        if db.BUILTIN==nil then db.BUILTIN=true end
        db.messages=db.messages or {}
        if db.whisperStyle=="Economy" then db.whisperStyle="Rough Times" end
        if db.whisperStyle~="Shuffle" and not presets[db.whisperStyle] then db.whisperStyle="Custom" end
        for k,v in pairs(defaults) do
            if db[k]==nil then db[k]=false end
            if type(db.messages[k])~="string" then db.messages[k]=v end
        end
        if not (db.BUILTIN or db.WHISPER or db.EMOTE or db.SAY) then db.BUILTIN=true end
        if type(db.pool)~="table" then
            db.pool={}
            for _,token in ipairs(choices) do
                db.pool[token]=(db.emote=="RANDOM" and token~="SALUTE") or token==db.emote
            end
        end
        if #selectedEmotes()==0 then db.pool.THANK=true end
        if C_Spell and C_Spell.GetSpellName then
            for id in pairs(spells) do
                local title = C_Spell.GetSpellName(id)
                if title then names[title]=true end
            end
        end
    elseif event=="PLAYER_LEAVING_WORLD" or event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_DEAD" then
        discard()
        ready,previous = false,nil
        if ns.heart then ns.heart.apply() end
        if J then J.pause(event) end
        back.event(event)
        if panel then panel:Hide() end
    elseif event=="UNIT_AURA" then
        if unit=="player" and ready then scan() end
    elseif db then
        back.event(event)
        ready=true
        if J then J.welcome() end
        if ns.heart then ns.heart.apply() end
        baseline()
    end
end)
for _,event in ipairs({"ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN","ADDON_LOADED","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD",
    "PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST"}) do
    f:RegisterEvent(event)
end
f:RegisterUnitEvent("UNIT_AURA","player")
