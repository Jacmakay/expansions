local s,id=GetID()
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_FIELD)
 n:SetCode(EFFECT_SPSUMMON_PROC)
 n:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 n:SetRange(LOCATION_HAND)
 n:SetCondition(s.sc)
 n:SetOperation(s.so)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) and Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.trap,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local g=Duel.SelectMatchingCard(tp,s.trap,tp,LOCATION_GRAVE,0,1,1,nil)
 local tc=g:GetFirst()
 if tc and Duel.SSet(tp,tc)>0 and tc:IsCode(160020060) then
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local dg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.Destroy(dg,REASON_EFFECT) end
end
function s.trap(c) return c:IsType(TYPE_TRAP) and c:IsSSetable() end
function s.mat(c) return c:IsAbleToGraveAsCost() and (c:IsType(TYPE_TRAP) or (c:IsRace(RACE_GALAXY) and c:IsAttribute(ATTRIBUTE_DARK))) end
function s.sc(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.mat,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,c)
end
function s.so(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.mat,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,c),REASON_COST)
end
