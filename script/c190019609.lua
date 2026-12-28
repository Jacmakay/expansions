-- Dark Dragias — Borragias | Rush Duel
local s,id=GetID()
function s.initial_effect(c)

 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 sp:SetOperation(s.spop)
 c:RegisterEffect(sp)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.pay(tc,tp)
 return (tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsRace(RACE_DRAGON|RACE_HIGHDRAGON)) and tc:IsAbleToGraveAsCost()
  and (tc:IsLocation(LOCATION_HAND) or tc:IsFaceup()) and Duel.GetMZoneCount(tp,tc)>0
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.pay,tp,LOCATION_HAND|LOCATION_MZONE,0,1,c,tp)
end
function s.spop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.pay,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,e:GetHandler(),tp)
 Duel.SendtoGrave(g,REASON_COST)
end

function s.recycle(c)
 return c:IsAbleToDeckOrExtraAsCost() and (c:IsRace(RACE_DRAGON))
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,2,2,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.temp(c,source,code,value)
 local ef=Effect.CreateEffect(source)
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(code)
 if value~=nil then ef:SetValue(value) end
 ef:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(ef)
end

function s.enemy(tc)
 return tc:IsFaceup() and tc:IsNotMaximumModeSide()
end
function s.enemies(tp)
 return Duel.GetMatchingGroup(s.enemy,tp,0,LOCATION_MZONE,nil)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
end

function s.operation(e,tp)
 local c=e:GetHandler()

 if #s.enemies(tp)==0 or Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))==0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil),REASON_EFFECT)
 else
  for tc in aux.Next(s.enemies(tp)) do s.temp(tc,c,EFFECT_UPDATE_ATTACK,-1500) end
 end
end
