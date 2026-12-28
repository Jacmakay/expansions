-- The Shade Monarch — Unleashed Madness (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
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
 if chk==0 then return s.can(e,tp,s.high) or (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.both,tp,LOCATION_HAND,0,1,nil,e,tp)) end
end

function s.can(e,tp,f)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil,e,tp)
end
function s.summon(e,tp,f)
 if not s.can(e,tp,f) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end

function s.pay(c)
 return c:IsMonster() and c:IsRace(RACE_FIEND) and c:IsAbleToGraveAsCost()
end
function s.high(c,e,tp)
 return c:IsRace(RACE_FIEND) and c:IsLevelAbove(8) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.both(c,e,tp)
 return s.pay(c) and s.high(c,e,tp)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local f=s.can(e,tp,s.high) and s.pay or s.both
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND,0,1,1,nil,e,tp)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.operation(e,tp)
 s.summon(e,tp,s.high)
end
