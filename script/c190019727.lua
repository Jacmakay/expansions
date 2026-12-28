-- Voiuzem — Underworld Endbringer Full Release
-- Creation Pack 05 | TCG/OCG | custom
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_IMMUNE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019727,slot))
 return e
end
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
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99,nil,nil,nil,nil,s.matcheck)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_IMMUNE_EFFECT)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCondition(s.immcon)
 e1:SetValue(s.immval)
 c:RegisterEffect(packProtectionHint(e1))
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCost(s.copycost)
 e2:SetOperation(s.copyop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCategory(CATEGORY_REMOVE)
 e3:SetCountLimit(1,id)
 e3:SetCost(s.ncost)
 e3:SetTarget(s.btg)
 e3:SetOperation(s.bop)
 c:RegisterEffect(e3)
end

function s.copyfilter(c) return c:IsMonster() and c:IsType(TYPE_EFFECT) and c:IsAbleToRemoveAsCost() and not c:IsCode(id) end
function s.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetFlagEffect(id)==0 and Duel.IsExistingMatchingCard(s.copyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
 e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=Duel.SelectMatchingCard(tp,s.copyfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil):GetFirst()
 e:SetLabel(tc:GetOriginalCode())
 Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.copyop(e,tp)
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsRelateToEffect(e) then c:CopyEffect(e:GetLabel(),RESET_EVENT|RESETS_STANDARD,1) end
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

function s.matcheck(g,sc,tp) return g:IsExists(s.umon,1,nil) end
function s.immcon(e) return Duel.IsExistingMatchingCard(Card.IsTrap,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil) end
function s.immval(e,te) return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActivated() end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD|LOCATION_GRAVE)
end
function s.bop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,2,nil)
 if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end

