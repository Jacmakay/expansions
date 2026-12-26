-- Assit!!!! The Big 3!
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.ok(c) return (c:IsFacedown() or (c:HasLevel() and c:IsLevelBelow(9))) and c:IsDestructable() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.ok,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local tc=Duel.SelectMatchingCard(tp,s.ok,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
 if not tc then return end
 local v=tc:GetTextAttack()
 if Duel.Destroy(tc,REASON_EFFECT)==0 or not Duel.GetOperatedGroup():IsContains(tc) or v<=0 or not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_UPDATE_ATTACK)
 a:SetValue(v)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
 c:RegisterEffect(a)
end
