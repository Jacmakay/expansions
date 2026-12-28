local s,id=GetID()
local DAWN=190019199
local DAWN_ALT=190019999
local TERMINUS_DAWN=190019849
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.filter(c) return c:IsMonster() and c:GetLevel()==0 and c:IsAbleToHand() end
function s.st(c) return c:IsSpellTrap() and c:IsDestructable() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 local c=g:GetFirst()
 if c:IsCode(DAWN,DAWN_ALT,TERMINUS_DAWN) or c:GetOriginalCode()==DAWN_ALT then
  if Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
   Duel.BreakEffect()
   Duel.Destroy(Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_ONFIELD,1,1,nil),REASON_EFFECT)
  end
 end
 if Duel.IsExistingMatchingCard(Card.IsFacedown,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  local h=Duel.SelectMatchingCard(tp,Card.IsFacedown,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
  Duel.ConfirmCards(tp,h)
 end
end
