-- Account achievements, time buckets and opt-in announcement scheduling.
local _,ns=...
local J={defs={},toasts={},pending={}}
ns.journal=J
local defs=J.defs
local function award(title,description,metric,goal)
    defs[#defs+1]={title=title,description=description,metric=metric,goal=goal,secret=#defs>=19}
end
award("A Little Buff Goes a Long Way","Buffed your first player!","unique",1)
award("Social Butterfly","Buffed 25 unique players!","unique",25)
award("Public Service","Buffed 100 unique players!","unique",100)
award("Certified Buff Dealer","Buffed 500 unique players!","unique",500)
award("Azeroth's Sweetheart","Buffed 1,000 unique players!","unique",1000)
award("Doing Blizzard's Work","Buffed 5,000 unique players!","unique",5000)
award("Patron Saint of Buffs","Buffed 10,000 unique players!","unique",10000)
award("Spoiled Already","Received your first buff!","received",1)
award("Professional Freeloader","Received 100 buffs!","received",100)
award("In This Economy?!","Received 1,000 buffs!","received",1000)
award("Generational Wealth","Received 5,000 buffs!","received",5000)
award("Raised Right","Thanked your first player!","thanks",1)
award("Manners Maketh Man","Thanked 100 different players!","thanks",100)
award("Return the Kindness","Buffed back 50 different players!","returnedPeople",50)
award("Mutual Benefits","Exchanged buffs with the same player!","mutual",1)
award("Playing Favorites","Buffed the same player 50 times!","favorite",50)
award("Local Celebrity","Received buffs from 100 different players!","givers",100)
award("Consistency Is Key","Kept a 7-day kindness streak!","streak",7)
award("Touch Grass","Kept a 30-day kindness streak!","streak",30)
award("Midnight Charity","Buffed someone at midnight!","midnight",1)
award("Nice.","Gave 69 buffs!","given",69)
award("Error 404","Gave 404 buffs!","given",404)
award("Emotional Support Buffer","Buffed one player 10 times in a day!","dailyMax",10)
award("Main Character Syndrome","Received five buffs within a minute!","burst",5)

local db,store,guard,log
local cooldown=0
local recent={}
local function now() return GetServerTime() end
-- Calendar-day ordinal avoids 23/25 hour days at daylight-saving boundaries.
local function calendar(timestamp)
    local d=date("*t",timestamp)
    local y=d.year-1
    local day=365*y+math.floor(y/4)-math.floor(y/100)+math.floor(y/400)+d.yday
    return day,day-(d.wday+5)%7,d
end
local function bucket(set,key)
    if not set[key] then set[key]={} end
    return set[key]
end
local function scopes(data,day,week)
    if data.day~=day then data.day=day data.today={} end
    if data.week~=week then data.week=week data.weekly={} end
    return bucket(data,"life"),data.today,data.weekly
end
local function char()
    local id=UnitGUID("player")
    if not (issecretvalue and issecretvalue(id)) and id then return bucket(store.characters,id) end
end
local function streak(b,day)
    return b.last and b.last>=day-1 and b.streak or 0
end
function J.stats(personal,period)
    local day,week=calendar(now())
    local data=store.account
    if personal then
        data=char()
        if not data then return {},0,false end
    end
    local life,today,weekly=scopes(data,day,week)
    local selected=period==1 and today or period==2 and weekly or life
    return selected,streak(selected,day),true
end
-- Negative queue IDs distinguish promotions from achievement IDs.
J.ranks={
    {0,"Civilian",{.91,.91,.98}},
    {10,"Helpful Stranger",{.99,.98,1}},
    {50,"Friendly Face",{.58,1,.78}},
    {100,"Local Hero",{.38,1,.56}},
    {250,"Certified Buff Dealer",{.42,.77,1}},
    {500,"Community Favorite",{.42,.83,1}},
    {1000,"Azeroth's Sweetheart",{.85,.58,1}},
    {2500,"Legendary Benefactor",{.9,.55,1}},
    {5000,"Guardian of Azeroth",{1,.55,.22}},
    {10000,"Patron Saint of Buffs",{1,.83,.31}}
}
function J.rank()
    local n=store.account.life and store.account.life.given or 0
    local i=#J.ranks
    while n<J.ranks[i][1] do i=i-1 end
    return i,n,store.favorite or i,store.favorite
end
function J.equip(i)
    if i and not J.unlocked[i] then return end
    store.favorite=i
end
local function shareKey(id,ch) return id<0 and "rank"..ch or ch end
function J.init(settings,safe,logger)
    db,guard,log=settings,safe,logger
    db.journal=db.journal or {account={},characters={},earned={},options={notify=true,description=true}}
    if store~=db.journal then recent={} J.pending={} J.toasts={} end
    store=db.journal
    bucket(store,"account")
    bucket(store,"characters")
    J.options=bucket(store,"options")
    J.earned=bucket(store,"earned")
    if J.options.notify==nil then J.options.notify=true end
    if J.options.description==nil then J.options.description=true end
    -- Recover milestones already supported by saved totals without replaying
    -- notifications or assigning a made-up unlock date.
    local life=store.account.life or {}
    if life.given==nil and life.unique then life.given=life.unique end
    for i,def in ipairs(defs) do
        if not J.earned[i] and (life[def.metric] or 0)>=def.goal then J.earned[i]=true end
    end
    J.unlocked=bucket(store,"ranks")
    for i=1,J.rank() do J.unlocked[i]=J.unlocked[i] or true end
    if not J.unlocked[store.favorite] then store.favorite=nil end
    if J.options.rankNotify==nil then J.options.rankNotify=true end
end
local function readable(v) return not issecretvalue or not issecretvalue(v) end
local function audience(channel)
    if channel=="GUILD" then
        if not IsInGuild() then return end
        local guild=GetGuildInfo("player")
        if readable(guild) and guild and guild~="" then return guild end
    elseif channel=="PARTY" and IsInGroup() and not IsInRaid() then
        local ids={}
        for i=1,4 do
            local guid=UnitGUID("party"..i)
            if not readable(guid) then return end
            if guid then ids[#ids+1]=guid end
        end
        if #ids>0 then table.sort(ids) return table.concat(ids,",") end
    end
end
local function canShare(id)
    if id<0 then return J.unlocked[-id] end
    return defs[id] and J.earned[id] and (not defs[id].secret or J.options.secret)
end
local function enqueue(id,ch)
    if not J.options[shareKey(id,ch)] or db.preview or not canShare(id) then return end
    local to=audience(ch)
    if to then J.pending[#J.pending+1]={id=id,ch=ch,to=to} end
end
function J.option(key)
    local opt=J.options
    opt[key]=not opt[key]
    if not opt[key] then
        if key=="notify" or key=="rankNotify" then
            for i=#J.toasts,1,-1 do
                if (J.toasts[i]<0)==(key=="rankNotify") then table.remove(J.toasts,i) end
            end
        end
        for i=#J.pending,1,-1 do
            local p=J.pending[i]
            if key==shareKey(p.id,p.ch) or not canShare(p.id) then table.remove(J.pending,i) end
        end
    end
    if J.redraw then J.redraw() end
end
local function broadcast(id,ch)
    local d=defs[id]
    local msg
    if id<0 then
        local rank=J.ranks[-id]
        msg="[Buffection] Rank unlocked: ["..rank[2]..(-id==10 and " - Please Touch Grass" or "").."] — Gave "..rank[1].." buffs!"
    else
        msg="[Buffection] "..(d.secret and "Secret achievement unlocked: " or "Achievement earned: ").."["..d.title.."]"
        if J.options.description then msg=msg.." — "..d.description end
    end
    local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if not send then log("Chat unavailable.") return end
    cooldown=GetTime()+5
    local ok,res=pcall(send,msg,ch)
    if not ok or (readable(res) and res==false) then log(ch.." share blocked. No retry.") end
end
function J.manual(id,ch)
    if db.preview or not guard() or not canShare(id) then return end
    if not audience(ch) then log("No eligible "..ch:lower().." channel.") return end
    if GetTime()<cooldown then log("Wait five seconds between shares.") return end
    for i=#J.pending,1,-1 do
        local p=J.pending[i]
        if p.id==id and p.ch==ch then table.remove(J.pending,i) end
    end
    broadcast(id,ch)
end
function J.flush()
    if not store or not guard() or GetTime()<cooldown then return end
    while #J.pending>0 do
        local p=table.remove(J.pending,1)
        if not db.preview and J.options[shareKey(p.id,p.ch)] and canShare(p.id) and audience(p.ch)==p.to then
            broadcast(p.id,p.ch)
            return
        end
    end
end
function J.cancel() J.pending={} end
local function inc(t,k) t[k]=(t[k] or 0)+1 return t[k] end
local function top(b,k,label)
    local values=bucket(b,k.."Counts")
    local count=inc(values,label)
    if count>(b[k.."Max"] or 0) then b[k.."Max"]=count b[k]=label end
end
local function update(b,kind,id,name,title,day,returned)
    if kind=="given" or kind=="received" then
        local giving=kind=="given"
        local key=giving and "unique" or "givers"
        local players=bucket(b,key.."List")
        local count=inc(players,id)
        if count==1 then inc(b,key) end
        local k=giving and "favorite" or "angel"
        if count>(b[k] or 0) then b[k]=count b[k.."Name"]=name end
        if b.uniqueList and b.giversList and b.uniqueList[id] and b.giversList[id] then b.mutual=1 end
        inc(b,kind)
        top(b,giving and "signature" or "fan",title)
        if giving then
            if b.last~=day then b.streak=streak(b,day)+1 b.last=day end
            if returned then
                inc(b,"returned")
                if inc(bucket(b,"returnList"),id)==1 then inc(b,"returnedPeople") end
            end
        end
    else
        if kind=="BUILTIN" then
            inc(b,"emotes")
            top(b,"gesture",title)
        elseif kind=="WHISPER" then inc(b,"whispers") end
        if inc(bucket(b,"thankedList"),id)==1 then inc(b,"thanks") end
    end
end
local function record(kind,id,name,title,returned)
    if not store or not guard() or not id or not title then return end
    local personal=char()
    if not personal then return end
    local timestamp=now()
    local day,week,d=calendar(timestamp)
    for _,data in ipairs({store.account,personal}) do
        local life,today,weekly=scopes(data,day,week)
        for _,b in ipairs({life,today,weekly}) do update(b,kind,id,name,title,day,returned) end
    end
    local a=store.account.life
    if kind=="given" then
        local i=J.rank()
        if not J.unlocked[i] then
            J.unlocked[i]=timestamp
            if J.options.rankNotify then J.toasts[#J.toasts+1]=-i end
            enqueue(-i,"GUILD")
            enqueue(-i,"PARTY")
        end
        if d.hour==0 and d.min==0 then a.midnight=1 end
        a.dailyMax=math.max(a.dailyMax or 0,store.account.today.favorite)
    elseif kind=="received" then
        local t=GetTime()
        recent[#recent+1]=t
        while #recent>0 and (t-recent[1]>60 or #recent>5) do table.remove(recent,1) end
        a.burst=#recent
    end
    for i,def in ipairs(defs) do
        if not J.earned[i] and (a[def.metric] or 0)>=def.goal then
            J.earned[i]=timestamp
            if J.options.notify then J.toasts[#J.toasts+1]=i end
            enqueue(i,"GUILD")
            enqueue(i,"PARTY")
        end
    end
    if J.redraw then J.redraw() end
end
-- Tracking must never suppress an existing automatic thank-you.
function J.record(...)
    local ok,err=pcall(record,...)
    if not ok and db.debug then log("Stats: "..tostring(err)) end
end
