-- This..is Seraphim Twoo!! Amazoness
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local h=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
 if chk==0 then return #h>0 and h:FilterCount(Card.IsAbleToGraveAsCost,nil)==#h end
 Duel.SendtoGrave(h,REASON_COST)
end
function s.pool(tp,c)
 local g=Duel.GetMatchingGroup(function(x) return x:IsMonster() and x:IsAbleToDeck() and x:IsCanBeFusionMaterial() end,tp,LOCATION_GRAVE,0,nil)
 g:AddCard(c)
 return g
end
function s.fus(x,e,tp,g,c)
 return x:IsType(TYPE_FUSION) and x:IsRace(RACE_CYBERSE) and x:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
  and x:CheckFusionMaterial(g,c,tp)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local c=e:GetHandler()
  local g=s.pool(tp,c)
  g:Merge(Duel.GetMatchingGroup(function(x) return x:IsMonster() and x:IsAbleToDeck() end,tp,LOCATION_HAND,0,nil))
  return c:IsAbleToDeck() and Duel.IsExistingMatchingCard(s.fus,tp,LOCATION_EXTRA,0,1,nil,e,tp,g,c)
 end
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:IsAbleToDeck() then return end
 local g=s.pool(tp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=Duel.SelectMatchingCard(tp,s.fus,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,g,c):GetFirst()
 if not fc then return end
 local m=Duel.SelectFusionMaterial(tp,fc,g,c,tp)
 if not m or #m<2 or not m:IsContains(c) then return end
 fc:SetMaterial(m)
 if Duel.SendtoDeck(m,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#m then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)==0 then return end
 fc:CompleteProcedure()
 local fid=fc:GetFieldID()
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_FIELD)
 a:SetCode(EFFECT_CANNOT_ATTACK)
 a:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE|EFFECT_FLAG_CLIENT_HINT)
 a:SetDescription(aux.Stringid(id,1))
 a:SetTargetRange(LOCATION_MZONE,0)
 a:SetTarget(function(_,x) return x:GetFieldID()~=fid end)
 a:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(a,tp)
end
