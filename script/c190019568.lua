-- Soul Dragon Vekoa
local s,id=GetID()
function s.initial_effect(c)

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SPSUM_PARAM)
 p:SetRange(LOCATION_HAND)
 p:SetTargetRange(POS_FACEUP_DEFENSE,0)
 p:SetCondition(function(e,x)
  if not x then return true end
  local tp=x:GetControler()
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(
   function(m) return m:IsFaceup() and m:IsLevel(4) end,tp,LOCATION_MZONE,0,1,nil)
 end)
 c:RegisterEffect(p)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeckAsCost,tp,LOCATION_GRAVE,0,nil)
 local function valid(sg) return #sg==4 and s.available(e,tp,sg) end
 if chk==0 then
  return #g>=4 and s.available(e,tp,nil)
   and aux.SelectUnselectGroup(g,e,tp,4,4,valid,0)
 end
 local sg=aux.SelectUnselectGroup(g,e,tp,4,4,valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.st(c) return c:IsSpellTrap() end
function s.available(e,tp)
 return Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_ONFIELD,1,nil)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_ONFIELD,1,1,nil)
 if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 then return end
 if Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)>0 and Duel.IsPlayerCanDraw(tp,1)
  and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local own=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,nil)
  if Duel.Destroy(own,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
 end
end
