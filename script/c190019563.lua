--Servitor of Knowledge Ember
local s,id=GetID()
s.listed_names={160316023}
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 n:SetValue(160316023)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_DESTROY)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.valid(c)
 return c:IsMonster() and c:IsRace(RACE_PYRO|RACE_AQUA|RACE_THUNDER|RACE_DIVINE)
end
function s.recover(c)
 return s.valid(c) and not c:IsType(TYPE_EXTRA|TYPE_RITUAL) and c:IsAbleToHand()
end
--Do not spend the only card that can be added to hand.
function s.payable(c,tp)
 return s.valid(c) and c:IsAbleToDeckAsCost()
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.recover),tp,LOCATION_GRAVE,0,1,c)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.payable,tp,LOCATION_GRAVE,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.payable,tp,LOCATION_GRAVE,0,1,1,nil,tp)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recover,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.st(c)
 return c:IsSpellTrap() and c:IsDestructable()
end
function s.op(e,tp)
 local pool=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.recover),tp,LOCATION_GRAVE,0,nil)
 if #pool==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=pool:Select(tp,1,1,nil)
 if Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_SZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_SZONE,1,1,nil),REASON_EFFECT)
 end
end
