-- Gloria Proto Suit Lupus 00
local s,id=GetID()
function s.initial_effect(c)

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

function s.ok(c) return c:IsSpell() and c:IsDestructable() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.ok,tp,LOCATION_SZONE,0,1,nil) and Duel.IsExistingMatchingCard(s.ok,tp,0,LOCATION_SZONE,1,nil) end
end
function s.op(e,tp)
 local a=Duel.GetMatchingGroup(s.ok,tp,LOCATION_SZONE,0,nil)
 local b=Duel.GetMatchingGroup(s.ok,tp,0,LOCATION_SZONE,nil)
 if #a==0 or #b==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=a:Select(tp,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 g:Merge(b:Select(tp,1,1,nil))
 Duel.Destroy(g,REASON_EFFECT)
end
