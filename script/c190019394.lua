-- Harbinger Technique: Final Jest Expansion
-- Creation Pack 3 Over Tempest; draft, not gameplay tested
local s,id=GetID()
local M,G,H=LOCATION_MZONE,LOCATION_GRAVE,LOCATION_HAND
local function exists(tp,f,loc,opp,n,exc,...)
 return Duel.IsExistingMatchingCard(f,tp,loc,opp,n or 1,exc,...)
end
local function choose(tp,f,loc,opp,lo,hi,hint,exc,...)
 Duel.Hint(HINT_SELECTMSG,tp,hint)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,lo,hi,exc,...)
end
local function recycle_filter(c,race)
 return c:IsMonster() and (not race or c:IsRace(race)) and c:IsAbleToDeckOrExtraAsCost()
end
local function recycle(e,tp,n,race,chk)
 if chk==0 then return exists(tp,recycle_filter,G,0,n,nil,race) end
 Duel.SendtoDeck(choose(tp,recycle_filter,G,0,n,n,HINTMSG_TODECK,nil,race),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
local function spfilter(c,e,tp,filter)
 return filter(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
local function canrevive(e,tp,filter,loc)
 return Duel.GetLocationCount(tp,M)>0 and exists(tp,spfilter,loc or G,0,1,nil,e,tp,filter)
end
local function revive(e,tp,filter,loc,optional)
 if not canrevive(e,tp,filter,loc) then return false end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local tc=choose(tp,spfilter,loc or G,0,1,1,HINTMSG_SPSUMMON,nil,e,tp,filter):GetFirst()
 return tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
end
local function register(c,monster,cost,tg,op,category,hard)
 local e=Effect.CreateEffect(c)
 e:SetType(monster and EFFECT_TYPE_IGNITION or EFFECT_TYPE_ACTIVATE)
 if monster then e:SetRange(M); e:SetCountLimit(1) else e:SetCode(EVENT_FREE_CHAIN) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 e:SetCategory(category)
 if cost then e:SetCost(cost) end
 e:SetTarget(tg); e:SetOperation(op); c:RegisterEffect(e)
end
local function ein(c) return c:IsCode(190019039) end
local function darkmachine(c) return c:IsMonster() and c:IsLevel(8) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) end
local function harbinger(c) return c:IsFaceup() and c:IsCode(190019477) end
local function monster_discard(c) return c:IsMonster() and c:IsAbleToGraveAsCost() end

local PRINCESS,JEST=160216046,160017058
s.listed_names={PRINCESS,JEST}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_CHANGE_CODE); e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetRange(G)
 e:SetValue(JEST); c:RegisterEffect(e)
 register(c,false,s.cost,s.target,s.operation,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND|CATEGORY_DESTROY,true)
end
function s.facegalaxy(c) return c:IsFaceup() and c:IsRace(RACE_GALAXY) end
function s.princess(c) return c:IsCode(PRINCESS) end
function s.jest(c) return c:IsCode(JEST) and c:IsAbleToHand() end
function s.fusion12(c) return s.facegalaxy(c) and c:IsLevel(12) and c:IsType(TYPE_FUSION) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return exists(tp,s.facegalaxy,M,0,1,nil) and recycle(e,tp,2,RACE_GALAXY,0) end
 recycle(e,tp,2,RACE_GALAXY,1)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return canrevive(e,tp,s.princess,G) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,G)
end
function s.operation(e,tp)
 if not revive(e,tp,s.princess,G,false) then return end
 if exists(tp,s.jest,G,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  local g=choose(tp,s.jest,G,0,1,1,HINTMSG_ATOHAND,nil)
  if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
 end
 if exists(tp,s.fusion12,M,0,1,nil) then
  local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
  if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
   Duel.BreakEffect(); Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
   Duel.Destroy(g:Select(tp,1,math.min(2,#g),nil),REASON_EFFECT)
  end
 end
end
