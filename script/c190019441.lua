-- Reino Heart Samasara The Servitor of Time / DARK Level 8 Warrior/Fusion
-- [REQUIREMENT] Opponent has 4+ GY cards; shuffle 'Veda's Samasara' (190019445)
-- from own GY into Deck.
-- [EFFECT] Once per Duel, invoke the EXISTING 190019445 turn-start snapshot
-- restoration. No new rewind script is created or overwritten.
-- LIMIT: 190019445's best-effort restoration is not a true engine-state rewind.


local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 -- Fusion Materials: 2 Level 4 Warriors with 1500 (current) ATK.
 Fusion.AddProcFunRep(c,s.matfilter,2,true)
 -- Contact Fusion by shuffling two eligible face-up monsters into your Deck.
 Fusion.AddContactProc(c,s.contactfilter,s.contactop,nil,nil,SUMMON_TYPE_FUSION,nil)
 
 -- Existing c190019445.lua is the snapshot provider; this card reuses it.
 Duel.LoadScript("c190019445.lua")
 if c190019445 and c190019445.remember_turn_start
   and not c190019445.global_check then
  c190019445.global_check=true
  local watcher=Effect.GlobalEffect()
  watcher:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  watcher:SetCode(EVENT_PHASE_START+PHASE_DRAW)
  watcher:SetOperation(c190019445.remember_turn_start)
  Duel.RegisterEffect(watcher,0)
 end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCategory(CATEGORY_TODECK)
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


local VEDAS_SAMASARA=190019445
s.listed_names={VEDAS_SAMASARA}
function s.condition(e,tp)
 return Duel.GetFieldGroupCount(tp,0,LOCATION_GRAVE)>=4
  and Duel.GetFlagEffect(tp,id)==0
  and c190019445~=nil and c190019445.previous~=nil
end
function s.vedafilter(c) return c:IsCode(VEDAS_SAMASARA) and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.vedafilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.vedafilter),tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if not c190019445 or not c190019445.previous then return end
 Duel.RegisterFlagEffect(tp,id,0,0,1)
 c190019445.activate(e,tp,eg,ep,ev,re,r,rp)
end
