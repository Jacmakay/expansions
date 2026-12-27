-- Ultimas Blue-Eyes White Dragon
local s,id=GetID()
local U,B,J=190019201,89631139,190019200
function s.initial_effect(c)
 do
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetCode(EFFECT_ADD_RACE)
  x:SetRange(LOCATION_MZONE)
  x:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  x:SetValue(RACE_GALAXY)
  c:RegisterEffect(x)
 end
 do
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetCode(EFFECT_ADD_ATTRIBUTE)
  x:SetRange(LOCATION_MZONE)
  x:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  x:SetValue(ATTRIBUTE_LIGHT)
  c:RegisterEffect(x)
 end
 do
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE)
  x:SetCode(EFFECT_CHANGE_CODE)
  x:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
  x:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  x:SetValue(B)
  c:RegisterEffect(x)
 end

 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 p:SetDescription(aux.Stringid(id,1))
 p:SetRange(LOCATION_HAND)
 p:SetCondition(s.spcon)
 c:RegisterEffect(p)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.recycle(c)
 return c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=2
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,n,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,n,n,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(
  function(x) return x:IsFaceup() and x:IsCode(U) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.valid(c)
 return c:IsFaceup() and c:IsLevelBelow(9) and c:IsDestructable()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.valid,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.valid,tp,0,LOCATION_MZONE,1,1,nil)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
