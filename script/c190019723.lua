-- Voiuzem The Underworld Endbringer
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
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetCountLimit(1,{id,0})
 e1:SetCost(s.sscost)
 e1:SetTarget(s.sstg)
 e1:SetOperation(s.ssop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.settg)
 e2:SetOperation(s.setop)
 c:RegisterEffect(e2)
 local e2b=e2:Clone()
 e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2b)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,{id,2})
 e3:SetCost(s.copycost)
 e3:SetOperation(s.copyop)
 c:RegisterEffect(e3)
end

function s.sendfilter(c) return s.supporttrap(c) and c:IsAbleToGraveAsCost() end
function s.sscost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.sendfilter,tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_DECK,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.sendfilter,tp,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_DECK,0,1,1,nil),REASON_COST)
end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
end
function s.ssop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.uset,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local tc=Duel.SelectMatchingCard(tp,s.uset,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if tc then s.setnow(e:GetHandler(),tc,tp) end
end

function s.copyfilter(c) return c:IsMonster() and c:IsType(TYPE_EFFECT) and c:IsAbleToRemoveAsCost() and not c:IsCode(id) end
function s.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.copyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=Duel.SelectMatchingCard(tp,s.copyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil):GetFirst()
 e:SetLabel(tc:GetOriginalCode())
 Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.copyop(e,tp)
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsRelateToEffect(e) then c:CopyEffect(e:GetLabel(),RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,1) end
end

