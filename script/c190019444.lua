-- Time's Absolute Reversal / Normal Spell
-- [REQUIREMENT] Shuffle 3 Warrior monsters from your GY to Deck.
-- [EFFECT] Revive 1 Warrior from GY; if 'The Harbinger of Time', bounce
-- 1 opponent face-up monster.
-- ASSUMPTION: 'The Harbinger of Time' refers to Harbinger of Time Veda (190019220).
local s,id=GetID()
local THE_HARBINGER_OF_TIME=190019220
s.listed_names={THE_HARBINGER_OF_TIME}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
 e1:SetCost(s.cost)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.reqfilter(c) return c:IsMonster() and c:IsRace(RACE_WARRIOR) and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.reqfilter,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.reqfilter),tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsRace(RACE_WARRIOR)
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
function s.bounce(c) return c:IsFaceup() and c:IsMonster() and c:IsAbleToHand() end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local filter=aux.NecroValleyFilter(s.spfilter)
 if not Duel.IsExistingMatchingCard(filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 local tc=sg:GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK)==0 then return end
 if not tc:IsCode(THE_HARBINGER_OF_TIME) then return end
 if not Duel.IsExistingMatchingCard(s.bounce,tp,0,LOCATION_MZONE,1,nil) then return end
 if not Duel.SelectEffectYesNo(tp,e:GetHandler()) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local bg=Duel.SelectMatchingCard(tp,s.bounce,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SendtoHand(bg,nil,REASON_EFFECT)
end
