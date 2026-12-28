-- Encounter: Retrieve What Is Mine
local s,id=GetID()
local GAUNTLET=190019844
local VERGIL=190019180
local BLADE=190019214
s.listed_names={GAUNTLET,VERGIL,BLADE}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK|CATEGORY_DRAW)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.addfilter(c) return c:IsCode(GAUNTLET) and c:IsAbleToHand() end
function s.spfilter(c,e,tp,code)
 return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.oppfilter(c) return c:IsAbleToDeck() or c:IsAbleToExtra() end
function s.options(e,tp)
 local a=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.addfilter),tp,LOCATION_GRAVE,0,1,nil)
 local b=Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp,VERGIL)
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp,BLADE)
 local d=Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.oppfilter),tp,0,LOCATION_GRAVE,1,nil)
 return {a,b,d}
end
function s.costvalid(sg,e,tp)
 local t=s.options(e,tp)
 if t[1] or t[2] or t[3] or sg:IsExists(Card.IsCode,1,nil,GAUNTLET) then return true end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return false end
 local function available(code)
  return sg:IsExists(Card.IsCode,1,nil,code) or Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp,code)
 end
 return available(VERGIL) and available(BLADE)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,nil)
 local function ok(sg) return s.costvalid(sg,e,tp) end
 if chk==0 then return #g>=2 and aux.SelectUnselectGroup(g,e,tp,2,2,ok,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,ok,1,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(sg,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.cost(e,tp,eg,ep,ev,re,r,rp,0) end
end
function s.operation(e,tp)
 local t=s.options(e,tp)
 local labels,keys={},{}
 for i=1,3 do if t[i] then labels[#labels+1]=aux.Stringid(id,i-1); keys[#keys+1]=i end end
 if #keys==0 then return end
 local op=#keys==1 and keys[1] or keys[Duel.SelectOption(tp,table.unpack(labels))+1]
 if op==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.addfilter),tp,LOCATION_GRAVE,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
 elseif op==2 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,VERGIL)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  g:Merge(Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,BLADE))
  if #g==2 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 elseif op==3 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.oppfilter),tp,0,LOCATION_GRAVE,1,3,nil)
  if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
 end
end
