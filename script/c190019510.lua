-- Chaos End Requiem
local s,id=GetID()
function s.initial_effect(c)

 c:EnableReviveLimit()
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CANNOT_DISABLE)
 p:SetCode(EFFECT_SPSUMMON_CONDITION)
 p:SetValue(function(e,se,sp,st) return Duel.GetLP(sp)<2000 end)
 c:RegisterEffect(p)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,0))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

-- A dual-Attribute monster may fill either slot, but never both.
function s.ld(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK)
end
function s.pool(tp)
 return Duel.GetMatchingGroup(function(c) return s.ld(c) and c:IsAbleToDeckAsCost() end,tp,LOCATION_GRAVE,0,nil)
end
function s.enough(tp,n)
 local g=s.pool(tp)
 return #g>=2*n and g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_LIGHT)>=n
  and g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_DARK)>=n
end
function s.paypair(tp,n)
 local g=s.pool(tp)
 local chosen=Group.CreateGroup()
 for i=1,n do
  local spare=g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_DARK)>n
  local eligible=g:Filter(function(c)
   return c:IsAttribute(ATTRIBUTE_LIGHT) and (spare or not c:IsAttribute(ATTRIBUTE_DARK))
  end,nil)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local pick=eligible:Select(tp,1,1,nil)
  chosen:Merge(pick)
  g:Sub(pick)
 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 chosen:Merge(g:Filter(Card.IsAttribute,nil,ATTRIBUTE_DARK):Select(tp,n,n,nil))
 Duel.SendtoDeck(chosen,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.enough(tp,3) end
 s.paypair(tp,3)
end
function s.count(tp)
 return Duel.GetMatchingGroupCount(s.ld,tp,LOCATION_GRAVE,0,nil)
end
-- These effects belong to the player and must survive the Ritual leaving play.
function s.after(tp)
 local drain=Effect.GlobalEffect()
 drain:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 drain:SetCode(EVENT_PHASE|PHASE_END)
 drain:SetCountLimit(1)
 drain:SetOperation(function()
  local loss=s.count(tp)*100
  if loss>0 then
   Duel.Hint(HINT_CARD,0,id)
   Duel.SetLP(tp,math.max(0,Duel.GetLP(tp)-loss))
  end
 end)
 Duel.RegisterEffect(drain,tp)
 Duel.RegisterFlagEffect(tp,id,0,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))
 -- Multiple resolutions stack the drain but cannot renew the first-zero rescue.
 if Duel.GetFlagEffect(tp,id)>1 then return end
 local guard=Effect.GlobalEffect()
 guard:SetType(EFFECT_TYPE_FIELD)
 guard:SetCode(EFFECT_CANNOT_LOSE_LP)
 guard:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
 guard:SetDescription(aux.Stringid(id,4))
 guard:SetTargetRange(1,0)
 Duel.RegisterEffect(guard,tp)
 local watchers={}
 local used=false
 local function check()
  if used or Duel.GetLP(tp)>0 then return end
  used=true
  local amount=200*s.count(tp)
  if amount>0 then
   Duel.Hint(HINT_CARD,0,id)
   Duel.SetLP(tp,amount)
  end
  guard:Reset()
  for _,w in ipairs(watchers) do w:Reset() end
 end
 for _,event in ipairs({EVENT_ADJUST,EVENT_DAMAGE,EVENT_PAY_LPCOST}) do
  local w=Effect.GlobalEffect()
  w:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  w:SetCode(event)
  w:SetOperation(check)
  watchers[#watchers+1]=w
  Duel.RegisterEffect(w,tp)
 end
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 Duel.BreakEffect()
 local names={}
 local survivors=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 for tc in aux.Next(survivors) do
  names[tc:GetOriginalCode()]=true
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetProperty(EFFECT_FLAG_CLIENT_HINT)
  x:SetDescription(aux.Stringid(id,1))
  x:SetCode(EFFECT_SET_ATTACK_FINAL)
  x:SetValue(math.floor(tc:GetAttack()/2))
  x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
  tc:RegisterEffect(x)
 end
 if next(names) then
  local lock=Effect.GlobalEffect()
  lock:SetType(EFFECT_TYPE_FIELD)
  lock:SetCode(EFFECT_CANNOT_ACTIVATE)
  lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
  lock:SetDescription(aux.Stringid(id,2))
  lock:SetTargetRange(1,1)
  lock:SetValue(function(_,re)
   local h=re:GetHandler()
   return h~=nil and names[h:GetOriginalCode()]==true
  end)
  lock:SetReset(RESET_PHASE|PHASE_END,2)
  Duel.RegisterEffect(lock,tp)
 end
 s.after(tp)
end
