local s,id=GetID()
function s.rel(c) return c:IsFaceup() and (c:GetAttack()==3000 or c:GetAttack()==0) end
function s.initial_effect(c)
local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE)
 a:SetCode(EFFECT_SUMMON_PROC)
 a:SetCondition(s.sumcon)
 a:SetOperation(s.sumop)
 c:RegisterEffect(a)
 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_SINGLE)
 b:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
 b:SetValue(1)
 c:RegisterEffect(b)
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
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_MZONE,1,nil) end
end
function s.operation(e,tp)
 local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_MZONE,1,1,nil)
 local tc=g:GetFirst()
 if tc then local atk=math.max(0,tc:GetBaseAttack()) if Duel.Destroy(tc,REASON_EFFECT)>0 then Duel.Recover(tp,atk,REASON_EFFECT) end end
end
function s.sumcon(e,c,minc)
 if not c then return true end
 local tp=c:GetControler()
 return minc<=1 and Duel.CheckTribute(c,1,1,Duel.GetMatchingGroup(s.rel,tp,LOCATION_MZONE,0,nil))
end
function s.sumop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.SelectTribute(tp,c,1,1,Duel.GetMatchingGroup(s.rel,tp,LOCATION_MZONE,0,nil))
 c:SetMaterial(g) Duel.Release(g,REASON_SUMMON|REASON_MATERIAL)
end
