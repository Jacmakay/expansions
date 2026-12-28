--Shaddoll Hedgehog
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.dark(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_SPELLCASTER)
end
function s.costfilter(c)
 return s.dark(c) and c:IsAbleToDeckAsCost()
end
function s.handfilter(c)
 return s.dark(c) and c:IsAbleToGraveAsCost()
end
function s.anyhand(c)
 return c:IsAbleToGraveAsCost()
end
function s.monhand(c)
 return c:IsMonster() and c:IsAbleToGraveAsCost()
end
function s.anydeck(c)
 return c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.recoverfilter(c)
 return c:IsCode(190019805,190019806) and c:IsAbleToHand()
end
function s.recover(e,tp)
 if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.recoverfilter),tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.recoverfilter),tp,LOCATION_GRAVE,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
end
function s.discard_recoverable(c)
 return s.anyhand(c) and s.filter(c)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local hasgy=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,nil)
 local cf=hasgy and s.anyhand or s.discard_recoverable
 if chk==0 then return Duel.IsExistingMatchingCard(cf,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,cf,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.filter(c)
 return ((s.dark(c) and c:IsLevelAbove(4)) or c:IsCode(190019805)) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return (Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,nil) or Duel.IsExistingMatchingCard(s.discard_recoverable,tp,LOCATION_HAND,0,1,nil)) end
 
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
