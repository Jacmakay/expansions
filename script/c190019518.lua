-- Gloria Proto Suit Ristella
local s,id=GetID()
function s.initial_effect(c)

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 p:SetRange(LOCATION_HAND)
 p:SetCondition(function(e,c)
  if not c then return true end
  local tp=c:GetControler()
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.light,tp,LOCATION_MZONE,0,1,nil)
 end)
 c:RegisterEffect(p)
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

function s.light(c)
 return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_GALAXY)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckAsCost,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeckAsCost,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.light,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or Duel.GetLocationCount(tp,LOCATION_SZONE)<1 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local tc=Duel.SelectMatchingCard(tp,s.light,tp,LOCATION_MZONE,0,1,1,c):GetFirst()
 if tc and Duel.Equip(tp,c,tc,true) then
  local l=Effect.CreateEffect(c)
  l:SetType(EFFECT_TYPE_SINGLE)
  l:SetCode(EFFECT_EQUIP_LIMIT)
  l:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  l:SetValue(function(_,x) return x==tc end)
  l:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(l)
  local u=l:Clone()
  u:SetCode(EFFECT_UNION_STATUS)
  u:SetValue(1)
  c:RegisterEffect(u)
  s.eqeffect(c,tc)
 end
end
function s.eqeffect(c,tc)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_EQUIP)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetProperty(EFFECT_FLAG_CLIENT_HINT)
 p:SetDescription(aux.Stringid(id,1))
 p:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
 p:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(p)
 for _,code in ipairs({EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do
  local q=p:Clone()
  q:SetProperty(0)
  q:SetCode(code)
  q:SetValue(function(e,x,rp,reason,re) return rp==1-e:GetHandlerPlayer() and (reason&REASON_EFFECT)~=0 end)
  c:RegisterEffect(q)
 end
end
