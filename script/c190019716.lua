local s,id=GetID()
local SET=0x135
function s.initial_effect(c)
c:EnableReviveLimit()
Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_CYBERSE),2,2,s.lcheck)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
e1:SetCode(EVENT_SPSUMMON_SUCCESS)
e1:SetCountLimit(1,{id,1})
e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end)
e1:SetProperty(EFFECT_FLAG_DELAY)
e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
e1:SetTarget(s.decktg)
e1:SetOperation(s.deckop)
c:RegisterEffect(e1)
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_IGNITION)
e2:SetCode(EVENT_FREE_CHAIN)
e2:SetRange(LOCATION_MZONE)
e2:SetCountLimit(1,{id,2})
e2:SetCost(s.cost)
e2:SetCategory(CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
e2:SetTarget(s.choicetg)
e2:SetOperation(s.choiceop)
c:RegisterEffect(e2)
local e3=Effect.CreateEffect(c)
e3:SetType(EFFECT_TYPE_QUICK_O)
e3:SetCode(EVENT_FREE_CHAIN)
e3:SetRange(LOCATION_MZONE)
e3:SetCountLimit(1,{id,3})
e3:SetCondition(function(e,tp) return Duel.IsMainPhase() and Duel.GetTurnPlayer()~=tp end)
e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
e3:SetTarget(s.linktg)
e3:SetOperation(s.linkop)
c:RegisterEffect(e3)

end
function s.ign(c) return c:IsSetCard(SET) and c:IsMonster() end
function s.sp(c,e,tp) return s.ign(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end end
function s.selfop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler(),e,tp) end end
function s.revop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,e:GetHandler(),e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
function s.lf(c,mc) return c:IsRace(RACE_CYBERSE) and c:IsLinkSummonable(mc) end
function s.linktg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.lf,tp,LOCATION_EXTRA,0,1,nil,e:GetHandler()) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.linkop(e,tp) local c=e:GetHandler() if not c:IsRelateToEffect(e) then return end local g=Duel.SelectMatchingCard(tp,s.lf,tp,LOCATION_EXTRA,0,1,1,nil,c) if #g>0 then Duel.LinkSummon(tp,g:GetFirst(),c) end end
function s.main() return Duel.IsMainPhase() end
function s.lcheck(g) return g:IsExists(Card.IsSetCard,1,nil,SET) end
function s.decktg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,e:GetHandler():GetLinkedZone(tp))>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.deckop(e,tp) local z=e:GetHandler():GetLinkedZone(tp) if Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_DECK,0,1,1,nil,e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP,z) end end
-- Link Monsters return to the Extra Deck, not the Main Deck.
function s.cf(c)
 return c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK)
  and (c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()))
  and c:IsAbleToExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,2,nil)
 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,2,2,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.rf(c,e,tp) return c:IsRace(RACE_CYBERSE) and c:IsLinkMonster() and c:GetLink()<=3 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.choices(e,tp)
 return {Duel.IsPlayerCanDraw(tp,1),
  Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_GRAVE,0,1,nil,e,tp),
  Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)}
end
function s.choicetg(e,tp,eg,ep,ev,re,r,rp,chk)
 local available=s.choices(e,tp)
 if chk==0 then return available[1] or available[2] or available[3] end
 local opts,map={},{}
 for i=1,3 do
  if available[i] then opts[#opts+1]=aux.Stringid(id,i-1) map[#map+1]=i end
 end
 local n=map[Duel.SelectOption(tp,table.unpack(opts))+1]
 e:SetLabel(n)
 if n==1 then
  e:SetCategory(CATEGORY_DRAW)
  Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
 elseif n==2 then
  e:SetCategory(CATEGORY_SPECIAL_SUMMON)
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
 else
  e:SetCategory(CATEGORY_TOHAND)
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
 end
end
function s.choiceop(e,tp)
 local n=e:GetLabel()
 if n==1 then
  Duel.Draw(tp,1,REASON_EFFECT)
 elseif n==2 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  local g=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 elseif n==3 then
  local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,2,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end
 end
end
