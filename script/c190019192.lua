-- U-T-S Santari - Harbinger of the Final Cosmos
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_CANNOT_TO_DECK then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019192,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,190019216,s.material)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_CANNOT_TO_DECK)
 e2:SetValue(function(e,tc,rp,r,re) return (r&REASON_EFFECT)~=0 and rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(e2))
end
s.listed_names={190019216}

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(packProtectionHint(e))
end

function s.material(c,fc,sub,mg,sg,contact,sumtype,tp)
 return c:IsLevel(1) or c:IsLevel(9)
end
function s.galaxy(c)
 return c:IsRace(RACE_GALAXY) and c:IsAbleToDeckAsCost()
end
function s.dark(c)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToDeckAsCost()
end
function s.valid(g)
 return #g==3 and g:IsExists(function(c,g) return s.dark(c) and g:FilterCount(s.galaxy,c)==2 end,1,nil,g)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(function(c) return s.galaxy(c) or s.dark(c) end,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,3,3,s.valid,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,s.valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.spfilter(c,e,tp)
 return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp):GetFirst()
 if not sc or Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)==0 then return end
 local high=sc:IsLevelAbove(9)
 if Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
  Duel.Destroy(g,REASON_EFFECT)
 end
 local c=e:GetHandler()
 if high and c:IsRelateToEffect(e) and c:IsFaceup() then s.apply(c,c,EFFECT_EXTRA_ATTACK_MONSTER,1) end
end
