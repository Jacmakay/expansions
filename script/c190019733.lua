-- Underworld Overlimit
-- Creation Pack 05 | TCG/OCG | custom
local s,id=GetID()
local SET_UNDERWORLD=0xa51
s.listed_series={SET_UNDERWORLD}
local TERROR={11110218,63086455,85698115}
s.listed_names={11110218,63086455,85698115,190019723,190019727,44508094}
function s.umon(c) return c:IsMonster() and c:IsSetCard(SET_UNDERWORLD) end
function s.utrap(c) return c:IsTrap() and c:IsSetCard(SET_UNDERWORLD) end
function s.terror(c) return c:IsTrap() and c:IsCode(table.unpack(TERROR)) end
function s.supporttrap(c) return s.utrap(c) or s.terror(c) end
function s.underworld(c) return c:IsSetCard(SET_UNDERWORLD) end
function s.voiuzem(c) return c:IsFaceup() and c:IsCode(190019723,190019727) end
function s.uset(c) return s.supporttrap(c) and c:IsSSetable() end
function s.setnow(c,tc,tp)
 if Duel.SSet(tp,tc)>0 then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
  e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  tc:RegisterEffect(e1)
 end
end
function s.summonable(c,e,tp) return s.umon(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.negate(c,re)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 re:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 re:RegisterEffect(e2)
end

function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_REMOVE|CATEGORY_ATKCHANGE|CATEGORY_DAMAGE)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end

function s.matfilter(c,e,tp)
 return c:IsFaceup() and s.umon(c) and c:IsReleasable() and Duel.GetLocationCountFromEx(tp,tp,c,TYPE_SYNCHRO)>0
end
function s.ssfilter(c,e,tp) return c:IsCode(190019727) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
 Duel.Release(Duel.SelectMatchingCard(tp,s.matfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD|LOCATION_GRAVE)
end
function s.chaincon(e,tp,eg,ep,ev,re,r,rp)
 return ep==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_TRAP)
end
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
 Duel.SetChainLimit(function(_,activating_player,responding_player) return responding_player==activating_player end)
end
function s.op(e,tp)
 if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.ssfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if not tc or Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)==0 then return end
 tc:CompleteProcedure()
 if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,3,nil)
  if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
 end
 local c=e:GetHandler()
 local at=Effect.CreateEffect(c) at:SetType(EFFECT_TYPE_FIELD) at:SetCode(EFFECT_UPDATE_ATTACK)
 at:SetTargetRange(LOCATION_MZONE,0) at:SetTarget(function(e,tc) return s.umon(tc) end) at:SetValue(2000)
 at:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(at,tp)
 local ch=Effect.CreateEffect(c) ch:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) ch:SetCode(EVENT_CHAINING)
 ch:SetCondition(s.chaincon) ch:SetOperation(s.chainop) ch:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(ch,tp)
 local dmg=Effect.CreateEffect(c) dmg:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) dmg:SetCode(EVENT_PHASE|PHASE_END)
 dmg:SetCountLimit(1) dmg:SetOperation(function(e,tp) Duel.Damage(tp,3000,REASON_EFFECT) end)
 dmg:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(dmg,tp)
end

