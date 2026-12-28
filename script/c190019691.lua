-- Cronimus The God of Time | Rush Duel
local s,id=GetID()
function s.initial_effect(c)

 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 sp:SetOperation(s.spop)
 c:RegisterEffect(sp)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.recycle(c)
 return c:IsAbleToDeckOrExtraAsCost() and (true)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,chk)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,3,nil)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.addable(tc)
 return (tc:IsCode(190019442,190019443,190019311)) and tc:IsAbleToHand()
end
function s.take(tp)
 if not Duel.IsExistingMatchingCard(s.addable,tp,LOCATION_GRAVE,0,1,nil) then return false end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.addable,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not tc or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,tc)
 return true
end

function s.operation(e,tp)
 local c=e:GetHandler()
 s.take(tp)
end
