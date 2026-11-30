-- Encounter: Ryu Force, Huh? I Like That Word.
-- Custom Rush Duel / EDOPro | ID 190019485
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

local YHWACH=190019155
local BLADE=190019158
s.listed_names={YHWACH,BLADE}
local function fusionritual(c) return c:IsFaceup() and c:IsType(TYPE_FUSION|TYPE_RITUAL) end
local function recent(c,tp)
    return c:IsFaceup() and c:IsControler(1-tp) and c:GetFlagEffectLabel(id)==Duel.GetTurnCount()-1
        and c:IsAbleToDeck() and (c:IsSummonType(SUMMON_TYPE_FUSION) or c:IsSummonType(SUMMON_TYPE_RITUAL))
end
-- Monitor actual successful Fusion/Ritual summons, not merely monster type.
function s.record(e,tp,eg,ep,ev,re,r,rp)
    for tc in aux.Next(eg) do
        if tc:IsSummonType(SUMMON_TYPE_FUSION) or tc:IsSummonType(SUMMON_TYPE_RITUAL) then
            tc:ResetFlagEffect(id)
            tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,Duel.GetTurnCount())
        end
    end
end
function s.initial_effect(c)
    aux.GlobalCheck(s,function()
        local ge=Effect.GlobalEffect()
        ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge:SetCode(EVENT_SPSUMMON_SUCCESS)
        ge:SetOperation(s.record)
        Duel.RegisterEffect(ge,0)
    end)
    activate(c,EFFECT_TYPE_ACTIVATE,CATEGORY_DISABLE|CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON|CATEGORY_DRAW,recycle(monster,2),s.tg,s.op,EFFECT_COUNT_CODE_OATH)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return has(tp,fusionritual,0,MZ,1) or has(tp,recent,0,MZ,1,tp) end
end
function s.op(e,tp)
    local c=e:GetHandler()
    local fg=Duel.GetMatchingGroup(fusionritual,tp,0,MZ,nil)
    for tc in aux.Next(fg) do
        -- Disable continuous monster effects first; core may also suppress on-field activated effects.
        temp(tc,c,EFFECT_DISABLE,1,1)
    end
    Duel.AdjustInstantly(c)
    local rg=Duel.GetMatchingGroup(recent,tp,0,MZ,nil,tp)
    local saved={}
    for tc in aux.Next(rg) do saved[tc]=tc:GetMaterial():Clone() end
    local mats=Group.CreateGroup()
    if #rg>0 then
        Duel.BreakEffect()
        Duel.SendtoDeck(rg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
        for tc in aux.Next(rg) do
            if tc:IsLocation(LOCATION_DECK|EX) then mats:Merge(saved[tc]) end
        end
    end
    mats=mats:Filter(aux.NecroValleyFilter(function(tc)
        return tc:IsLocation(GY) and tc:IsControler(1-tp) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK,1-tp)
    end),nil)
    while #mats>0 and Duel.GetLocationCount(1-tp,MZ)>0 do
        Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
        local tc=mats:Select(1-tp,1,1,nil):GetFirst()
        mats:RemoveCard(tc)
        if Duel.SpecialSummonStep(tc,0,tp,1-tp,false,false,POS_FACEUP_ATTACK) then
            temp(tc,c,EFFECT_SET_ATTACK_FINAL,0,1)
        end
    end
    Duel.SpecialSummonComplete()
    if onfield(tp,YHWACH,BLADE) and Duel.IsPlayerCanDraw(tp,1) then
        Duel.BreakEffect()
        if yes(tp,1) then Duel.Draw(tp,1,REASON_EFFECT) end
    end
end
