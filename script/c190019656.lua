-- Toon Dawn Fragment Gandora-G
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(Cost.PayLP(1/2))
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.f(c) return c:IsFaceup() and c:IsDestructable() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.f,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
 local n=Duel.Destroy(g,REASON_EFFECT)
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local bonus=500*n+300*Duel.GetMatchingGroupCount(Card.IsCode,tp,LOCATION_GRAVE,0,nil,190019661)
 if bonus==0 then return end
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(bonus)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(a)
end
