-- Overlimit Chaos End
-- Creation Pack 3 Over Tempest
local s,id=GetID()
-- LEGEND Spell: deck construction classification is separate from this effect script.
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_TODECK)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.filter(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK) and c:IsAbleToDeckOrExtraAsCost()
end
function s.valid(g)
 return g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_LIGHT)>=3
  and g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_DARK)>=3
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return #g>=6 and aux.SelectUnselectGroup(g,e,tp,6,6,s.valid,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,6,6,s.valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.operation(e,tp)
 local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 Duel.BreakEffect()
 -- Collect after destruction, including newly sent cards. Return to each owner's deck.
 local gg=Duel.GetFieldGroup(tp,LOCATION_GRAVE,LOCATION_GRAVE)
 if #gg>0 then Duel.SendtoDeck(gg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 Duel.BreakEffect()
 local a,b=Duel.GetLP(tp),Duel.GetLP(1-tp)
 Duel.SetLP(tp,math.floor(a/2))
 Duel.SetLP(1-tp,math.floor(b/2))
end
