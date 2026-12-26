-- Encounter: Teach Me Spirit Force!!
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.wind(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_PSYCHIC) end

function s.boss(c,e,tp)
 return c:IsCode(190019597) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP)
end
function s.pool(tp,rc)
 local loc=LOCATION_HAND|LOCATION_MZONE
 if Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and x:IsCode(160006013) end,tp,LOCATION_MZONE,0,1,nil) then loc=loc|LOCATION_GRAVE end
 return Duel.GetMatchingGroup(function(x)
  if not s.wind(x) or not x:HasLevel() or not x:IsCanBeRitualMaterial(rc) then return false end
  if x:IsLocation(LOCATION_GRAVE) then return x:IsAbleToDeck() end
  return x:IsAbleToGrave()
 end,tp,loc,0,nil)
end
function s.valid(g,e,tp)
 local sum=g:GetSum(Card.GetLevel)
 if sum<12 or Duel.GetMZoneCount(tp,g)<1 then return false end
 return not g:IsExists(function(x) return sum-x:GetLevel()>=12 and Duel.GetMZoneCount(tp,g-x)>0 end,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local rc=Duel.GetFirstMatchingCard(s.boss,tp,LOCATION_EXTRA,0,nil,e,tp)
  if not rc then return false end
  local g=s.pool(tp,rc)
  return #g>0 and aux.SelectUnselectGroup(g,e,tp,1,#g,s.valid,0)
 end
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=Duel.SelectMatchingCard(tp,s.boss,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if not rc then return end
 local g=s.pool(tp,rc)
 if #g==0 or not aux.SelectUnselectGroup(g,e,tp,1,#g,s.valid,0) then return end
 local m=aux.SelectUnselectGroup(g,e,tp,1,#g,s.valid,1,tp,HINTMSG_RELEASE)
 if not m or #m==0 then return end
 rc:SetMaterial(m)
 local gy=m:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
 local rest=m-gy
 local reason=REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL
 if #gy>0 and Duel.SendtoDeck(gy,nil,SEQ_DECKSHUFFLE,reason)~=#gy then return end
 if #rest>0 and Duel.SendtoGrave(rest,reason)~=#rest then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
