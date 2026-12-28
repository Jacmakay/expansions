-- Blade of Finality
-- Custom EDOPro Rush Duel script; artwork ID 190019475
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_BATTLE then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019475,slot))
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

local function mill(n)
    return function(e,tp,eg,ep,ev,re,r,rp,chk)
        if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
        Duel.DiscardDeck(tp,n,REASON_COST)
    end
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

function s.initial_effect(c)
    s.listed_names={SOVEREIGN}
    activate(c,mill(2),s.tg,s.op)
    -- The equip limit is registered when this card equips.
    local a=Effect.CreateEffect(c)
    a:SetType(EFFECT_TYPE_EQUIP)
    a:SetCode(EFFECT_UPDATE_ATTACK)
    a:SetValue(1000)
    c:RegisterEffect(a)
    local b=a:Clone()
    b:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    b:SetValue(1)
    c:RegisterEffect(packProtectionHint(b))
    local t=Effect.CreateEffect(c)
    t:SetType(EFFECT_TYPE_FIELD)
    t:SetCode(EFFECT_CANNOT_ACTIVATE)
    t:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    t:SetRange(LOCATION_SZONE)
    t:SetTargetRange(0,1)
    t:SetCondition(function(e) return Duel.GetAttacker()==e:GetHandler():GetEquipTarget() and Duel.GetAttacker()~=nil and Duel.CheckEvent(EVENT_ATTACK_ANNOUNCE) end)
    t:SetValue(function(e,re,tp) return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsTrap() end)
    c:RegisterEffect(t)
end
local function eqfilter(c)
    return c:IsFaceup() and c:IsRace(RACE_GALAXY) and c:IsLevelAbove(10) and not c:GetEquipGroup():IsExists(function(eq) return eq:IsOriginalType(TYPE_UNION) or eq:IsHasEffect(EFFECT_UNION_STATUS) end,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(eqfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
end
function s.op(e,tp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
    local g=pick(tp,function(tc) return tc~=c and eqfilter(tc) end,LOCATION_MZONE,0,1,1)
    local tc=g:GetFirst()
    if not tc or tc==c then return end
    if not Duel.Equip(tp,c,tc,false) then return end
    local x=Effect.CreateEffect(c)
    x:SetType(EFFECT_TYPE_SINGLE)
    x:SetCode(EFFECT_EQUIP_LIMIT)
    x:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    x:SetLabelObject(tc)
    x:SetValue(function(e,c) return e:GetLabelObject()==c end)
    x:SetReset(RESET_EVENT|RESETS_STANDARD)
    c:RegisterEffect(x)
    local u=Effect.CreateEffect(c)
    u:SetType(EFFECT_TYPE_SINGLE)
    u:SetCode(EFFECT_UNION_STATUS)
    u:SetReset(RESET_EVENT|RESETS_STANDARD)
    c:RegisterEffect(u)
end
