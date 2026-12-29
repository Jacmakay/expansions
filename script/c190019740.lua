-- Perfect Dragonic Requiem Technique Crimson Lullaby
local s,id=GetID()
local B,A,S,R=0x3,0x3d,0x16d,0x57
s.listed_series={A,S,R}
function s.initial_effect(c)
 c:EnableCounterPermit(B,LOCATION_FZONE)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetRange(LOCATION_FZONE)
 e2:SetCondition(s.ctcon)
 e2:SetOperation(s.ctop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EFFECT_DESTROY_REPLACE)
 e3:SetRange(LOCATION_FZONE)
 e3:SetTarget(s.reptg)
 e3:SetValue(s.repval)
 e3:SetOperation(s.repop)
 c:RegisterEffect(e3)
end
function s.thf(c) return c:IsMonster() and (c:IsSetCard(A) or c:IsSetCard(S) or c:IsSetCard(R)) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if Duel.IsExistingMatchingCard(s.thf,tp,LOCATION_DECK,0,1,nil) then Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end
end
function s.thop(e,tp)
 if Duel.IsExistingMatchingCard(s.thf,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.thf,tp,LOCATION_DECK,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
 end
end
function s.ctf(c,tp) return c:IsSummonPlayer(tp) and (c:IsSummonType(SUMMON_TYPE_SYNCHRO) or c:IsSummonType(SUMMON_TYPE_LINK)) end
function s.ctcon(e,tp,eg) return eg:IsExists(s.ctf,1,nil,tp) end
function s.ctop(e,tp)
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsLocation(LOCATION_FZONE) then
  c:AddCounter(B,2)
  Duel.Damage(1-tp,200,REASON_EFFECT)
 end
end
function s.repfilter(c,tp)
 return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsType(TYPE_SYNCHRO)
  and (c:IsRace(RACE_WARRIOR|RACE_WYRM) or (c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK)))
  and c:IsReason(REASON_BATTLE|REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return eg:IsExists(s.repfilter,1,nil,tp) and Duel.IsCanRemoveCounter(tp,1,0,B,2,REASON_EFFECT) end
 return Duel.SelectYesNo(tp,aux.Stringid(id,1))
end
function s.repval(e,c) return s.repfilter(c,e:GetHandlerPlayer()) end
function s.repop(e,tp) Duel.RemoveCounter(tp,1,0,B,2,REASON_EFFECT) end
