-- Ultimecia the Arisen Heart
local s,id=GetID()
local U,B,J=190019201,89631139,190019200
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,U,190019577,function(x) return x:IsRace(RACE_DRAGON) end)
 do
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetCode(EFFECT_ADD_RACE)
  x:SetRange(LOCATION_MZONE)
  x:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  x:SetValue(RACE_GALAXY)
  c:RegisterEffect(x)
 end
 do
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
  x:SetRange(LOCATION_MZONE)
  x:SetProperty(EFFECT_FLAG_SINGLE_RANGE | EFFECT_FLAG_CLIENT_HINT)
  x:SetDescription(aux.Stringid(id,1))
  x:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
  c:RegisterEffect(x)
 end

 local guard=Effect.CreateEffect(c)
 guard:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 guard:SetCode(EFFECT_SEND_REPLACE)
 guard:SetProperty(EFFECT_FLAG_CLIENT_HINT)
 guard:SetRange(LOCATION_MZONE)
 guard:SetDescription(aux.Stringid(id,2))
 guard:SetTarget(s.preventreturn)
 c:RegisterEffect(guard)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.recycle(c)
 return c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=3
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,n,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,n,n,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.preventreturn(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk~=0 then return true end
 local c=e:GetHandler()
 return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsReason(REASON_EFFECT)
  and not c:IsReason(REASON_COST) and (c:GetDestination() & (LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA))~=0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
 for tc in aux.Next(g) do
  if not tc:IsImmuneToEffect(e) then
   local x=Effect.CreateEffect(e:GetHandler())
   x:SetType(EFFECT_TYPE_SINGLE)
   x:SetCode(EFFECT_UPDATE_ATTACK)
   x:SetValue(-3000)
   x:SetReset(reset,2)
   tc:RegisterEffect(x)
   tc:RegisterFlagEffect(id,reset,EFFECT_FLAG_CLIENT_HINT,2,0,aux.Stringid(id,3))
  end
 end
 local lock=Effect.CreateEffect(e:GetHandler())
 lock:SetType(EFFECT_TYPE_FIELD)
 lock:SetCode(EFFECT_CANNOT_ACTIVATE)
 lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 lock:SetTargetRange(1,1)
 lock:SetValue(function(_,re)
  local h=re:GetHandler()
  return h and h:IsLocation(LOCATION_MZONE) and h:GetFlagEffect(id)>0
 end)
 lock:SetReset(RESET_PHASE|PHASE_END,2)
 Duel.RegisterEffect(lock,tp)
end
