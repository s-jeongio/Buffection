-- Optional shortcut. No button or update handler is created until enabled.
local _,ns=...
local J=ns.journal
local H={}
ns.heart=H
local cfg,safe,open,button,dragging,suppress
local function clamp(n,a,b) return math.max(a,math.min(b,n)) end
local function dismiss()
    if button and GameTooltip and GameTooltip:IsOwned(button) then GameTooltip:Hide() end
end
local function place()
    button:ClearAllPoints()
    if not cfg.floating and Minimap then
        local ratio=Minimap:GetEffectiveScale()/UIParent:GetEffectiveScale()
        button:SetPoint("CENTER",Minimap,"CENTER",cfg.dx*Minimap:GetWidth()*ratio/2,cfg.dy*Minimap:GetHeight()*ratio/2)
    else
        button:SetPoint("CENTER",UIParent,"BOTTOMLEFT",cfg.x*UIParent:GetWidth(),cfg.y*UIParent:GetHeight())
    end
end
local function move()
    local x,y=GetCursorPosition()
    if not cfg.floating and Minimap then
        local cx,cy=Minimap:GetCenter()
        if not cx then return end
        local scale=Minimap:GetEffectiveScale()
        local dx,dy=x/scale-cx,y/scale-cy
        local len=math.sqrt(dx*dx+dy*dy)
        if len<1 then return end
        cfg.dx,cfg.dy=dx/len,dy/len
    else
        local scale=UIParent:GetEffectiveScale()
        local w,h=UIParent:GetWidth(),UIParent:GetHeight()
        local r=cfg.size/2
        cfg.x=clamp(x/scale,r,w-r)/w
        cfg.y=clamp(y/scale,r,h-r)/h
    end
    place()
end
local function stop()
    dragging=false
    button:SetScript("OnUpdate",nil)
    dismiss()
end
local function tooltip()
    if not cfg.tooltip or dragging or not safe() or not GameTooltip then return end
    local stats=J.stats(false,1)
    local rank=J.ranks[J.rank()]
    local t=GameTooltip
    t:SetOwner(button,"ANCHOR_CURSOR")
    t:SetText("Buffection",1,.45,.6)
    t:AddLine(rank[2],rank[3][1],rank[3][2],rank[3][3])
    t:AddLine("Today • Account",1,.82,.7)
    t:AddDoubleLine("Buffs given",tostring(stats.given or 0))
    t:AddDoubleLine("Buffs received",tostring(stats.received or 0))
    t:AddDoubleLine("Unique players buffed",tostring(stats.unique or 0))
    t:AddLine("Left-click for statistics  •  Right-click for settings",.85,.82,.9)
    if not cfg.locked then t:AddLine("Shift + drag to move",.85,.82,.9) end
    t:Show()
end
local function build()
    button=CreateFrame("Button","BuffectionHeart",UIParent)
    button:SetFrameStrata("MEDIUM")
    button:SetClampedToScreen(true)
    button:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local path="Interface\\AddOns\\Buffection\\Media\\Heart.tga"
    local shadow=button:CreateTexture(nil,"BACKGROUND")
    shadow:SetTexture(path)
    shadow:SetVertexColor(0,0,0,.65)
    shadow:SetPoint("TOPLEFT",-1,0)
    shadow:SetPoint("BOTTOMRIGHT",1,-2)
    local icon=button:CreateTexture(nil,"ARTWORK")
    icon:SetTexture(path)
    icon:SetAllPoints(button)
    button:SetScript("OnEnter",tooltip)
    button:SetScript("OnLeave",dismiss)
    button:SetScript("OnHide",stop)
    button:SetScript("OnMouseDown",function(_,key)
        suppress=false
        if key~="LeftButton" or not IsShiftKeyDown() or not safe() then return end
        suppress=true
        if cfg.locked then return end
        dismiss()
        dragging=true
        button:SetScript("OnUpdate",function()
            if not safe() or not IsMouseButtonDown("LeftButton") then stop() else move() end
        end)
    end)
    button:SetScript("OnMouseUp",function() if dragging then stop() end end)
    button:SetScript("OnClick",function(_,key)
        if suppress or dragging or not safe() then return end
        dismiss()
        open(key=="RightButton" and "settings" or "stats")
    end)
    button:RegisterEvent("UI_SCALE_CHANGED")
    button:RegisterEvent("DISPLAY_SIZE_CHANGED")
    button:SetScript("OnEvent",function() if button:IsShown() then place() end end)
end
function H.apply()
    if not cfg.enabled or not safe() then
        if button then button:Hide() end
        return
    end
    if not button then build() end
    button:SetSize(cfg.size,cfg.size)
    button:SetAlpha(cfg.opacity/100)
    place()
    button:Show()
end
function H.init(db,guard,show)
    db.heart=db.heart or {}
    cfg,safe,open=db.heart,guard,show
    for k,v in pairs({enabled=false,floating=false,locked=false,tooltip=true,size=24,opacity=100,
        x=.84,y=.72,dx=-.8,dy=-.6}) do
        if type(cfg[k])~=type(v) then cfg[k]=v end
    end
end
function H.settings(v,label,btn,art)
    local switches={}
    for i,item in ipairs({{"enabled","Show heart icon"},{"floating","Placement"},{"locked","Lock position"},{"tooltip","Show tooltip"}}) do
        local key,y=item[1],153+44*(i-1)
        label(v,40,y,258,34,item[2],16)
        switches[key]=btn(v,324,y,144,34,"",function() cfg[key]=not cfg[key] H.apply() end)
        J.tip(switches[key],({
            "Hide or show the shortcut. You can always type /bfn heart.",
            "Choose the minimap edge or a free position on the screen.",
            "Prevent Shift-drag from moving the heart.",
            "Show today's totals and your rank when hovering over the heart."
        })[i])
    end
    art(v,"Heart",39,111,24,22)
    label(v,74,104,385,36,"Heart shortcut",20)
    local values={}
    for i,item in ipairs({{"size","Icon size",16,48,2},{"opacity","Opacity",20,100,10}}) do
        local key,y=item[1],329+44*(i-1)
        label(v,40,y,235,34,item[2],16)
        values[key]=label(v,357,y,78,34,"",15,nil,"CENTER")
        local function adjust(d)
            cfg[key]=clamp(cfg[key]+d*item[5],item[3],item[4])
            H.apply()
        end
        btn(v,324,y,32,34,"-",function() adjust(-1) end)
        btn(v,436,y,32,34,"+",function() adjust(1) end)
    end
    label(v,20,425,470,25,"Left-click for Statistics   •   Right-click for Settings",14,nil,"CENTER")
    label(v,20,453,470,25,"Shift + drag to move while unlocked and outside combat.",14,nil,"CENTER")
    label(v,20,481,470,25,"All commands work with the icon hidden.",14,nil,"CENTER")
    btn(v,142,524,226,34,"Reset positions",function()
        cfg.x,cfg.y,cfg.dx,cfg.dy=.84,.72,-.8,-.6
        H.apply()
    end)
    return function()
        for k,b in pairs(switches) do
            b:select(cfg[k])
            b.txt:SetText(k=="floating" and (cfg[k] and "Floating" or "Minimap") or (cfg[k] and "ON" or "OFF"))
        end
        values.size:SetText(cfg.size.." px")
        values.opacity:SetText(cfg.opacity.."%")
    end
end
