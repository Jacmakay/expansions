-- El Shaddoll Winda
-- Custom Rush Duel | 190019167
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_COUNT then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019167,slot))
 return e
end
function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,190019165,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_DARK))
    Duel.EnableGlobalFlag(GLOBALFLAG_SPSUMMON_COUNT)
    local ei=Effect.CreateEffect(c)
    ei:SetType(EFFECT_TYPE_SINGLE)
    ei:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    ei:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ei:SetRange(LOCATION_MZONE)
    ei:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
    c:RegisterEffect(packProtectionHint(ei))
    local eb=Effect.CreateEffect(c) eb:SetType(EFFECT_TYPE_SINGLE) eb:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
    eb:SetCountLimit(1) eb:SetValue(function(e,re,r,rp) return (r&REASON_BATTLE)~=0 end) c:RegisterEffect(packProtectionHint(eb))
    local es=Effect.CreateEffect(c) es:SetType(EFFECT_TYPE_FIELD) es:SetCode(EFFECT_SPSUMMON_COUNT_LIMIT)
    es:SetRange(LOCATION_MZONE) es:SetProperty(EFFECT_FLAG_PLAYER_TARGET) es:SetTargetRange(1,1) es:SetValue(1) c:RegisterEffect(es)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_DESTROY)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
    Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.df(c) return c:IsMonster() and c:IsFaceup() and c:IsLevelBelow(8) and c:IsDestructable() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.df,tp,0,LOCATION_MZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local g=Duel.SelectMatchingCard(tp,s.df,tp,0,LOCATION_MZONE,1,1,nil)
        if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
