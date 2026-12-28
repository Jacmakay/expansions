-- Quandrafinales — Monarch of Supreme Shadows (Rush Duel)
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
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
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
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.origin(c,tp)
 return c:IsFaceup() and c:IsCode(190019636,190019642) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.origin,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.spop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.origin,tp,LOCATION_MZONE,0,1,1,nil,tp)
 Duel.SendtoGrave(g,REASON_COST)
end

function s.take(tp,filter)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not c or Duel.SendtoHand(c,nil,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,c)
 return true
end

function s.revive(c,e,tp)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_FIEND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spell(c)
 return c:IsCode(94820406,160461026,190019332) and c:IsAbleToHand()
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.revive,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
 if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
  and Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  s.take(tp,s.spell)
 end
end
