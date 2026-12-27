-- Aria Twin Chaos
local s,id=GetID()
function s.initial_effect(c)

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 p:SetRange(LOCATION_HAND)
 p:SetDescription(aux.Stringid(id,1))
 p:SetCondition(function(e,x)
  if x==nil then return true end
  local tp=x:GetControler()
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and s.enough(tp,1)
 end)
 p:SetOperation(function(e,tp) s.paypair(tp,1) end)
 c:RegisterEffect(p)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,0))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCondition(s.turn)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end

-- A dual-Attribute monster may fill either slot, but never both.
function s.ld(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK)
end
function s.pool(tp)
 return Duel.GetMatchingGroup(function(c) return s.ld(c) and c:IsAbleToDeckAsCost() end,tp,LOCATION_GRAVE,0,nil)
end
function s.enough(tp,n)
 local g=s.pool(tp)
 return #g>=2*n and g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_LIGHT)>=n
  and g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_DARK)>=n
end
function s.paypair(tp,n)
 local g=s.pool(tp)
 local chosen=Group.CreateGroup()
 for i=1,n do
  local spare=g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_DARK)>n
  local eligible=g:Filter(function(c)
   return c:IsAttribute(ATTRIBUTE_LIGHT) and (spare or not c:IsAttribute(ATTRIBUTE_DARK))
  end,nil)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local pick=eligible:Select(tp,1,1,nil)
  chosen:Merge(pick)
  g:Sub(pick)
 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 chosen:Merge(g:Filter(Card.IsAttribute,nil,ATTRIBUTE_DARK):Select(tp,n,n,nil))
 Duel.SendtoDeck(chosen,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.turn(e)
 local c=e:GetHandler()
 return c:IsStatus(STATUS_SPSUMMON_TURN)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=s.pool(tp)
 if chk==0 then return #g>0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(g:Select(tp,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_SZONE,1,nil)
   and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,nil)
 end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,1-tp,LOCATION_ONFIELD)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Group.CreateGroup()
 for _,loc in ipairs({LOCATION_SZONE,LOCATION_MZONE}) do
  if Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,loc,1,nil) then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
   g:Merge(Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,loc,1,1,nil))
  end
 end
 if #g==0 or Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetProperty(EFFECT_FLAG_CLIENT_HINT)
 x:SetDescription(aux.Stringid(id,2))
 x:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 x:SetValue(1)
 x:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(x)
end
