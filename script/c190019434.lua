-- Reich X The Servant of Time / DARK Level 4 Warrior
-- [REQUIREMENT] Send 1 Warrior monster from your hand to the GY.
-- [EFFECT] Draw 1; mill top 4 of opponent's Deck. If one was a monster, draw 1.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCategory(CATEGORY_DRAW|CATEGORY_DECKDES)
 e1:SetCost(s.cost)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.costfilter(c) return c:IsMonster() and c:IsRace(RACE_WARRIOR) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 local dg=Duel.GetDecktopGroup(1-tp,4)
 if #dg>0 then
  Duel.SendtoGrave(dg,REASON_EFFECT)
  local moved=Duel.GetOperatedGroup()
  if moved:IsExists(function(c)
    return c:IsMonster() and c:IsLocation(LOCATION_GRAVE) and c:IsControler(1-tp)
   end,1,nil) then
   Duel.Draw(tp,1,REASON_EFFECT)
  end
 end
end
