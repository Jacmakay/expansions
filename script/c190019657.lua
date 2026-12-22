-- Toon Dawn Fragment Exodia
local s,id=GetID()
function s.initial_effect(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetCode(EFFECT_SUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 p:SetCondition(s.sumcon)
 p:SetOperation(s.sumop)
 c:RegisterEffect(p)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id) e:SetCost(s.cost) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.mat(c,tp)
 return c:IsMonster() and c:IsLevel(8,10) and c:IsAbleToGraveAsCost()
  and (c:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or c:IsLocation(LOCATION_MZONE) and c:IsFaceup())
end
function s.sumcon(e,c,minc)
 if not c then return true end
 local tp=c:GetControler()
 return (minc or 0)==0 and Duel.IsExistingMatchingCard(s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,1,c,tp)
end
function s.sumop(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,c,tp)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.op(e,tp)
 local c=e:GetHandler()
 Duel.Recover(tp,math.floor(Duel.GetLP(tp)/2),REASON_EFFECT)
 local n=Duel.GetMatchingGroupCount(Card.IsCode,tp,LOCATION_GRAVE,0,nil,190019661)
 if c:IsFaceup() and c:IsRelateToEffect(e) and n>0 then
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(n*1000)
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(a)
 end
 Duel.BreakEffect()
 local g=Duel.GetMatchingGroup(Card.IsDestructable,tp,0,LOCATION_SZONE|LOCATION_FZONE,nil)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
