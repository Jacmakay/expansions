-- Underworld Ascension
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
 e1:SetCountLimit(1,{id,0},EFFECT_COUNT_CODE_OATH)
 e1:SetCost(s.choosecost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,3))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.gcost)
 e2:SetTarget(s.gtg)
 e2:SetOperation(s.gop)
 c:RegisterEffect(e2)
end

function s.mode1cost(c) return c:IsAbleToGraveAsCost() end
function s.setfilter(c,tp) return c:IsSSetable() and (s.supporttrap(c) or (c:IsType(TYPE_TRAP) and not c:IsType(TYPE_CONTINUOUS|TYPE_COUNTER) and Duel.IsExistingMatchingCard(s.voiuzem,tp,LOCATION_MZONE,0,1,nil))) end
function s.anyrev(c,e,tp) return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.choosecost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local b1=Duel.IsExistingMatchingCard(s.mode1cost,tp,LOCATION_ONFIELD,0,1,c) and Duel.IsExistingMatchingCard(s.summonable,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or Duel.IsExistingMatchingCard(s.mode1cost,tp,LOCATION_MZONE,0,1,c))
 local b2=Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil,tp)
 local b3=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.anyrev,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp)
 if chk==0 then return b1 or b2 or b3 end
 local opt={} local mode={}
 if b1 then table.insert(opt,aux.Stringid(id,0)) table.insert(mode,1) end
 if b2 then table.insert(opt,aux.Stringid(id,1)) table.insert(mode,2) end
 if b3 then table.insert(opt,aux.Stringid(id,2)) table.insert(mode,3) end
 local m=mode[Duel.SelectOption(tp,table.unpack(opt))+1] e:SetLabel(m)
 if m==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local loc=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and LOCATION_ONFIELD or LOCATION_MZONE
  Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.mode1cost,tp,loc,0,1,1,c),REASON_COST)
 end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local m=e:GetLabel()
 e:SetCategory(m==2 and 0 or CATEGORY_SPECIAL_SUMMON)
 if m==1 then Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
 elseif m==3 then Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,LOCATION_GRAVE) end
end
function s.op(e,tp)
 local m=e:GetLabel()
 if m==2 then
  if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
  local tc=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
  if tc then s.setnow(e:GetHandler(),tc,tp) end
  return
 end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g
 if m==1 then g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.summonable),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp)
 else g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.anyrev),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp) end
 local tc=g:GetFirst()
 if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 and m==3 then s.negate(e:GetHandler(),tc) end
end
function s.gfilter(c) return s.umon(c) and c:IsAbleToRemoveAsCost() end
function s.gcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.gfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.gfilter,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.gtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToHand() end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.gop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT) end end

