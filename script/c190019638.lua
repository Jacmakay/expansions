-- Unwritten Seraphim Ascension (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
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
 if chk==0 then return #s.pool(e,tp)>0 end
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.take(tp,filter)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not c or Duel.SendtoHand(c,nil,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_HAND) then return false end
 Duel.ConfirmCards(1-tp,c)
 return true
end
function s.mat(c,e)
 return c:IsMonster() and c:IsNotMaximumModeSide() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
function s.ritmat(c,rc,tp)
 return c:GetLevel()>0 and c:IsCanBeRitualMaterial(rc,tp)
end
function s.first(c,g,lv,tp)
 if not c:IsLocation(LOCATION_MZONE) or Duel.GetMZoneCount(tp,c)<1 then return false end
 Duel.SetSelectedCard(c)
 return g:CheckWithSumGreater(Card.GetLevel,lv)
end
function s.ritual(c,e,tp,g)
 if not c:IsType(TYPE_RITUAL) or not c:IsAttribute(ATTRIBUTE_DARK) or not c:IsRace(RACE_GALAXY|RACE_FIEND) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false,POS_FACEUP_ATTACK) then return false end
 local pool=g:Filter(s.ritmat,nil,c,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return pool:IsExists(s.first,1,nil,pool,c:GetLevel(),tp) end
 return pool:CheckWithSumGreater(Card.GetLevel,c:GetLevel())
end

function s.pool(e,tp)
 local g=Duel.GetMatchingGroup(s.mat,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_GRAVE,nil,e)
 return Duel.GetMatchingGroup(s.ritual,tp,LOCATION_EXTRA,0,nil,e,tp,g),g
end
function s.spell(c)
 return c:IsCode(94820406,12071500,160461026,160461025) and c:IsAbleToHand()
end
function s.operation(e,tp)
 local rg,g=s.pool(e,tp)
 if #rg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local rc=rg:Select(tp,1,1,nil):GetFirst()
  local pool=g:Filter(s.ritmat,nil,rc,tp)
  local first
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
   first=pool:FilterSelect(tp,s.first,1,1,nil,pool,rc:GetLevel(),tp):GetFirst()
   pool:RemoveCard(first)
   Duel.SetSelectedCard(first)
  end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
  local mg=pool:SelectWithSumGreater(tp,Card.GetLevel,rc:GetLevel())
  if first then mg:AddCard(first) end

 if not mg or #mg==0 then return end
 rc:SetMaterial(mg)
 local all=mg:AddMaximumCheck()
 if Duel.SendtoDeck(all,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=#all then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP_ATTACK)==0 then return end
 rc:CompleteProcedure()
 if Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  s.take(tp,s.spell)
 end
end
