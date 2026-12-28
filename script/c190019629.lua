-- Xtrella Access Key (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.pick,tp,LOCATION_GRAVE,0,1,nil) end
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.take(tp,filter)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not c or Duel.SendtoHand(c,nil,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,c)
 return true
end

function s.pick(c)
 return c:IsCode(190019625,190019628) and c:IsAbleToHand()
end
function s.operation(e,tp)
 s.take(tp,s.pick)
end
