local _,ns=...
local J=ns.journal
local db,safe,hello
local peach={1,.65,.53}
local muted={.81,.77,.85}
local tagline="Making Azeroth a little kinder, one buff at a time!"
function J.configure(settings,guard)
    db,safe=settings,guard
    if type(db.positions)~="table" then db.positions={} end
    for k,point in pairs(db.positions) do
        if type(point)~="table" or type(point.x)~="number" or type(point.y)~="number" then db.positions[k]=nil end
    end
    if type(db.notices)~="table" then db.notices={} end
    local function bounded(value,default,maximum)
        if type(value)~="number" then return default end
        return math.max(30,math.min(maximum,value))
    end
    for _,key in ipairs({"achievement","rank","back"}) do
        local opt=db.notices[key]
        if type(opt)~="table" then opt={} db.notices[key]=opt end
        opt.opacity=bounded(opt.opacity,100,100)
        if key=="back" then
            if opt.duration~=15 and opt.duration~=20 then opt.duration=10 end
        else
            opt.size=bounded(opt.size,db.panelPercent or 80,120)
            if opt.duration~=3 and opt.duration~=8 and opt.duration~=10 then opt.duration=5 end
        end
    end
    if db.tips==nil then db.tips=true end
end
function J.place(f,key)
    local p=db.positions[key]
    f:ClearAllPoints()
    if p then
        local scale=f:GetScale()
        f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",p.x/scale,p.y/scale)
    elseif key=="rank" or key=="achievement" then
        f:SetPoint("TOP",UIParent,"TOP",0,key=="rank" and -230 or -215)
    else f:SetPoint("CENTER") end
end
function J.drag(f,key)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(s) if safe() then s:StartMoving() end end)
    f:SetScript("OnDragStop",function(s)
        s:StopMovingOrSizing()
        s:SetUserPlaced(false)
        local x,y=s:GetCenter()
        if x and y then db.positions[key]={x=x*s:GetScale(),y=y*s:GetScale()} end
    end)
    f:SetScript("OnHide",function(s) s:StopMovingOrSizing() end)
end
function J.tip(b,tip)
    b:SetScript("OnEnter",function()
        if db.tips and GameTooltip then
            GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
            GameTooltip:SetText(tip,1,.9,.82,1,true)
            GameTooltip:Show()
        end
    end)
    local function clear()
        b:SetAlpha(1)
        if GameTooltip and GameTooltip:IsOwned(b) then GameTooltip:Hide() end
    end
    b:SetScript("OnLeave",clear)
    b:SetScript("OnHide",clear)
end
function J.dismissWelcome() if hello then hello:Hide() end end
function J.welcome()
    if not db.welcomePending or not safe() then return end
    if not hello then
        hello=CreateFrame("Frame","BuffectionWelcome",UIParent)
        hello:SetSize(420,324)
        hello:SetPoint("CENTER")
        hello:SetFrameStrata("DIALOG")
        hello:EnableMouse(true)
        table.insert(UISpecialFrames,"BuffectionWelcome")
        local art,label=J.art,J.label
        art(hello,"Intro",0,0,420,324,"BACKGROUND")
        label(hello,17,20,350,40,"Welcome to Buffection",29,nil,"CENTER",true)
        art(hello,"Heart",338,32,20,18)
        label(hello,8,62,404,25,tagline,14,peach,"CENTER")
        for i,s in ipairs({"Automatically thank players who buff you.","Offer a buff back to a stranger.","Collect achievements and unlock heart emblems."}) do
            label(hello,29,79+i*28,369,23,s,14)
        end
        label(hello,10,199,400,23,"Private preview is enabled.",16,peach,"CENTER")
        label(hello,10,223,400,24,"Automatic replies stay private until you go live.",14,muted,"CENTER")
        local b=CreateFrame("Button",nil,hello)
        b:SetSize(234,36)
        b:SetPoint("TOP",0,-263)
        art(b,"Active",0,0,234,36,"BACKGROUND")
        label(b,0,0,234,36,"Explore Buffection",16,{.1,.07,.11},"CENTER")
        b:SetScript("OnClick",function() J.open(6) end)
        local close=CreateFrame("Button",nil,hello)
        close:SetSize(34,34)
        close:SetPoint("TOPRIGHT",-8,-8)
        art(close,"Close",10,10,14,14)
        close:SetScript("OnClick",function() hello:Hide() end)
    end
    hello:SetScale(db.panelPercent/100)
    hello:Show()
    db.welcomePending=nil
end

function J.pages(views,updates,area,btn,label,art,color)
    local function view(i)
        local v=area()
        views[i]=v
        updates[i]=function() end
        return v
    end
    local home=view(6)
    art(home,"Card",22,77,466,123,"BACKGROUND")
    local emblem=art(home,"Rank1",27,95,158,84)
    local rank=label(home,190,88,286,34,"",19)
    local count=label(home,190,126,287,26,"",15,muted)
    local rail=home:CreateTexture(nil,"ARTWORK")
    rail:SetPoint("TOPLEFT",191,-166)
    rail:SetSize(268,7)
    rail:SetColorTexture(.27,.22,.33,1)
    local fill=home:CreateTexture(nil,"OVERLAY")
    fill:SetPoint("TOPLEFT",191,-166)
    for i,item in ipairs({
        {"General","General",7,"Detection, emotes, cooldowns, notifications and more."},
        {"Replies","Replies",0,"Choose automatic replies and edit your messages."},
        {"Buff Back","Back",-1,"Suggest return buffs based on the recipient's class and level."},
        {"Statistics","Stats",1,"Compare activity by account, character and time period."},
        {"Ranks","Ranks",4,"Browse and equip your unlocked heart emblems."},
        {"Achievements","Awards",2,"View earned achievements and progress."}
    }) do
        local b=btn(home,22+(i-1)%2*238,212+math.floor((i-1)/2)*104,228,94,item[1],function()
            if item[3]==0 then ns.editor(true)
            elseif item[3]==-1 then J.close() ns.back.open()
            else J.open(item[3]) end
        end)
        b.line:Hide()
        b.bg:SetTexture("Interface\\AddOns\\Buffection\\Media\\Tile.tga")
        b.txt:ClearAllPoints()
        b.txt:SetPoint("TOPLEFT",0,-54)
        b.txt:SetSize(228,28)
        art(b,"Home"..item[2],95,11,38,38)
        J.tip(b,item[4])
    end
    local heart=btn(home,23,534,308,34,"",function() J.open(5) end)
    heart.bg:Hide()
    art(heart,"HomeHeart",3,6,22,22)
    J.tip(heart,"Set the position, size and visibility of the optional shortcut.")
    label(home,350,535,133,32,"v0.9.12",14,muted,"RIGHT")
    updates[6]=function()
        local i,n,e=J.rank()
        local r,nextRank=J.ranks[i],J.ranks[i+1]
        emblem:SetTexture("Interface\\AddOns\\Buffection\\Media\\Rank"..e..".tga")
        rank:SetText(r[2]) color(rank,r[3])
        count:SetText(n.." buffs given"..(nextRank and "" or "  •  Max rank"))
        local pct=nextRank and (n-r[1])/(nextRank[1]-r[1]) or 1
        fill:SetShown(pct>0)
        fill:SetSize(math.max(.1,268*pct),7)
        fill:SetColorTexture(r[3][1],r[3][2],r[3][3],1)
        heart.txt:SetText("Heart shortcut     "..(db.heart and db.heart.enabled and "ON" or "OFF").."   >")
    end

    local general=view(7)
    local tips
    for i,item in ipairs({
        {"Detection, emotes & cooldowns",0,"Configure private preview, party and raid replies, diagnostics and emotes."},
        {"Notifications",8,"Adjust each notification separately or preview its position."},
        {"Sharing & alerts",3,"Manage automatic announcements, local alerts and achievement sound."},
        {"Heart shortcut",5,"Choose an optional minimap or floating shortcut."},
        {"Tooltips",nil,"Show explanations when hovering over controls."},
        {"About",9,"Version, commands and a message from Stella."},
        {"Full reset",10,"Opens a confirmation screen. Nothing is deleted yet."}
    }) do
        local b=btn(general,34,113+(i-1)*63,442,46,item[1],function()
            if item[2]==0 then ns.editor(false)
            elseif item[2] then J.open(item[2])
            else db.tips=not db.tips end
        end)
        b.txt:ClearAllPoints()
        b.txt:SetPoint("TOPLEFT",46,0)
        b.txt:SetSize(356,46)
        b.txt:SetJustifyH("LEFT")
        b.txt:SetFont("Interface\\AddOns\\Buffection\\Media\\DMSans_400Regular.ttf",16,"")
        art(b,"Menu",7,11,24,24):SetTexCoord((i-1)/8,i/8,0,1)
        art(b,"Menu",412,13,20,20):SetTexCoord(7/8,1,0,1)
        b.line:SetPoint("BOTTOM",b,"BOTTOM",0,-7)
        J.tip(b,item[3])
        if i==5 then tips=b end
        if i==7 then color(b.txt,{1,.46,.54}) end
    end
    updates[7]=function() tips.txt:SetText("Explanatory tooltips   "..(db.tips and "ON" or "OFF")) end

    local notices=view(8)
    local keys={"back","achievement","rank"}
    local pick=1
    local backOnly=false
    function J.noticeScope(only)
        backOnly=only==true
        if backOnly then pick=1 end
    end
    local tabs,values={},{}
    for i,t in ipairs({"Buff Back","Achievements","Rank-ups"}) do
        tabs[i]=btn(notices,23+(i-1)*156,116,150,34,t,function()
            if pick~=i then J.clearSamples() end
            pick=i
        end)
    end
    local function adjust(k,delta)
        local opt=db.notices[keys[pick]]
        if k=="duration" then
            local choices=pick==1 and {10,15,20} or {3,5,8,10}
            for i,n in ipairs(choices) do
                if opt.duration==n then opt.duration=choices[(i-1+delta)%#choices+1] break end
            end
        else
            local target,key=opt,k
            if k=="size" and pick==1 then target,key=db,"backSize" end
            target[key]=math.max(30,math.min(k=="opacity" and 100 or 120,target[key]+delta*10))
        end
        if pick==1 then ns.back.restyle() end
    end
    for i,k in ipairs({"size","opacity","duration"}) do
        local y=182+(i-1)*60
        label(notices,42,y,225,36,({"Size","Opacity","Duration"})[i],17)
        values[k]=label(notices,319,y,94,36,"",17,peach,"CENTER")
        for _,d in ipairs({-1,1}) do
            local control=btn(notices,d<0 and 268 or 421,y,46,36,d<0 and "-" or "+",function() adjust(k,d) end)
            J.tip(control,({"Adjust from 30% to 120% in 10-point steps.","Adjust from 30% to 100%.","Cycle through the available durations in seconds."})[i])
        end
    end
    btn(notices,38,382,209,40,"Preview & drag",function()
        if pick==1 then ns.back.preview() else J.previewNotice(keys[pick]) end
    end)
    btn(notices,263,382,209,40,"Reset position",function()
        if pick==1 then db.backX,db.backY=nil,nil ns.back.restyle()
        else db.positions[keys[pick]]=nil J.reposition(keys[pick]) end
    end)
    label(notices,20,445,470,26,"Drag the preview to move it. Changes save automatically.",14,muted,"CENTER")
    label(notices,20,476,470,26,"Previews never cast, share or unlock anything.",14,muted,"CENTER")
    btn(notices,136,522,238,34,"Sharing & alerts",function() J.open(3) end)
    updates[8]=function()
        local opt=db.notices[keys[pick]]
        for i,b in ipairs(tabs) do b:SetShown(not backOnly or i==1) b:select(i==pick) end
        values.size:SetText((pick==1 and db.backSize or opt.size).."%")
        values.opacity:SetText(opt.opacity.."%")
        values.duration:SetText(opt.duration.."s")
    end

    local about=view(9)
    label(about,20,103,470,33,"Buffection 0.9.12 alpha   •   Created by Stella",17,peach,"CENTER")
    label(about,12,140,486,26,tagline,15,nil,"CENTER")
    local story=label(about,38,180,434,88,"I made Buffection because I wanted to thank every stranger who buffed me, but they always run faster than I can type...\n\nNaturally, I thought I'd make an addon about it!",14,nil,"CENTER")
    story:SetWordWrap(true)
    label(about,10,275,490,28,"THIS ONE'S FOR YOU, UNSUNG HEROES OF AZEROTH!!!",15,peach,"CENTER")
    for i,t in ipairs({"Dashboard  /bfn    •    /bfn general    •    /bfn size 60–100","/bfn stats    •    /bfn ranks    •    /bfn achievements","/bfn heart    •    /bfn sharing    •    /bfn notifications","/bfn back    •    /bfn back preview    •    /bfn test","/bfn status    •    /bfn about"}) do
        label(about,15,292+i*31,480,26,t,14,muted,"CENTER")
    end
    local help=label(about,40,492,430,68,"Reporting a bug? Include the steps, the spell and your /bfn status output. Remove player names first.",14,nil,"CENTER")
    help:SetWordWrap(true)

    local back=view(11)
    local switch=btn(back,42,134,426,44,"",function()
        db.buffBack=not db.buffBack
        ns.back.clear()
    end)
    J.tip(switch,"Strangers only. Click to select target, then click to cast.")
    local state=label(back,20,190,470,40,"",15,peach,"CENTER")
    local desc=label(back,47,242,416,107,"Strangers only. Click to select target, then click to cast. Party, raid and PvP-flagged players are skipped.",16,nil,"CENTER")
    desc:SetWordWrap(true)
    btn(back,42,383,426,44,"Preview & drag",function() ns.back.preview() end)
    btn(back,42,445,426,44,"Notification settings",function() J.open(8,true) end)
    updates[11]=function()
        switch.txt:SetText(db.buffBack and "Buff Back   ON" or "Buff Back   OFF")
        switch:select(db.buffBack)
        state:SetText(not db.enabled and "Enable detection under General." or db.preview and "Private preview pauses real offers." or "Outside combat only   •   "..db.notices.back.duration.."s per player")
    end

    local reset=view(10)
    label(reset,20,123,470,44,"Reset Buffection?",28,peach,"CENTER",true)
    local warn=label(reset,45,177,420,132,"This permanently deletes statistics, lifetime progress, achievements, emblems, custom messages, preferences and appearance settings for all characters on this account.\n\nThe UI will reload with private preview on.\nThis cannot be undone.",15,nil,"CENTER")
    warn:SetWordWrap(true)
    label(reset,20,329,470,34,"Type RESET exactly to confirm.",16,peach,"CENTER")
    local input=CreateFrame("EditBox","BuffectionResetText",reset,"InputBoxTemplate")
    input:SetAutoFocus(false)
    input:SetSize(246,34)
    input:SetPoint("TOPLEFT",132,-377)
    btn(reset,47,454,194,41,"Cancel",function() J.open(7) end)
    local erase=btn(reset,266,454,194,41,"Reset Buffection",function()
        if safe() and reset:IsVisible() and input:GetText()=="RESET" then ns.erase() end
    end)
    erase:SetScript("OnEnter",function() if input:GetText()=="RESET" then erase:SetAlpha(.84) end end)
    local function validate()
        local ok=input:GetText()=="RESET"
        erase:SetEnabled(ok)
        erase:SetAlpha(ok and 1 or .35)
    end
    erase:SetScript("OnLeave",validate)
    input:SetScript("OnTextChanged",validate)
    input:SetScript("OnEscapePressed",function() J.open(7) end)
    reset:SetScript("OnHide",function() input:ClearFocus() input:SetText("") validate() end)
    validate()
end
