-- Destruction's Regret / Normal Spell
-- [REQUIREMENT] Pay 900 LP.
-- [EFFECT] Shuffle 3 Level 1 OR Level 9 monsters from your GY into Deck.
-- Shuffle 1 opposing monster into its owner's Deck; if it was Level 9+
-- you may revive a Level 9 monster from your GY.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e1:SetCost(s.cost)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,900) end
 Duel.PayLPCost(tp,900)
end
function s.recfilter(c)
 return c:IsMonster() and (c:IsLevel(1) or c:IsLevel(9)) and c:IsAbleToDeck()
end
function s.oppfilter(c) return c:IsMonster() and c:IsAbleToDeck() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsExistingMatchingCard(s.recfilter,tp,LOCATION_GRAVE,0,3,nil)
   and Duel.IsExistingMatchingCard(s.oppfilter,tp,0,LOCATION_MZONE,1,nil)
 end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,4,PLAYER_ALL,LOCATION_GRAVE|LOCATION_MZONE)
end
function s.revfilter(c,e,tp)
 return c:IsMonster() and c:IsLevel(9)
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsExistingMatchingCard(s.recfilter,tp,LOCATION_GRAVE,0,3,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.recfilter),tp,LOCATION_GRAVE,0,3,3,nil)
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)<3 then return end
 if not Duel.IsExistingMatchingCard(s.oppfilter,tp,0,LOCATION_MZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local og=Duel.SelectMatchingCard(tp,s.oppfilter,tp,0,LOCATION_MZONE,1,1,nil)
 local tc=og:GetFirst()
 local high=tc and tc:IsLevelAbove(9)
 if Duel.SendtoDeck(og,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 if not high or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp) then return end
 if not Duel.SelectEffectYesNo(tp,e:GetHandler()) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP_ATTACK)
end
