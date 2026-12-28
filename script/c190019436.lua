-- Rium X The Servant of Time / LIGHT Level 4 Warrior
-- [REQUIREMENT] Send top 3 own Deck to GY.
-- [EFFECT] Shuffle exactly 4 cards from opponent GY into Deck; add Level 4/8/11 Warrior from own GY.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCategory(CATEGORY_DECKDES|CATEGORY_TODECK|CATEGORY_TOHAND)
 e1:SetCost(s.cost)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.thfilter(c)
 return c:IsMonster() and c:IsRace(RACE_WARRIOR)
  and (c:IsLevel(4) or c:IsLevel(8) or c:IsLevel(11)) and c:IsAbleToHand()
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local dg=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_GRAVE,nil)
 if #dg<4 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local sg=dg:Select(tp,4,4,nil)
 if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)<4 then return end
 local filter=aux.NecroValleyFilter(s.thfilter)
 if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local th=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil)
 if Duel.SendtoHand(th,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,th) end
end
