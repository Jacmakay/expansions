-- Greater Titan Spirit Ancestor Harpanima
local s,id=GetID()
function s.initial_effect(c)

 c:EnableReviveLimit()
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
 a:SetDescription(aux.Stringid(id,1))
 a:SetRange(LOCATION_MZONE)
 a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 a:SetValue(1)
 c:RegisterEffect(a)
 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_FIELD)
 b:SetRange(LOCATION_MZONE)
 b:SetTargetRange(LOCATION_MZONE,0)
 b:SetTarget(function(e,x) return x:IsFaceup() and s.wind(x) end)
 b:SetCode(EFFECT_UPDATE_ATTACK)
 b:SetValue(function(e) return 500*Duel.GetMatchingGroupCount(function(x) return x:IsFaceup() and x:IsSpell() and x:IsType(TYPE_EQUIP) end,e:GetHandlerPlayer(),LOCATION_SZONE,0,nil) end)
 c:RegisterEffect(b)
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
function s.wind(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_PSYCHIC) end

function s.rec(c) return s.wind(c) and c:IsAbleToDeckAsCost() end
function s.union(c) return s.wind(c) and c:IsType(TYPE_UNION) and not c:IsForbidden() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.rec,tp,LOCATION_GRAVE,0,nil)
 local u=Duel.GetMatchingGroup(s.union,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return #g>=2 and #u>0 and (#g>2 or u:IsExists(function(x) return not g:IsContains(x) end,1,nil)) end
 local sg=Group.CreateGroup()
 for i=1,2 do
  local pool=g:Filter(function(x) return #u>1 or not u:IsContains(x) end,nil)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local x=pool:Select(tp,1,1,nil):GetFirst()
  sg:AddCard(x)
  g:RemoveCard(x)
  u:RemoveCard(x)
 end
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
end
function s.op(e,tp)
 local n=0
 for i=1,2 do
  if Duel.GetLocationCount(tp,LOCATION_SZONE)<1 or not Duel.IsPlayerCanDraw(tp,i) then break end
  local u=Duel.GetMatchingGroup(s.union,tp,LOCATION_GRAVE,0,nil)
  if #u==0 or (i==2 and not Duel.SelectYesNo(tp,aux.Stringid(id,2))) then break end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
  local x=u:Select(tp,1,1,nil):GetFirst()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
  if not tc or not Duel.Equip(tp,x,tc,true,true) then break end
  local mt=x:GetMetatable()
  if mt and type(mt.eqeffect)=="function" then mt.eqeffect(x,tc) end
  local l=Effect.CreateEffect(x)
  l:SetType(EFFECT_TYPE_SINGLE)
  l:SetCode(EFFECT_EQUIP_LIMIT)
  l:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  l:SetValue(function(_,y) return y==tc end)
  l:SetReset(RESET_EVENT|RESETS_STANDARD)
  x:RegisterEffect(l)
  local b=l:Clone()
  b:SetCode(EFFECT_UNION_STATUS)
  b:SetValue(1)
  x:RegisterEffect(b)
  n=n+1
 end
 if n>0 then Duel.EquipComplete() Duel.BreakEffect() Duel.Draw(tp,n,REASON_EFFECT) end
end
