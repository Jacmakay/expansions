-- Juragen, Harbinger of Knowledge / LIGHT Level 11 Spellcaster
-- Continuous: cannot be destroyed or returned by card effects; cannot be
-- destroyed in battle with monsters Special Summoned from GY.
-- [REQUIREMENT] Send 3 top cards from own Deck to GY.
-- [EFFECT] Sort top 5 own and top 3 opponent Deck; draw 2. Optionally reveal
-- a Spell Card in hand to destroy opponent face-up monster.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CANNOT_TO_HAND)
 c:RegisterEffect(e2)
 local e3=e1:Clone()
 e3:SetCode(EFFECT_CANNOT_TO_DECK)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e4:SetValue(s.battleind)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_IGNITION)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCountLimit(1)
 e5:SetCategory(CATEGORY_DECKDES|CATEGORY_DRAW|CATEGORY_DESTROY)
 e5:SetCost(s.cost)
 e5:SetOperation(s.operation)
 c:RegisterEffect(e5)
end
function s.battleind(e,bc)
 return bc and bc:IsSummonType(SUMMON_TYPE_SPECIAL) and bc:IsSummonLocation(LOCATION_GRAVE)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.spellfilter(c) return c:IsType(TYPE_SPELL) end
function s.faceupmonster(c) return c:IsMonster() and c:IsFaceup() and c:IsDestructable() end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local own=math.min(5,Duel.GetFieldGroupCount(tp,LOCATION_DECK,0))
 local opp=math.min(3,Duel.GetFieldGroupCount(tp,0,LOCATION_DECK))
 if own>1 then Duel.SortDecktop(tp,tp,own) end
 if opp>1 then Duel.SortDecktop(tp,1-tp,opp) end
 Duel.Draw(tp,2,REASON_EFFECT)
 if not Duel.IsExistingMatchingCard(s.spellfilter,tp,LOCATION_HAND,0,1,nil)
   or not Duel.IsExistingMatchingCard(s.faceupmonster,tp,0,LOCATION_MZONE,1,nil) then return end
 if not Duel.SelectEffectYesNo(tp,e:GetHandler()) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local sg=Duel.SelectMatchingCard(tp,s.spellfilter,tp,LOCATION_HAND,0,1,1,nil)
 Duel.ConfirmCards(1-tp,sg)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local mg=Duel.SelectMatchingCard(tp,s.faceupmonster,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.Destroy(mg,REASON_EFFECT)
end
