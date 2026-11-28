-- Claim Back What You Created
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end

function s.high(c)
 return c:IsFaceup() and c:IsLevelAbove(8)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.high,tp,LOCATION_MZONE,0,1,nil)
  and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
-- Copy one field-activated monster effect, not the entire card script.
-- Effects that rely on the original card's separate labels, flags or helpers may need bespoke adapters.
function s.copyable(te)
 return te and te:IsHasType(EFFECT_TYPE_IGNITION|EFFECT_TYPE_TRIGGER_O|EFFECT_TYPE_TRIGGER_F|EFFECT_TYPE_QUICK_O|EFFECT_TYPE_QUICK_F)
  and not te:IsHasType(EFFECT_TYPE_CONTINUOUS)
  and te:GetRange()&LOCATION_MZONE~=0 and te:GetOperation()~=nil
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsExistingMatchingCard(s.high,tp,LOCATION_MZONE,0,1,nil)
  or not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local oc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local c=Duel.SelectMatchingCard(tp,s.high,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
 if not c or not oc then return end
 s.apply(c,e:GetHandler(),EFFECT_UPDATE_ATTACK,math.floor(math.max(0,oc:GetBaseAttack())/2))
 local effects,options={},{}
 local own={oc:GetOwnEffects()}
 for _,te in ipairs(own) do
  if s.copyable(te) then
   effects[#effects+1]=te
   options[#options+1]=te:GetDescription()
  end
 end
 if #effects==0 then return end
 local index=1
 if #effects>1 then index=Duel.SelectOption(tp,table.unpack(options))+1 end
 local te=effects[index]
 -- Create a new effect owned by the recipient, keeping the original requirement and operation.
 local ce=Effect.CreateEffect(c)
 ce:SetType(te:GetType())
 ce:SetCode(te:GetCode())
 ce:SetCategory(te:GetCategory())
 ce:SetDescription(te:GetDescription())
 local prop,prop2=te:GetProperty()
 ce:SetProperty(prop&~(EFFECT_FLAG_INITIAL|EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_COUNT_LIMIT),prop2 or 0)
 ce:SetRange(LOCATION_MZONE)
 local con,cost,tg=te:GetCondition(),te:GetCost(),te:GetTarget()
 if con then ce:SetCondition(con) end
 if cost then ce:SetCost(cost) end
 if tg then ce:SetTarget(tg) end
 ce:SetOperation(te:GetOperation())
 local value=te:GetValue()
 if value~=nil then ce:SetValue(value) end
 ce:SetCountLimit(1)
 ce:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(ce)
end
