local _,ns=...
local J=ns.journal
local db,guard,log
local media="Interface\\AddOns\\Buffection\\Media\\"
local root,toast,render,showToast
local events=CreateFrame("Frame")
local tab,personal,period,page,selected=1,false,3,1,nil
local white={.98,.97,1}
local muted={.78,.74,.83}
local peach={1,.61,.49}
local dark={.1,.07,.11}
local function color(l,c) l:SetTextColor(c[1],c[2],c[3]) end
local function skin(t,id) t:SetTexture(media..id..".tga") end
local function art(p,id,x,y,w,h,layer)
    local t=p:CreateTexture(nil,layer or "ARTWORK")
    t:SetSize(w,h)
    t:SetPoint("TOPLEFT",x,-y)
    skin(t,id)
    return t
end
local function label(p,x,y,w,h,t,size,c,align,serif)
    local l=p:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    l:SetFont(media..(serif and "CormorantGaramond_400Regular.ttf" or "DMSans_400Regular.ttf"),size,"")
    l:SetPoint("TOPLEFT",x,-y)
    l:SetSize(w,h)
    l:SetWordWrap(false)
    l:SetShadowOffset(0,0)
    l:SetJustifyH(align or "LEFT")
    l:SetText(t)
    color(l,c or white)
    return l
end
local function btn(p,x,y,w,h,title,fn)
    local b=CreateFrame("Button",nil,p)
    b:SetSize(w,h)
    b:SetPoint("TOPLEFT",x,-y)
    b.bg=b:CreateTexture(nil,"BACKGROUND")
    b.bg:SetAllPoints(b)
    local hover=b:CreateTexture(nil,"HIGHLIGHT")
    hover:SetAllPoints(b)
    hover:SetColorTexture(1,.59,.47,.09)
    local line=b:CreateTexture(nil,"BORDER")
    b.line=line
    line:SetPoint("BOTTOM",b,"BOTTOM",0,0)
    line:SetSize(w-4,1)
    line:SetColorTexture(.5,.41,.54,.56)
    if title=="" or title=="×" then line:Hide() end
    b.txt=label(b,0,0,w,h,title,14,white,"CENTER")
    function b:select(active)
        line:SetShown(active)
        line:SetSize(w-8,2)
        line:SetColorTexture(1,.59,.47,1)
        color(self.txt,active and peach or white)
    end
    b:SetScript("OnClick",function() fn() render() end)
    b:SetScript("OnLeave",function() b:SetAlpha(1) end)
    return b
end
local function area()
    local v=CreateFrame("Frame",nil,root)
    v:SetAllPoints(root)
    return v
end
local ranks=J.ranks
local focus
local function badge(t,i)
    skin(t,"Rank"..i)
    t:SetDesaturated(not J.unlocked[i])
end
local function progress(v)
    art(v,"Card",20,101,470,96,"BACKGROUND")
    local left=art(v,"Rank1",40,108,116,60)
    local right=art(v,"Rank2",354,108,116,60)
    local a=label(v,20,167,160,24,"",13,white,"CENTER")
    local b=label(v,330,167,160,24,"",13,white,"CENTER")
    local count=label(v,162,109,186,25,"",14,white,"CENTER")
    local note=label(v,154,149,202,25,"",13,muted,"CENTER")
    local track=v:CreateTexture(nil,"ARTWORK")
    track:SetPoint("TOPLEFT",171,-138)
    track:SetSize(168,7)
    track:SetColorTexture(.26,.24,.34,1)
    local fill={}
    for i=1,42 do
        local t=v:CreateTexture(nil,"OVERLAY")
        t:SetPoint("TOPLEFT",171+4*(i-1),-138)
        fill[i]=t
    end
    local favorite=art(v,"Rank1",370,8,66,36)
    favorite:ClearAllPoints()
    favorite:SetPoint("TOPLEFT",root,"TOPLEFT",370,-8)
    local caption=label(v,346,42,114,14,"Equipped",11,muted,"CENTER")
    caption:ClearAllPoints()
    caption:SetPoint("TOPLEFT",root,"TOPLEFT",346,-42)
    return function()
        local i,n,e=J.rank()
        local r,nextRank=ranks[i],ranks[i+1]
        badge(favorite,e)
        badge(left,i)
        a:SetText(r[2]) color(a,r[3])
        right:SetShown(nextRank~=nil)
        if nextRank then badge(right,i+1) end
        b:SetText(nextRank and nextRank[2] or "Please Touch Grass")
        color(b,nextRank and muted or r[3])
        count:SetText(nextRank and n.." / "..nextRank[1].." buffs" or n.." buffs")
        note:SetText(nextRank and (nextRank[1]-n).." buffs to go" or "Maximum rank reached")
        local pct=nextRank and (n-r[1])/(nextRank[1]-r[1]) or 1
        for k,t in ipairs(fill) do
            local w=math.min(4,168*pct-4*(k-1))
            t:SetShown(w>0)
            if w>0 then
                local c=r[3]
                local f=.68+.32*k/42
                t:SetSize(w,7)
                t:SetColorTexture(c[1]*f,c[2]*f,c[3]*f,1)
            end
        end
    end
end
local function makeRanks()
    local v=area()
    art(v,"Card",20,104,470,282,"BACKGROUND")
    local tag=label(v,30,110,450,24,"",13,muted,"CENTER")
    local icon=art(v,"Rank1",121,137,268,140)
    local name=label(v,25,278,460,34,"",23,white,"CENTER")
    local sub=label(v,25,311,460,22,"",15,peach,"CENTER")
    local info=label(v,25,341,460,26,"",14,muted,"CENTER")
    local cells={}
    local function step(delta)
        focus=(focus-1+delta)%#ranks+1
    end
    btn(v,20,404,35,42,"<",function() step(-1) end)
    btn(v,455,404,35,42,">",function() step(1) end)
    for k=1,5 do
        local c=btn(v,60+(k-1)*79,396,74,57,"",function() step(k-3) end)
        c.icon=art(c,"Rank1",1,9,72,38)
        cells[k]=c
    end
    local pageText=label(v,25,457,460,25,"",14,muted,"CENTER")
    local equip=btn(v,66,490,180,35,"",function() J.equip(focus) end)
    local auto=btn(v,264,490,180,35,"Auto-equip",function() J.equip(nil) end)
    local hint=label(v,20,532,470,32,"",13,muted,"CENTER")
    v:SetScript("OnHide",function() focus=nil end)
    return v,function()
        local i,n,e,pinned=J.rank()
        focus=focus or i
        local r,at=ranks[focus],J.unlocked[focus]
        tag:SetText(focus==i and "CURRENT RANK" or at and "UNLOCKED" or "LOCKED")
        badge(icon,focus)
        name:SetText(r[2]) color(name,at and r[3] or muted)
        sub:SetText(focus==10 and "Please Touch Grass" or n.." buffs given")
        info:SetText("Requires "..r[1].." buffs"..(type(at)=="number" and "   •   Unlocked "..date("%d %b %Y",at) or ""))
        for k,c in ipairs(cells) do
            local id=(focus+k-4)%#ranks+1
            badge(c.icon,id)
            c:select(id==focus)
        end
        pageText:SetText(focus.." / "..#ranks)
        equip.txt:SetText(not at and "Locked" or e==focus and (pinned and "Equipped" or "Equipped • Pin") or "Equip")
        equip:SetEnabled(not not at and (e~=focus or not pinned))
        equip:select(e==focus)
        auto:select(not pinned)
        hint:SetText(pinned and "Favorite saved. Auto-equip follows your current rank." or "Auto-equip is on. Click your equipped emblem’s button to pin it.")
    end
end
local function makeStats()
    local v=area()
    local updateProgress=progress(v)
    local buttons,values,rows={},{},{}
    for i,t in ipairs({"Account","Character","Today","This week","Lifetime"}) do
        buttons[i]=btn(v,20+(i-1)*94,203,88,28,t,function()
            if i<3 then personal=i==2 else period=i-2 end
        end)
    end
    for i,t in ipairs({"Buffs given","Buffs received","Unique players buffed","Buffs returned"}) do
        local x=21+((i-1)%2)*238
        local y=237+math.floor((i-1)/2)*54
        art(v,"Card",x,y,230,50,"BACKGROUND")
        label(v,x+10,y+2,208,20,t,14,muted)
        values[i]=label(v,x+10,y+20,208,28,"",21,peach)
    end
    local titles={"Unique buff givers","Thank-you emotes","Whispers sent","Your signature buff","Fan favorite","Your favorite gesture","Your guardian angel","Your favorite person","Kindness streak"}
    for i,t in ipairs(titles) do
        local y=346+22*(i-1)
        if i==8 then art(v,"Heart",27,y+6,14,13) end
        label(v,i==8 and 48 or 27,y,200,24,t,15,muted)
        rows[i]=label(v,220,y,263,24,"",15,white,"RIGHT")
    end
    label(v,26,544,461,31,"Emotes and whispers count requests, not confirmed delivery.",13,muted)
    return v,function()
        updateProgress()
        local b,days,available=J.stats(personal,period)
        for i,k in ipairs({"given","received","unique","returned"}) do values[i]:SetText(b[k] or 0) end
        for i,k in ipairs({"givers","emotes","whispers","signature","fan","gesture","angelName","favoriteName"}) do
            rows[i]:SetText(b[k] or (i<4 and 0 or "—"))
        end
        rows[9]:SetText(days..(days==1 and " day" or " days"))
        if not available then
            for _,l in ipairs(values) do l:SetText("—") end
            for _,l in ipairs(rows) do l:SetText("—") end
        end
        for i,bn in ipairs(buttons) do bn:select(i==(personal and 2 or 1) or i==period+2) end
    end
end
local function makeAwards()
    local v=area()
    local rows={}
    local count=label(v,25,103,257,31,"",15,peach)
    btn(v,312,104,48,29,"<",function() page=(page+2)%4+1 selected=nil end)
    local current=label(v,362,103,64,31,"",15,white,"CENTER")
    btn(v,430,104,48,29,">",function() page=page%4+1 selected=nil end)
    for i=1,6 do
        local r=btn(v,22,143+(i-1)*60,466,56,"",function()
            local id=(page-1)*6+i
            if J.earned[id] then selected=id else selected=nil end
        end)
        r.icon=art(r,"Award25",8,5,46,46)
        r.title=label(r,64,2,305,26,"",16)
        r.desc=label(r,64,26,393,24,"",13,muted)
        r.progress=label(r,352,2,104,26,"",13,peach,"RIGHT")
        rows[i]=r
    end
    local note=label(v,25,508,460,28,"",14,muted,"CENTER")
    local party=btn(v,44,539,200,32,"Share to party",function() if selected then J.manual(selected,"PARTY") end end)
    local guild=btn(v,265,539,200,32,"Share to guild",function() if selected then J.manual(selected,"GUILD") end end)
    return v,function()
        local a,streak=J.stats(false,3)
        local total=0
        for _ in pairs(J.earned) do total=total+1 end
        count:SetText(total.." / 24   •   Account-wide")
        current:SetText(page.." / 4")
        for i,r in ipairs(rows) do
            local id=(page-1)*6+i
            local d,at=J.defs[id],J.earned[id]
            local hidden=d.secret and not at
            skin(r.bg,"Row")
            r.bg:SetVertexColor(selected==id and 1.65 or 1,1,1)
            skin(r.icon,"Award"..(hidden and 25 or id))
            r.icon:SetDesaturated(not at)
            r.title:SetText(hidden and "Secret achievement" or d.title)
            color(r.title,not at and muted or d.secret and {.84,.65,1} or {1,.82,.46})
            local amount=d.metric=="streak" and streak or a[d.metric] or 0
            r.progress:SetText(at and (type(at)=="number" and date("%d %b %Y",at) or "Earned") or hidden and "?" or math.min(amount,d.goal).." / "..d.goal)
            r.desc:SetText(hidden and "Unlock to reveal" or d.description)
        end
        local can=not db.preview and selected and J.earned[selected] and (not J.defs[selected].secret or J.options.secret)
        note:SetText(db.preview and "Sharing is off in Private preview." or not selected and "Select an unlocked achievement to share it." or
            can and J.defs[selected].title or "Secret sharing is off in Sharing & alerts.")
        guild:SetShown(not not can)
        party:SetShown(not not can)
    end
end
local function makeSettings()
    local v=area()
    local toggles={}
    for i,item in ipairs({{"notify","Achievement notifications"},{"sound","Achievement sound"},{"GUILD","Share achievements in guild"},{"PARTY","Share achievements in party"},{"secret","Allow sharing secret achievements"},{"description","Include achievement description"},{"rankNotify","Rank-up notifications"},{"rankGUILD","Share ranks in guild"},{"rankPARTY","Share ranks in party"}}) do
        local y=101+34*(i-1)
        local key=item[1]
        label(v,26,y,354,34,item[2],16)
        toggles[key]=btn(v,398,y+3,84,28,"",function() J.option(key) end)
        J.tip(toggles[key],({
            "Show a local banner for each new achievement.",
            "Play a sound for achievement banners only.",
            "Announce new achievements to your guild in live mode.",
            "Announce new achievements in an eligible party in live mode.",
            "Allow sharing earned secret achievements only.",
            "Add the achievement requirement to shared messages.",
            "Show a silent banner when your lifetime rank increases.",
            "Announce new ranks to your guild in live mode.",
            "Announce new ranks to your party outside raids in live mode."
        })[i])
    end
    local help=label(v,26,411,458,68,"Auto-sharing applies only to new unlocks in live mode. Announcements are spaced 5 seconds apart. WoW may block them. Use Achievements to share manually.",14,muted)
    help:SetWordWrap(true)
    btn(v,120,515,270,36,"Notification appearance",function() J.open(8) end)
    return v,function()
        for k,b in pairs(toggles) do b.txt:SetText(J.options[k] and "ON" or "OFF") b:select(J.options[k]) end
    end
end
J.art,J.label=art,label
local function build()
    root=CreateFrame("Frame","BuffectionJournal",UIParent)
    root:Hide()
    root:SetSize(510,590)
    root:SetPoint("CENTER")
    root:SetFrameStrata("DIALOG")
    root:SetClampedToScreen(true)
    root:EnableMouse(true)
    J.drag(root,"journal")
    table.insert(UISpecialFrames,"BuffectionJournal")
    art(root,"Journal",0,0,510,590,"BACKGROUND")
    local titleText=label(root,22,10,285,42,"Buffection",32,white,"LEFT",true)
    titleText:SetFont(media.."CormorantGaramond_700Bold.ttf",32,"")
    btn(root,446,17,40,31,"×",function() root:Hide() end)
    local views,updates={},{}
    local home=btn(root,21,59,105,32,"< Home",function() J.open(6) end)
    local title=label(root,139,58,340,35,"",19,peach,"RIGHT")
    local mode=art(root,"Badge",315,17,107,30)
    local status=label(root,315,17,107,30,"",14,nil,"CENTER")
    local names={"Statistics","Achievements","Sharing & alerts","Ranks","Heart shortcut","","General","Notifications","About","Full reset","Buff Back"}
    views[1],updates[1]=makeStats()
    views[2],updates[2]=makeAwards()
    views[3],updates[3]=makeSettings()
    views[4],updates[4]=makeRanks()
    views[5]=area()
    updates[5]=ns.heart.settings(views[5],label,btn,art)
    J.pages(views,updates,area,btn,label,art,color)
    render=function()
        for i=1,#views do views[i]:SetShown(i==tab) end
        home:SetShown(tab~=6)
        title:SetText(names[tab])
        status:SetText(not db.enabled and "OFF" or db.preview and "PREVIEW" or "LIVE")
        mode:SetShown(tab==6)
        status:SetShown(tab==6)
        updates[tab]()
    end
end
function J.redraw() if root and root:IsShown() then render() end end
function J.rescale()
    if root then root:SetScale(db.panelPercent/100) J.place(root,"journal") end
end
function J.close() if root then root:Hide() end end
function J.open(index,backOnly)
    if not guard() then return end
    J.dismissWelcome()
    if ns.hideEditor then ns.hideEditor() end
    if not root then build() end
    if index==8 then J.noticeScope(backOnly) end
    if index==11 or index==8 then J.clearSamples() end
    tab=index
    selected=nil
    root:SetScale(db.panelPercent/100)
    if not root:IsShown() then J.place(root,"journal") end
    root:Show()
    render()
end
local function makeToast()
    toast=CreateFrame("Frame",nil,UIParent)
    toast:SetSize(484,154)
    toast:SetPoint("TOP",UIParent,"TOP",0,-215)
    toast:SetFrameStrata("HIGH")
    toast:Hide()
    toast.bg=art(toast,"Gold",0,0,484,154,"BACKGROUND")
    toast.icon=art(toast,"Award1",217,11,50,50)
    -- Keep all three lines centered on the medallion and clear of the end caps.
    toast.tag=label(toast,50,68,384,18,"",13,peach,"CENTER")
    toast.title=label(toast,50,86,384,30,"",23,white,"CENTER",true)
    toast.desc=label(toast,50,116,384,24,"",14,white,"CENTER")
    J.drag(toast,"achievement")
    toast:SetScript("OnUpdate",function(s)
        local age=GetTime()-s.start
        if age>=s.duration or (not s.sample and not J.options.notify) then s:Hide() return end
        s:SetAlpha(s.opacity*math.max(0,math.min(1,age*5,(s.duration-age)*4)))
    end)
end
local banner
local function promotion(i,sample)
    if not banner then
        banner=CreateFrame("Frame",nil,UIParent)
        banner:SetSize(372,88)
        banner:SetPoint("TOP",UIParent,"TOP",0,-230)
        banner:SetFrameStrata("HIGH")
        art(banner,"Card",0,0,372,88,"BACKGROUND")
        banner.icon=art(banner,"Rank1",7,14,112,60)
        label(banner,125,9,233,24,"Rank unlocked!",15)
        banner.name=label(banner,125,32,237,48,"",17,white)
        banner.name:SetWordWrap(true)
        J.drag(banner,"rank")
        banner:SetScript("OnUpdate",function(s)
            local age=GetTime()-s.start
            if age>=s.duration or (not s.sample and not J.options.rankNotify) or not guard() then s:Hide() return end
            s:SetAlpha(s.opacity*math.max(0,math.min(1,age*5,(s.duration-age)*4)))
        end)
    end
    badge(banner.icon,i)
    banner.name:SetText(ranks[i][2]..(i==10 and "\nPlease Touch Grass" or ""))
    color(banner.name,ranks[i][3])
    banner.start=GetTime()
    banner.sample=sample
    local cfg=db.notices.rank
    banner.duration=cfg.duration
    banner.opacity=cfg.opacity/100
    banner:SetScale(cfg.size/100)
    J.place(banner,"rank")
    banner:SetFrameStrata(sample and "FULLSCREEN_DIALOG" or "HIGH")
    banner:SetAlpha(0)
    banner:Show()
end
showToast=function(id,sample)
    if id<0 then return promotion(-id,sample) end
    if not toast then makeToast() end
    local d=J.defs[id]
    skin(toast.bg,d.secret and "Silver" or "Gold")
    skin(toast.icon,"Award"..id)
    toast.tag:SetText(d.secret and "Secret Achievement Unlocked" or "Achievement Earned")
    color(toast.tag,d.secret and {.84,.72,1} or {1,.83,.44})
    toast.title:SetText(d.title)
    toast.desc:SetText(d.description)
    toast.start=GetTime()
    toast.sample=sample
    local cfg=db.notices.achievement
    toast.duration=cfg.duration
    toast.opacity=cfg.opacity/100
    toast:SetScale(cfg.size/100)
    J.place(toast,"achievement")
    toast:SetFrameStrata(sample and "FULLSCREEN_DIALOG" or "HIGH")
    toast:SetAlpha(0)
    toast:Show()
    if not sample and J.options.sound and PlaySound and SOUNDKIT then
        local idSound=SOUNDKIT.ACHIEVEMENT_MENU_OPEN or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON
        if idSound then PlaySound(idSound,"SFX") end
    end
end
function J.reposition(key)
    local f
    if key=="rank" then f=banner else f=toast end
    if f then J.place(f,key) end
end
function J.clearSamples()
    if ns.back and ns.back.cancelSample then ns.back.cancelSample() end
    if toast and toast.sample then toast:Hide() end
    if banner and banner.sample then banner:Hide() end
end
function J.prepareSample()
    if not guard() then return false end
    for _,f in pairs({toast,banner}) do
        if f:IsShown() and not f.sample then log("Wait for the current notification to finish.") return end
    end
    J.clearSamples()
    return true
end
function J.previewNotice(key)
    if not J.prepareSample() then return end
    showToast(key=="rank" and -J.rank() or 1,true)
end
function J.pause(event)
    J.dismissWelcome()
    J.clearTracking()
    if root then root:Hide() end
    if banner then banner:Hide() end
    if toast then toast:Hide() end
    if event=="PLAYER_LEAVING_WORLD" then J.cancel() J.toasts={} end
end
local function run(fn,...)
    local ok,err=pcall(fn,...)
    if not ok and db.debug then log("Journal: "..tostring(err)) end
end
function J.ui(settings,safe,logger)
    db,guard,log=settings,safe,logger
    J.configure(settings,safe)
    events:SetScript("OnEvent",function(_,event,...)
        if event=="GROUP_ROSTER_UPDATE" or event=="PLAYER_GUILD_UPDATE" then
            local ch=event=="GROUP_ROSTER_UPDATE" and "PARTY" or "GUILD"
            for i=#J.pending,1,-1 do if J.pending[i].ch==ch then table.remove(J.pending,i) end end
        else run(J.cast,event,...) end
    end)
    for _,e in ipairs({"UNIT_SPELLCAST_SENT","UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_INTERRUPTED"}) do
        events:RegisterUnitEvent(e,"player")
    end
    events:RegisterEvent("GROUP_ROSTER_UPDATE")
    events:RegisterEvent("PLAYER_GUILD_UPDATE")
    local elapsed=0
    local nextDateCheck=0
    events:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed<.12 then return end
        elapsed=0
        if not guard() then return end
        if root and root:IsShown() and GetTime()>=nextDateCheck then
            nextDateCheck=GetTime()+30
            run(J.redraw)
        end
        run(J.poll)
        if #J.pending>0 then run(J.flush) end
        if #J.toasts>0 and not (ns.back and ns.back.previewing and ns.back.previewing()) and (not banner or not banner:IsShown()) and (not toast or not toast:IsShown()) then
            run(showToast,table.remove(J.toasts,1))
        end
    end)
end
