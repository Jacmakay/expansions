-- Underworld Sovereign of the Departed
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
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_CHAINING)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.trapcon)
 e1:SetTarget(s.sstg)
 e1:SetOperation(s.ssop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.addtg)
 e2:SetOperation(s.addop)
 c:RegisterEffect(e2)
 local e2b=e2:Clone()
 e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2b)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCountLimit(1,{id,2})
 e3:SetTarget(s.mtg)
 e3:SetOperation(s.mop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,3))
 e4:SetType(EFFECT_TYPE_QUICK_O)
 e4:SetCode(EVENT_FREE_CHAIN)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCategory(CATEGORY_REMOVE)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e4:SetCountLimit(1,{id,3})
 e4:SetCost(s.bcost)
 e4:SetTarget(s.btg)
 e4:SetOperation(s.bop)
 c:RegisterEffect(e4)
end

function s.trapcon(e,tp,eg,ep,ev,re,r,rp) return re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE) end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
end
function s.ssop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.addfilter(c) return (s.underworld(c) or s.terror(c)) and c:IsAbleToHand() end
function s.addtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.addfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.addop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.addfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.mfilter(c,e,tp)
 return c:IsTrap() and Duel.IsPlayerCanSpecialSummonMonster(tp,c:GetOriginalCode(),0,TYPE_NORMAL|TYPE_MONSTER,1500,1500,4,RACE_FIEND,ATTRIBUTE_DARK)
end
function s.mtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.mfilter(chkc,e,tp) end
 local ct=math.min(2,Duel.GetLocationCount(tp,LOCATION_MZONE)) if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=math.min(ct,1) end
 if chk==0 then return ct>0 and Duel.IsExistingTarget(s.mfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.mfilter,tp,LOCATION_GRAVE,0,1,ct,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,#g,tp,LOCATION_GRAVE)
end
function s.mop(e,tp)
 local g=Duel.GetTargetCards(e):Filter(aux.NecroValleyFilter(s.mfilter),nil,e,tp)
 local ct=math.min(#g,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=math.min(ct,1) end
 if ct<=0 then return end
 if #g>ct then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON) g=g:Select(tp,ct,ct,nil) end
 local sg=Group.CreateGroup()
 for tc in aux.Next(g) do
  tc:AddMonsterAttribute(TYPE_NORMAL,ATTRIBUTE_DARK,RACE_FIEND,4,1500,1500)
  if Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then tc:AddMonsterAttributeComplete()
   local et=Effect.CreateEffect(e:GetHandler())
   et:SetType(EFFECT_TYPE_SINGLE)
   et:SetCode(EFFECT_CHANGE_TYPE)
   et:SetValue(TYPE_MONSTER|TYPE_NORMAL)
   et:SetReset(RESET_EVENT|RESETS_STANDARD)
   tc:RegisterEffect(et)
   sg:AddCard(tc) end
 end
 Duel.SpecialSummonComplete()
 if #sg>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local tc=sg:Select(tp,1,1,nil):GetFirst()
  local et=Effect.CreateEffect(e:GetHandler()) et:SetType(EFFECT_TYPE_SINGLE) et:SetCode(EFFECT_ADD_TYPE) et:SetValue(TYPE_TUNER) et:SetReset(RESET_EVENT|RESETS_STANDARD) tc:RegisterEffect(et)
 end
end
function s.costfilter(c) return c:IsTrap() and c:IsAbleToGraveAsCost() end
function s.bcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil),REASON_COST)
end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.bop(e,tp) local tc=Duel.GetFirstTarget() if tc and tc:IsRelateToEffect(e) then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end end

