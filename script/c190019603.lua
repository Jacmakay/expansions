-- Gravity Sage Tatin (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_TOHAND)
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
 local g=Duel.GetMatchingGroup(function(c) return c:IsCode(190019604) and c:IsAbleToHand() end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) end
end

function s.temp(c,source,code,value,turns)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 ef:SetValue(value)
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns)
 c:RegisterEffect(ef)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end

function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 if #g==0 then return end
 for tc in aux.Next(g) do
  s.temp(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,-200*tc:GetLevel(),1)
 end
 Duel.BreakEffect()
 s.getback(tp)
end
