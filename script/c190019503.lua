--Don's God Bringer Core
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToGraveAsCost() end
 Duel.SendtoGrave(c,REASON_COST)
end
function s.max(c) return c:IsType(TYPE_MAXIMUM) and c:IsAbleToHand() end
function s.don(c) return c:IsCode(190019502) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.max,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp)
 if not Duel.IsExistingMatchingCard(s.max,tp,LOCATION_GRAVE,0,1,nil) then return end
 local opt=0
 if Duel.IsExistingMatchingCard(s.don,tp,LOCATION_GRAVE,0,1,nil) then opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2)) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.max,tp,LOCATION_GRAVE,0,1,opt==0 and 2 or 1,nil)
 if opt==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local d=Duel.SelectMatchingCard(tp,s.don,tp,LOCATION_GRAVE,0,1,1,nil)
  if #d==0 then return end
  g:Merge(d)
 end
 Duel.SendtoHand(g,nil,REASON_EFFECT)
 Duel.ConfirmCards(1-tp,g)
end
