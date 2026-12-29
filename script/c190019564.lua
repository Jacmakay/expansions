--Servitor of Knowledge Icelyn
local s,id=GetID()
s.listed_names={160210064}
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 n:SetValue(160210064)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_POSITION)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.valid(c)
 return c:IsMonster() and c:IsRace(RACE_PYRO|RACE_AQUA|RACE_THUNDER|RACE_DIVINE)
end
function s.payable(c)
 return s.valid(c) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.payable,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.payable,tp,LOCATION_GRAVE,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.flip(c)
 return c:IsFaceup() and c:IsCanTurnSet()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.flip,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,1-tp,LOCATION_MZONE)
end
function s.op(e,tp)
 if not Duel.IsExistingMatchingCard(s.flip,tp,0,LOCATION_MZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
 local g=Duel.SelectMatchingCard(tp,s.flip,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
end
