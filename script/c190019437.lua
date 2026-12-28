-- Reino X The Servant of Time / WATER Level 4 Warrior
-- [REQUIREMENT] Opponent has at least 4 cards in GY.
-- [EFFECT] Revive any Level 4 in Attack; if Warrior, bounce 1 opposing S/T.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.condition(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_GRAVE)>=4 end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsLevel(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.bouncefilter(c) return c:IsAbleToHand() end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 local tc=sg:GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK)==0 then return end
 if not tc:IsRace(RACE_WARRIOR) then return end
 if not Duel.IsExistingMatchingCard(s.bouncefilter,tp,0,LOCATION_SZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local b=Duel.SelectMatchingCard(tp,s.bouncefilter,tp,0,LOCATION_SZONE,1,1,nil)
 Duel.SendtoHand(b,nil,REASON_EFFECT)
end
