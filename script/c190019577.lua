-- Maiden of Endless Darkness
local s,id=GetID()
local U,B,J=190019201,89631139,190019200
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.rename(e,tp,other)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return false end
 local code=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))==0 and U or other
 Duel.Hint(HINT_CARD,0,code)
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(EFFECT_CHANGE_CODE)
 x:SetValue(code)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(x)
 return c:IsCode(code)
end

function s.operation(e,tp)
 if not s.rename(e,tp,J) then return end
 if Duel.IsExistingMatchingCard(Card.IsCanChangePosition,tp,0,LOCATION_MZONE,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
  local g=Duel.SelectMatchingCard(tp,Card.IsCanChangePosition,tp,0,LOCATION_MZONE,1,1,nil)
  Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
 end
 if Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(U,B) end,tp,LOCATION_MZONE,0,1,nil)
  and Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
  Duel.Draw(tp,1,REASON_EFFECT)
 end
end
