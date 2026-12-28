-- Xtrella Mode WOTA (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 c:RegisterEffect(sp)

 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SET)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and (Duel.IsExistingMatchingCard(s.settable,tp,LOCATION_GRAVE,0,1,nil) or Duel.IsExistingMatchingCard(s.handtrap,tp,LOCATION_HAND,0,1,nil)) end
end

function s.trap(c)
 return c:IsType(TYPE_TRAP)
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.trap,tp,LOCATION_GRAVE,0,1,nil)
end
function s.settable(c)
 return s.trap(c) and c:IsSSetable()
end
function s.handtrap(c)
 return s.trap(c) and c:IsAbleToGraveAsCost() and c:IsSSetable()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local f=Duel.IsExistingMatchingCard(s.settable,tp,LOCATION_GRAVE,0,1,nil) and Card.IsAbleToGraveAsCost or s.handtrap
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.operation(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<1 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local g=Duel.SelectMatchingCard(tp,s.settable,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SSet(tp,g) end
end
