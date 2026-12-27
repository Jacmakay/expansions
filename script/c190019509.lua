-- Aria Seraphim of Chaos
local s,id=GetID()
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019646,190019017)
 Fusion.AddContactProc(c,function(tp)
  return Duel.GetMatchingGroup(function(x) return x:IsFaceup() and x:IsMonster() and x:IsAbleToDeckAsCost() end,tp,LOCATION_MZONE,0,nil)
 end,function(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_ADD_ATTRIBUTE)
 a:SetRange(LOCATION_MZONE)
 a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 a:SetValue(ATTRIBUTE_LIGHT)
 c:RegisterEffect(a)
 local d=a:Clone()
 d:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 d:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
 d:SetDescription(aux.Stringid(id,1))
 d:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(d)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 p:SetCode(EFFECT_SEND_REPLACE)
 p:SetRange(LOCATION_MZONE)
 p:SetProperty(EFFECT_FLAG_CLIENT_HINT)
 p:SetDescription(aux.Stringid(id,2))
 p:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk~=0 then return true end
  local x=e:GetHandler()
  return x:IsFaceup() and x:IsReason(REASON_EFFECT) and not x:IsReason(REASON_COST)
   and (x:GetDestination() & (LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA))~=0
 end)
 c:RegisterEffect(p)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,0))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCondition(s.turn)
 e:SetTarget(s.target)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.turn(e)
 local c=e:GetHandler()
 return c:IsStatus(STATUS_SPSUMMON_TURN)
end

function s.weak(x,atk)
 return x:IsFaceup() and x:GetAttack()<atk and x:IsAbleToGrave()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.weak,tp,LOCATION_MZONE,LOCATION_MZONE,c,c:GetAttack())
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,#g,0,0)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local g=Duel.GetMatchingGroup(s.weak,tp,LOCATION_MZONE,LOCATION_MZONE,c,c:GetAttack())
 if #g==0 or Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(EFFECT_UPDATE_ATTACK)
 x:SetValue(1000)
 x:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(x)
end
