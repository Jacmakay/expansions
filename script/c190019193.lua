-- Encounter: The Friends You Made Along the Way
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end

function s.big(c)
 return c:IsFaceup() and c:IsAttackAbove(4000)
end
function s.different(c,g)
 return g:IsExists(function(tc,c) return not tc:IsCode(c:GetCode()) end,1,c,c)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 if chk==0 then return Duel.IsExistingMatchingCard(s.big,tp,0,LOCATION_MZONE,1,nil)
  and g:IsExists(s.different,1,nil,g) end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 if #g<2 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local c=g:Select(tp,1,1,nil):GetFirst()
 g:RemoveCard(c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local other=g:Select(tp,1,1,nil):GetFirst()
 if not other then return end
 s.apply(c,e:GetHandler(),EFFECT_UPDATE_ATTACK,math.max(0,other:GetBaseAttack()))
 s.apply(c,e:GetHandler(),EFFECT_PIERCE,1)
end
