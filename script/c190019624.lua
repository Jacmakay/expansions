-- Encounter: A Husband’s Duty (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND|CATEGORY_TODECK)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp,s.ori) or s.can(e,tp,s.galaxy) or Duel.IsExistingMatchingCard(s.back,tp,0,LOCATION_ONFIELD,1,nil) end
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

function s.take(tp,filter)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not c or Duel.SendtoHand(c,nil,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,c)
 return true
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_HAND,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_HAND,0,1,1,c)
 Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_COST)
end
function s.ori(c,e,tp)
 return c:IsCode(190019601) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.galaxy(c,e,tp)
 return c:IsRace(RACE_GALAXY) and (c:GetAttack()==900 or c:GetDefense()==2600)
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.magic(c)
 return c:IsCode(190019604) and c:IsAbleToHand()
end
function s.back(c)
 return c:IsNotMaximumModeSide() and c:IsAbleToDeck()
end
function s.operation(e,tp)
 local a,b=s.can(e,tp,s.ori),s.can(e,tp,s.galaxy)
 local d=Duel.IsExistingMatchingCard(s.back,tp,0,LOCATION_ONFIELD,1,nil)
 if not (a or b or d) then return end
 local op=Duel.SelectEffect(tp,{a,aux.Stringid(id,0)},{b,aux.Stringid(id,1)},{d,aux.Stringid(id,2)})
 if op==1 then
  if s.summon(e,tp,s.ori) and Duel.IsExistingMatchingCard(s.magic,tp,LOCATION_GRAVE,0,1,nil)
   and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
   Duel.BreakEffect()
   s.take(tp,s.magic)
  end
 elseif op==2 then
  s.summon(e,tp,s.galaxy)
 elseif op==3 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local g=Duel.SelectMatchingCard(tp,s.back,tp,0,LOCATION_ONFIELD,1,2,nil)
  Duel.SendtoDeck(g:AddMaximumCheck(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end
