-- Mikumari Servitor of Finality
-- Custom EDOPro Rush Duel script; artwork ID 190019474
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019474,slot))
 return e
end
local ENFORCER=190019213
local TERMINUS_BLADE=190019214
local FORTUNE=190019217
local FROST=190019469
local SOVEREIGN=190019471
local FINALITY_BLADE=190019475
local TERMINUS=190019499
local DAWN=190019199

local function activate(c,cost,tg,op,spell,hard)
    local e=Effect.CreateEffect(c)
    e:SetType(spell and EFFECT_TYPE_ACTIVATE or EFFECT_TYPE_IGNITION)
    if spell then e:SetCode(EVENT_FREE_CHAIN) else e:SetRange(LOCATION_MZONE) end
    if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) elseif not spell then e:SetCountLimit(1) end
    if cost then e:SetCost(cost) end
    if tg then e:SetTarget(tg) end
    e:SetOperation(op)
    c:RegisterEffect(e)
    return e
end

local function pick(tp,f,loc,opp,min,max,...)
    local g=Duel.GetMatchingGroup(f,tp,loc,opp,nil,...)
    if #g<min or #g==0 then return Group.CreateGroup() end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
    return g:Select(tp,min,math.min(max,#g),nil)
end
local function has(tp,f,loc,opp,n,...)
    return Duel.IsExistingMatchingCard(f,tp,loc,opp,n,nil,...)
end
local function face(c,code)
    return c:IsFaceup() and c:IsCode(code)
end
local function onfield(tp,code)
    return has(tp,face,LOCATION_MZONE,0,1,code)
end

local function recycle(f,n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        local function filter(c) return c:IsAbleToDeckAsCost() and f(c) end
        if chk==0 then return has(tp,filter,LOCATION_GRAVE,0,n) end
        Duel.SendtoDeck(pick(tp,filter,LOCATION_GRAVE,0,n,n),nil,SEQ_DECKSHUFFLE,REASON_COST)
    end
end
local function galaxy(c) return c:IsMonster() and c:IsRace(RACE_GALAXY) end
local function lv7(c) return c:IsMonster() and c:IsLevel(7) end

local function summonfilter(c,e,tp,code,pos)
    return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,pos)
end
local function cansummon(e,tp,code,loc,pos)
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and has(tp,summonfilter,loc,0,1,e,tp,code,pos or POS_FACEUP)
end
local function summon(e,tp,code,loc,pos)
    pos=pos or POS_FACEUP
    if not cansummon(e,tp,code,loc,pos) then return false end
    local g=pick(tp,summonfilter,loc,0,1,1,e,tp,code,pos)
    return Duel.SpecialSummon(g,0,tp,tp,false,false,pos)>0
end
local function selfsummon(c,check,pos)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_FIELD)
    e:SetCode(EFFECT_SPSUMMON_PROC)
    e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e:SetRange(LOCATION_HAND)
    if pos then e:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SPSUM_PARAM) e:SetTargetRange(pos,0) end
    e:SetCondition(function(e,c)
        if c==nil then return true end
        local tp=c:GetControler()
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and check(tp)
    end)
    c:RegisterEffect(e)
end
local function freenormal(c,check)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(EFFECT_SUMMON_PROC)
    e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
    e:SetCondition(function(e,c,minc)
        if c==nil then return true end
        local tp=c:GetControler()
        return minc==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (not check or check(tp))
    end)
    c:RegisterEffect(e)
end

local function destroy(tp,loc,n,optional)
    if not has(tp,Card.IsDestructable,0,loc,1) then return false end
    if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
    local g=pick(tp,Card.IsDestructable,0,loc,1,n or 1)
    return #g>0 and Duel.Destroy(g,REASON_EFFECT)>0
end
local function shuffleopp(tp)
    local g=pick(tp,Card.IsAbleToDeck,0,LOCATION_ONFIELD,1,1)
    return #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
end
local function bounceopp(tp,optional)
    if not has(tp,Card.IsAbleToHand,0,LOCATION_ONFIELD,1) then return false end
    if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
    return Duel.SendtoHand(pick(tp,Card.IsAbleToHand,0,LOCATION_ONFIELD,1,1),nil,REASON_EFFECT)>0
end
local function oppsend(tp)
    local g=pick(1-tp,Card.IsAbleToGrave,LOCATION_ONFIELD,0,1,1)
    return #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0
end

local function single(c,code,value)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e:SetRange(LOCATION_MZONE)
    e:SetCode(code)
    e:SetValue(value)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function opponent_effect(e,re,rp)
    return rp~=e:GetHandlerPlayer()
end
local function temp(c,code,val,reset,owner)
    local e=Effect.CreateEffect(owner or c)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(code)
    if val~=nil then e:SetValue(val) end
    e:SetReset(RESET_EVENT|RESETS_STANDARD|reset)
    c:RegisterEffect(packProtectionHint(e))
    return e
end
local function battleboost(c,n)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
    e:SetCode(EVENT_BATTLE_DESTROYING)
    e:SetCondition(function(e) return e:GetHandler():IsRelateToBattle() and e:GetHandler():IsFaceup() end)
    e:SetOperation(function(e) temp(e:GetHandler(),EFFECT_UPDATE_ATTACK,n,RESET_PHASE|PHASE_END) end)
    c:RegisterEffect(e)
end

-- Finality's five effects; reusable by Mikumari without paying the boss cost.
local function gysp(c,e,tp) return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
local function possible(e,tp,n)
    if n==1 then return has(tp,Card.IsFaceup,0,LOCATION_MZONE,1)
    elseif n==2 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and has(tp,gysp,LOCATION_GRAVE,0,1,e,tp)
    elseif n==3 then return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>=3
    elseif n==4 then return has(tp,Card.IsAbleToDeck,0,LOCATION_ONFIELD,1)
    elseif n==5 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
    return false
end
local function apply(e,tp,n)
    if n==1 then
        local g=pick(tp,Card.IsFaceup,0,LOCATION_MZONE,1,2)
        local codes={}
        for tc in aux.Next(g) do
            codes[tc:GetOriginalCode()]=true
            for _,code in ipairs({EFFECT_CANNOT_ATTACK,EFFECT_CANNOT_CHANGE_POSITION,EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM,EFFECT_CANNOT_BE_FUSION_MATERIAL,EFFECT_UNRELEASABLE_EFFECT,EFFECT_CANNOT_CHANGE_POS_E}) do
                local x=Effect.CreateEffect(e:GetHandler())
                x:SetType(EFFECT_TYPE_SINGLE)
                x:SetCode(code)
                x:SetValue(1)
                x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1)
                tc:RegisterEffect(packProtectionHint(x))
            end
            local m=Effect.CreateEffect(e:GetHandler())
            m:SetType(EFFECT_TYPE_SINGLE)
            m:SetCode(EFFECT_CANNOT_BE_MATERIAL)
            m:SetValue(aux.cannotmatfilter(SUMMON_TYPE_FUSION,SUMMON_TYPE_RITUAL))
            m:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1)
            tc:RegisterEffect(m)
        end
        if #g>0 then
            local x=Effect.CreateEffect(e:GetHandler())
            x:SetType(EFFECT_TYPE_FIELD)
            x:SetCode(EFFECT_CANNOT_ACTIVATE)
            x:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            x:SetTargetRange(0,1)
            x:SetValue(function(_,re) return re:IsMonsterEffect() and codes[re:GetHandler():GetOriginalCode()]==true end)
            x:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1)
            Duel.RegisterEffect(x,tp)
        end
    elseif n==2 then
        local g=pick(tp,gysp,LOCATION_GRAVE,0,1,1,e,tp)
        if #g>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    elseif n==3 then
        if Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)<3 then return end
        local g=Duel.GetDecktopGroup(1-tp,3)
        Duel.ConfirmCards(tp,g)
        Duel.SortDecktop(tp,1-tp,3)
    elseif n==4 then shuffleopp(tp)
    elseif n==5 then
        -- The core's CreateToken API instantiates a REAL non-Token card ID.
        -- No Token monster is summoned.
        if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
        local code=Duel.AnnounceCard(tp,TYPE_MONSTER,OPCODE_ISTYPE,TYPE_TOKEN,OPCODE_ISTYPE,OPCODE_NOT,OPCODE_AND)
        if not code or code==0 then return end
        local tc=Duel.CreateToken(tp,code)
        if not tc or not tc:IsMonster() or tc:IsType(TYPE_TOKEN) then return end
        if Duel.SendtoHand(tc,tp,REASON_EFFECT)==0 then return end
        if tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) end
        if not tc:IsLocation(LOCATION_HAND|LOCATION_EXTRA) then return end
        if tc:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,tc)<=0 then return end
        if tc:IsCanBeSpecialSummoned(e,0,tp,true,true,POS_FACEUP) then Duel.SpecialSummon(tc,0,tp,tp,true,true,POS_FACEUP) end
    end
end
local function anychoice(e,tp)
    for i=1,5 do if possible(e,tp,i) then return true end end
    return false
end
local function chooseeffects(e,tp,limit)
    local chosen={}
    for step=1,limit do
        local opts,indices={},{}
        for i=1,5 do
            if not chosen[i] and possible(e,tp,i) then
                opts[#opts+1]=aux.Stringid(SOVEREIGN,i-1)
                indices[#indices+1]=i
            end
        end
        if #opts==0 then break end
        if step>1 and not Duel.SelectYesNo(tp,aux.Stringid(SOVEREIGN,5)) then break end
        local i=indices[Duel.SelectOption(tp,table.unpack(opts))+1]
        chosen[i]=true
    end
    for i=1,5 do if chosen[i] then apply(e,tp,i) end end
end

function s.initial_effect(c)
    s.listed_names={SOVEREIGN}
    selfsummon(c,function(tp) return has(tp,function(c) return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsMonster() and c:IsAttribute(ATTRIBUTE_DIVINE) and c:IsRace(RACE_GALAXY) end,LOCATION_GRAVE|LOCATION_MZONE,0,1) end,POS_FACEUP_ATTACK)
    local x=single(c,EFFECT_INDESTRUCTABLE_EFFECT,opponent_effect)
    x:SetCondition(function(e) return has(e:GetHandlerPlayer(),function(c) return c:IsFaceup() and c:IsLevel(12) and c:IsAttribute(ATTRIBUTE_DIVINE) and c:IsRace(RACE_GALAXY) end,LOCATION_MZONE,0,1) end)
    activate(c,recycle(galaxy,2),s.tg,s.op)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    local a=onfield(tp,SOVEREIGN) and anychoice(e,tp)
    if chk==0 then return a or cansummon(e,tp,SOVEREIGN,LOCATION_HAND|LOCATION_GRAVE) end
    e:SetLabel(onfield(tp,SOVEREIGN) and 1 or 0)
end
function s.op(e,tp)
    local a=cansummon(e,tp,SOVEREIGN,LOCATION_HAND|LOCATION_GRAVE)
    local b=e:GetLabel()==1 and anychoice(e,tp)
    if b and (not a or Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))==1) then chooseeffects(e,tp,1)
    elseif a then summon(e,tp,SOVEREIGN,LOCATION_HAND|LOCATION_GRAVE) end
end
