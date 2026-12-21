-- Wish of OuTerverSe — Emperor of Unwritten Realities [L] (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(160022200)
 c:RegisterEffect(n)

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetRange(LOCATION_MZONE)
 p:SetTargetRange(LOCATION_MZONE,0)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetCondition(Maximum.sideCon)
 p:SetTarget(function(_,tc) return tc:IsMaximumMode() end)
 p:SetValue(aux.indoval)
 c:RegisterEffect(p)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCondition(function(e) return e:GetHandler():IsMaximumMode() end)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 c:AddSideMaximumHandler(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.enemy,tp,0,LOCATION_MZONE,1,nil) end
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end

s.MaximumSide="Left"
function s.enemy(c)
 return c:IsFaceup() and c:IsNotMaximumModeSide() and c:CanChangeIntoTypeRush(RACE_FAIRY)
end
function s.operation(e,tp)
 for tc in Duel.GetMatchingGroup(s.enemy,tp,0,LOCATION_MZONE,nil):Iter() do
  s.temp(tc,e:GetHandler(),EFFECT_CHANGE_RACE,RACE_FAIRY,2)
 end
end
