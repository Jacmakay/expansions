local s,id=GetID()
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,c)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,c),REASON_COST)
end
function s.f(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.initial_effect(c)
local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 p:SetRange(LOCATION_HAND)
 p:SetCondition(s.spcon)
 p:SetOperation(s.spop)
 c:RegisterEffect(p)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,nil) end
end
function s.operation(e,tp)
 local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,1,nil)
 Duel.Destroy(g,REASON_EFFECT)
end
