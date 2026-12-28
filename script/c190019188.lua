-- Encounter: Get Up Idiot!
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,e:GetHandler()) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,e:GetHandler())
 Duel.SendtoGrave(g,REASON_COST)
end

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end

s.listed_names={190019199}
function s.dawn(c)
 return c:IsFaceup() and c:IsCode(190019199)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.dawn,tp,LOCATION_MZONE,0,1,nil)
  and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsExistingMatchingCard(s.dawn,tp,LOCATION_MZONE,0,1,nil)
  or not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local c=Duel.SelectMatchingCard(tp,s.dawn,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local oc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
 if not c or not oc then return end
 s.apply(c,e:GetHandler(),EFFECT_UPDATE_ATTACK,math.max(0,oc:GetBaseAttack())+500)
 s.apply(c,e:GetHandler(),EFFECT_CANNOT_DIRECT_ATTACK,1)
end
