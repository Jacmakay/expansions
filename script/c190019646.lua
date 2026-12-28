local s,id=GetID()
function s.add(tp,f)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function s.f(c) return c:IsAbleToHand() and c:IsCode(190019017,190019019,190019028,190019388,190019647) end
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.operation(e,tp) s.add(tp,s.f) end
