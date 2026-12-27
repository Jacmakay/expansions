-- Endless Darkness Purification
local s,id=GetID()
local U,B,J=190019201,89631139,190019200
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.recover(c)
 return c:IsMonster() and not c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_RITUAL) and c:IsAbleToHand()
  and (c:IsCode(U) or (c:IsLevel(8) and c:IsRace(RACE_DRAGON))
  or (c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_PSYCHIC)))
end
function s.boss(c)
 return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:IsLevelAbove(10)
end
function s.st(c)
 return c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsDestructable()
end
function s.operation(e,tp)
 if Duel.IsExistingMatchingCard(s.recover,tp,LOCATION_GRAVE,0,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.recover,tp,LOCATION_GRAVE,0,1,1,nil)
  if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
 end
 if Duel.IsExistingMatchingCard(s.boss,tp,LOCATION_MZONE,0,1,nil)
  and Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_ONFIELD,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_ONFIELD,1,1,nil)
  Duel.Destroy(g,REASON_EFFECT)
 end
end
