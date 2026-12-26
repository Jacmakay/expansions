-- Music Princess of the Eternal Symphony
local s,id=GetID()
function s.initial_effect(c)

 c:EnableReviveLimit()
 Fusion.AddProcMixRep(c,true,true,s.wind,3,3)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
 p:SetDescription(aux.Stringid(id,1))
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(p)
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
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.wind(c) return c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_WIND) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 for tc in aux.Next(g) do
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetCode(EFFECT_UPDATE_ATTACK)
  a:SetValue(-3000)
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
  tc:RegisterEffect(a)
 end
 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 b:SetCode(EVENT_ATTACK_ANNOUNCE)
 b:SetOperation(function()
  local x=Duel.GetAttacker()
  if x and x:IsControler(tp) and s.wind(x) then
   Duel.SetChainLimitTillChainEnd(function(te,_,p) return p==tp or not (te:IsActiveType(TYPE_TRAP) and te:IsHasType(EFFECT_TYPE_ACTIVATE)) end)
  end
 end)
 b:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(b,tp)
end
