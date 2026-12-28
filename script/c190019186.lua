-- Vergil: Sin Devil Trigger
-- Custom Rush Duel | 190019186
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019186,slot))
 return e
end
function s.initial_effect(c)
    c:EnableReviveLimit()
    -- Doppelgänger's on-field name becomes Vergil; its original code still qualifies for its named material.
    Fusion.AddProcMix(c,false,true,190019180,function(c) return c:IsCode(190019184) or c:GetOriginalCode()==190019184 end)
    local ei=Effect.CreateEffect(c)
    ei:SetType(EFFECT_TYPE_SINGLE)
    ei:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    ei:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ei:SetRange(LOCATION_MZONE)
    ei:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
    c:RegisterEffect(packProtectionHint(ei))
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_TOGRAVE|CATEGORY_ATKCHANGE)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cf(c) return (c:IsRace(RACE_WARRIOR) and c:IsMonster()) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.atk(c,owner,n,final,lasting)
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
    local e=Effect.CreateEffect(owner)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(final and EFFECT_SET_ATTACK_FINAL or EFFECT_UPDATE_ATTACK)
    e:SetValue(n)
    e:SetReset(RESET_EVENT|RESETS_STANDARD|(lasting and 0 or RESET_PHASE|PHASE_END))
    c:RegisterEffect(packProtectionHint(e))
end
function s.gf(c) return c:IsFaceup() and c:IsAbleToGrave() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.gf,tp,0,LOCATION_MZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_MZONE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.gf,tp,0,LOCATION_MZONE,1,2,nil)
    if #g==0 or Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    s.atk(c,c,1000,false,false)
    local ec=Effect.CreateEffect(c) ec:SetType(EFFECT_TYPE_SINGLE) ec:SetCode(EFFECT_EXTRA_ATTACK) ec:SetValue(1) ec:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(ec)
end
