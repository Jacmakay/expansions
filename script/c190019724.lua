-- Underworld Endbringer Core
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
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetCountLimit(1,{id,0})
 e1:SetTarget(s.acttg)
 e1:SetOperation(s.actop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCategory(CATEGORY_DISABLE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.cost)
 e2:SetTarget(s.ntg)
 e2:SetOperation(s.nop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCountLimit(1,{id,2})
 e3:SetTarget(s.gytg)
 e3:SetOperation(s.gyop)
 c:RegisterEffect(e3)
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

function s.search(c) return s.umon(c) and c:IsAbleToHand() end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local b=Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0))
 e:SetLabel(b and 1 or 0)
 e:SetCategory(b and CATEGORY_TOHAND|CATEGORY_SEARCH or 0)
 if b then Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE) end
end
function s.actop(e,tp)
 if e:GetLabel()~=1 or not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.search),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.trapcost(c) return c:IsTrap() and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) return s.paytrap(e,tp,chk,s.trapcost,LOCATION_ONFIELD,e:GetHandler()) end
function s.nfilter(c) return c:IsFaceup() and not c:IsDisabled() end
function s.ntg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and s.nfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.nfilter,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local g=Duel.SelectTarget(tp,s.nfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
function s.nop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not e:GetHandler():IsRelateToEffect(e) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE) e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) tc:RegisterEffect(e1)
 local e2=e1:Clone() e2:SetCode(EFFECT_DISABLE_EFFECT) tc:RegisterEffect(e2)
end
function s.othertrap(c) return s.uset(c) and not c:IsCode(id) end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.othertrap,tp,LOCATION_DECK,0,1,nil) end
end
function s.gyop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local tc=Duel.SelectMatchingCard(tp,s.othertrap,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if tc then s.setnow(e:GetHandler(),tc,tp) end
end

