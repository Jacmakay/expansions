local s,id=GetID()
function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_DRAGON|RACE_WINGEDBEAST) end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_MZONE)
 n:SetValue(76812113)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.mill)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.rec(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsType(TYPE_MAXIMUM) and c:IsAbleToHand() end
function s.zeph(c) return c:IsCode(190019512) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,1,nil) end end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
 Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(s.zeph,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
 local h=Duel.SelectMatchingCard(tp,s.zeph,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoHand(h,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,h)
 end end
end
