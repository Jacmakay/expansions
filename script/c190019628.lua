-- Dominus Purge (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TODECK|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_TO_HAND)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
end

function s.added(c,opp)
 return c:IsControler(opp) and c:IsPreviousLocation(LOCATION_GRAVE|LOCATION_DECK)
  and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_DRAW)
end
function s.condition(e,tp,eg)
 return eg:IsExists(s.added,1,nil,1-tp)
end
function s.trap(c)
 return c:IsType(TYPE_TRAP)
end
function s.operation(e,tp)
 local hand=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #hand==0 then return end
 local pick=hand:RandomSelect(tp,1)
 if Duel.SendtoDeck(pick,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 if Duel.IsExistingMatchingCard(s.trap,tp,LOCATION_GRAVE,0,1,nil)
  and Duel.IsExistingMatchingCard(Card.IsNotMaximumModeSide,tp,0,LOCATION_ONFIELD,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,Card.IsNotMaximumModeSide,tp,0,LOCATION_ONFIELD,1,1,nil)
  Duel.Destroy(g:AddMaximumCheck(),REASON_EFFECT)
 end
end
