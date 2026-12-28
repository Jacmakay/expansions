-- Storm Sage Marxus (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_TOHAND)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.getback(tp)
 local g=Duel.GetMatchingGroup(function(c) return c:IsCode(190019601) and c:IsAbleToHand() end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) end
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_ONFIELD,1,nil) end
end

function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_ONFIELD,1,1,nil)
 if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 then
  Duel.BreakEffect()
  s.getback(tp)
 end
end

function s.st(c)
 return c:IsType(TYPE_SPELL|TYPE_TRAP)
end
