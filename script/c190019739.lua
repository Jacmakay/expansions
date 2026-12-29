-- Six Samurai Soul- Ryu Force Awakening
local s,id=GetID()
local B,A,S,R=0x3,0x3d,0x16d,0x57
s.listed_series={A,S,R}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_COUNTER)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,{id,0})
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.thcon)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 aux.GlobalCheck(s,function()
  local ge=Effect.GlobalEffect()
  ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  ge:SetCode(EVENT_CHAINING)
  ge:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) Duel.RegisterFlagEffect(rp,id,RESET_PHASE|PHASE_END,0,1) end)
  Duel.RegisterEffect(ge,0)
 end)
end
function s.dk(tp)
 return Duel.GetFlagEffect(1-tp,id)>0 or Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.darkdragon(c) return c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK) end
function s.spfilter(c,e,tp)
 local arc=c:IsMonster() and (c:IsSetCard(A) or c:IsSetCard(S) or c:IsSetCard(R))
 local synch=c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_SYNCHRO) and s.darkdragon(c)
 return (arc or synch) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local loc=LOCATION_HAND|LOCATION_GRAVE
 if s.dk(tp) then loc=loc|LOCATION_DECK end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,loc,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
end
function s.ctf(c) return c:IsFaceup() and c:IsCanAddCounter(B,3) end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local loc=LOCATION_HAND|LOCATION_GRAVE
 if s.dk(tp) then loc=loc|LOCATION_DECK end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,loc,0,1,1,nil,e,tp):GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local g=Duel.GetMatchingGroup(s.ctf,tp,LOCATION_ONFIELD,0,nil)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local cc=g:Select(tp,1,1,nil):GetFirst()
  if cc then cc:AddCounter(B,3) end
 end
end
function s.thfilter(c,tp)
 return c:IsSummonPlayer(tp) and (c:IsSummonType(SUMMON_TYPE_SYNCHRO) or c:IsSummonType(SUMMON_TYPE_LINK)) and (c:IsRace(RACE_WARRIOR) or s.darkdragon(c))
end
function s.thcon(e,tp,eg) return eg:IsExists(s.thfilter,1,nil,tp) end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToHand() end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.thop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsAbleToHand() then Duel.SendtoHand(c,nil,REASON_EFFECT) end
end
