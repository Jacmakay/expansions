-- Underworld Retribution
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
 e1:SetCode(EVENT_CHAINING)
 e1:SetCategory(CATEGORY_NEGATE|CATEGORY_REMOVE)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.con)
 e1:SetCost(s.cost)
 e1:SetTarget(s.negtg)
 e1:SetOperation(s.negop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.gycon)
 e2:SetTarget(s.gytg)
 e2:SetOperation(s.gyop)
 c:RegisterEffect(e2)
 local eh=Effect.CreateEffect(c)
 eh:SetType(EFFECT_TYPE_SINGLE)
 eh:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 eh:SetCondition(s.handcon)
 c:RegisterEffect(eh)
end

function s.hasvoi(tp) return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(190019723) and not c:IsDisabled() end,tp,LOCATION_MZONE,0,1,nil) end
function s.relfilter(c) return c:IsMonster() and c:IsReleasable() end
function s.paytrap(e,tp,chk,filter,loc,ex)
 local normal=Duel.IsExistingMatchingCard(filter,tp,loc,0,1,ex)
 local replace=s.hasvoi(tp) and Duel.IsExistingMatchingCard(s.relfilter,tp,0,LOCATION_MZONE,1,nil)
 if chk==0 then return normal or replace end
 if replace and (not normal or Duel.SelectYesNo(tp,aux.Stringid(id,3))) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
  local g=Duel.SelectMatchingCard(tp,s.relfilter,tp,0,LOCATION_MZONE,1,1,nil)
  Duel.Release(g,REASON_COST)
 else
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local g=Duel.SelectMatchingCard(tp,filter,tp,loc,0,1,1,ex)
  Duel.SendtoGrave(g,REASON_COST)
 end
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp) return ep==1-tp and Duel.IsChainNegatable(ev) end
function s.ncostfilter(c) return c:IsTrap() and c:IsAbleToGraveAsCost() end
function s.ncost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.ncostfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.ncostfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil),REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 local rc=re:GetHandler()
 if rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then Duel.SetOperationInfo(0,CATEGORY_REMOVE,rc,1,0,0) end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Remove(re:GetHandler(),POS_FACEUP,REASON_EFFECT) end
end

function s.gycon(e,tp,eg,ep,ev,re,r,rp) return e:GetHandler():IsReason(REASON_EFFECT) and re and re:IsActiveType(TYPE_MONSTER) end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsSSetable() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
function s.gyop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsSSetable() then Duel.SSet(tp,c) end
end

function s.fumon(c) return c:IsFaceup() and s.umon(c) end
function s.handcon(e) return Duel.IsExistingMatchingCard(function(c) return s.fumon(c) and c:IsType(TYPE_SYNCHRO) end,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil) end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 return Duel.IsChainNegatable(ev) and (re:IsHasType(EFFECT_TYPE_ACTIVATE) or re:IsActiveType(TYPE_MONSTER)) and Duel.IsExistingMatchingCard(s.fumon,tp,LOCATION_MZONE,0,1,nil)
end
function s.costfilter(c) return s.underworld(c) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) return s.paytrap(e,tp,chk,s.costfilter,LOCATION_HAND|LOCATION_ONFIELD,e:GetHandler()) end

