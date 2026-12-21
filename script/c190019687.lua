local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local l=Effect.CreateEffect(c)
 l:SetType(EFFECT_TYPE_SINGLE)
 l:SetCode(EFFECT_EQUIP_LIMIT)
 l:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 l:SetValue(function(e,c) return s.filter(c) end)
 c:RegisterEffect(l)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_EQUIP)
 a:SetCode(EFFECT_UPDATE_ATTACK)
 a:SetValue(2500)
 c:RegisterEffect(a)
 local p=a:Clone()
 p:SetCode(EFFECT_PIERCE)
 p:SetValue(1)
 c:RegisterEffect(p)
 local b=a:Clone()
 b:SetCode(EFFECT_ATTACK_ALL)
 b:SetCondition(function(e) local t=e:GetHandler():GetEquipTarget() return t and t:IsCode(190019680) end)
 b:SetValue(1)
 c:RegisterEffect(b)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.filter(c) return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_LIGHT) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 local t=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,c):GetFirst()
 if not t or not Duel.Equip(tp,c,t) then return end
 if t:IsCode(190019680) then
  Duel.BreakEffect()
  local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
  if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 end
end
