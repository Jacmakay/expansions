local s,id=GetID()
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_DECREASE_TRIBUTE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_UNCOPYABLE)
 n:SetRange(LOCATION_HAND)
 n:SetValue(1)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
if chk==0 then return e:GetHandler():IsStatus(STATUS_SUMMON_TURN+STATUS_SPSUMMON_TURN) and Duel.IsPlayerCanDiscardDeckAsCost(tp,2) and Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.rev,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.rev(c,e,tp) return ((c:IsRace(RACE_GALAXY) and c:IsLevel(4)) or (c:IsRace(RACE_DRAGON) and c:IsLevel(7,8))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
