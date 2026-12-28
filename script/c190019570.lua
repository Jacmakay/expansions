-- Nozett — Ultimate Soul Singularity
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=15
 elseif code==EFFECT_SEND_REPLACE then slot=14
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019570,slot))
 return e
end
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,190019289,s.high,s.high)

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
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

 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 b:SetCode(EFFECT_SEND_REPLACE)
 b:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  local x=e:GetHandler()
  if chk==0 then
   return x:IsFaceup() and x:IsLocation(LOCATION_MZONE) and x:IsReason(REASON_EFFECT)
    and not x:IsReason(REASON_COST) and (x:GetDestination()&(LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA))~=0
  end
  return true
 end)
 c:RegisterEffect(packProtectionHint(b))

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

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeckAsCost,tp,LOCATION_GRAVE,0,nil)
 local function valid(sg) return #sg==4 and s.available(e,tp,sg) end
 if chk==0 then
  return #g>=4 and s.available(e,tp,nil)
   and aux.SelectUnselectGroup(g,e,tp,4,4,valid,0)
 end
 local sg=aux.SelectUnselectGroup(g,e,tp,4,4,valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.high(c) return c:IsMonster() and c:IsLevelAbove(10) end
function s.big(c,e,tp) return s.high(c) and s.revive(c,e,tp) end
function s.spell(c) return c:IsType(TYPE_SPELL) and c:IsAbleToHand() end
function s.flip(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.pool(tp,except)
 return Duel.GetMatchingGroup(function(c)
  return c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
   and c:IsAbleToDeck() and c:IsCanBeFusionMaterial()
 end,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,except)
end
function s.fusion(c,e,tp,g)
 return c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
  and c:CheckFusionMaterial(g,nil,tp)
end
s.checks={
 function(e,tp,exc) return Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,exc) end,
 function(e,tp,exc) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,exc,e,tp) end,
 function(e,tp,exc) return Duel.IsExistingMatchingCard(s.fusion,tp,LOCATION_EXTRA,0,1,nil,e,tp,s.pool(tp,exc)) end,
 function(e,tp) return Duel.IsExistingMatchingCard(s.flip,tp,0,LOCATION_MZONE,1,nil) end,
 function(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
}
function s.available(e,tp,exc)
 return s.checks[5](e,tp) or s.checks[1](e,tp,exc) or s.checks[2](e,tp,exc) or s.checks[3](e,tp,exc)
end
function s.sage(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.spell,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.big,tp,LOCATION_GRAVE,0,1,nil,e,tp)
  and Duel.SelectYesNo(tp,aux.Stringid(id,7)) then
  Duel.BreakEffect()
  s.summon(e,tp,s.big,0)
 end
end
function s.raise(e,tp)
 if not s.summon(e,tp,s.revive,LOCATION_GRAVE) or Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)==0 then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 Duel.Destroy(Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,2,nil),REASON_EFFECT)
end
function s.sol(e,tp)
 local pool=s.pool(tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local fc=Duel.SelectMatchingCard(tp,s.fusion,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,pool):GetFirst()
 if not fc then return end
 local m=Duel.SelectFusionMaterial(tp,fc,pool,nil,tp)
 if not m or #m==0 then return end
 fc:SetMaterial(m)
 local n=#m
 if Duel.SendtoDeck(m,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=n then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)==0 then return end
 fc:CompleteProcedure()
 if Duel.IsExistingMatchingCard(Card.IsType,tp,0,LOCATION_ONFIELD,1,nil,TYPE_SPELL)
  and Duel.SelectYesNo(tp,aux.Stringid(id,8)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,Card.IsType,tp,0,LOCATION_ONFIELD,1,2,nil,TYPE_SPELL),REASON_EFFECT)
 end
end
function s.down(e,tp)
 local g=Duel.GetMatchingGroup(s.flip,tp,0,LOCATION_MZONE,nil)
 if #g==0 or Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)==0 then return end
 if not Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,2,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
function s.dawn(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,3,nil)
 local before,names={},{}
 for x in aux.Next(g) do before[x]=x:GetOriginalCode() end
 if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 then return end
 for x in aux.Next(Duel.GetOperatedGroup()) do
  if before[x] and x:IsReason(REASON_DESTROY) then names[before[x]]=true end
 end
 if not next(names) then return end
 local function sealed(x) return x and names[x:GetOriginalCode()]==true end
 for _,code in ipairs({EFFECT_CANNOT_SUMMON,EFFECT_CANNOT_SPECIAL_SUMMON,EFFECT_CANNOT_ACTIVATE}) do
  local a=Effect.CreateEffect(e:GetHandler())
  a:SetType(EFFECT_TYPE_FIELD)
  a:SetCode(code)
  a:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  a:SetTargetRange(0,1)
  a:SetCondition(function() return Duel.GetTurnPlayer()==1-tp end)
  if code==EFFECT_CANNOT_ACTIVATE then
   a:SetValue(function(_,re) return sealed(re:GetHandler()) end)
  else
   a:SetTarget(function(_,x) return sealed(x) end)
  end
  a:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN)
  Duel.RegisterEffect(packProtectionHint(a),tp)
 end
end
s.actions={s.sage,s.raise,s.sol,s.down,s.dawn}
function s.op(e,tp)
 local two=e:GetHandler():GetFlagEffect(id)>0
 local first=s.choose(e,tp)
 if first and two then Duel.BreakEffect() s.choose(e,tp,first,true) end
end
