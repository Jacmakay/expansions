-- Bunnillin Wota Mod- Lagann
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
 local g=Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,e:GetHandler())
 if chk==0 then return #g>0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local sg=g:Select(tp,1,2,nil)
 e:SetLabel(#sg)
 Duel.SendtoGrave(sg,REASON_COST)
end
function s.rit(c) return c:IsMonster() and c:IsType(TYPE_RITUAL) and c:HasLevel() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rit,tp,LOCATION_EXTRA,0,1,nil) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local rc=Duel.SelectMatchingCard(tp,s.rit,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
 if not rc then return end
 Duel.ConfirmCards(1-tp,rc)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_CHANGE_LEVEL)
 a:SetValue(rc:GetLevel())
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(a)
 local count=0
 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 b:SetCode(EVENT_ATTACK_ANNOUNCE)
 b:SetOperation(function()
  local x=Duel.GetAttacker()
  if x and x:IsControler(tp) then count=count+1 end
 end)
 b:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(b,tp)
 local lock=Effect.CreateEffect(c)
 lock:SetType(EFFECT_TYPE_FIELD)
 lock:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
 lock:SetTargetRange(LOCATION_MZONE,0)
 lock:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 lock:SetCondition(function() return count>=2 end)
 lock:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(lock,tp)
 local watch=Effect.CreateEffect(c)
 watch:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 watch:SetCode(EVENT_SPSUMMON_SUCCESS)
 watch:SetOperation(function(ef,_,eg)
  if eg:IsExists(function(x) return x:IsSummonType(SUMMON_TYPE_RITUAL) and x:IsLevelAbove(10) and x:GetMaterial():IsContains(c) end,1,nil) then
   ef:Reset()
   Duel.Hint(HINT_CARD,tp,id)
   Duel.Draw(tp,1,REASON_EFFECT)
  end
 end)
 watch:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(watch,tp)
 if e:GetLabel()~=2 or not c:IsAbleToGrave() or not c:IsCanBeRitualMaterial(rc) or c:GetLevel()~=rc:GetLevel()
  or Duel.GetMZoneCount(tp,c)<1 or not rc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP)
  or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 rc:SetMaterial(Group.FromCards(c))
 if Duel.SendtoGrave(c,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)==0 then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
