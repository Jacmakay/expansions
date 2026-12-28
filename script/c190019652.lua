local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.f(c,e,tp) return c:IsLevelBelow(10) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.f,tp,LOCATION_GRAVE,0,1,nil,e,tp) end end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local tc=Duel.SelectMatchingCard(tp,s.f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local a=Effect.CreateEffect(e:GetHandler()) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_MATCH_KILL) a:SetValue(1) a:SetReset(RESET_EVENT|RESETS_STANDARD) tc:RegisterEffect(a)
end
