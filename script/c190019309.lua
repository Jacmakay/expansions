-- Endless Darkness Buster Dragon
-- Creation Pack 3 Over Tempest / Rush Duel
local s,id=GetID()
local HANDY,ALT,ORDER=160006013,160022000,160421024
local ZIXA,TEMPEST=190019307,190019301
local ULTIME,REVERSAL,CHAOS=190019201,190019208,190019209
local JURAGEN,SLIFER=190019450,190019367
local DRAGIAS,STAR=160302001,160204026
local function has(tp,f,loc,opp,n,ex,...)
 return Duel.IsExistingMatchingCard(f,tp,loc,opp,n or 1,ex,...)
end
local function pick(tp,f,loc,opp,min,max,hint,ex,...)
 Duel.Hint(HINT_SELECTMSG,tp,hint)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,ex,...)
end
local function yes(tp,i) return Duel.SelectYesNo(tp,aux.Stringid(id,i or 0)) end
local function single(c,code,value,range)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(range)
 e:SetValue(value)
 c:RegisterEffect(e)
end
local ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
local function temporary(c,code,value,reset,count)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(reset or ENDRESET,count or 1)
 c:RegisterEffect(e)
end
local function ready(c,e) return c:IsFaceup() and c:IsRelateToEffect(e) end
local function face(c) return c:IsFaceup() end
local function handy(c) return c:IsCode(HANDY,ALT) end
local function facehandy(c) return c:IsFaceup() and handy(c) end
local function facezixa(c) return c:IsFaceup() and c:IsCode(ZIXA) end
local function wind(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_WIND) end
local function wind1200(c) return wind(c) and c:IsDefense(1200) end
local function dragon(c) return c:IsMonster() and c:IsRace(RACE_DRAGON) end
local function lightdark(c) return c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK) end
local function extratype(c) return c:IsType(TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) end
-- Never call IsAbleToDeckOrExtra or IsAbleToDeckOrExtraAsCost.
local function deckable(c)
 if extratype(c) and Card.IsAbleToExtra then return c:IsAbleToExtra() end
 return c:IsAbleToDeck()
end
local function deckcost(c)
 if extratype(c) and Card.IsAbleToExtraAsCost then return c:IsAbleToExtraAsCost() end
 return c:IsAbleToDeckAsCost()
end
local function rcfilter(c,f) return f(c) and deckcost(c) end
local function handfilter(c,f) return f(c) and c:IsAbleToHand() and not (c:IsMonster() and extratype(c)) end
local function canrecover(tp,f,ex) return has(tp,handfilter,LOCATION_GRAVE,0,1,ex,f) end
local function recover(tp,f,optional,i)
 if not canrecover(tp,f) or (optional and not yes(tp,i)) then return false end
 local g=pick(tp,handfilter,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND,nil,f)
 Duel.SendtoHand(g,nil,REASON_EFFECT)
 local h=g:Filter(Card.IsLocation,nil,LOCATION_HAND)
 if #h==0 then return false end
 Duel.ConfirmCards(1-tp,h)
 return true
end
local function spfilter(c,e,tp,f) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
local function canrevive(e,tp,f,ex)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and has(tp,spfilter,LOCATION_GRAVE,0,1,ex,e,tp,f)
end
local function revive(e,tp,f,optional,i)
 if not canrevive(e,tp,f) or (optional and not yes(tp,i)) then return false end
 local g=pick(tp,spfilter,LOCATION_GRAVE,0,1,1,HINTMSG_SPSUMMON,nil,e,tp,f)
 return Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end
local function ign(c,cost,hard,category)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 if category then e:SetCategory(category) end
 if cost then e:SetCost(cost) end
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
local function trap(c,events,cond,cost,category)
 for _,event in ipairs(events) do
  local e=Effect.CreateEffect(c)
  e:SetType(EFFECT_TYPE_ACTIVATE)
  e:SetCode(event)
  if category then e:SetCategory(category) end
  e:SetCondition(cond)
  if cost then e:SetCost(cost) end
  e:SetTarget(s.tg)
  e:SetOperation(s.op)
  c:RegisterEffect(e)
 end
end
local function opponent_summon(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(function(c,p) return c:IsControler(p) and c:IsFaceup() end,1,nil,1-tp)
end
local function summon_from_hand(c,condition)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(function(e,c)
  if not c then return true end
  local tp=c:GetControler()
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and condition(tp)
 end)
 c:RegisterEffect(e)
end
local function recycle(n,f,remain)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  local g=Duel.GetMatchingGroup(rcfilter,tp,LOCATION_GRAVE,0,nil,f)
  if not remain then
   if chk==0 then return #g>=n end
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
   Duel.SendtoDeck(g:Select(tp,n,n,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
   return
  end
  local check=function(sg,e,tp,mg) return remain(e,tp,sg) end
  if chk==0 then return #g>=n and aux.SelectUnselectGroup(g,e,tp,n,n,check,0) end
  local sg=aux.SelectUnselectGroup(g,e,tp,n,n,check,1,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
 end
end
local function mill(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
  Duel.DiscardDeck(tp,n,REASON_COST)
 end
end
local function boardcard(c)
 return not c:IsMonster() or not Card.IsNotMaximumModeSide or c:IsNotMaximumModeSide()
end
local function destroy(tp,f,max,optional,i)
 if not has(tp,f,0,LOCATION_ONFIELD) or (optional and not yes(tp,i)) then return false end
 local g=pick(tp,f,0,LOCATION_ONFIELD,1,max,HINTMSG_DESTROY,nil)
 return Duel.Destroy(g,REASON_EFFECT)>0
end

s.listed_names={ULTIME,CHAOS,REVERSAL}
function s.costfilter(c) return c:IsMonster() and c:IsRace(RACE_DRAGON|RACE_GALAXY) end
function s.recovery(c) return c:IsCode(CHAOS,REVERSAL) end
function s.revival(c) return c:IsMonster() and c:IsLevel(4) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_GALAXY|RACE_SPELLCASTER) end
function s.remain(e,tp,sg) return canrecover(tp,s.recovery,sg) or canrevive(e,tp,s.revival,sg) end
function s.matfilter(c) return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsAbleToGrave() end
function s.initial_effect(c)
 single(c,EFFECT_ADD_ATTRIBUTE,ATTRIBUTE_LIGHT,LOCATION_MZONE|LOCATION_GRAVE)
 summon_from_hand(c,function(tp) return has(tp,function(tc) return tc:IsFaceup() and tc:IsCode(ULTIME) end,LOCATION_MZONE,0) end)
 ign(c,recycle(2,s.costfilter,s.remain),true,CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.remain(e,tp,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local a,b=canrecover(tp,s.recovery),canrevive(e,tp,s.revival)
 if not a and not b then return end
 local choice=a and 0 or 1
 if a and b then choice=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1)) end
 if choice==0 then recover(tp,s.recovery)
 elseif revive(e,tp,s.revival) then
  Duel.BreakEffect()
  local ft=Fusion.SummonEffTG(nil,s.matfilter)
  if ft(e,tp,eg,ep,ev,re,r,rp,0) and yes(tp,2) then
   Fusion.SummonEffOP(nil,s.matfilter)(e,tp,eg,ep,ev,re,r,rp)
  end
 end
end
