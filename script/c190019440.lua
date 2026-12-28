-- Rium Heart Samasara The Servitor of Time / DARK Level 8 Warrior/Fusion
-- [REQUIREMENT] Opponent has 4+ GY cards.
-- [EFFECT] Shuffle up to 4 opponent GY cards. Gain half combined ATK of
-- shuffled monsters and up to 3 attacks on monsters this turn.


local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 -- Fusion Materials: 2 Level 4 Warriors with 1500 (current) ATK.
 Fusion.AddProcFunRep(c,s.matfilter,2,true)
 -- Contact Fusion by shuffling two eligible face-up monsters into your Deck.
 Fusion.AddContactProc(c,s.contactfilter,s.contactop,nil,nil,SUMMON_TYPE_FUSION,nil)
 
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_ATKCHANGE)
 e1:SetCondition(s.condition)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)

end
function s.matfilter(c,fc,sumtype,tp)
 return c:IsMonster() and c:IsRace(RACE_WARRIOR) and c:IsLevel(4) and c:IsAttack(1500)
end
function s.contactmat(c)
 return c:IsFaceup() and s.matfilter(c) and c:IsAbleToDeckOrExtraAsCost()
end
function s.contactfilter(tp)
 return Duel.GetMatchingGroup(s.contactmat,tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp,c)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end


function s.condition(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_GRAVE)>=4 end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local gy=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_GRAVE,nil)
 if #gy<1 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local sg=gy:Select(tp,1,math.min(4,#gy),nil)
 local attack_by_card={}
 for tc in aux.Next(sg) do
  if tc:IsMonster() then attack_by_card[tc]=math.max(0,tc:GetAttack()) end
 end
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 local moved=Duel.GetOperatedGroup()
 local total=0
 for tc in aux.Next(moved) do
  if tc:IsLocation(LOCATION_DECK) then total=total+(attack_by_card[tc] or 0) end
 end
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsRelateToEffect(e) then
  local a=Effect.CreateEffect(c)
  a:SetType(EFFECT_TYPE_SINGLE)
  a:SetCode(EFFECT_UPDATE_ATTACK)
  a:SetValue(math.floor(total/2))
  a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(a)
  local ex=Effect.CreateEffect(c)
  ex:SetType(EFFECT_TYPE_SINGLE)
  ex:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
  ex:SetValue(2)
  ex:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(ex)
 end
end
