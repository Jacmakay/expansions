-- Edo Ulquiorra Cifer — Azamina Resurrección
local s,id=GetID()
local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end

s.listed_names={190019831,190019835}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,190019831,190019835)
 Fusion.AddContactProc(c,s.contactgroup,s.contactop,nil,nil,SUMMON_TYPE_FUSION)
 local re=Ritual.CreateProc({handler=c,lvtype=RITPROC_GREATER,filter=s.ritfilter,location=LOCATION_EXTRA,matfilter=s.ritmat,customoperation=s.ritop})
 s.rt=re:GetTarget()
 s.ro=re:GetOperation()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_SPECIAL_SUMMON)
 e:SetCost(discard)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.contactgroup(tp)
 return Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsAbleToGraveAsCost),tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp,c)
 Duel.SendtoGrave(g,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end
function s.spfilter(c,e,tp)
 return c:IsLevel(4) and c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.options(e,tp,eg,ep,ev,re,r,rp)
 local a=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
 local b=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
 local d=s.rt(e,tp,eg,ep,ev,re,r,rp,0)
 return {a,b,d}
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local t=s.options(e,tp,eg,ep,ev,re,r,rp)
 if chk==0 then return t[1] or t[2] or t[3] end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local t=s.options(e,tp,eg,ep,ev,re,r,rp)
 local labels,keys={},{}
 for i=1,3 do if t[i] then labels[#labels+1]=aux.Stringid(id,i-1); keys[#keys+1]=i end end
 if #keys==0 then return end
 local op=#keys==1 and keys[1] or keys[Duel.SelectOption(tp,table.unpack(labels))+1]
 if op==1 then
  local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
  for tc in g:Iter() do
   local x=Effect.CreateEffect(e:GetHandler())
   x:SetType(EFFECT_TYPE_SINGLE)
   x:SetCode(EFFECT_UPDATE_ATTACK)
   x:SetValue(-2000)
   x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1)
   tc:RegisterEffect(x)
  end
 elseif op==2 then
  local n=math.min(2,Duel.GetLocationCount(tp,LOCATION_MZONE))
  if Duel.IsPlayerAffectedByEffect(tp,59822133) then n=math.min(n,1) end
  if n<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,n,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 elseif op==3 then s.ro(e,tp,eg,ep,ev,re,r,rp) end
end

function s.ritfilter(c)
 return c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.ritmat(c,e,tp)
 return c:IsControler(tp) and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE)) and c:IsAbleToGrave()
end
function s.ritop(mat,e,tp,eg,ep,ev,re,r,rp,rc)
 if #mat==0 then return end
 rc:SetMaterial(mat)
 Duel.ReleaseRitualMaterial(mat)
 if mat:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)~=#mat then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
