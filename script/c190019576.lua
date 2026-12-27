-- Blue-Eyes Bright Dragoon
local s,id=GetID()
local U,B,J=190019201,89631139,190019200
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,B,U)
 Fusion.AddContactProc(c,s.pool,s.payment)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.recycle(c)
 return c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=3
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,n,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,n,n,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.pool(tp)
 return Duel.GetMatchingGroup(function(c)
  return c:IsFaceup() and c:IsMonster() and c:IsAbleToDeckAsCost()
 end,tp,LOCATION_MZONE,0,nil)
end
function s.payment(g)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local n=Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,B) and 2 or 1
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,n,nil)
 if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 or not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 Duel.BreakEffect()
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(EFFECT_UPDATE_ATTACK)
 x:SetValue(500)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
 c:RegisterEffect(x)
 local y=x:Clone()
 y:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 y:SetProperty(EFFECT_FLAG_CLIENT_HINT)
 y:SetDescription(aux.Stringid(id,1))
 y:SetValue(1)
 c:RegisterEffect(y)
end
