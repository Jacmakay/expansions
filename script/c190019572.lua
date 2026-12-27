-- Blade Master: Eclipse Shogun!!
local s,id=GetID()
function s.protect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
 e:SetDescription(aux.Stringid(id,1))
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e:SetValue(1)
 c:RegisterEffect(e)
 -- Replacement only applies to effect-driven returns, never costs.
 local f=Effect.CreateEffect(c)
 f:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 f:SetCode(EFFECT_SEND_REPLACE)
 f:SetTarget(s.block)
 c:RegisterEffect(f)
end
function s.block(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then
  return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and not c:IsDisabled()
   and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST)
   and (c:GetDestination()&(LOCATION_DECK|LOCATION_HAND|LOCATION_EXTRA))~=0
 end
 return true
end
function s.costfilter(c)
 return c:IsAbleToDeckAsCost() and c:IsMonster() and c:IsRace(RACE_WARRIOR|RACE_WYRM)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.destfilter,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(s.destfilter,tp,0,LOCATION_ONFIELD,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 g=g:Select(tp,1,math.min(2,#g),nil)
 local n=Duel.Destroy(g,REASON_EFFECT)
 local c=e:GetHandler()
 if n>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetCode(EFFECT_UPDATE_ATTACK)
  a:SetValue(n*1000)
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(a)
 end
end
function s.destfilter(c) return true end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019580,function(x) return x:IsRace(RACE_WYRM) and x:IsLevelAbove(9) end)
 s.protect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCondition(function(e,tp)
  return Duel.GetTurnPlayer()==tp and Duel.IsMainPhase() and e:GetHandler():GetFlagEffect(id)>0
 end)
 local t=Effect.CreateEffect(c)
 t:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 t:SetCode(EVENT_SPSUMMON_SUCCESS)
 t:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 t:SetOperation(function(e,tp)
  local x=e:GetHandler()
  if Duel.GetTurnPlayer()==tp and Duel.IsMainPhase() and x:IsSummonType(SUMMON_TYPE_FUSION) then
   x:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|Duel.GetCurrentPhase(),0,1)
  end
 end)
 c:RegisterEffect(t)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
