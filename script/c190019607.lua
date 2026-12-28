-- Ishvalin The Demonic Sage Greater Titan (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)

 local sp=Effect.CreateEffect(c)
 sp:SetType(EFFECT_TYPE_FIELD)
 sp:SetCode(EFFECT_SPSUMMON_PROC)
 sp:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 sp:SetRange(LOCATION_HAND)
 sp:SetCondition(s.spcon)
 c:RegisterEffect(sp)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCategory(CATEGORY_POSITION|CATEGORY_TOHAND)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end

function s.getback(tp)
 local g=Duel.GetMatchingGroup(function(c) return c:IsCode(190019606) and c:IsAbleToHand() end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) end
end

function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(
  function(tc) return tc:IsFaceup() and tc:IsRace(RACE_SPELLCASTER) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.flip(c)
 return c:IsFaceup() and c:IsCanTurnSet()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.flip,tp,0,LOCATION_MZONE,1,nil) end
end

function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEDOWN)
 local g=Duel.SelectMatchingCard(tp,s.flip,tp,0,LOCATION_MZONE,1,1,nil)
 if #g>0 and Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0 then
  Duel.BreakEffect()
  s.getback(tp)
 end
end
