-- Harbinger of Sealing Tori
-- Custom Rush Duel / EDOPro | ID 190019480
local s,id=GetID()
local GY=LOCATION_GRAVE
local MZ=LOCATION_MZONE
local EX=LOCATION_EXTRA
local function has(tp,f,loc,opp,n,...)
    return Duel.IsExistingMatchingCard(f,tp,loc,opp,n,nil,...)
end
local function pick(tp,f,loc,opp,n,m,hint,...)
    local g=Duel.GetMatchingGroup(f,tp,loc,opp,nil,...)
    if #g<n then return Group.CreateGroup() end
    Duel.Hint(HINT_SELECTMSG,tp,hint or HINTMSG_SELECT)
    return g:Select(tp,n,math.min(m,#g),nil)
end
local function yes(tp,index) return Duel.SelectYesNo(tp,aux.Stringid(id,index or 0)) end
local function activate(c,typ,cat,cost,tg,op,hard,event,con)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    if cat then e:SetCategory(cat) end
    e:SetType(typ)
    if typ==EFFECT_TYPE_IGNITION then e:SetRange(MZ) e:SetCountLimit(1)
    else e:SetCode(event or EVENT_FREE_CHAIN) end
    if hard then e:SetCountLimit(1,id,hard) end
    if con then e:SetCondition(con) end
    if cost then e:SetCost(cost) end
    if tg then e:SetTarget(tg) end
    e:SetOperation(op)
    c:RegisterEffect(e)
    return e
end
local function recycle(f,n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        local function filter(c) return c:IsAbleToDeckAsCost() and f(c) end
        if chk==0 then return has(tp,filter,GY,0,n) end
        Duel.SendtoDeck(pick(tp,filter,GY,0,n,n,HINTMSG_TODECK),nil,SEQ_DECKSHUFFLE,REASON_COST)
    end
end
local function mill(n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
        Duel.DiscardDeck(tp,n,REASON_COST)
    end
end
local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,e:GetHandler()) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,e:GetHandler())
    Duel.SendtoGrave(g,REASON_COST)
end
local function monster(c) return c:IsMonster() end
local function facecode(c,...) return c:IsFaceup() and c:IsCode(...) end
local function onfield(tp,...) return has(tp,facecode,MZ,0,1,...) end
local function spfilter(c,e,tp,f,pos)
    return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,pos)
end
local function canrevive(e,tp,f,loc,pos)
    return Duel.GetLocationCount(tp,MZ)>0 and has(tp,aux.NecroValleyFilter(spfilter),loc or GY,0,1,e,tp,f,pos or POS_FACEUP)
end
local function revive(e,tp,f,loc,pos)
    pos=pos or POS_FACEUP
    if not canrevive(e,tp,f,loc,pos) then return nil end
    local g=pick(tp,aux.NecroValleyFilter(spfilter),loc or GY,0,1,1,HINTMSG_SPSUMMON,e,tp,f,pos)
    local tc=g:GetFirst()
    if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,pos)>0 then return tc end
    return nil
end
local function thfilter(c,f) return f(c) and c:IsAbleToHand() end
local function canrecover(tp,f) return has(tp,aux.NecroValleyFilter(thfilter),GY,0,1,f) end
local function recover(tp,f)
    local g=pick(tp,aux.NecroValleyFilter(thfilter),GY,0,1,1,HINTMSG_ATOHAND,f)
    if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
local function selfsummon(c,check)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_FIELD)
    e:SetCode(EFFECT_SPSUMMON_PROC)
    e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e:SetRange(LOCATION_HAND)
    e:SetCondition(function(e,c)
        if c==nil then return true end
        local tp=c:GetControler()
        return Duel.GetLocationCount(tp,MZ)>0 and check(tp)
    end)
    c:RegisterEffect(e)
end
local function single(c,code,value,range)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(code)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e:SetRange(range or MZ)
    e:SetValue(value)
    c:RegisterEffect(e)
    return e
end
local function temp(c,source,code,val,turns,condition)
    local e=Effect.CreateEffect(source)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(code)
    if val~=nil then e:SetValue(val) end
    if condition then e:SetCondition(condition) end
    e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns or 1)
    c:RegisterEffect(e)
    return e
end
local function oppdestroy(e,re,rp) return rp==1-e:GetHandlerPlayer() end
local function contactgroup(tp)
    return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost() end,tp,MZ,0,nil)
end
local function contactop(g)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end

local function seal(c,code,value,target)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_FIELD)
    e:SetCode(code)
    e:SetRange(MZ)
    e:SetTargetRange(0,LOCATION_DECK)
    if value~=nil then e:SetValue(value) end
    if target then e:SetTarget(target) end
    c:RegisterEffect(e)
end
function s.initial_effect(c)
    -- Continuous lock: card effects cannot add cards from opponent's Deck.
    seal(c,EFFECT_CANNOT_TO_HAND,1,function(e,tc) return tc:IsLocation(LOCATION_DECK) end)
    activate(c,EFFECT_TYPE_IGNITION,nil,recycle(monster,2),function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end end,s.op)
end
function s.op(e,tp)
    local c=e:GetHandler()
    local opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2),aux.Stringid(id,3))
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(0,1)
    if opt==0 then
        e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        e1:SetTarget(function(e,tc) return tc:IsLocation(GY) end)
    elseif opt==1 then
        e1:SetCode(EFFECT_CANNOT_TO_HAND)
        e1:SetProperty(0)
        e1:SetTargetRange(0,GY)
    else
        e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        e1:SetTarget(function(e,tc) return tc:IsLocation(EX) and tc:IsLevelBelow(8) end)
    end
    e1:SetReset(RESET_PHASE|PHASE_END,2)
    Duel.RegisterEffect(e1,tp)
end
