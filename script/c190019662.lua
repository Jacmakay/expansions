-- Toon Gear 5 Tachyon Dragon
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
 e:SetDescription(aux.Stringid(190019662,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,s.toon,s.toon)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 a:SetRange(LOCATION_MZONE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 a:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(a))
 local b=a:Clone()
 b:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
 b:SetValue(function(e,re,r,rp) return (r&REASON_BATTLE)~=0 and 1 or 0 end)
 c:RegisterEffect(packProtectionHint(b))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1)
 e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.toon(c) return c:IsMonster() and c:IsType(TYPE_TOON) end
function s.cf(c) return s.toon(c) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_ADD_TYPE) a:SetValue(TYPE_TOON)
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
  tc:RegisterEffect(a)
  local b=a:Clone()
  b:SetCode(EFFECT_UPDATE_ATTACK) b:SetValue(-2000)
  tc:RegisterEffect(b)
 end
end
