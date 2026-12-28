-- New Memory: What's This Bankai Thing
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.low(c)
 return c:IsMonster() and c:IsAbleToDeck()
end
function s.high(c,low,e,tp)
 return c:IsMonster() and c:GetLevel()>low:GetLevel()
  and c:GetRace()==low:GetRace() and c:GetAttribute()==low:GetAttribute()
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
function s.pair(c,e,tp)
 return s.low(c) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.high),tp,LOCATION_GRAVE,0,1,c,c,e,tp)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.pair),tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local low=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.pair),tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
 if not low then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local high=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.high),tp,LOCATION_GRAVE,0,1,1,low,low,e,tp):GetFirst()
 if not high then return end
 if Duel.SendtoDeck(low,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 Duel.BreakEffect()
 if high:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  Duel.SpecialSummon(high,0,tp,tp,false,false,POS_FACEUP_ATTACK)
 end
end
