local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(0)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_FIELD)
 a:SetCode(EFFECT_UPDATE_ATTACK)
 a:SetRange(LOCATION_FZONE)
 a:SetTargetRange(LOCATION_MZONE,0)
 a:SetValue(function(e,c) return c:GetLevel()*100 end)
 a:SetReset(RESET_EVENT+RESETS_STANDARD)
 c:RegisterEffect(a)
end
