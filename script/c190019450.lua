-- Juragen, Harbinger of Knowledge
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_INDESTRUCTABLE_BATTLE then slot=7
 elseif code==EFFECT_SEND_REPLACE then slot=6
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019450,slot))
 return e
end
function s.initial_effect(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetValue(1)
 c:RegisterEffect(packProtectionHint(p))
 local b=p:Clone()
 b:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 b:SetValue(function(e,other)
  return other and other:IsSummonType(SUMMON_TYPE_SPECIAL) and other:IsSummonLocation(LOCATION_GRAVE)
 end)
 c:RegisterEffect(packProtectionHint(b))
 -- Do not block IsAbleToHand/IsAbleToDeck checks in any zone.
 local r=Effect.CreateEffect(c)
 r:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 r:SetCode(EFFECT_SEND_REPLACE)
 r:SetRange(LOCATION_MZONE)
 r:SetTarget(s.prevent)
 c:RegisterEffect(packProtectionHint(r))
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DRAW|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.prevent(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then
  return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsReason(REASON_EFFECT)
   and not c:IsReason(REASON_COST) and (c:GetDestination()&(LOCATION_HAND|LOCATION_DECK))~=0
 end
 return true
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=8
   and Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>=3 and Duel.IsPlayerCanDraw(tp,2)
 end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.destroyable(c)
 return c:IsFaceup() and c:IsDestructable()
end
function s.spell(c)
 return c:IsSpell() and not c:IsPublic()
end
function s.operation(e,tp)
 if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 or Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)<3 then return end
 Duel.SortDecktop(tp,tp,5)
 Duel.SortDecktop(tp,1-tp,3)
 Duel.BreakEffect()
 if Duel.Draw(tp,2,REASON_EFFECT)~=2 then return end
 if not Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_HAND,0,1,nil)
  or not Duel.IsExistingMatchingCard(s.destroyable,tp,0,LOCATION_MZONE,1,nil)
  or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local g=Duel.SelectMatchingCard(tp,s.spell,tp,LOCATION_HAND,0,1,1,nil)
 Duel.ConfirmCards(1-tp,g)
 Duel.ShuffleHand(tp)
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local dg=Duel.SelectMatchingCard(tp,s.destroyable,tp,0,LOCATION_MZONE,1,1,nil)
 if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
end
