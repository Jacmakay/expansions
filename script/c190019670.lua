local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_BATTLE then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019670,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_INDESTRUCTABLE_BATTLE) a:SetValue(1) c:RegisterEffect(packProtectionHint(a))
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) a:SetValue(s.protect) c:RegisterEffect(packProtectionHint(a))
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_ATTACK_ALL) a:SetValue(1) c:RegisterEffect(a)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
function s.cf(c) return c:IsRace(RACE_MACHINE) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.protect(e,re,rp) return rp~=e:GetHandlerPlayer() and re:IsActiveType(TYPE_MONSTER) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) end end
function s.op(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY) Duel.Destroy(Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,3,nil),REASON_EFFECT) end
