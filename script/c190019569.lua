-- Soul Magic Dragon Aurelios
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019569,slot))
 return e
end
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMixRep(c,true,true,function(x) return x:IsLevel(10) end,2,2)

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetValue(1)
 c:RegisterEffect(packProtectionHint(p))
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 a:SetCode(EVENT_SPSUMMON_SUCCESS)
 a:SetOperation(function(e)
  local x=e:GetHandler()
  if x:IsSummonType(SUMMON_TYPE_FUSION) then
   x:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
  end
 end)
 c:RegisterEffect(a)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.options(e,tp,used,except)
 local keys,labels={},{}
 for k,f in ipairs(s.checks) do
  if k~=used and f(e,tp,except) then
   keys[#keys+1]=k
   labels[#labels+1]=aux.Stringid(id,k)
  end
 end
 return keys,labels
end
function s.choose(e,tp,used,optional)
 local keys,labels=s.options(e,tp,used)
 if #keys==0 or (optional and not Duel.SelectYesNo(tp,aux.Stringid(id,6))) then return end
 local k=keys[Duel.SelectOption(tp,table.unpack(labels))+1]
 Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,k))
 s.actions[k](e,tp)
 return k
end
function s.revive(c,e,tp)
 return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.summon(e,tp,filter,other)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,filter,tp,LOCATION_GRAVE,other,1,1,nil,e,tp)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end

function s.ten(c,e,tp) return c:IsLevel(10) and s.revive(c,e,tp) end
s.checks={
 function(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end,
 function(e,tp) return Duel.IsPlayerCanDraw(tp,1) end,
 function(e,tp) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.ten,tp,LOCATION_GRAVE,0,1,nil,e,tp) end,
 function(e) return e:GetHandler():IsFaceup() end
}
s.actions={
 function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil),REASON_EFFECT)
 end,
 function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,
 function(e,tp) s.summon(e,tp,s.ten,0) end,
 function(e,tp)
  local c=e:GetHandler()
  if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetCode(EFFECT_UPDATE_ATTACK)
  a:SetValue(2000)
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(a)
 end
}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  if e:GetHandler():GetFlagEffect(id)==0 or not Duel.IsPlayerCanDiscardDeckAsCost(tp,3) then return false end
  local n=0
  for i,f in ipairs(s.checks) do
   if f(e,tp) and (i~=2 or Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>3) then n=n+1 end
  end
  return n>=2
 end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.op(e,tp)
 local first=s.choose(e,tp)
 if first then Duel.BreakEffect() s.choose(e,tp,first) end
end
