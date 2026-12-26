-- Zero Destruction Final Geas
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=math.min(2,Duel.GetMatchingGroupCount(Card.IsFaceup,tp,0,LOCATION_MZONE,nil))
 local g=Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,e:GetHandler())
 if chk==0 then return #g>0 and n>0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local sg=g:Select(tp,1,n,nil)
 e:SetLabel(#sg)
 Duel.SendtoGrave(sg,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp)
 local n=e:GetLabel()
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 if #g<n then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local sg=g:Select(tp,n,n,nil)
 for tc in aux.Next(sg) do
  local a=Effect.CreateEffect(e:GetHandler())
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetCode(EFFECT_SET_ATTACK_FINAL)
  a:SetValue(0)
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  tc:RegisterEffect(a)
  local b=a:Clone()
  b:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
  b:SetProperty(EFFECT_FLAG_CLIENT_HINT)
  b:SetDescription(aux.Stringid(id,1))
  b:SetValue(1)
  tc:RegisterEffect(b)
 end
end
