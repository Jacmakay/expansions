-- Six Samurai Soul- Spiral The Celestial Saint
local s,id=GetID()
local B,A,S=0x3,0x3d,0x16d
s.listed_series={A,S}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetCountLimit(1,{id,0})
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_COUNTER)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_BE_MATERIAL)
 e4:SetCountLimit(1,{id,2})
 e4:SetCondition(function(e,tp,eg,ep,ev,re,r) return r&REASON_SYNCHRO~=0 and e:GetHandler():IsLocation(LOCATION_GRAVE) end)
 e4:SetTarget(s.cttg)
 e4:SetOperation(s.ctop)
 c:RegisterEffect(e4)
end
function s.arc(c) return c:IsSetCard(A) or c:IsSetCard(S) end
function s.f(c) return c:IsFaceup() and s.arc(c) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.f,tp,LOCATION_MZONE,0,1,nil) and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,e:GetHandler():GetLocation())
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.thf(c) return c:IsSpellTrap() and s.arc(c) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thf,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thf,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.ctf(c) return c:IsFaceup() and c:IsCanAddCounter(B,1) end
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.ctf,tp,LOCATION_ONFIELD,0,1,nil) end
end
function s.ctop(e,tp)
 for i=1,3 do
  local g=Duel.GetMatchingGroup(s.ctf,tp,LOCATION_ONFIELD,0,nil)
  if #g==0 then break end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local tc=g:Select(tp,1,1,nil):GetFirst()
  if not tc or not tc:AddCounter(B,1) then break end
 end
end
