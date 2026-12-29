--Toon Slifer the Sky Dragon
local s,id=GetID()
s.listed_names={190019367}
function s.initial_effect(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetCode(EFFECT_SUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 p:SetDescription(aux.Stringid(id,0))
 p:SetCondition(s.free)
 c:RegisterEffect(p)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 n:SetValue(190019367)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,1))
 e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.enabler(c)
 return c:IsMonster() and (c:IsType(TYPE_TOON) or c:IsRace(RACE_DIVINE))
end
function s.free(e,c,minc)
 if not c then return true end
 local tp=c:GetControler()
 return minc==0 and c:GetLevel()>4 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(s.enabler,tp,LOCATION_GRAVE,0,1,nil)
end
function s.payable(c)
 return c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.payable,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.payable,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.modify(c,tc,value,turns)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_UPDATE_ATTACK)
 a:SetValue(value)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,turns)
 tc:RegisterEffect(a)
end
function s.zero(tc)
 return tc:IsFaceup() and tc:IsAttack(0)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 for tc in aux.Next(g) do s.modify(c,tc,-2000,1) end
 Duel.AdjustInstantly()
 local dg=Duel.GetMatchingGroup(s.zero,tp,0,LOCATION_MZONE,nil)
 if #dg>0 then
  Duel.BreakEffect()
  Duel.Destroy(dg,REASON_EFFECT)
 end
 if c:IsFaceup() and c:IsRelateToEffect(e) then
  local ct=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
  if ct>0 then s.modify(c,c,1000*ct,2) end
 end
end
