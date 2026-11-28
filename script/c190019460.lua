-- Infinity, Time, and Tides / Normal Trap
-- Trigger: when opponent Normal/Special Summons a monster.
-- [REQUIREMENT] Shuffle 3 monsters of 3 DISTINCT Types from own GY to Deck.
-- [EFFECT] All monsters you control gain 1500 ATK this turn. If all 3
-- returned monsters were Level 10+, destroy 1 opposing card.
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_SUMMON_SUCCESS)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_ATKCHANGE|CATEGORY_DESTROY)
 e1:SetCondition(s.condition)
 e1:SetCost(s.cost)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
end
function s.condition(e,tp,eg)
 return eg:IsExists(Card.IsControler,1,nil,1-tp)
end
function s.gyfilter(c) return c:IsMonster() and c:IsAbleToDeckAsCost() end
function s.hasthree(g)
 local races={}
 for tc in aux.Next(g) do races[tc:GetRace()]=true end
 local n=0
 for _ in pairs(races) do n=n+1 end
 return n>=3
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local avail=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return s.hasthree(avail) end
 -- Sequential choices maintain distinct Types. Only allow a first or second
 -- selection if enough different Types remain for subsequent selections.
 local selected=Group.CreateGroup()
 local used={}
 for i=1,3 do
  local legal=avail:Filter(function(c)
   if used[c:GetRace()] then return false end
   local variants={[c:GetRace()]=true}
   for k in pairs(used) do variants[k]=true end
   local unseen={}
   for tc in aux.Next(avail) do
    if not selected:IsContains(tc) and tc~=c and not variants[tc:GetRace()] then
     unseen[tc:GetRace()]=true
    end
   end
   local n=0
   for _ in pairs(unseen) do n=n+1 end
   return n>=3-i
  end,nil)
  if #legal==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local sg=legal:Select(tp,1,1,nil)
  local tc=sg:GetFirst()
  selected:AddCard(tc)
  used[tc:GetRace()]=true
 end
 local high=true
 for tc in aux.Next(selected) do if not tc:IsLevelAbove(10) then high=false end end
 local moved=Duel.SendtoDeck(selected,nil,SEQ_DECKSHUFFLE,REASON_COST)
 e:SetLabel((high and moved==3) and 1 or 0)
end
function s.faceup(c) return c:IsFaceup() and c:IsMonster() end
function s.desfilter(c) return c:IsDestructable() end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(s.faceup,tp,LOCATION_MZONE,0,nil)
 for tc in aux.Next(g) do
  local eff=Effect.CreateEffect(e:GetHandler())
  eff:SetType(EFFECT_TYPE_SINGLE)
  eff:SetCode(EFFECT_UPDATE_ATTACK)
  eff:SetValue(1500)
  eff:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  tc:RegisterEffect(eff)
 end
 if e:GetLabel()==0 or not Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_ONFIELD,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local d=Duel.SelectMatchingCard(tp,s.desfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.Destroy(d,REASON_EFFECT)
end
