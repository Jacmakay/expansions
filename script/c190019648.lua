local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019648,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 local watch=Effect.CreateEffect(c)
 watch:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 watch:SetRange(LOCATION_MZONE)
 watch:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 watch:SetCode(EVENT_ADJUST)
 watch:SetOperation(s.applylimit)
 c:RegisterEffect(watch)
 local summoned=watch:Clone()
 summoned:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 summoned:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(summoned)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) a:SetValue(1) c:RegisterEffect(packProtectionHint(a))
 local b=Effect.CreateEffect(c) b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS) b:SetCode(EVENT_SPSUMMON_SUCCESS) b:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL) end) b:SetOperation(function(e,tp) Duel.SetChainLimitTillChainEnd(function(e,rp,tp) return not e:IsHasType(EFFECT_TYPE_ACTIVATE) or not e:GetHandler():IsType(TYPE_TRAP) end) end) c:RegisterEffect(b)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL) and Duel.CheckLPCost(tp,1000) end
 Duel.PayLPCost(tp,1000)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 local n=Duel.GetOperatedGroup():FilterCount(function(c) return c:IsLocation(LOCATION_DECK|LOCATION_EXTRA) end,nil)
 if n>0 then Duel.Damage(1-tp,n*300,REASON_EFFECT) end
end

function s.applylimit(e)
 local c=e:GetHandler()
 local tp=c:GetControler()
 if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or Duel.GetFlagEffect(tp,id)>0 then return end
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
 local lock=Effect.CreateEffect(c)
 lock:SetType(EFFECT_TYPE_FIELD)
 lock:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
 lock:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_IGNORE_IMMUNE)
 lock:SetTargetRange(LOCATION_MZONE,0)
 lock:SetCondition(function() return Duel.GetActivityCount(tp,ACTIVITY_ATTACK)>0 end)
 lock:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(lock,tp)
end
