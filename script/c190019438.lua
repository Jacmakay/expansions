-- Reich Heart Samsara The Servitor of Time / DARK Level 8 Warrior/Fusion
-- [REQUIREMENT] Opponent 4+ GY cards, send 1 Warrior in hand to GY.
-- [EFFECT] Turn all opposing monsters face-up Defense, then move 4 monster cards
-- from opponent GY to top of their Deck in chosen order.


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
 e1:SetCategory(CATEGORY_POSITION|CATEGORY_TODECK)
 e1:SetCondition(s.condition)
 e1:SetCost(s.cost)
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
function s.discardfilter(c) return c:IsMonster() and c:IsRace(RACE_WARRIOR) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.discardfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.discardfilter,tp,LOCATION_HAND,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.oppmonster(c) return c:IsMonster() and c:IsCanChangePosition() end
function s.gymonster(c) return c:IsMonster() and c:IsAbleToDeck() end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local mons=Duel.GetMatchingGroup(s.oppmonster,tp,0,LOCATION_MZONE,nil)
 if #mons>0 then Duel.ChangePosition(mons,POS_FACEUP_DEFENSE) end
 local gg=Duel.GetMatchingGroup(s.gymonster,tp,0,LOCATION_GRAVE,nil)
 if #gg<4 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local sel=gg:Select(tp,4,4,nil)
 if Duel.SendtoDeck(sel,1-tp,SEQ_DECKTOP,REASON_EFFECT)>1 then
  local moved=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_DECK)
  if #moved>1 then Duel.SortDecktop(tp,1-tp,#moved) end
 end
end
