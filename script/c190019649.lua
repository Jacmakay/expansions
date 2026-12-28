local s,id=GetID()
function s.f(c,att,bottom) return c:IsMonster() and c:IsAttribute(att) and c:IsAbleToDeckOrExtraAsCost() and (not bottom or not c:IsType(TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)) end
function s.pair(g) return g:GetCount()==2 and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_LIGHT) and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_DARK) end
function s.pool(tp,b) return Duel.GetMatchingGroup(function(c) return s.f(c,ATTRIBUTE_LIGHT|ATTRIBUTE_DARK,b) end,tp,LOCATION_GRAVE,0,nil) end
function s.other(c,first,b)
 return c~=first and ((first:IsAttribute(ATTRIBUTE_LIGHT) and s.f(c,ATTRIBUTE_DARK,b)) or (first:IsAttribute(ATTRIBUTE_DARK) and s.f(c,ATTRIBUTE_LIGHT,b)))
end
function s.first(c,tp,b)
 return s.f(c,ATTRIBUTE_LIGHT|ATTRIBUTE_DARK,b) and Duel.IsExistingMatchingCard(s.other,tp,LOCATION_GRAVE,0,1,c,c,b)
end
function s.can(tp,b)
 return Duel.IsExistingMatchingCard(s.first,tp,LOCATION_GRAVE,0,1,nil,tp,b)
end
function s.pay(tp,b)
 local g=Duel.SelectMatchingCard(tp,s.first,tp,LOCATION_GRAVE,0,1,1,nil,tp,b)
 local first=g:GetFirst()
 if not first then return end
 local h=Duel.SelectMatchingCard(tp,s.other,tp,LOCATION_GRAVE,0,1,1,first,first,b)
 g:Merge(h)
 if g:GetCount()==2 then
  Duel.SendtoDeck(g,nil,b and SEQ_DECKBOTTOM or SEQ_DECKSHUFFLE,REASON_COST)
  if b then Duel.SortDeckbottom(tp,tp,2) end
 end
end
function s.spcon(e,c) if not c then return true end local tp=c:GetControler() return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and s.can(tp,true) end
function s.spop(e,tp) s.pay(tp,true) end
function s.initial_effect(c)
local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 p:SetRange(LOCATION_HAND)
 p:SetCondition(s.spcon)
 p:SetOperation(s.spop)
 c:RegisterEffect(p)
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
 if chk==0 then return s.can(tp,false) end s.pay(tp,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil) end
end
function s.operation(e,tp)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and e:GetHandler():IsRelateToEffect(e) then local a=Effect.CreateEffect(e:GetHandler()) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(1000) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) e:GetHandler():RegisterEffect(a) end
end
