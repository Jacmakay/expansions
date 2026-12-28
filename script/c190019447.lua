-- Time's Chronological Rupture / Normal Spell
-- [REQUIREMENT] Opponent has 5+ GY cards.
-- [EFFECT] Shuffle up to 5 of those into Deck; opponent face-up monsters
-- lose 300 ATK per card actually returned, until end of turn.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_ATKCHANGE)
 e1:SetCondition(s.condition)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.condition(e,tp)
 return Duel.GetFieldGroupCount(tp,0,LOCATION_GRAVE)>=5
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_GRAVE,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local sg=g:Select(tp,1,math.min(5,#g),nil)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 local moved=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_DECK)
 local ct=#moved
 if ct==0 then return end
 local field=Duel.GetMatchingGroup(s.faceup,tp,0,LOCATION_MZONE,nil)
 for tc in aux.Next(field) do
  local ex=Effect.CreateEffect(e:GetHandler())
  ex:SetType(EFFECT_TYPE_SINGLE)
  ex:SetCode(EFFECT_UPDATE_ATTACK)
  ex:SetValue(-300*ct)
  ex:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  tc:RegisterEffect(ex)
 end
end
function s.faceup(c) return c:IsFaceup() and c:IsMonster() end
