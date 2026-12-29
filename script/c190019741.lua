-- Over Limit Remants of The Dragon Harbinger
local s,id=GetID()
local HYPERNOVA=30698243
s.listed_names={HYPERNOVA}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,function(mc) return mc:IsType(TYPE_EFFECT) end,2,4,s.linkcheck)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_IMMUNE_EFFECT)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetValue(s.immval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
 e3:SetCost(s.hcost)
 e3:SetTarget(s.htg)
 e3:SetOperation(s.hop)
 c:RegisterEffect(e3)
end
function s.linkcheck(g,lc,sumtype,tp) return g:IsExists(Card.IsType,1,nil,TYPE_SYNCHRO) end
function s.revivefilter(c,e,tp)
 return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON|RACE_WYRM|RACE_WARRIOR) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revivefilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revivefilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.immval(e,te)
 local mc=te:GetHandler()
 return te:IsActivated() and te:IsMonsterEffect() and mc and mc:IsMonster() and mc:GetAttack()<e:GetHandler():GetAttack()
end
function s.hfilter(c,e,tp)
 return c:IsCode(HYPERNOVA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,true,false)
end
function s.costfilter(c) return c:IsMonster() and c:IsAbleToRemoveAsCost() end
-- Exactly five different cards: one assigned Synchro, two remaining Tuners, two remaining non-Tuners.
function s.costcheck(g)
 if #g~=5 then return false end
 for sc in g:Iter() do
  if sc:IsType(TYPE_SYNCHRO) and g:FilterCount(Card.IsType,sc,TYPE_TUNER)==2 then return true end
 end
 return false
end
function s.hcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_GRAVE,0,nil)
 local lp=math.floor(Duel.GetLP(tp)/2)
 if chk==0 then return Duel.CheckLPCost(tp,lp) and aux.SelectUnselectGroup(g,e,tp,5,5,s.costcheck,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,5,5,s.costcheck,1,tp,HINTMSG_REMOVE)
 Duel.PayLPCost(tp,lp)
 Duel.Remove(sg,POS_FACEUP,REASON_COST)
end
function s.htg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.hfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.hop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.hfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if not tc then return end
 if Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,true,false,POS_FACEUP)>0 then
  tc:CompleteProcedure()
  -- Duel-long LP loss belongs to the activating player, not the card. No reset.
  local loss=Effect.CreateEffect(e:GetHandler())
  loss:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  loss:SetCode(EVENT_PHASE|PHASE_END)
  loss:SetCountLimit(1)
  loss:SetCondition(function(e) return Duel.IsTurnPlayer(e:GetLabel()) end)
  loss:SetLabel(tp)
  loss:SetOperation(function(e) local p=e:GetLabel() Duel.SetLP(p,math.max(0,Duel.GetLP(p)-1500)) end)
  Duel.RegisterEffect(loss,tp)
 end
end
