-- Aizen — Reformed Agent of Terminus
-- Custom Rush Duel | 190019156
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019156,slot))
 return e
end
function s.initial_effect(c)
    local ei=Effect.CreateEffect(c)
    ei:SetType(EFFECT_TYPE_SINGLE)
    ei:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    ei:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ei:SetRange(LOCATION_MZONE)
    ei:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() and re and re:IsActiveType(TYPE_MONSTER) end)
    c:RegisterEffect(packProtectionHint(ei))
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_CONTROL)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cf(c) return (c:IsSpell()) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tf(c) return c:IsFaceup() and c:IsControlerCanBeChanged() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.tf,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
    local tc=Duel.SelectMatchingCard(tp,s.tf,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
    if tc and Duel.GetControl(tc,tp,PHASE_END,1)>0 then
        local ec=Effect.CreateEffect(e:GetHandler())
        ec:SetType(EFFECT_TYPE_SINGLE) ec:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
        ec:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) tc:RegisterEffect(ec)
    end
end
