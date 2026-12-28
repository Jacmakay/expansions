-- Rise X The Servant of Time / FIRE Level 4 Warrior
-- [REQUIREMENT] Shuffle a Level 4 Warrior from your GY into Deck.
-- [EFFECT] Mill bottom 4 opponent Deck cards. Protect and boost all your Level 4 monsters
-- by 1500 ATK through the end of the opponent's next turn.
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019435,slot))
 return e
end
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_DECKDES|CATEGORY_ATKCHANGE)
 e1:SetCost(s.cost)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.gyfilter(c)
 return c:IsMonster() and c:IsLevel(4) and c:IsRace(RACE_WARRIOR) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 -- Deck index 0 is the bottom; this avoids confusing bottom-mill with top-mill.
 local dg=Duel.GetFieldGroup(1-tp,LOCATION_DECK,0)
 local cards={}
 for tc in aux.Next(dg) do cards[#cards+1]=tc end
 table.sort(cards,function(a,b) return a:GetSequence()<b:GetSequence() end)
 local togy=Group.CreateGroup()
 for i=1,math.min(4,#cards) do togy:AddCard(cards[i]) end
 if #togy>0 then Duel.SendtoGrave(togy,REASON_EFFECT) end
 local g=Duel.GetMatchingGroup(s.lvfour,tp,LOCATION_MZONE,0,nil)
 for tc in aux.Next(g) do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(1500)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
  tc:RegisterEffect(e1)
  local e2=e1:Clone()
  e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
  e2:SetValue(1)
  tc:RegisterEffect(packProtectionHint(e2))
 end
end
function s.lvfour(c) return c:IsFaceup() and c:IsMonster() and c:IsLevel(4) end
