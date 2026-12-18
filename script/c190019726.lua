-- Underworld Requiem Dragon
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
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.syncon)
 e1:SetTarget(s.settg)
 e1:SetOperation(s.setop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCategory(CATEGORY_NEGATE|CATEGORY_REMOVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.negcon)
 e2:SetCost(s.ncost)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_DESTROYED)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCountLimit(1,{id,2})
 e3:SetCondition(s.revcon)
 e3:SetTarget(s.revtg)
 e3:SetOperation(s.revop)
 c:RegisterEffect(e3)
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

function s.syncon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end
function s.setfilter(c) return c:IsTrap() and c:IsSSetable() end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.setfilter(chkc) end
 local ct=math.min(2,Duel.GetLocationCount(tp,LOCATION_SZONE))
 if chk==0 then return ct>0 and Duel.IsExistingTarget(s.setfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_GRAVE,0,1,ct,nil)
end
function s.setop(e,tp)
 local g=Duel.GetTargetCards(e):Filter(aux.NecroValleyFilter(s.setfilter),nil)
 local ct=math.min(#g,Duel.GetLocationCount(tp,LOCATION_SZONE))
 if ct<=0 then return end
 if #g>ct then g=g:Select(tp,ct,ct,nil) end
 for tc in aux.Next(g) do s.setnow(e:GetHandler(),tc,tp) end
end
function s.revcon(e,tp,eg,ep,ev,re,r,rp) return e:GetHandler():IsReason(REASON_BATTLE|REASON_EFFECT) end
function s.revfilter(c,e,tp) return s.summonable(c,e,tp) and not c:IsCode(id) end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.revop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end

