-- Ultimecia
local s,id=GetID()
local U,B,J=190019201,89631139,190019200
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.rename(e,tp,other)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return false end
 local code=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))==0 and U or other
 Duel.Hint(HINT_CARD,0,code)
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(EFFECT_CHANGE_CODE)
 x:SetValue(code)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(x)
 return c:IsCode(code)
end

function s.light(c)
 return c:IsMonster() and c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_LIGHT)
end
function s.revive(c,e,tp)
 return c:IsMonster() and c:IsLevelBelow(8)
  and (s.light(c) or (c:IsRace(RACE_PSYCHIC) and c:IsAttribute(ATTRIBUTE_DARK)))
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.operation(e,tp)
 if not s.rename(e,tp,B) then return end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.light,tp,LOCATION_GRAVE,0,1,nil)
  and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,0,1,nil,e,tp)
  and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,s.revive,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
  Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
 end
end
