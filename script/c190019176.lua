-- Six Eyes - Perfect Perception
local s,id=GetID()
s.listed_names={190019172}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_TOGRAVE|CATEGORY_DESTROY)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCondition(s.condition)
 e1:SetCost(s.cost)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
end
function s.gojofilter(c)
 return c:IsFaceup() and c:IsCode(190019172)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return Duel.IsExistingMatchingCard(s.gojofilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.costfilter(c)
 return c:IsSpell() and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,2,2,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.thfilter(c)
 return c:IsSpell() and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 -- The requirement returns two Spells to the Deck before resolution.
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<3 then return end
 local g=Duel.GetDecktopGroup(tp,3)
 if #g~=3 then return end
 Duel.ConfirmCards(tp,g)
 Duel.DisableShuffleCheck()
 local sg=g:Filter(s.thfilter,nil)
 if #sg>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local hg=sg:Select(tp,0,1,nil)
  local tc=hg:GetFirst()
  if tc then
   Duel.SendtoHand(tc,nil,REASON_EFFECT)
   if tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) end
   g:RemoveCard(tc)
  end
 end
 Duel.DisableShuffleCheck()
 if Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
 -- Looking at a Set Spell/Trap is optional, and does not target.
 if not Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_SZONE,1,nil) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local dg=Duel.SelectMatchingCard(tp,Card.IsFacedown,tp,0,LOCATION_SZONE,0,1,nil)
 local dc=dg:GetFirst()
 if not dc then return end
 Duel.ConfirmCards(tp,dc)
 -- str1 in the CDB: Destroy the card you looked at?
 if Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Destroy(dc,REASON_EFFECT)
 end
end
