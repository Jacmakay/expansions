-- Quandrafinales — Seraphim of Supreme Darkness (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 sp:SetOperation(s.spop)
 c:RegisterEffect(sp)

 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.enemy,tp,0,LOCATION_MZONE,1,nil) end
end

function s.pay(c)
 return c:IsAbleToGraveAsCost() and c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.pay,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.pay,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.origin(c,tp)
 return c:IsFaceup() and c:IsCode(190019635) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.origin,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.spop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.origin,tp,LOCATION_MZONE,0,1,1,nil,tp)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end


function s.enemy(c)
 return c:IsFaceup() and c:IsNotMaximumModeSide()
end

function s.zero(c)
 return s.enemy(c) and c:GetAttack()==0
end
function s.operation(e,tp)
 for tc in Duel.GetMatchingGroup(s.enemy,tp,0,LOCATION_MZONE,nil):Iter() do
  s.temp(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,-3000,2)
 end
 Duel.BreakEffect()
 local g=Duel.GetMatchingGroup(s.zero,tp,0,LOCATION_MZONE,nil)
 if #g>0 then Duel.Destroy(g:AddMaximumCheck(),REASON_EFFECT) end
end
