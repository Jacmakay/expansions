-- Amelia, the God Bringer
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.toon(c) return c:IsType(TYPE_TOON) and c:IsMonster() and c:IsAbleToHand() end
function s.spell(c) return c:IsCode(190019661) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.toon,tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp)
 if not Duel.IsExistingMatchingCard(s.toon,tp,LOCATION_GRAVE,0,1,nil) or not Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.toon,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 g:Merge(Duel.SelectMatchingCard(tp,s.spell,tp,LOCATION_GRAVE,0,1,1,nil))
 Duel.SendtoHand(g,nil,REASON_EFFECT)
 local h=g:Filter(Card.IsLocation,nil,LOCATION_HAND)
 if #h>0 then Duel.ConfirmCards(1-tp,h) end
end
